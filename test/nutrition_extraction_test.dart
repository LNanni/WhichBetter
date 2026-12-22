import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:which_better/ai/ai_provider.dart';
import 'package:which_better/features/compare/comparison_result.dart';
import 'package:which_better/features/compare/nutrition_extraction.dart';
import 'package:which_better/features/compare/product.dart';

import 'support/fakes.dart';

const valid = {
  'name': 'Galletitas',
  'unit': 'kg',
  'energy_kcal': 450,
  'protein_g': 7.5,
  'carbs_g': 70,
  'sugars_g': 20,
  'fat_g': 15,
  'saturated_fat_g': null,
  'fiber_g': 2,
  'sodium_mg': 400,
  'uncertain': ['sodium_mg', 'campo_raro'],
};

final img = ImageInput(
  bytes: Uint8List.fromList([1, 2]),
  mimeType: 'image/png',
);

void main() {
  group('NutritionExtraction.parse', () {
    test('válido', () {
      final e = NutritionExtraction.parse(jsonEncode(valid));
      expect(e.name, 'Galletitas');
      expect(e.unit, ProductUnit.kg);
      expect(e.values[ProductField.energy], 450);
      expect(e.values[ProductField.protein], 7.5);
      expect(e.values.containsKey(ProductField.saturatedFat), isFalse);
      expect(e.uncertain, {ProductField.sodium});
      expect(e.isEmpty, isFalse);
    });

    test('con fences y todo null', () {
      final e = NutritionExtraction.parse(
        '```json\n{"name":null,"unit":null,"uncertain":[]}\n```',
      );
      expect(e.isEmpty, isTrue);
      expect(e.name, isNull);
      expect(e.unit, isNull);
    });

    test('inválidos', () {
      for (final t in [
        'no es json',
        '[1,2]',
        jsonEncode({...valid, 'unit': 'g'}),
        jsonEncode({...valid, 'energy_kcal': '450'}),
        jsonEncode({...valid, 'protein_g': -1}),
        jsonEncode({...valid, 'name': 5}),
        jsonEncode({...valid, 'uncertain': 'x'}),
        jsonEncode({
          ...valid,
          'uncertain': [1],
        }),
      ]) {
        expect(
          () => NutritionExtraction.parse(t),
          throwsA(isA<InvalidAIResponseException>()),
          reason: t,
        );
      }
    });
  });

  group('NutritionExtractionService', () {
    test('envía solo imagen e instrucción, sin datos del usuario', () async {
      final p = ScriptedProvider([jsonEncode(valid)]);
      await NutritionExtractionService(p).extract(img);
      expect(p.images.single, same(img));
      expect(p.prompts.single.system, extractionSystemPrompt);
      expect(p.prompts.single.user, extractionUserPrompt);
    });

    test('reintenta una vez ante JSON inválido', () async {
      final p = ScriptedProvider(['basura', jsonEncode(valid)]);
      final e = await NutritionExtractionService(p).extract(img);
      expect(p.calls, 2);
      expect(e.name, 'Galletitas');
    });

    test('dos inválidos fallan y no reintenta más', () async {
      final p = ScriptedProvider(['x', 'y', jsonEncode(valid)]);
      await expectLater(
        NutritionExtractionService(p).extract(img),
        throwsA(isA<InvalidAIResponseException>()),
      );
      expect(p.calls, 2);
    });

    test('auth y visión no soportada no se reintentan', () async {
      for (final ex in [
        const AIAuthException(),
        const AIVisionUnsupportedException(),
      ]) {
        final p = ScriptedProvider([ex]);
        await expectLater(
          NutritionExtractionService(p).extract(img),
          throwsA(isA<AIException>()),
        );
        expect(p.calls, 1);
      }
    });
  });
}
