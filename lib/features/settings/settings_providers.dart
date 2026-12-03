import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../ai/ai_provider.dart';
import '../profile/nutrition_profile.dart';
import 'settings_repository.dart';

/// Se sobrescribe en main() / tests.
final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => throw UnimplementedError('settingsRepositoryProvider sin override'),
);

/// Estado inicial cargado antes de arrancar la app.
final initialSettingsProvider = Provider<AppSettings>(
  (ref) => const AppSettings(),
);

class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.read(initialSettingsProvider);

  SettingsRepository get _repo => ref.read(settingsRepositoryProvider);

  Future<void> saveConfig(ProviderConfig config) async {
    await _repo.saveConfig(config);
    state = AppSettings(config: config, profile: state.profile);
  }

  Future<void> clearConfig() async {
    await _repo.clearConfig();
    state = AppSettings(profile: state.profile);
  }

  Future<void> setProfile(NutritionProfile profile) async {
    await _repo.saveProfile(profile);
    state = AppSettings(config: state.config, profile: profile);
  }
}

final settingsProvider = NotifierProvider<SettingsController, AppSettings>(
  SettingsController.new,
);

/// Dio inyectable para la validación de la key (null = Dio por defecto).
final aiDioProvider = Provider<Dio?>((ref) => null);
