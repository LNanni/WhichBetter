import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../ai/ai_provider.dart';
import '../profile/nutrition_profile.dart';

class AppSettings {
  const AppSettings({this.config, this.profile});

  final ProviderConfig? config;
  final NutritionProfile? profile;

  bool get isConfigured => config?.isComplete ?? false;
  bool get hasProfile => profile != null;
}

class SettingsRepository {
  SettingsRepository(this._secure, this._prefs);

  static const apiKeyStorageKey = 'api_key';
  static const providerPrefKey = 'provider';
  static const modelPrefKey = 'model';
  static const baseUrlPrefKey = 'base_url';
  static const profilePrefKey = 'nutrition_profile';

  final FlutterSecureStorage _secure;
  final SharedPreferences _prefs;

  Future<AppSettings> load() async =>
      AppSettings(config: await readConfig(), profile: readProfile());

  Future<ProviderConfig?> readConfig() async {
    final type = AIProviderType.fromName(_prefs.getString(providerPrefKey));
    if (type == null) return null;
    String? key;
    try {
      key = await _secure.read(key: apiKeyStorageKey);
    } catch (_) {
      key = null;
    }
    return ProviderConfig(
      type: type,
      model: _prefs.getString(modelPrefKey) ?? '',
      baseUrl: _prefs.getString(baseUrlPrefKey),
      apiKey: key,
    );
  }

  /// La key va solo a secure storage; el resto a shared_preferences.
  Future<void> saveConfig(ProviderConfig config) async {
    final key = config.apiKey;
    if (key != null && key.isNotEmpty) {
      await _secure.write(key: apiKeyStorageKey, value: key);
    } else {
      await _secure.delete(key: apiKeyStorageKey);
    }
    await _prefs.setString(providerPrefKey, config.type.name);
    await _prefs.setString(modelPrefKey, config.model);
    final baseUrl = config.baseUrl;
    if (config.type.needsBaseUrl && baseUrl != null && baseUrl.isNotEmpty) {
      await _prefs.setString(baseUrlPrefKey, baseUrl);
    } else {
      await _prefs.remove(baseUrlPrefKey);
    }
  }

  /// Borra key y configuración del proveedor (el perfil se conserva).
  Future<void> clearConfig() async {
    await _secure.delete(key: apiKeyStorageKey);
    await _prefs.remove(providerPrefKey);
    await _prefs.remove(modelPrefKey);
    await _prefs.remove(baseUrlPrefKey);
  }

  NutritionProfile? readProfile() =>
      NutritionProfile.fromName(_prefs.getString(profilePrefKey));

  Future<void> saveProfile(NutritionProfile profile) =>
      _prefs.setString(profilePrefKey, profile.name);
}
