import 'package:flutter_test/flutter_test.dart';
import 'package:which_better/ai/ai_provider.dart';
import 'package:which_better/app/router.dart';
import 'package:which_better/features/profile/nutrition_profile.dart';
import 'package:which_better/features/settings/settings_repository.dart';

void main() {
  const config = ProviderConfig(
    type: AIProviderType.openai,
    model: 'gpt-5-mini',
    apiKey: 'sk-12345678',
  );

  test('sin config -> /setup', () {
    const s = AppSettings();
    expect(computeRedirect(s, '/'), '/setup');
    expect(computeRedirect(s, '/settings'), '/setup');
    expect(computeRedirect(s, '/setup'), isNull);
  });

  test('config sin perfil -> /profile', () {
    const s = AppSettings(config: config);
    expect(computeRedirect(s, '/'), '/profile');
    expect(computeRedirect(s, '/setup'), '/profile');
    expect(computeRedirect(s, '/profile'), isNull);
  });

  test('config y perfil -> home, sin salir de pantallas válidas', () {
    const s = AppSettings(config: config, profile: NutritionProfile.balanced);
    expect(computeRedirect(s, '/'), isNull);
    expect(computeRedirect(s, '/settings'), isNull);
    expect(computeRedirect(s, '/profile'), isNull);
    expect(computeRedirect(s, '/settings/edit'), isNull);
    expect(computeRedirect(s, '/setup'), '/');
  });

  test('compatible sin key con baseUrl cuenta como configurado', () {
    const s = AppSettings(
      config: ProviderConfig(
        type: AIProviderType.openaiCompatible,
        model: 'llama3',
        baseUrl: 'http://localhost:11434/v1',
      ),
    );
    expect(computeRedirect(s, '/'), '/profile');
  });

  test('key faltante en proveedor que la exige -> /setup', () {
    const s = AppSettings(
      config: ProviderConfig(type: AIProviderType.gemini, model: 'm'),
    );
    expect(computeRedirect(s, '/'), '/setup');
  });
}
