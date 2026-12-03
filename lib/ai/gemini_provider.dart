import 'ai_provider.dart';

class GeminiProvider extends AIProvider {
  GeminiProvider({required this.model, required this._apiKey, super.dio});

  final String? _apiKey;

  @override
  final String model;

  @override
  AIProviderType get type => AIProviderType.gemini;

  @override
  Future<String> complete({
    required String system,
    required String user,
  }) => postForText(
    'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent',
    {'x-goog-api-key': _apiKey ?? ''},
    {
      'systemInstruction': {
        'parts': [
          {'text': system},
        ],
      },
      'contents': [
        {
          'role': 'user',
          'parts': [
            {'text': user},
          ],
        },
      ],
      'generationConfig': {'responseMimeType': 'application/json'},
    },
    (data) {
      final candidates = (data as Map)['candidates'] as List;
      final content = (candidates.first as Map)['content'] as Map;
      final parts = content['parts'] as List;
      return parts.map((p) => (p as Map)['text'] as String? ?? '').join();
    },
  );

  /// La key va en el header, nunca en la URL.
  @override
  Future<KeyValidationResult> validateKey() => probe(
    'https://generativelanguage.googleapis.com/v1beta/models',
    {'x-goog-api-key': _apiKey ?? ''},
  );
}
