import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/paths.dart';
import 'table_photo_entry.dart';
import 'table_photo_flow.dart';

export 'table_photo_entry.dart';

/// Abre el escáner y devuelve el código leído (null si se cancela).
/// Sobreescribible en tests para no depender de la cámara.
typedef BarcodeScanner = Future<String?> Function(BuildContext context);

final barcodeScannerProvider = Provider<BarcodeScanner>(
  (ref) =>
      (context) => GoRouter.of(context).push<String>(scanPath),
);

final tablePhotoEntryProvider = Provider<TablePhotoEntry?>(
  (ref) => AiTablePhotoEntry(ref),
);
