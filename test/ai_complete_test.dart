import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:which_better/ai/ai_provider.dart';
import 'package:which_better/ai/ai_provider_factory.dart';

import 'support/fakes.dart';

const key = 'KEY-abcdef123456';

ProviderConfig cfg(AIProviderType t, {String? k = key, String? baseUrl}) =>
    ProviderConfig(type: t, model: 'mdl', apiKey: k, baseUrl: baseUrl);

Future<String> complete(AIProviderType t, FakeAdapter a, {String? baseUrl}) =>
    createAIProvider(
      cfg(t, baseUrl: baseUrl),
      dio: dioWith(a),
    ).complete(system: 'SYS', user: 'USR');

Map<String, Object?> body(FakeAdapter a) =>
    (a.last!.data as Map).cast<String, Object?>();

void main() {
  test('OpenAI', () async {
    final a = FakeAdapter(
      body: jsonEncode({
        'choices': [
          {
            'message': {'content': 'hola'},
          },
        ],
      }),
    );
    expect(await complete(AIProviderType.openai, a), 'hola');
    expect(a.last!.method, 'POST');
    expect(
      a.last!.uri.toString(),
      'https://api.openai.com/v1/chat/completions',
    );
    expect(a.last!.headers['Authorization'], 'Bearer $key');
    final b = body(a);
    expect(b['model'], 'mdl');
    expect(b['messages'], [
      {'role': 'system', 'content': 'SYS'},
      {'role': 'user', 'content': 'USR'},
    ]);
    expect(b['response_format'], {'type': 'json_object'});
    expect(b.containsKey('temperature'), isFalse);
    expect(b.containsKey('max_tokens'), isFalse);
    expect(a.last!.receiveTimeout, const Duration(seconds: 60));
  });

  test('Compatible: sin response_format, baseUrl normalizada', () async {
    final a = FakeAdapter(
      body: jsonEncode({
        'choices': [
          {
            'message': {'content': 'ok'},
          },
        ],
      }),
    );
    expect(
      await complete(
        AIProviderType.openaiCompatible,
        a,
        baseUrl: 'https://openrouter.ai/api/v1/',
      ),
      'ok',
    );
    expect(
      a.last!.uri.toString(),
      'https://openrouter.ai/api/v1/chat/completions',
    );
    expect(a.last!.headers['Authorization'], 'Bearer $key');
    expect(body(a).containsKey('response_format'), isFalse);
    expect(body(a).containsKey('temperature'), isFalse);
  });

  test('Anthropic: concatena bloques de texto', () async {
    final a = FakeAdapter(
      body: jsonEncode({
        'content': [
          {'type': 'text', 'text': 'uno '},
          {'type': 'thinking', 'thinking': 'x'},
          {'type': 'text', 'text': 'dos'},
        ],
      }),
    );
    expect(await complete(AIProviderType.anthropic, a), 'uno dos');
    expect(a.last!.uri.toString(), 'https://api.anthropic.com/v1/messages');
    expect(a.last!.headers['x-api-key'], key);
    expect(a.last!.headers['anthropic-version'], '2023-06-01');
    final b = body(a);
    expect(b['max_tokens'], 2048);
    expect(b['system'], 'SYS');
    expect(b['messages'], [
      {'role': 'user', 'content': 'USR'},
    ]);
  });

  test('Gemini: key en header, no en la URL', () async {
    final a = FakeAdapter(
      body: jsonEncode({
        'candidates': [
          {
            'content': {
              'parts': [
                {'text': 'a'},
                {'text': 'b'},
              ],
            },
          },
        ],
      }),
    );
    expect(await complete(AIProviderType.gemini, a), 'ab');
    expect(
      a.last!.uri.toString(),
      'https://generativelanguage.googleapis.com/v1beta/models/mdl:generateContent',
    );
    expect(a.last!.uri.toString(), isNot(contains(key)));
    expect(a.last!.headers['x-goog-api-key'], key);
    final b = body(a);
    expect(b['systemInstruction'], {
      'parts': [
        {'text': 'SYS'},
      ],
    });
    expect(b['contents'], [
      {
        'role': 'user',
        'parts': [
          {'text': 'USR'},
        ],
      },
    ]);
    expect(b['generationConfig'], {'responseMimeType': 'application/json'});
  });

  group('errores tipados sin filtrar la key', () {
    for (final t in AIProviderType.values) {
      test('${t.name}: 401 y 403 -> AIAuthException', () async {
        for (final code in [401, 403]) {
          final a = FakeAdapter(status: code);
          await expectLater(
            complete(t, a, baseUrl: 'http://h/v1'),
            throwsA(
              isA<AIAuthException>().having(
                (e) => e.toString(),
                'msg',
                isNot(contains(key)),
              ),
            ),
          );
        }
      });
    }

    test('500 -> AIResponseException con código', () async {
      await expectLater(
        complete(AIProviderType.openai, FakeAdapter(status: 500)),
        throwsA(
          isA<AIResponseException>().having((e) => e.statusCode, 'code', 500),
        ),
      );
    });

    test('formato inesperado -> AIResponseException', () async {
      await expectLater(
        complete(AIProviderType.openai, FakeAdapter()),
        throwsA(isA<AIResponseException>()),
      );
      await expectLater(
        complete(AIProviderType.gemini, FakeAdapter(body: '{"candidates":[]}')),
        throwsA(isA<AIResponseException>()),
      );
    });

    test('timeout/red -> AINetworkException', () async {
      await expectLater(
        complete(
          AIProviderType.anthropic,
          FakeAdapter(error: DioExceptionType.receiveTimeout),
        ),
        throwsA(isA<AINetworkException>()),
      );
    });
  });
}
