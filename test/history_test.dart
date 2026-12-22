import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart' hide ComparisonResult;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:which_better/ai/ai_provider.dart';
import 'package:which_better/data/app_database.dart';
import 'package:which_better/features/compare/comparison_controller.dart';
import 'package:which_better/features/compare/comparison_repository.dart';
import 'package:which_better/features/compare/comparison_result.dart';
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

class FailingSaveRepository extends ComparisonRepository {
  FailingSaveRepository(super.db);

  @override
  Future<int> save({
    required productA,
    required productB,
    required profile,
    required providerType,
    required model,
    required pricesComparable,
    required result,
    DateTime? createdAt,
  }) => throw Exception('disco lleno');
}

late AppDatabase db;
late ScriptedProvider noAi;

Future<Widget> app({
  AppSettings initial = settings,
  FakeAdapter? adapter,
  bool failingSave = false,
}) async {
  SharedPreferences.setMockInitialValues({});
  db = AppDatabase(NativeDatabase.memory());
  noAi = ScriptedProvider([StateError('no se debe llamar a la IA')]);
  final repo = SettingsRepository(
    memorySecureStorage(),
    await SharedPreferences.getInstance(),
  );
  return ProviderScope(
    overrides: [
      settingsRepositoryProvider.overrideWithValue(repo),
      initialSettingsProvider.overrideWithValue(initial),
      appDatabaseProvider.overrideWithValue(db),
      if (adapter != null) aiDioProvider.overrideWithValue(dioWith(adapter)),
      if (adapter == null) aiProviderProvider.overrideWithValue(noAi),
      if (failingSave)
        comparisonRepositoryProvider.overrideWithValue(
          FailingSaveRepository(db),
        ),
    ],
    child: const WhichBetterApp(),
  );
}

Future<int> seed(String a, String b, DateTime at, {String winner = 'A'}) =>
    ComparisonRepository(db).save(
      productA: sampleProduct(name: a),
      productB: sampleProduct(name: b),
      profile: NutritionProfile.lowSugar,
      providerType: AIProviderType.gemini,
      model: 'gemini-x',
      pricesComparable: false,
      result: ComparisonResult.parse(validResultText(winner: winner)),
      createdAt: at,
    );

Future<void> openHistory(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('open_history')));
  await tester.pumpAndSettle();
}

Future<void> fill(
  WidgetTester tester,
  String id, {
  String name = 'Producto',
}) async {
  Future<void> put(String f, String v) async {
    await tester.ensureVisible(find.byKey(Key('${id}_$f')));
    await tester.enterText(find.byKey(Key('${id}_$f')), v);
  }

  await put('name', name);
  await put('price', '4500,50');
  await put('energy', '60');
  await put('protein', '3,5');
  await put('carbs', '8');
  await put('sugars', '6');
  await put('fat', '1,5');
  await put('sodium', '50');
}

/// Desmonta la app (cancela los streams de drift) y recién ahí cierra la base.
Future<void> closeDb(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
  await db.close();
}

void bigView(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 3200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('historial vacío muestra mensaje amable', (tester) async {
    bigView(tester);
    await tester.pumpWidget(await app());
    await tester.pumpAndSettle();
    await openHistory(tester);
    expect(find.text('Todavía no hiciste comparaciones'), findsOneWidget);
    expect(find.byKey(const Key('history_delete_all')), findsNothing);
    await closeDb(tester);
  });

  testWidgets('lista de la más reciente a la más antigua con sus datos', (
    tester,
  ) async {
    bigView(tester);
    await tester.pumpWidget(await app());
    await tester.pumpAndSettle();
    await seed('Viejo', 'X', DateTime(2026, 12, 1, 9, 5));
    await seed('Nuevo', 'Y', DateTime(2026, 12, 22, 18, 40), winner: 'tie');
    await openHistory(tester);
    final newer = tester.getTopLeft(find.text('Nuevo vs Y')).dy;
    final older = tester.getTopLeft(find.text('Viejo vs X')).dy;
    expect(newer, lessThan(older));
    expect(find.textContaining('22/12/2026 18:40'), findsOneWidget);
    expect(find.textContaining('01/12/2026 09:05'), findsOneWidget);
    expect(find.textContaining('Empate'), findsOneWidget);
    expect(find.textContaining('Ganó A: Viejo'), findsOneWidget);
    expect(
      find.textContaining('Perfil: Bajo en azúcares · Gemini · gemini-x'),
      findsNWidgets(2),
    );
    await closeDb(tester);
  });

  testWidgets('abrir el detalle muestra lo guardado sin llamar a la IA', (
    tester,
  ) async {
    bigView(tester);
    await tester.pumpWidget(await app());
    await tester.pumpAndSettle();
    await seed('Yogur', 'Queso', DateTime(2026, 12, 22, 18, 40));
    await openHistory(tester);
    await tester.tap(find.text('Yogur vs Queso'));
    await tester.pumpAndSettle();
    expect(find.text('Gana: Yogur (Producto A)'), findsOneWidget);
    expect(find.text('A es mejor.'), findsOneWidget);
    expect(find.text('Puntaje: 80/100'), findsOneWidget);
    expect(find.textContaining('Precio:'), findsNWidgets(2));
    expect(find.text('+ Más proteína'), findsNWidgets(2));
    expect(find.text('- Más caro'), findsNWidgets(2));
    expect(find.text('Perfil usado: Bajo en azúcares'), findsOneWidget);
    expect(find.textContaining('Gemini · Modelo: gemini-x'), findsOneWidget);
    expect(
      find.textContaining('Los precios no son comparables'),
      findsOneWidget,
    );
    expect(find.text('No es consejo médico.'), findsOneWidget);
    expect(find.text('Fecha: 22/12/2026 18:40'), findsOneWidget);
    expect(find.byKey(const Key('history_save_failed')), findsNothing);
    expect(noAi.calls, 0);
    await closeDb(tester);
  });

  testWidgets('JSON guardado corrupto muestra error claro', (tester) async {
    bigView(tester);
    await tester.pumpWidget(await app());
    await tester.pumpAndSettle();
    await db
        .into(db.comparisons)
        .insert(
          ComparisonsCompanion.insert(
            createdAt: DateTime(2026, 1, 1),
            productA: '{"name":"Roto"}',
            productB: '{}',
            profile: 'balanced',
            providerType: 'openai',
            model: 'm',
            pricesComparable: true,
            rawResponse: '{no es json',
            winner: 'A',
          ),
        );
    await openHistory(tester);
    await tester.tap(find.text('Roto vs Producto B'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('No pudimos leer esta comparación'),
      findsOneWidget,
    );
    expect(find.text('Volver'), findsOneWidget);
    expect(noAi.calls, 0);
    await closeDb(tester);
  });

  testWidgets('borrar con confirmación (cancelar y confirmar)', (tester) async {
    bigView(tester);
    await tester.pumpWidget(await app());
    await tester.pumpAndSettle();
    final id = await seed('Uno', 'Dos', DateTime(2026, 1, 1));
    await openHistory(tester);
    await tester.tap(find.byKey(Key('history_delete_$id')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(find.text('Uno vs Dos'), findsOneWidget);
    await tester.tap(find.byKey(Key('history_delete_$id')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm_delete')));
    await tester.pumpAndSettle();
    expect(find.text('Uno vs Dos'), findsNothing);
    expect(find.text('Todavía no hiciste comparaciones'), findsOneWidget);
    await closeDb(tester);
  });

  testWidgets('deslizar borra tras confirmar', (tester) async {
    bigView(tester);
    await tester.pumpWidget(await app());
    await tester.pumpAndSettle();
    await seed('Uno', 'Dos', DateTime(2026, 1, 1));
    await openHistory(tester);
    await tester.drag(find.text('Uno vs Dos'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm_delete')));
    await tester.pumpAndSettle();
    expect(find.text('Uno vs Dos'), findsNothing);
    await closeDb(tester);
  });

  testWidgets('borrar todo el historial pide confirmación', (tester) async {
    bigView(tester);
    await tester.pumpWidget(await app());
    await tester.pumpAndSettle();
    await seed('Uno', 'Dos', DateTime(2026, 1, 1));
    await seed('Tres', 'Cuatro', DateTime(2026, 1, 2));
    await openHistory(tester);
    await tester.tap(find.byKey(const Key('history_delete_all')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(find.text('Uno vs Dos'), findsOneWidget);
    await tester.tap(find.byKey(const Key('history_delete_all')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm_delete_all')));
    await tester.pumpAndSettle();
    expect(find.text('Todavía no hiciste comparaciones'), findsOneWidget);
    expect(await ComparisonRepository(db).list(), isEmpty);
    await closeDb(tester);
  });

  testWidgets('una comparación nueva aparece en el historial', (tester) async {
    bigView(tester);
    final adapter = FakeAdapter(body: openAiBody(validResultText()));
    await tester.pumpWidget(await app(adapter: adapter));
    await tester.pumpAndSettle();
    await fill(tester, 'a', name: 'Yogur');
    await fill(tester, 'b', name: 'Queso');
    await tester.ensureVisible(find.text('Comparar'));
    await tester.tap(find.text('Comparar'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('history_save_failed')), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('open_history')));
    await tester.pumpAndSettle();
    expect(find.text('Yogur vs Queso'), findsOneWidget);
    await closeDb(tester);
  });

  testWidgets('si falla el guardado se muestra el resultado con un aviso', (
    tester,
  ) async {
    bigView(tester);
    final adapter = FakeAdapter(body: openAiBody(validResultText()));
    await tester.pumpWidget(await app(adapter: adapter, failingSave: true));
    await tester.pumpAndSettle();
    await fill(tester, 'a', name: 'Yogur');
    await fill(tester, 'b', name: 'Queso');
    await tester.ensureVisible(find.text('Comparar'));
    await tester.tap(find.text('Comparar'));
    await tester.pumpAndSettle();
    expect(find.text('Gana: Yogur (Producto A)'), findsOneWidget);
    expect(find.text('No se pudo guardar en el historial'), findsOneWidget);
    await closeDb(tester);
  });

  testWidgets('configuración muestra el aviso de costo', (tester) async {
    bigView(tester);
    await tester.pumpWidget(await app());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ajustes'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining(
        'Cada comparación usa tu cuenta de OpenAI y puede tener costo. '
        'Te sugerimos configurar un límite de gasto en tu proveedor.',
      ),
      findsOneWidget,
    );
    await closeDb(tester);
  });

  testWidgets('el alta del proveedor muestra el aviso de costo', (
    tester,
  ) async {
    bigView(tester);
    await tester.pumpWidget(await app(initial: const AppSettings()));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('cost_notice')), findsOneWidget);
    expect(find.textContaining('tu cuenta de OpenAI'), findsOneWidget);
    await closeDb(tester);
  });
}

String openAiBody(String content) =>
    '{"choices":[{"message":{"content":${_q(content)}}}]}';
String _q(String s) => jsonEncode(s);
