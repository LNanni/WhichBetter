import 'dart:convert';

import 'package:flutter_test/flutter_test.dart' hide ComparisonResult;
import 'package:which_better/features/compare/comparison_result.dart';

import 'support/fakes.dart';

void main() {
  test('JSON válido', () {
    final r = ComparisonResult.parse(validResultText());
    expect(r.winner, Winner.a);
    expect(r.productA.score, 80);
    expect(r.productB.score, 55.5);
    expect(r.productB.priceArsPerUnit, isNull);
    expect(r.productA.pros, ['Más proteína']);
  });

  test('quita fences ```json y ```', () {
    expect(
      ComparisonResult.parse('```json\n${validResultText()}\n```').winner,
      Winner.a,
    );
    expect(
      ComparisonResult.parse('```\n${validResultText(winner: 'tie')}\n```')
          .winner,
      Winner.tie,
    );
  });

  void invalid(String name, void Function(Map<String, Object?> m) mutate) {
    test('inválido: $name', () {
      final m = jsonDecode(validResultText()) as Map<String, Object?>;
      mutate(m);
      expect(
        () => ComparisonResult.parse(jsonEncode(m)),
        throwsA(isA<InvalidAIResponseException>()),
      );
    });
  }

  List<Map<String, Object?>> prods(Map<String, Object?> m) =>
      (m['products'] as List).cast<Map<String, Object?>>();

  test('inválido: no es JSON', () {
    expect(
      () => ComparisonResult.parse('hola'),
      throwsA(isA<InvalidAIResponseException>()),
    );
  });
  test('inválido: raíz no es objeto', () {
    expect(
      () => ComparisonResult.parse('[1]'),
      throwsA(isA<InvalidAIResponseException>()),
    );
  });
  invalid('winner desconocido', (m) => m['winner'] = 'C');
  invalid('summary vacío', (m) => m['summary'] = '  ');
  invalid('summary no es texto', (m) => m['summary'] = 5);
  invalid('profile faltante', (m) => m.remove('profile'));
  invalid('disclaimer no es texto', (m) => m['disclaimer'] = null);
  invalid('un solo producto', (m) => m['products'] = [prods(m).first]);
  invalid('ids repetidos', (m) => prods(m)[1]['id'] = 'A');
  invalid('score > 100', (m) => prods(m)[0]['score'] = 101);
  invalid('score negativo', (m) => prods(m)[0]['score'] = -1);
  invalid('score texto', (m) => prods(m)[0]['score'] = '80');
  invalid('price texto', (m) => prods(m)[0]['price_ars_per_unit'] = 'x');
  invalid('unit inválida', (m) => prods(m)[0]['unit'] = 'g');
  invalid('pros no es lista', (m) => prods(m)[0]['pros'] = 'a');
  invalid('cons con no-strings', (m) => prods(m)[1]['cons'] = [1]);
}
