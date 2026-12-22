import 'ai_provider.dart';

class OpenAIProvider extends AIProvider {
  OpenAIProvider({
    required this.model,
    required this._apiKey,
    String baseUrl = 'https://api.openai.com/v1',
    super.dio,
  }) : baseUrl = _normalize(baseUrl);

  final String? _apiKey;
  final String baseUrl;

  @override
  final String model;

  @override
  AIProviderType get type => AIProviderType.openai;

  static String _normalize(String url) {
    var u = url.trim();
    while (u.endsWith('/')) {
      u = u.substring(0, u.length - 1);
    }
    return u;
  }

  /// El proveedor compatible no recibe response_format.
  bool get sendsJsonMode => true;

  Map<String, String> get _headers {
    final key = _apiKey;
    return {if (key != null && key.isNotEmpty) 'Authorization': 'Bearer $key'};
  }

  @override
  Future<String> complete({
    required String system,
    required String user,
    ImageInput? image,
  }) => postForText(
    '$baseUrl/chat/completions',
    _headers,
    {
      'model': model,
      'messages': [
        {'role': 'system', 'content': system},
        {
          'role': 'user',
          'content': image == null
              ? user
              : [
                  {'type': 'text', 'text': user},
                  {
                    'type': 'image_url',
                    'image_url': {
                      'url':
                          'data:${image.mimeType};base64,${image.base64Data}',
                    },
                  },
                ],
        },
      ],
      if (sendsJsonMode) 'response_format': {'type': 'json_object'},
    },
    (data) {
      final choices = (data as Map)['choices'] as List;
      final message = (choices.first as Map)['message'] as Map;
      return message['content'] as String?;
    },
    withImage: image != null,
  );

  @override
  Future<KeyValidationResult> validateKey() {
    final key = _apiKey;
    return probe('$baseUrl/models', {
      if (key != null && key.isNotEmpty) 'Authorization': 'Bearer $key',
    });
  }
}

/// OpenRouter, Ollama, etc. La key es opcional.
class OpenAICompatibleProvider extends OpenAIProvider {
  // ignore: use_super_parameters
  OpenAICompatibleProvider({
    required super.model,
    required String? apiKey,
    required super.baseUrl,
    super.dio,
  }) : super(apiKey: apiKey);

  @override
  AIProviderType get type => AIProviderType.openaiCompatible;

  @override
  bool get sendsJsonMode => false;
}
