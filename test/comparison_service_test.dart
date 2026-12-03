import 'package:flutter_test/flutter_test.dart' hide ComparisonResult;
import 'package:which_better/ai/ai_provider.dart';
import 'package:which_better/features/compare/comparison_result.dart';
import 'package:which_better/features/compare/comparison_service.dart';
import 'package:which_better/features/profile/nutrition_profile.dart';

import 'support/fakes.dart';

Future<ComparisonResult> run(ScriptedProvider p) =>
    ComparisonService(p).compare(
      profile: NutritionProfile.balanced,
      a: sampleProduct(),
      b: sampleProduct(name: 'Otro'),
    );

void main() {
  test('éxito al primer intento', () async {
    final p = ScriptedProvider([validResultText()]);
    expect((await run(p)).winner, Winner.a);
    expect(p.calls, 1);
  });

  test('JSON inválido: reintenta una vez y tiene éxito', () async {
    final p = ScriptedProvider(['no json', validResultText(winner: 'B')]);
    expect((await run(p)).winner, Winner.b);
    expect(p.calls, 2);
  });

  test('JSON inválido dos veces: error claro tras 2 llamadas', () async {
    final p = ScriptedProvider([
      'no json',
      '{"winner":"Z"}',
      validResultText(),
    ]);
    await expectLater(run(p), throwsA(isA<InvalidAIResponseException>()));
    expect(p.calls, 2);
  });

  test('auth y red no se reintentan', () async {
    final auth = ScriptedProvider([const AIAuthException()]);
    await expectLater(run(auth), throwsA(isA<AIAuthException>()));
    expect(auth.calls, 1);
    final net = ScriptedProvider([const AINetworkException()]);
    await expectLater(run(net), throwsA(isA<AINetworkException>()));
    expect(net.calls, 1);
  });
}
