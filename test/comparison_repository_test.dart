import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart' hide ComparisonResult;
import 'package:which_better/ai/ai_provider.dart';
import 'package:which_better/data/app_database.dart';
import 'package:which_better/features/compare/comparison_repository.dart';
import 'package:which_better/features/compare/comparison_result.dart';
import 'package:which_better/features/profile/nutrition_profile.dart';

import 'support/fakes.dart';

void main() {
  late AppDatabase db;
  late ComparisonRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = ComparisonRepository(db);
  });
  tearDown(() => db.close());

  Future<int> save(String name, DateTime at, {String winner = 'A'}) =>
      repo.save(
        productA: sampleProduct(name: name),
        productB: sampleProduct(name: 'B'),
        profile: NutritionProfile.lowSugar,
        providerType: AIProviderType.gemini,
        model: 'gemini-x',
        pricesComparable: true,
        result: ComparisonResult.parse(validResultText(winner: winner)),
        createdAt: at,
      );

  test('guarda y lista del más reciente al más antiguo', () async {
    await save('viejo', DateTime(2026, 1, 1));
    await save('nuevo', DateTime(2026, 3, 1), winner: 'B');
    await save('medio', DateTime(2026, 2, 1));
    final list = await repo.list();
    expect(list.map((c) => c.productA.name), ['nuevo', 'medio', 'viejo']);
    expect(list.first.winner, Winner.b);
    expect(list.first.profile, NutritionProfile.lowSugar);
    expect(list.first.providerType, AIProviderType.gemini);
    expect(list.first.model, 'gemini-x');
    expect(list.first.pricesComparable, isTrue);
  });

  test('getById devuelve la comparación o null', () async {
    final id = await save('x', DateTime(2026, 1, 1));
    final c = await repo.getById(id);
    expect(c!.productA.name, 'x');
    expect(c.result.productA.score, 80);
    expect(await repo.getById(id + 99), isNull);
  });

  test('borrar uno deja el resto', () async {
    final a = await save('a', DateTime(2026, 1, 1));
    await save('b', DateTime(2026, 2, 1));
    await repo.delete(a);
    expect((await repo.list()).map((c) => c.productA.name), ['b']);
    await repo.delete(a + 99); // inexistente: no falla
  });

  test('borrar todo vacía el historial', () async {
    await save('a', DateTime(2026, 1, 1));
    await save('b', DateTime(2026, 2, 1));
    await repo.deleteAll();
    expect(await repo.list(), isEmpty);
  });

  test('watchHistory emite en orden y se actualiza', () async {
    await save('viejo', DateTime(2026, 1, 1));
    final emissions = <List<String>>[];
    final sub = repo.watchHistory().listen(
      (items) => emissions.add(items.map((i) => i.nameA).toList()),
    );
    await pumpEventQueue();
    await save('nuevo', DateTime(2026, 3, 1), winner: 'tie');
    await pumpEventQueue();
    await sub.cancel();
    expect(emissions.first, ['viejo']);
    expect(emissions.last, ['nuevo', 'viejo']);
    expect((await repo.watchHistory().first).first.winner, Winner.tie);
  });

  test('watchHistory tolera JSON dañado', () async {
    await db
        .into(db.comparisons)
        .insert(
          ComparisonsCompanion.insert(
            createdAt: DateTime(2026, 1, 1),
            productA: 'no json',
            productB: '{}',
            profile: 'x',
            providerType: 'y',
            model: 'm',
            pricesComparable: true,
            rawResponse: '{',
            winner: 'Z',
          ),
        );
    final item = (await repo.watchHistory().first).single;
    expect(item.nameA, 'Producto A');
    expect(item.winner, isNull);
    expect(item.profile, isNull);
  });
}
