import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:which_better/ai/ai_provider.dart';
import 'package:which_better/ai/ai_provider_factory.dart';
import 'package:which_better/ai/vision_support.dart';

import 'support/fakes.dart';

const key = 'KEY-abcdef123456';
final image = ImageInput(
  bytes: Uint8List.fromList([1, 2, 3, 4, 250]),
  mimeType: 'image/jpeg',
);
final b64 = base64Encode(image.bytes);

Future<String> withImage(AIProviderType t, FakeAdapter a, {ImageInput? img}) =>
    createAIProvider(
      ProviderConfig(
        type: t,
        model: 'mdl',
        apiKey: key,
        baseUrl: t.needsBaseUrl ? 'http://h/v1' : null,
      ),
      dio: dioWith(a),
    ).complete(system: 'SYS', user: 'USR', image: img ?? image);

Map<String, Object?> body(FakeAdapter a) =>
    (a.last!.data as Map).cast<String, Object?>();

final openAiOk = jsonEncode({
  'choices': [
    {
      'message': {'content': 'ok'},
    },
  ],
});

void main() {
  test('OpenAI: data URL en content', () async {
    final a = FakeAdapter(body: openAiOk);
    expect(await withImage(AIProviderType.openai, a), 'ok');
    expect(body(a)['messages'], [
      {'role': 'system', 'content': 'SYS'},
      {
        'role': 'user',
        'content': [
          {'type': 'text', 'text': 'USR'},
          {
            'type': 'image_url',
            'image_url': {'url': 'data:image/jpeg;base64,$b64'},
          },
        ],
      },
    ]);
  });

  test('Compatible: igual formato y sin response_format', () async {
    final a = FakeAdapter(body: openAiOk);
    await withImage(AIProviderType.openaiCompatible, a);
    final content = ((body(a)['messages'] as List)[1] as Map)['content'];
    expect((content as List)[1]['image_url']['url'], startsWith('data:'));
    expect(body(a).containsKey('response_format'), isFalse);
  });

  test('Anthropic: source base64', () async {
    final a = FakeAdapter(
      body: jsonEncode({
        'content': [
          {'type': 'text', 'text': 'ok'},
        ],
      }),
    );
    expect(await withImage(AIProviderType.anthropic, a), 'ok');
    expect(body(a)['messages'], [
      {
        'role': 'user',
        'content': [
          {
            'type': 'image',
            'source': {
              'type': 'base64',
              'media_type': 'image/jpeg',
              'data': b64,
            },
          },
          {'type': 'text', 'text': 'USR'},
        ],
      },
    ]);
  });

  test('Gemini: inlineData y key solo en header', () async {
    final a = FakeAdapter(
      body: jsonEncode({
        'candidates': [
          {
            'content': {
              'parts': [
                {'text': 'ok'},
              ],
            },
          },
        ],
      }),
    );
    expect(await withImage(AIProviderType.gemini, a), 'ok');
    final contents = body(a)['contents'] as List;
    expect((contents.first as Map)['parts'], [
      {'text': 'USR'},
      {
        'inlineData': {'mimeType': 'image/jpeg', 'data': b64},
      },
    ]);
    expect(a.last!.uri.toString(), isNot(contains(key)));
    expect(a.last!.uri.query, isEmpty);
    expect(a.last!.headers['x-goog-api-key'], key);
  });

  test('sin imagen el body no cambia', () async {
    final a = FakeAdapter(body: openAiOk);
    await createAIProvider(
      const ProviderConfig(
        type: AIProviderType.openai,
        model: 'mdl',
        apiKey: key,
      ),
      dio: dioWith(a),
    ).complete(system: 'SYS', user: 'USR');
    expect((body(a)['messages'] as List)[1], {
      'role': 'user',
      'content': 'USR',
    });
  });

  for (final t in AIProviderType.values) {
    test('400 de "no soporta imágenes" (${t.name})', () async {
      final a = FakeAdapter(
        status: 400,
        body: jsonEncode({
          'error': {'message': 'This model does not support image input'},
        }),
      );
      await expectLater(
        withImage(t, a),
        throwsA(
          isA<AIVisionUnsupportedException>().having(
            (e) => e.message,
            'message',
            allOf(isNot(contains(key)), isNot(contains(b64))),
          ),
        ),
      );
    });
  }

  test('400 ajeno a imágenes, o sin imagen, sigue siendo AIResponse', () async {
    final a = FakeAdapter(
      status: 400,
      body: jsonEncode({
        'error': {'message': 'bad request'},
      }),
    );
    await expectLater(
      withImage(AIProviderType.openai, a),
      throwsA(
        isA<AIResponseException>().having(
          (e) => e is AIVisionUnsupportedException,
          'vision',
          isFalse,
        ),
      ),
    );
    final b = FakeAdapter(
      status: 400,
      body: jsonEncode({
        'error': {'message': 'image not supported'},
      }),
    );
    await expectLater(
      createAIProvider(
        const ProviderConfig(
          type: AIProviderType.openai,
          model: 'm',
          apiKey: key,
        ),
        dio: dioWith(b),
      ).complete(system: 's', user: 'u'),
      throwsA(
        isA<AIResponseException>().having(
          (e) => e is AIVisionUnsupportedException,
          'vision',
          isFalse,
        ),
      ),
    );
  });

  group('visionSupport', () {
    VisionSupport v(AIProviderType t, String m) => visionSupport(t, m);
    const o = AIProviderType.openai;
    const an = AIProviderType.anthropic;
    const g = AIProviderType.gemini;

    test('supported', () {
      for (final m in [
        'gpt-4o',
        'gpt-4o-mini',
        'gpt-4.1',
        'gpt-5-mini',
        'gpt-5',
        'o3',
        'o4-mini',
        'GPT-4o',
      ]) {
        expect(v(o, m), VisionSupport.supported, reason: m);
      }
      for (final m in [
        'claude-3-haiku-20240307',
        'claude-3-5-sonnet-latest',
        'claude-haiku-5-5',
        'claude-sonnet-4-5',
        'claude-opus-4-1',
      ]) {
        expect(v(an, m), VisionSupport.supported, reason: m);
      }
      for (final m in [
        'gemini-1.5-flash',
        'gemini-2.5-flash',
        'gemini-3-pro',
        'models/gemini-2.0-flash',
      ]) {
        expect(v(g, m), VisionSupport.supported, reason: m);
      }
    });

    test('unsupported', () {
      for (final m in [
        'gpt-3.5-turbo',
        'o1-mini',
        'o3-mini',
        'text-davinci-003',
        'text-embedding-3-small',
      ]) {
        expect(v(o, m), VisionSupport.unsupported, reason: m);
      }
      expect(v(an, 'claude-2.1'), VisionSupport.unsupported);
      expect(v(g, 'text-embedding-004'), VisionSupport.unsupported);
    });

    test('unknown', () {
      expect(v(o, 'gpt-4'), VisionSupport.unknown);
      expect(v(o, 'mi-modelo'), VisionSupport.unknown);
      expect(v(an, 'otro'), VisionSupport.unknown);
      expect(v(g, 'gemma-3'), VisionSupport.unknown);
      expect(
        v(AIProviderType.openaiCompatible, 'gpt-4o'),
        VisionSupport.unknown,
      );
      expect(
        v(AIProviderType.openaiCompatible, 'llava'),
        VisionSupport.unknown,
      );
      expect(v(o, ''), VisionSupport.unknown);
    });
  });
}
