import 'package:material_ui/material_ui.dart';

import '../../data/open_food_facts_client.dart';
import 'nutrition_extraction.dart';
import 'product.dart';

/// Estado del formulario de un producto (textos, unidad y errores).
class ProductFormModel extends ChangeNotifier {
  final controllers = {
    for (final f in ProductField.values) f: TextEditingController(),
  };
  ProductUnit unit = ProductUnit.kg;
  Map<ProductField, String> errors = const {};

  /// Código escaneado cuyos datos se autocompletaron desde Open Food Facts.
  String? offCode;

  /// Consultando Open Food Facts.
  bool loading = false;

  /// Campos que OFF no trajo y el usuario debe completar.
  Set<ProductField> pending = const {};

  /// Texto de ayuda de los campos [pending] según el origen de los datos.
  String pendingHint = 'No vino de Open Food Facts: completalo';

  /// Campos leídos de la foto que la IA marcó como dudosos.
  Set<ProductField> uncertain = const {};

  /// Los datos actuales se leyeron de una foto de la tabla nutricional.
  bool fromPhoto = false;

  ProductInput get input => ProductInput(
    name: controllers[ProductField.name]!.text,
    unit: unit,
    price: controllers[ProductField.price]!.text,
    energy: controllers[ProductField.energy]!.text,
    protein: controllers[ProductField.protein]!.text,
    carbs: controllers[ProductField.carbs]!.text,
    sugars: controllers[ProductField.sugars]!.text,
    fat: controllers[ProductField.fat]!.text,
    saturatedFat: controllers[ProductField.saturatedFat]!.text,
    sodium: controllers[ProductField.sodium]!.text,
    fiber: controllers[ProductField.fiber]!.text,
  );

  /// Valida y marca los campos con error.
  ProductValidation validate() {
    final v = input.validate();
    errors = v.errors;
    notifyListeners();
    return v;
  }

  void setUnit(ProductUnit u) {
    unit = u;
    notifyListeners();
  }

  void clearError(ProductField f) {
    final hadError = errors.containsKey(f);
    final wasPending = pending.contains(f);
    final wasUncertain = uncertain.contains(f);
    if (hadError) errors = {...errors}..remove(f);
    if (wasPending) pending = {...pending}..remove(f);
    if (wasUncertain) uncertain = {...uncertain}..remove(f);
    if (hadError || wasPending || wasUncertain) notifyListeners();
  }

  void setLoading(bool v) {
    loading = v;
    notifyListeners();
  }

  /// Autocompleta nombre, unidad y nutrientes desde OFF. El precio no se toca.
  /// Lo que OFF no trae queda vacío y marcado para completar.
  void applyOff(OffProduct p) {
    final values = <ProductField, String?>{
      ProductField.name: p.name,
      ProductField.energy: formatDecimal(p.energyKcal),
      ProductField.protein: formatDecimal(p.proteinG),
      ProductField.carbs: formatDecimal(p.carbsG),
      ProductField.sugars: formatDecimal(p.sugarsG),
      ProductField.fat: formatDecimal(p.fatG),
      ProductField.saturatedFat: formatDecimal(p.saturatedFatG),
      ProductField.sodium: formatDecimal(p.sodiumMg),
      ProductField.fiber: formatDecimal(p.fiberG),
    };
    final missing = <ProductField>{};
    values.forEach((f, v) {
      controllers[f]!.text = v ?? '';
      if (v == null &&
          f != ProductField.saturatedFat &&
          f != ProductField.fiber) {
        missing.add(f);
      }
    });
    unit = p.unit;
    offCode = p.code;
    pending = missing;
    pendingHint = 'No vino de Open Food Facts: completalo';
    uncertain = const {};
    fromPhoto = false;
    errors = const {};
    notifyListeners();
  }

  /// Rellena desde la foto de la tabla. El nombre y la unidad solo si vienen
  /// y el nombre está vacío; nunca toca el precio. Los obligatorios que
  /// quedan vacíos se marcan como pendientes y los dudosos como "revisá".
  void applyExtraction(NutritionExtraction e) {
    final nameCtrl = controllers[ProductField.name]!;
    if (e.name != null && nameCtrl.text.trim().isEmpty) nameCtrl.text = e.name!;
    if (e.unit != null) unit = e.unit!;
    for (final f in nutrientJsonKeys.values) {
      controllers[f]!.text = formatDecimal(e.values[f]) ?? '';
    }
    const optional = {ProductField.saturatedFat, ProductField.fiber};
    pending = {
      if (nameCtrl.text.trim().isEmpty) ProductField.name,
      for (final f in nutrientJsonKeys.values)
        if (controllers[f]!.text.isEmpty && !optional.contains(f)) f,
    };
    pendingHint = 'No se leyó en la foto: completalo';
    uncertain = {
      for (final f in e.uncertain)
        if (controllers[f]!.text.isNotEmpty) f,
    };
    fromPhoto = true;
    offCode = null;
    errors = const {};
    notifyListeners();
  }

  @override
  void dispose() {
    for (final c in controllers.values) {
      c.dispose();
    }
    super.dispose();
  }
}
