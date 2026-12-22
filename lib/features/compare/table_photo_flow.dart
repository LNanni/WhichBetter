import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../ai/ai_provider.dart';
import '../../ai/vision_support.dart';
import 'comparison_controller.dart';
import 'nutrition_extraction.dart';
import 'photo_picker.dart';
import 'product_form_model.dart';
import 'table_photo_entry.dart';

/// Flujo "Fotografiar tabla": foto -> IA con visión -> formulario a revisar.
/// La imagen vive solo en memoria durante la llamada: el archivo temporal se
/// borra siempre y nada se guarda ni se loguea (NFR-02).
class AiTablePhotoEntry implements TablePhotoEntry {
  AiTablePhotoEntry(this._ref);

  final Ref _ref;

  @override
  Future<void> run(BuildContext context, ProductFormModel model) async {
    final provider = _ref.read(aiProviderProvider);
    if (provider == null) {
      await _info(
        context,
        'Falta configurar el proveedor de IA',
        'Configurá tu proveedor y modelo en Ajustes para leer la tabla.',
        settings: true,
      );
      return;
    }
    final support = visionSupport(provider.type, provider.model);
    if (support != VisionSupport.supported) {
      final proceed = await _confirmVision(context, provider.model, support);
      if (!proceed || !context.mounted) return;
    }

    final source = await _chooseSource(context);
    if (source == null || !context.mounted) return;

    final XFile? file;
    try {
      file = await _ref.read(photoPickerProvider).pick(source);
    } on PhotoPermissionDenied {
      if (context.mounted) await _permissionDenied(context);
      return;
    } catch (_) {
      if (context.mounted) {
        await _failure(
          context,
          model,
          'No pudimos abrir la cámara o la galería.',
        );
      }
      return;
    }
    if (file == null || !context.mounted) return;

    // Los bytes se leen en memoria y el temporal se borra de inmediato.
    ImageInput image;
    try {
      image = ImageInput(
        bytes: await file.readAsBytes(),
        mimeType: _mimeType(file),
      );
    } catch (_) {
      await _deleteTemp(file);
      if (context.mounted) {
        await _failure(context, model, 'No pudimos leer la foto.');
      }
      return;
    } finally {
      await _deleteTemp(file);
    }
    if (!context.mounted) return;

    final nav = Navigator.of(context, rootNavigator: true);
    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        useRootNavigator: true,
        builder: (_) => const _AnalyzingDialog(),
      ),
    );
    NutritionExtraction? extraction;
    Object? error;
    try {
      extraction = await NutritionExtractionService(provider).extract(image);
    } catch (e) {
      error = e;
    } finally {
      nav.pop();
    }
    if (!context.mounted) return;

    if (error != null) {
      await _handleError(context, model, provider.model, error);
      return;
    }
    if (extraction!.isEmpty) {
      await _failure(
        context,
        model,
        'No pudimos leer la tabla nutricional en la foto. Probá de nuevo con '
        'más luz y la tabla bien enfocada y de frente.',
      );
      return;
    }
    model.applyExtraction(extraction);
  }

  Future<void> _handleError(
    BuildContext context,
    ProductFormModel model,
    String modelName,
    Object error,
  ) async {
    switch (error) {
      case AIVisionUnsupportedException():
        await _confirmVision(context, modelName, VisionSupport.unsupported);
      case AIAuthException():
        await _info(
          context,
          error.message,
          'Revisá tu key en Ajustes.',
          settings: true,
        );
      case AINetworkException():
        await _failure(context, model, error.message);
      case AIException():
        await _failure(context, model, error.message);
      default:
        await _failure(context, model, 'Ocurrió un error inesperado.');
    }
  }

  static String _mimeType(XFile f) {
    final declared = f.mimeType;
    if (declared != null && declared.startsWith('image/')) return declared;
    final p = f.path.toLowerCase();
    if (p.endsWith('.png')) return 'image/png';
    if (p.endsWith('.webp')) return 'image/webp';
    if (p.endsWith('.heic')) return 'image/heic';
    return 'image/jpeg';
  }

  static Future<void> _deleteTemp(XFile f) async {
    try {
      final file = File(f.path);
      if (await file.exists()) await file.delete();
    } catch (_) {
      // Mejor esfuerzo: el cache del sistema lo limpia igual.
    }
  }

  /// true = continuar. Para "unsupported" siempre devuelve false (el aviso
  /// ofrece cambiar de modelo o cargar a mano).
  Future<bool> _confirmVision(
    BuildContext context,
    String modelName,
    VisionSupport support,
  ) async {
    final unsupported = support == VisionSupport.unsupported;
    final choice = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          unsupported
              ? 'Tu modelo ($modelName) no acepta imágenes'
              : 'No sabemos si tu modelo acepta imágenes',
        ),
        content: Text(
          unsupported
              ? 'Para leer la tabla desde una foto necesitás un modelo con '
                    'visión. Podés cambiar el modelo en Ajustes o cargar los '
                    'datos a mano.'
              : 'Tu modelo ($modelName) puede no funcionar con imágenes. '
                    'Podés probar igual, cambiar el modelo en Ajustes o '
                    'cargar los datos a mano.',
        ),
        actions: [
          TextButton(
            key: const Key('vision_manual'),
            onPressed: () => Navigator.pop(ctx, 'manual'),
            child: const Text('Cargar a mano'),
          ),
          TextButton(
            key: const Key('vision_change'),
            onPressed: () => Navigator.pop(ctx, 'change'),
            child: const Text('Cambiar modelo'),
          ),
          if (!unsupported)
            FilledButton(
              key: const Key('vision_continue'),
              onPressed: () => Navigator.pop(ctx, 'continue'),
              child: const Text('Continuar'),
            ),
        ],
      ),
    );
    if (choice == 'change' && context.mounted) {
      await GoRouter.of(context).push<void>('/settings');
    }
    return choice == 'continue';
  }

  Future<ImageSource?> _chooseSource(BuildContext context) {
    return showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              key: const Key('source_camera'),
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Sacar foto'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              key: const Key('source_gallery'),
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Elegir de la galería'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _permissionDenied(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Falta el permiso de cámara'),
        content: const Text(
          'Necesitamos acceso a la cámara para fotografiar la tabla.\n\n'
          'Para habilitarlo: tocá "Abrir ajustes", entrá a "Permisos", '
          'después a "Cámara" y elegí "Permitir solo mientras se usa la '
          'app". Después volvé acá. También podés elegir una foto de la '
          'galería o cargar los datos a mano.',
        ),
        actions: [
          TextButton(
            key: const Key('perm_manual'),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cargar a mano'),
          ),
          FilledButton.icon(
            key: const Key('perm_settings'),
            onPressed: openAppSettings,
            icon: const Icon(Icons.settings),
            label: const Text('Abrir ajustes'),
          ),
        ],
      ),
    );
  }

  /// Falla recuperable: "Repetir foto" vuelve a empezar.
  Future<void> _failure(
    BuildContext context,
    ProductFormModel model,
    String message,
  ) async {
    final retry = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('No pudimos leer la tabla'),
        content: Text(message),
        actions: [
          TextButton(
            key: const Key('photo_manual'),
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cargar a mano'),
          ),
          FilledButton(
            key: const Key('photo_retry'),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Repetir foto'),
          ),
        ],
      ),
    );
    if (retry == true && context.mounted) await run(context, model);
  }

  Future<void> _info(
    BuildContext context,
    String title,
    String message, {
    bool settings = false,
  }) async {
    final goSettings = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cerrar'),
          ),
          if (settings)
            FilledButton(
              key: const Key('info_settings'),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Ir a Ajustes'),
            ),
        ],
      ),
    );
    if (goSettings == true && context.mounted) {
      await GoRouter.of(context).push<void>('/settings');
    }
  }
}

class _AnalyzingDialog extends StatelessWidget {
  const _AnalyzingDialog();

  @override
  Widget build(BuildContext context) {
    return const PopScope(
      canPop: false,
      child: AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 20),
            Expanded(child: Text('Analizando la tabla…')),
          ],
        ),
      ),
    );
  }
}
