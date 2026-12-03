import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:which_better/data/open_food_facts_client.dart';
import 'package:which_better/features/compare/product.dart';

import 'support/fakes.dart';

String body(Map<String, Object?> product, {int status = 1}) =>
    jsonEncode({'status': status, 'code': '7790001', 'product': product});

Future<OffResult> run(FakeAdapter a) =>
    OpenFoodFactsClient(dioWith(a)).fetch('7790001234567');

OffProduct found(OffResult r) => (r as OffFound).product;

void main() {
  test('URL, fields, User-Agent y timeout', () async {
    final a = FakeAdapter(body: body({'product_name': 'X'}));
    await run(a);
    final o = a.last!;
    expect(o.uri.host, 'world.openfoodfacts.org');
    expect(o.uri.path, '/api/v2/product/7790001234567');
    expect(o.uri.queryParameters['fields'], offFields);
    expect(o.headers['User-Agent'], 'WhichBetter/0.1 (Android app)');
    expect(o.receiveTimeout, const Duration(seconds: 10));
    expect(
      o.headers.keys.map((k) => k.toLowerCase()),
      isNot(contains('authorization')),
    );
  });

  test('mapeo completo', () async {
    final p = found(
      await run(
        FakeAdapter(
          body: body({
            'code': '7790001234567',
            'product_name': 'Yogur',
            'product_name_es': 'Yogur natural',
            'brands': 'La Serenísima,Otra',
            'nutriments': {
              'energy-kcal_100g': 61,
              'proteins_100g': 3.5,
              'carbohydrates_100g': 4.7,
              'sugars_100g': 4.7,
              'fat_100g': '3.3',
              'saturated-fat_100g': 2.1,
              'fiber_100g': 0,
              'sodium_100g': 0.05,
            },
          }),
        ),
      ),
    );
    expect(p.name, 'Yogur natural - La Serenísima');
    expect(p.unit, ProductUnit.kg);
    expect(p.energyKcal, 61);
    expect(p.proteinG, 3.5);
    expect(p.carbsG, 4.7);
    expect(p.sugarsG, 4.7);
    expect(p.fatG, 3.3);
    expect(p.saturatedFatG, 2.1);
    expect(p.fiberG, 0);
    expect(p.sodiumMg, closeTo(50, 1e-9));
  });

  test('kJ a kcal, sal a sodio, datos parciales', () async {
    final p = found(
      await run(
        FakeAdapter(
          body: body({
            'product_name': 'Galletas',
            'nutriments': {'energy-kj_100g': 418.4, 'salt_100g': 1.25},
          }),
        ),
      ),
    );
    expect(p.energyKcal, closeTo(100, 1e-9));
    expect(p.sodiumMg, closeTo(500, 1e-9));
    expect(p.proteinG, isNull);
    expect(p.fatG, isNull);
  });

  test(
    'unidad litro por product_quantity_unit, quantity y per 100ml',
    () async {
      for (final extra in [
        {'product_quantity_unit': 'ml'},
        {'product_quantity_unit': 'l'},
        {'quantity': '1.5 L'},
        {'quantity': '500 ml'},
        {'nutrition_data_per': '100ml'},
      ]) {
        final p = found(await run(FakeAdapter(body: body({...extra}))));
        expect(p.unit, ProductUnit.l, reason: '$extra');
      }
      final kg = found(
        await run(
          FakeAdapter(
            body: body({'quantity': '500 g', 'nutrition_data_per': '100g'}),
          ),
        ),
      );
      expect(kg.unit, ProductUnit.kg);
    },
  );

  test('no encontrado: status 0 y 404', () async {
    expect(
      await run(FakeAdapter(body: jsonEncode({'status': 0}))),
      isA<OffNotFound>(),
    );
    expect(
      await run(FakeAdapter(status: 404, body: jsonEncode({'status': 0}))),
      isA<OffNotFound>(),
    );
  });

  test('error de red, timeout y 500', () async {
    expect(
      await run(FakeAdapter(error: DioExceptionType.connectionError)),
      isA<OffNetworkError>(),
    );
    expect(
      await run(FakeAdapter(error: DioExceptionType.receiveTimeout)),
      isA<OffNetworkError>(),
    );
    expect(await run(FakeAdapter(status: 500)), isA<OffNetworkError>());
  });

  test('formatDecimal es compatible con parseDecimal', () {
    expect(formatDecimal(4.7), '4,7');
    expect(formatDecimal(50.0), '50');
    expect(formatDecimal(1234.5678), '1234,57');
    expect(formatDecimal(null), isNull);
    expect(parseDecimal(formatDecimal(1234.5678)!), 1234.57);
  });
}
