import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'product.dart';

/// Estado del formulario de un producto (textos, unidad y errores).
class ProductFormModel extends ChangeNotifier {
  final controllers = {
    for (final f in ProductField.values) f: TextEditingController(),
  };
  ProductUnit unit = ProductUnit.kg;
  Map<ProductField, String> errors = const {};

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
    if (errors.containsKey(f)) {
      errors = {...errors}..remove(f);
      notifyListeners();
    }
  }

  @override
  void dispose() {
    for (final c in controllers.values) {
      c.dispose();
    }
    super.dispose();
  }
}

class ProductFormCard extends StatelessWidget {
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
        ),
        onChanged: (_) => model.clearError(f),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
