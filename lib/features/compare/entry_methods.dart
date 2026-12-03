import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paths.dart';
import 'product_form.dart';

/// Abre el escáner y devuelve el código leído (null si se cancela).
/// Sobreescribible en tests para no depender de la cámara.
typedef BarcodeScanner = Future<String?> Function(BuildContext context);

final barcodeScannerProvider = Provider<BarcodeScanner>(
  (ref) =>
      (context) => GoRouter.of(context).push<String>(scanPath),
);

/// PUNTO DE EXTENSIÓN (etapa 5): "Fotografiar tabla".
/// La etapa 5 sobreescribe [tablePhotoEntryProvider] con una implementación
/// que capture la foto, llame a la IA y rellene el [ProductFormModel].
/// Mientras sea null, el botón se muestra deshabilitado ("Próximamente").
abstract class TablePhotoEntry {
  Future<void> run(BuildContext context, ProductFormModel model);
}

final tablePhotoEntryProvider = Provider<TablePhotoEntry?>((ref) => null);
