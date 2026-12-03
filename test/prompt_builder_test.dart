import 'package:flutter_test/flutter_test.dart';
import 'package:which_better/features/compare/product.dart';
import 'package:which_better/features/compare/prompt_builder.dart';
import 'package:which_better/features/profile/nutrition_profile.dart';

import 'support/fakes.dart';

void main() {
  test('incluye perfil, esquema y unidades; sin regla si son iguales', () {
    final p = buildComparisonPrompt(
      profile: NutritionProfile.lowSodium,
      a: sampleProduct(),
      b: sampleProduct(name: 'Queso'),
    );
    expect(p.system, contains('Bajo en sodio'));
    expect(p.system, contains(NutritionProfile.lowSodium.description));
    expect(p.system, contains('"winner":"A"|"B"|"tie"'));
    expect(p.system, contains('"price_ars_per_unit":number|null'));
    expect(p.system, contains('No es consejo médico'));
    expect(p.system, contains('por 100 g'));
    expect(p.system, isNot(contains('REGLA DE UNIDADES DISTINTAS')));
    expect(p.user, contains('Yogur'));
    expect(p.user, contains('Queso'));
  });

  test('unidades distintas agrega la regla', () {
    final p = buildComparisonPrompt(
      profile: NutritionProfile.lowestPrice,
      a: sampleProduct(),
      b: sampleProduct(name: 'Leche', unit: ProductUnit.l),
    );
    expect(p.system, contains('REGLA DE UNIDADES DISTINTAS'));
    expect(p.system, contains('Menor precio'));
    expect(p.user, contains('"prices_comparable": false'));
  });
}
