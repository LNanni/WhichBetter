import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/open_food_facts_client.dart';
import 'entry_methods.dart';
import 'product.dart';
import 'product_form_model.dart';

export 'product_form_model.dart';

class ProductFormCard extends ConsumerWidget {
  const ProductFormCard({
    super.key,
    required this.id,
    required this.title,
    required this.model,
  });

  /// 'a' o 'b': prefijo de las keys de los campos (a_name, a_price, ...).
  final String id;
  final String title;
  final ProductFormModel model;

  static const _labels = {
    ProductField.name: 'Nombre',
    ProductField.energy: 'Energía (kcal)',
    ProductField.protein: 'Proteínas (g)',
    ProductField.carbs: 'Hidratos de carbono (g)',
    ProductField.sugars: 'Azúcares (g)',
    ProductField.fat: 'Grasas totales (g)',
    ProductField.saturatedFat: 'Grasas saturadas (g) - opcional',
    ProductField.sodium: 'Sodio (mg)',
    ProductField.fiber: 'Fibra (g) - opcional',
  };

  Widget _field(ProductField f, String label, {bool text = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        key: Key('${id}_${f.name}'),
        controller: model.controllers[f],
        keyboardType: text
            ? TextInputType.text
            : const TextInputType.numberWithOptions(decimal: true),
        textCapitalization: text
            ? TextCapitalization.sentences
            : TextCapitalization.none,
        inputFormatters: text
            ? null
            : [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          errorText: model.errors[f],
          helperText: model.pending.contains(f)
              ? model.pendingHint
              : model.uncertain.contains(f)
              ? 'Revisá este valor'
              : null,
        ),
        onChanged: (_) => model.clearError(f),
      ),
    );
  }

  Future<void> _scan(BuildContext context, WidgetRef ref) async {
    final code = await ref.read(barcodeScannerProvider)(context);
    if (code == null || !context.mounted) return;
    await _lookup(context, ref, code);
  }

  Future<void> _lookup(BuildContext context, WidgetRef ref, String code) async {
    model.setLoading(true);
    OffResult result;
    try {
      result = await ref.read(offClientProvider).fetch(code);
    } catch (_) {
      result = const OffNetworkError();
    } finally {
      model.setLoading(false);
    }
    if (!context.mounted) return;
    switch (result) {
      case OffFound(:final product):
        model.applyOff(product);
      case OffNotFound():
        await _showNotFound(context, ref, code);
      case OffNetworkError():
        await _showError(context, ref, code);
    }
  }

  Future<void> _showNotFound(
    BuildContext context,
    WidgetRef ref,
    String code,
  ) async {
    final photo = ref.read(tablePhotoEntryProvider);
    final choice = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('No encontramos este producto'),
        content: Text(
          'El código $code no está en Open Food Facts. Podés fotografiar la '
          'tabla nutricional o cargar los datos a mano.',
        ),
        actions: [
          TextButton(
            key: const Key('notfound_photo'),
            // Punto de extensión: se habilita cuando hay TablePhotoEntry.
            onPressed: photo == null ? null : () => Navigator.pop(ctx, 'photo'),
            child: Text(
              photo == null
                  ? 'Fotografiar tabla (próximamente)'
                  : 'Fotografiar tabla',
            ),
          ),
          FilledButton(
            key: const Key('notfound_manual'),
            onPressed: () => Navigator.pop(ctx, 'manual'),
            child: const Text('Cargar a mano'),
          ),
        ],
      ),
    );
    if (choice == 'photo' && context.mounted) {
      await photo!.run(context, model);
    }
  }

  Future<void> _showError(
    BuildContext context,
    WidgetRef ref,
    String code,
  ) async {
    final retry = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('No pudimos consultar Open Food Facts'),
        content: const Text(
          'Revisá tu conexión a internet. Podés reintentar o cargar los '
          'datos a mano.',
        ),
        actions: [
          TextButton(
            key: const Key('error_manual'),
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cargar a mano'),
          ),
          FilledButton(
            key: const Key('error_retry'),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Reintentar'),
          ),
        ],
      ),
    );
    if (retry == true && context.mounted) await _lookup(context, ref, code);
  }

  Widget _entryButtons(BuildContext context, WidgetRef ref) {
    final photo = ref.watch(tablePhotoEntryProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.tonalIcon(
          key: Key('${id}_scan'),
          onPressed: model.loading ? null : () => _scan(context, ref),
          icon: const Icon(Icons.qr_code_scanner),
          label: const Text('Escanear código'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          key: Key('${id}_photo'),
          onPressed: photo == null || model.loading
              ? null
              : () => photo.run(context, model),
          icon: const Icon(Icons.photo_camera_outlined),
          label: Text(
            photo == null
                ? 'Fotografiar tabla (próximamente)'
                : 'Fotografiar tabla',
          ),
        ),
        const SizedBox(height: 16),
        Text('Cargar a mano', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        if (model.loading) ...[
          const LinearProgressIndicator(key: Key('off_loading')),
          const SizedBox(height: 8),
        ],
        if (model.fromPhoto)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Datos leídos de la foto, revisalos antes de comparar. '
                    'El precio lo ingresás vos.',
                    key: Key('${id}_photo_banner'),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                TextButton(
                  key: Key('${id}_photo_retry'),
                  onPressed: photo == null
                      ? null
                      : () => photo.run(context, model),
                  child: const Text('Repetir foto'),
                ),
              ],
            ),
          ),
        if (model.offCode != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              'Código escaneado: ${model.offCode}\n'
              'Datos de Open Food Facts, revisalos. El precio lo ingresás vos.',
              key: Key('${id}_off_banner'),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListenableBuilder(
      listenable: model,
      builder: (context, _) {
        final unit = model.unit;
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                _entryButtons(context, ref),
                _field(
                  ProductField.name,
                  _labels[ProductField.name]!,
                  text: true,
                ),
                SegmentedButton<ProductUnit>(
                  key: Key('${id}_unit'),
                  segments: [
                    for (final u in ProductUnit.values)
                      ButtonSegment(value: u, label: Text(u.priceLabel)),
                  ],
                  selected: {unit},
                  onSelectionChanged: (s) => model.setUnit(s.first),
                ),
                const SizedBox(height: 12),
                _field(ProductField.price, 'Precio (ARS ${unit.priceLabel})'),
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    'Nutrientes ${unit.nutrientsLabel}',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                for (final f in [
                  ProductField.energy,
                  ProductField.protein,
                  ProductField.carbs,
                  ProductField.sugars,
                  ProductField.fat,
                  ProductField.saturatedFat,
                  ProductField.sodium,
                  ProductField.fiber,
                ])
                  _field(f, _labels[f]!),
              ],
            ),
          ),
        );
      },
    );
  }
}
