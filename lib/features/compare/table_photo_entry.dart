import 'package:material_ui/material_ui.dart';

import 'product_form_model.dart';

/// "Fotografiar tabla": captura la foto, llama a la IA con visión y rellena
/// el [ProductFormModel]. Sobreescribible en tests; si un override devuelve
/// null, los botones quedan deshabilitados.
abstract class TablePhotoEntry {
  Future<void> run(BuildContext context, ProductFormModel model);
}
