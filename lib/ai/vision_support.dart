import 'ai_provider.dart';

enum VisionSupport { supported, unsupported, unknown }

/// Heurística conservadora sobre si [model] acepta imágenes. Solo marca
/// "unsupported" para modelos conocidos como solo texto; ante la duda,
/// "unknown".
VisionSupport visionSupport(AIProviderType type, String model) {
  var m = model.trim().toLowerCase();
  if (m.startsWith('models/')) m = m.substring('models/'.length);
  if (m.isEmpty) return VisionSupport.unknown;
  if (m.contains('embedding') || m.startsWith('text-')) {
    return VisionSupport.unsupported;
  }
  switch (type) {
    case AIProviderType.openai:
      if (m.startsWith('gpt-3.5') ||
          m.startsWith('o1-mini') ||
          m.startsWith('o1-preview') ||
          m.startsWith('o3-mini')) {
        return VisionSupport.unsupported;
      }
      if (m.startsWith('gpt-4o') ||
          m.startsWith('gpt-4.1') ||
          m.startsWith('gpt-4.5') ||
          m.startsWith('gpt-4-turbo') ||
          m.startsWith('gpt-5') ||
          RegExp(r'^o[134](-|$)').hasMatch(m)) {
        return VisionSupport.supported;
      }
      return VisionSupport.unknown;
    case AIProviderType.anthropic:
      if (m.startsWith('claude-2') || m.startsWith('claude-instant')) {
        return VisionSupport.unsupported;
      }
      if (RegExp(r'^claude-(\d|(haiku|sonnet|opus)-\d)').hasMatch(m)) {
        return VisionSupport.supported;
      }
      return VisionSupport.unknown;
    case AIProviderType.gemini:
      if (RegExp(r'^gemini-(1\.5|2|3)').hasMatch(m)) {
        return VisionSupport.supported;
      }
      return VisionSupport.unknown;
    case AIProviderType.openaiCompatible:
      return VisionSupport.unknown;
  }
}
