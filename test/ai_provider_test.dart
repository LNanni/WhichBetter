import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:which_better/ai/ai_provider.dart';
import 'package:which_better/ai/ai_provider_factory.dart';

import 'support/fakes.dart';

const key = 'KEY-abcdef123456';

ProviderConfig cfg(AIProviderType t, {String? k = key, String? baseUrl}) =>
    ProviderConfig(type: t, model: 'm', apiKey: k, baseUrl: baseUrl);

void main() {
  group('request armada', () {
    test('OpenAI', () async {
      final a = FakeAdapter();
      final r = await createAIProvider(
        cfg(AIProviderType.openai),
        dio: dioWith(a),
      ).validateKey();
      expect(r.status, KeyValidationStatus.valid);
      expect(a.last!.uri.toString(), 'https://api.openai.com/v1/models');
      expect(a.last!.method, 'GET');
      expect(a.last!.headers['Authorization'], 'Bearer $key');
    });

    test('Anthropic', () async {
      final a = FakeAdapter();
      await createAIProvider(
        cfg(AIProviderType.anthropic),
        dio: dioWith(a),
      ).validateKey();
      expect(a.last!.uri.toString(), 'https://api.anthropic.com/v1/models');
      expect(a.last!.headers['x-api-key'], key);
      expect(a.last!.headers['anthropic-version'], '2023-06-01');
    });

    test('Gemini: key en header, no en la URL', () async {
      final a = FakeAdapter();
      await createAIProvider(
        cfg(AIProviderType.gemini),
        dio: dioWith(a),
      ).validateKey();
      expect(
        a.last!.uri.toString(),
        'https://generativelanguage.googleapis.com/v1beta/models',
      );
      expect(a.last!.uri.toString(), isNot(contains(key)));
      expect(a.last!.uri.query, isEmpty);
      expect(a.last!.headers['x-goog-api-key'], key);
    });

    test('Compatible con key y baseUrl con barra final', () async {
      final a = FakeAdapter();
      await createAIProvider(
        cfg(
          AIProviderType.openaiCompatible,
          baseUrl: 'https://openrouter.ai/api/v1/',
        ),
        dio: dioWith(a),
      ).validateKey();
      expect(a.last!.uri.toString(), 'https://openrouter.ai/api/v1/models');
      expect(a.last!.headers['Authorization'], 'Bearer $key');
    });

    test('Compatible sin key: sin Authorization', () async {
      final a = FakeAdapter();
      await createAIProvider(
        cfg(
          AIProviderType.openaiCompatible,
          k: null,
          baseUrl: 'http://localhost:11434/v1',
        ),
        dio: dioWith(a),
      ).validateKey();
      expect(a.last!.uri.toString(), 'http://localhost:11434/v1/models');
      expect(a.last!.headers.containsKey('Authorization'), isFalse);
    });
  });

  group('mapeo de resultados', () {
    for (final t in AIProviderType.values) {
      final c = cfg(t, baseUrl: 'https://x.test/v1');
      test('${t.name}: 200 válida', () async {
        final r = await createAIProvider(
          c,
          dio: dioWith(FakeAdapter(status: 200)),
        ).validateKey();
        expect(r.isValid, isTrue);
      });
      for (final code in [401, 403]) {
        test('${t.name}: $code inválida', () async {
          final r = await createAIProvider(
            c,
            dio: dioWith(FakeAdapter(status: code)),
          ).validateKey();
          expect(r.status, KeyValidationStatus.invalid);
          expect(r.message, 'La key no es válida');
        });
      }
      test('${t.name}: error de red', () async {
        final r = await createAIProvider(
          c,
          dio: dioWith(FakeAdapter(error: DioExceptionType.connectionError)),
        ).validateKey();
        expect(r.status, KeyValidationStatus.unreachable);
        expect(r.message, 'No se pudo conectar');
      });
      test('${t.name}: 500 inesperado', () async {
        final r = await createAIProvider(
          c,
          dio: dioWith(FakeAdapter(status: 500)),
        ).validateKey();
        expect(r.status, KeyValidationStatus.unexpected);
      });
    }
  });
}
