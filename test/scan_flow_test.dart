import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:which_better/data/open_food_facts_client.dart';
import 'package:which_better/features/compare/entry_methods.dart';

import 'compare_flow_test.dart' as base;
import 'support/fakes.dart';

Future<Widget> scanApp(
  FakeAdapter off, {
  String? code = '7790001234567',
}) async {
  final w = await base.app(FakeAdapter());
  final scope = w as ProviderScope;
  return ProviderScope(
    overrides: [
      ...scope.overrides,
      offClientProvider.overrideWithValue(OpenFoodFactsClient(dioWith(off))),
      barcodeScannerProvider.overrideWithValue((_) async => code),
    ],
    child: scope.child,
  );
}

String field(WidgetTester t, String k) =>
    t.widget<TextField>(find.byKey(Key(k))).controller!.text;

void main() {
  testWidgets('autocompleta desde OFF y deja el precio vacío', (t) async {
    final off = FakeAdapter(
      body: jsonEncode({
        'status': 1,
        'product': {
          'product_name': 'Leche',
          'brands': 'Marca',
          'nutrition_data_per': '100ml',
          'nutriments': {
            'energy-kcal_100g': 46,
            'proteins_100g': 3.1,
            'carbohydrates_100g': 4.8,
            'sugars_100g': 4.8,
            'fat_100g': 1.5,
            'sodium_100g': 0.045,
          },
        },
      }),
    );
    await t.pumpWidget(await scanApp(off));
    await t.pumpAndSettle();
    await t.ensureVisible(find.byKey(const Key('a_scan')));
    await t.tap(find.byKey(const Key('a_scan')));
    await t.pumpAndSettle();

    expect(field(t, 'a_name'), 'Leche - Marca');
    expect(field(t, 'a_energy'), '46');
    expect(field(t, 'a_protein'), '3,1');
    expect(field(t, 'a_sodium'), '45');
    expect(field(t, 'a_fiber'), '');
    expect(field(t, 'a_price'), '');
    expect(find.textContaining('7790001234567'), findsOneWidget);
    expect(find.textContaining('Datos de Open Food Facts'), findsOneWidget);
    // Editable
    await t.enterText(find.byKey(const Key('a_energy')), '50');
    expect(field(t, 'a_energy'), '50');
    // Producto B intacto
    expect(field(t, 'b_name'), '');
  });

  testWidgets('no encontrado muestra opciones', (t) async {
    await t.pumpWidget(
      await scanApp(FakeAdapter(status: 404, body: '{"status":0}')),
    );
    await t.pumpAndSettle();
    await t.ensureVisible(find.byKey(const Key('b_scan')));
    await t.tap(find.byKey(const Key('b_scan')));
    await t.pumpAndSettle();

    expect(find.text('No encontramos este producto'), findsOneWidget);
    expect(find.textContaining('Fotografiar tabla'), findsWidgets);
    final photo = t.widget<TextButton>(find.byKey(const Key('notfound_photo')));
    expect(photo.onPressed, isNotNull);
    await t.tap(find.byKey(const Key('notfound_manual')));
    await t.pumpAndSettle();
    expect(find.text('No encontramos este producto'), findsNothing);
  });

  testWidgets('error de red permite reintentar', (t) async {
    final off = FakeAdapter(error: DioExceptionType.connectionError);
    await t.pumpWidget(await scanApp(off));
    await t.pumpAndSettle();
    await t.ensureVisible(find.byKey(const Key('a_scan')));
    await t.tap(find.byKey(const Key('a_scan')));
    await t.pumpAndSettle();
    expect(find.text('No pudimos consultar Open Food Facts'), findsOneWidget);
    await t.tap(find.byKey(const Key('error_retry')));
    await t.pumpAndSettle();
    expect(off.calls, 2);
  });

  testWidgets('escaneo cancelado no consulta', (t) async {
    final off = FakeAdapter();
    await t.pumpWidget(await scanApp(off, code: null));
    await t.pumpAndSettle();
    await t.ensureVisible(find.byKey(const Key('a_scan')));
    await t.tap(find.byKey(const Key('a_scan')));
    await t.pumpAndSettle();
    expect(off.calls, 0);
  });
}
