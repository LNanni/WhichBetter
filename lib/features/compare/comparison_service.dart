import '../../ai/ai_provider.dart';
import '../profile/nutrition_profile.dart';
import 'comparison_result.dart';
import 'product.dart';
import 'prompt_builder.dart';

class ComparisonService {
  ComparisonService(this._provider);

  final AIProvider _provider;

  /// Un JSON inválido se reintenta UNA vez (NFR-04). Errores de auth, red o
  /// respuesta HTTP no se reintentan.
  Future<ComparisonResult> compare({
    required NutritionProfile profile,
    required Product a,
    required Product b,
  }) async {
    final prompt = buildComparisonPrompt(profile: profile, a: a, b: b);
    for (var attempt = 1; ; attempt++) {
      final text = await _provider.complete(
        system: prompt.system,
        user: prompt.user,
      );
      try {
        return ComparisonResult.parse(text);
      } on InvalidAIResponseException {
        if (attempt >= 2) {
          throw const InvalidAIResponseException(
            'La IA no devolvió una respuesta válida después de dos intentos. '
            'Probá de nuevo o elegí otro modelo en Ajustes.',
          );
        }
      }
    }
  }
}
