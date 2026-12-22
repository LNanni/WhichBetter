import 'ai_provider.dart';

class AnthropicProvider extends AIProvider {
  AnthropicProvider({required this.model, required this._apiKey, super.dio});

  final String? _apiKey;

  @override
  final String model;

  @override
  AIProviderType get type => AIProviderType.anthropic;

  @override
  Future<String> complete({
    required String system,
    required String user,
    ImageInput? image,
  }) => postForText(
    'https://api.anthropic.com/v1/messages',
    {'x-api-key': _apiKey ?? '', 'anthropic-version': '2023-06-01'},
    {
      'model': model,
      'max_tokens': 2048,
      'system': system,
      'messages': [
        {
          'role': 'user',
          'content': image == null
              ? user
              : [
                  {
                    'type': 'image',
                    'source': {
                      'type': 'base64',
                      'media_type': image.mimeType,
                      'data': image.base64Data,
                    },
                  },
                  {'type': 'text', 'text': user},
                ],
        },
      ],
    },
    (data) {
      final blocks = (data as Map)['content'] as List;
      return blocks
          .whereType<Map>()
          .where((b) => b['type'] == 'text')
          .map((b) => b['text'] as String)
          .join();
    },
    withImage: image != null,
  );

  @override
  Future<KeyValidationResult> validateKey() => probe(
    'https://api.anthropic.com/v1/models',
    {'x-api-key': _apiKey ?? '', 'anthropic-version': '2023-06-01'},
  );
}
