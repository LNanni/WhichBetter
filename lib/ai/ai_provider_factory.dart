import 'package:dio/dio.dart';

import 'ai_provider.dart';
import 'anthropic_provider.dart';
import 'gemini_provider.dart';
import 'openai_provider.dart';

AIProvider createAIProvider(ProviderConfig config, {Dio? dio}) {
  switch (config.type) {
    case AIProviderType.openai:
      return OpenAIProvider(
        model: config.model,
        apiKey: config.apiKey,
        dio: dio,
      );
    case AIProviderType.anthropic:
      return AnthropicProvider(
        model: config.model,
        apiKey: config.apiKey,
        dio: dio,
      );
    case AIProviderType.gemini:
      return GeminiProvider(
        model: config.model,
        apiKey: config.apiKey,
        dio: dio,
      );
    case AIProviderType.openaiCompatible:
      return OpenAICompatibleProvider(
        model: config.model,
        apiKey: config.apiKey,
        baseUrl: config.baseUrl ?? '',
        dio: dio,
      );
  }
}
