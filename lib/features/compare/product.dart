/// Unidad de venta: el precio es por kg (sólidos) o por litro (líquidos).
enum ProductUnit {
  kg('kg', 'por kg', 'por 100 g'),
  l('l', 'por litro', 'por 100 ml');

  const ProductUnit(this.code, this.priceLabel, this.nutrientsLabel);

  /// Valor usado en el prompt y el contrato JSON.
  final String code;
  final String priceLabel;
  final String nutrientsLabel;

  static ProductUnit? fromCode(String? code) {
    for (final u in values) {
      if (u.code == code) return u;
    }
    return null;
  }
}

enum ProductField {
  name,
  price,
  energy,
  protein,
  carbs,
  sugars,
  fat,
  saturatedFat,
  sodium,
  fiber,
}

/// Número ≥ 0 aceptando coma decimal ("4500,50"). null si no es válido.
final _thousandsOnly = RegExp(r'^[1-9]\d{0,2}(\.\d{3})+$');

double? parseDecimal(String raw) {
  var s = raw.trim().replaceAll(' ', '');
  if (s.isEmpty) return null;
  if (s.contains(',')) {
    s = s.replaceAll('.', '').replaceAll(',', '.');
  } else if (_thousandsOnly.hasMatch(s)) {
    // Formato argentino sin decimales: "4.500" o "1.234.567" son miles.
    s = s.replaceAll('.', '');
  }
  final v = double.tryParse(s);
  if (v == null || v.isNaN || v.isInfinite) return null;
  return v;
}

class Product {
  const Product({
    required this.name,
    required this.unit,
    required this.priceArs,
    required this.energyKcal,
    required this.proteinG,
    required this.carbsG,
    required this.sugarsG,
    required this.fatG,
    required this.sodiumMg,
    this.saturatedFatG,
    this.fiberG,
  });

  final String name;
  final ProductUnit unit;

  /// ARS por [unit] (kg o litro).
  final double priceArs;

  // Nutrientes por 100 g o 100 ml.
  final double energyKcal;
  final double proteinG;
  final double carbsG;
  final double sugarsG;
  final double fatG;
  final double? saturatedFatG;
  final double sodiumMg;
  final double? fiberG;

  Map<String, Object?> toJson() => {
    'name': name,
    'unit': unit.code,
    'price_ars_per_unit': priceArs,
    'energy_kcal': energyKcal,
    'protein_g': proteinG,
    'carbs_g': carbsG,
    'sugars_g': sugarsG,
    'fat_g': fatG,
    'saturated_fat_g': saturatedFatG,
    'sodium_mg': sodiumMg,
    'fiber_g': fiberG,
  };

  factory Product.fromJson(Map<String, Object?> j) => Product(
    name: j['name'] as String,
    unit: ProductUnit.fromCode(j['unit'] as String?)!,
    priceArs: (j['price_ars_per_unit'] as num).toDouble(),
    energyKcal: (j['energy_kcal'] as num).toDouble(),
    proteinG: (j['protein_g'] as num).toDouble(),
    carbsG: (j['carbs_g'] as num).toDouble(),
    sugarsG: (j['sugars_g'] as num).toDouble(),
    fatG: (j['fat_g'] as num).toDouble(),
    saturatedFatG: (j['saturated_fat_g'] as num?)?.toDouble(),
    sodiumMg: (j['sodium_mg'] as num).toDouble(),
    fiberG: (j['fiber_g'] as num?)?.toDouble(),
  );
}

/// Valores crudos del formulario (texto).
class ProductInput {
  const ProductInput({
    this.name = '',
    this.unit = ProductUnit.kg,
    this.price = '',
    this.energy = '',
    this.protein = '',
    this.carbs = '',
    this.sugars = '',
    this.fat = '',
    this.saturatedFat = '',
    this.sodium = '',
    this.fiber = '',
  });

  final String name;
  final ProductUnit unit;
  final String price;
  final String energy;
  final String protein;
  final String carbs;
  final String sugars;
  final String fat;
  final String saturatedFat;
  final String sodium;
  final String fiber;

  ProductValidation validate() {
    final errors = <ProductField, String>{};

    double? required(ProductField f, String raw, {bool positive = false}) {
      if (raw.trim().isEmpty) {
        errors[f] = 'Campo obligatorio';
        return null;
      }
      final v = parseDecimal(raw);
      if (v == null) {
        errors[f] = 'Ingresá un número válido';
        return null;
      }
      if (v < 0) {
        errors[f] = 'No puede ser negativo';
        return null;
      }
      if (positive && v <= 0) {
        errors[f] = 'Debe ser mayor que 0';
        return null;
      }
      return v;
    }

    double? optional(ProductField f, String raw) {
      if (raw.trim().isEmpty) return null;
      final v = parseDecimal(raw);
      if (v == null) {
        errors[f] = 'Ingresá un número válido';
      } else if (v < 0) {
        errors[f] = 'No puede ser negativo';
        return null;
      }
      return v;
    }

    final trimmedName = name.trim();
    if (trimmedName.isEmpty) errors[ProductField.name] = 'Campo obligatorio';
    final priceV = required(ProductField.price, price, positive: true);
    final energyV = required(ProductField.energy, energy);
    final proteinV = required(ProductField.protein, protein);
    final carbsV = required(ProductField.carbs, carbs);
    final sugarsV = required(ProductField.sugars, sugars);
    final fatV = required(ProductField.fat, fat);
    final satV = optional(ProductField.saturatedFat, saturatedFat);
    final sodiumV = required(ProductField.sodium, sodium);
    final fiberV = optional(ProductField.fiber, fiber);

    if (sugarsV != null && carbsV != null && sugarsV > carbsV) {
      errors[ProductField.sugars] = 'No puede superar los hidratos de carbono';
    }
    if (satV != null && fatV != null && satV > fatV) {
      errors[ProductField.saturatedFat] = 'No puede superar las grasas totales';
    }

    if (errors.isNotEmpty) return ProductValidation(null, errors);
    return ProductValidation(
      Product(
        name: trimmedName,
        unit: unit,
        priceArs: priceV!,
        energyKcal: energyV!,
        proteinG: proteinV!,
        carbsG: carbsV!,
        sugarsG: sugarsV!,
        fatG: fatV!,
        saturatedFatG: satV,
        sodiumMg: sodiumV!,
        fiberG: fiberV,
      ),
      const {},
    );
  }
}

class ProductValidation {
  const ProductValidation(this.product, this.errors);

  final Product? product;
  final Map<ProductField, String> errors;

  bool get isValid => product != null;
}

/// Número en formato que [parseDecimal] entiende: coma decimal, sin miles,
/// hasta 2 decimales. null si [v] es null.
String? formatDecimal(double? v) {
  if (v == null || v.isNaN || v.isInfinite) return null;
  var s = v.toStringAsFixed(2);
  if (s.contains('.')) {
    s = s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }
  if (s == '-0') s = '0';
  return s.replaceAll('.', ',');
}
