import 'package:flutter_test/flutter_test.dart';
import 'package:which_better/features/compare/product.dart';

ProductInput full({
  String name = 'Yogur',
  String price = '4500,50',
  String sugars = '6',
  String carbs = '8',
  String fat = '1,5',
  String sat = '',
  String fiber = '',
  String energy = '60',
}) => ProductInput(
  name: name,
  price: price,
  energy: energy,
  protein: '3,5',
  carbs: carbs,
  sugars: sugars,
  fat: fat,
  saturatedFat: sat,
  sodium: '50',
  fiber: fiber,
);

void main() {
  test('producto válido, con coma decimal y opcionales vacíos', () {
    final v = full().validate();
    expect(v.isValid, isTrue);
    expect(v.product!.priceArs, 4500.5);
    expect(v.product!.proteinG, 3.5);
    expect(v.product!.saturatedFatG, isNull);
    expect(v.product!.fiberG, isNull);
  });

  test('todos los obligatorios vacíos se marcan; opcionales no', () {
    final v = const ProductInput().validate();
    expect(v.isValid, isFalse);
    expect(
      v.errors.keys.toSet(),
      ProductField.values.toSet()
        ..remove(ProductField.saturatedFat)
        ..remove(ProductField.fiber),
    );
  });

  test('precio debe ser > 0; resto ≥ 0', () {
    expect(full(price: '0').validate().errors, contains(ProductField.price));
    expect(full(price: '-5').validate().errors, contains(ProductField.price));
    expect(full(energy: '0').validate().isValid, isTrue);
    expect(full(energy: '-1').validate().errors, contains(ProductField.energy));
    expect(
      full(energy: 'abc').validate().errors,
      contains(ProductField.energy),
    );
  });

  test('azúcares ≤ hidratos y saturadas ≤ grasas totales', () {
    expect(
      full(sugars: '9', carbs: '8').validate().errors,
      contains(ProductField.sugars),
    );
    expect(full(sugars: '8', carbs: '8').validate().isValid, isTrue);
    expect(
      full(sat: '2', fat: '1,5').validate().errors,
      contains(ProductField.saturatedFat),
    );
    expect(full(sat: '1,5', fat: '1,5').validate().isValid, isTrue);
  });

  test('opcional inválido se marca', () {
    expect(full(fiber: 'x').validate().errors, contains(ProductField.fiber));
    expect(full(fiber: '2,5').validate().product!.fiberG, 2.5);
  });

  test('toJson / fromJson son simétricos', () {
    final p = full(sat: '1', fiber: '2').validate().product!;
    final back = Product.fromJson(p.toJson());
    expect(back.toJson(), p.toJson());
  });

  group('parseDecimal', () {
    test('punto de miles sin coma (formato argentino)', () {
      expect(parseDecimal('4.500'), 4500);
      expect(parseDecimal('1.234.567'), 1234567);
    });
    test('coma decimal con y sin punto de miles', () {
      expect(parseDecimal('4500,50'), 4500.5);
      expect(parseDecimal('1.234,50'), 1234.5);
    });
    test('punto decimal cuando no es grupo de miles', () {
      expect(parseDecimal('4.5'), 4.5);
      expect(parseDecimal('0.500'), 0.5);
      expect(parseDecimal('12.34'), 12.34);
      expect(parseDecimal('1.2345'), 1.2345);
    });
    test('inválidos', () {
      expect(parseDecimal(''), isNull);
      expect(parseDecimal('abc'), isNull);
    });
  });
}
