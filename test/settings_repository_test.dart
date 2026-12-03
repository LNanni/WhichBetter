import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:which_better/ai/ai_provider.dart';
import 'package:which_better/features/profile/nutrition_profile.dart';
import 'package:which_better/features/settings/settings_repository.dart';

import 'support/fakes.dart';

void main() {
  const secret = 'sk-SECRET-1234567890';

  test('la key va a secure storage y no a shared_preferences', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = <String, String>{};
    final repo = SettingsRepository(memorySecureStorage(store), prefs);

    await repo.saveConfig(
      const ProviderConfig(
        type: AIProviderType.openai,
        model: 'gpt-5-mini',
        apiKey: secret,
      ),
    );

    expect(store[SettingsRepository.apiKeyStorageKey], secret);
    for (final k in prefs.getKeys()) {
      expect(prefs.get(k).toString(), isNot(contains(secret)));
    }
    final loaded = await repo.readConfig();
    expect(loaded!.apiKey, secret);
    expect(loaded.toString(), isNot(contains(secret)));
    expect(loaded.isComplete, isTrue);
  });

  test('borrar elimina la key y la config, y conserva el perfil', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = <String, String>{};
    final repo = SettingsRepository(memorySecureStorage(store), prefs);
    await repo.saveConfig(
      const ProviderConfig(
        type: AIProviderType.anthropic,
        model: 'm',
        apiKey: secret,
      ),
    );
    await repo.saveProfile(NutritionProfile.lowSodium);

    await repo.clearConfig();

    expect(store, isEmpty);
    expect(await repo.readConfig(), isNull);
    expect(repo.readProfile(), NutritionProfile.lowSodium);
  });

  test('compatible sin key se considera configurado con baseUrl', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repo = SettingsRepository(memorySecureStorage(), prefs);
    await repo.saveConfig(
      const ProviderConfig(
        type: AIProviderType.openaiCompatible,
        model: 'llama3',
        baseUrl: 'http://localhost:11434/v1',
      ),
    );
    final s = await repo.load();
    expect(s.isConfigured, isTrue);
    expect(s.hasProfile, isFalse);
  });
}
