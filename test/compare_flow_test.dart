import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:which_better/ai/ai_provider.dart';
import 'package:which_better/data/app_database.dart';
import 'package:which_better/features/compare/comparison_repository.dart';
import 'package:which_better/features/profile/nutrition_profile.dart';
import 'package:which_better/features/settings/settings_providers.dart';
import 'package:which_better/features/settings/settings_repository.dart';
import 'package:which_better/main.dart';

import 'support/fakes.dart';

const settings = AppSettings(
  config: ProviderConfig(
    type: AIProviderType.openai,
    model: 'gpt-5-mini',
    apiKey: 'sk-SECRETKEY-abcd',
  ),
  profile: NutritionProfile.balanced,
);

String openAiBody(String content) => jsonEncode({
  'choices': [
    {
      'message': {'content': content},
    },
  ],
});

late AppDatabase db;

Future<Widget> app(FakeAdapter adapter, {AppSettings? initial}) async {
  SharedPreferences.setMockInitialValues({});
  db = AppDatabase(NativeDatabase.memory());
  final repo = SettingsRepository(
    memorySecureStorage(),
    await SharedPreferences.getInstance(),
  );
  return ProviderScope(
    overrides: [
      settingsRepositoryProvider.overrideWithValue(repo),
      initialSettingsProvider.overrideWithValue(initial ?? settings),
      aiDioProvider.overrideWithValue(dioWith(adapter)),
      appDatabaseProvider.overrideWithValue(db),
    ],
    child: const WhichBetterApp(),
  );
}

Future<void> fill(
  WidgetTester tester,
  String id, {
  String name = 'Producto',
  bool skipPrice = false,
}) async {
  Future<void> put(String f, String v) async {
    await tester.ensureVisible(find.byKey(Key('${id}_$f')));
    await tester.enterText(find.byKey(Key('${id}_$f')), v);
  }

  await put('name', name);
  if (!skipPrice) await put('price', '4500,50');
  await put('energy', '60');
  await put('protein', '3,5');
  await put('carbs', '8');
  await put('sugars', '6');
  await put('fat', '1,5');
  await put('sodium', '50');
}

Future<void> tapCompare(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Comparar'));
  await tester.tap(find.text('Comparar'));
}

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  testWidgets('falta un campo obligatorio: se marca y no se llama a la IA', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final adapter = FakeAdapter(body: openAiBody(validResultText()));
    await tester.pumpWidget(await app(adapter));
    await tester.pumpAndSettle();
    await fill(tester, 'a', name: 'Yogur');
    await fill(tester, 'b', name: 'Queso', skipPrice: true);
    await tapCompare(tester);
    await tester.pumpAndSettle();
    expect(find.text('Campo obligatorio'), findsOneWidget);
    expect(find.text('Resultado'), findsNothing);
    expect(adapter.calls, 0);
    await db.close();
  });

  testWidgets('selector de unidad cambia la etiqueta de nutrientes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(await app(FakeAdapter()));
    await tester.pumpAndSettle();
    expect(find.text('Nutrientes por 100 g'), findsNWidgets(2));
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('a_unit')),
        matching: find.text('por litro'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Nutrientes por 100 ml'), findsOneWidget);
    expect(find.text('Nutrientes por 100 g'), findsOneWidget);
    await db.close();
  });

  testWidgets('resultado: ganador, disclaimer propio y guardado en historial', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // La IA no manda disclaimer útil: la app muestra el suyo igual.
    final m = validResultMap()..['disclaimer'] = '';
    final adapter = FakeAdapter(body: openAiBody(jsonEncode(m)));
    await tester.pumpWidget(await app(adapter));
    await tester.pumpAndSettle();
    await fill(tester, 'a', name: 'Yogur');
    await fill(tester, 'b', name: 'Queso');
    await tapCompare(tester);
    await tester.pumpAndSettle();
    expect(adapter.calls, 1);
    expect(find.text('Gana: Yogur (Producto A)'), findsOneWidget);
    expect(find.text('No es consejo médico.'), findsOneWidget);
    expect(find.textContaining('gpt-5-mini'), findsOneWidget);
    expect(find.textContaining('Los precios no son comparables'), findsNothing);
    // No recalcula al reconstruir.
    await tester.pump(const Duration(seconds: 1));
    expect(adapter.calls, 1);
    final saved = await ComparisonRepository(db).list();
    expect(saved, hasLength(1));
    await db.close();
  });

  testWidgets('unidades distintas muestran el aviso de precios', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final adapter = FakeAdapter(body: openAiBody(validResultText()));
    await tester.pumpWidget(await app(adapter));
    await tester.pumpAndSettle();
    await fill(tester, 'a');
    await fill(tester, 'b');
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('b_unit')),
        matching: find.text('por litro'),
      ),
    );
    await tester.pumpAndSettle();
    await tapCompare(tester);
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Los precios no son comparables (kg vs litro): se comparó solo la '
        'información nutricional',
      ),
      findsOneWidget,
    );
    final req = jsonEncode(adapter.last!.data);
    expect(req, contains('REGLA DE UNIDADES DISTINTAS'));
    await db.close();
  });

  testWidgets('error de auth: mensaje, sugerencia de Ajustes y Reintentar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final adapter = FakeAdapter(status: 401);
    await tester.pumpWidget(await app(adapter));
    await tester.pumpAndSettle();
    await fill(tester, 'a');
    await fill(tester, 'b');
    await tapCompare(tester);
    await tester.pumpAndSettle();
    expect(find.text('Reintentar'), findsOneWidget);
    expect(find.textContaining('Ajustes'), findsWidgets);
    expect(adapter.calls, 1);
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(adapter.calls, 2);
    await db.close();
  });
}
