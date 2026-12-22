import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/compare/compare_screen.dart';
import '../features/compare/result_screen.dart';
import '../features/compare/scanner_screen.dart';
import '../features/history/history_detail_screen.dart';
import '../features/history/history_screen.dart';
import 'paths.dart';
import '../features/profile/profile_screen.dart';
import '../features/settings/settings_repository.dart';
import '../features/settings/settings_providers.dart';
import '../features/settings/settings_screen.dart';
import '../features/settings/setup_screen.dart';

const setupPath = '/setup';
const profilePath = '/profile';
const settingsPath = '/settings';
const settingsEditPath = '/settings/edit';
const homePath = '/';
const resultPath = '/result';

/// Lógica pura del redirect; devuelve null si no hay que redirigir.
String? computeRedirect(AppSettings settings, String location) {
  if (!settings.isConfigured) {
    return location == setupPath ? null : setupPath;
  }
  if (!settings.hasProfile) {
    return location == profilePath ? null : profilePath;
  }
  if (location == setupPath) return homePath;
  return null;
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(settingsProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: homePath,
    refreshListenable: refresh,
    redirect: (context, state) =>
        computeRedirect(ref.read(settingsProvider), state.uri.path),
    routes: [
      GoRoute(path: homePath, builder: (_, _) => const CompareScreen()),
      GoRoute(path: resultPath, builder: (_, _) => const ResultScreen()),
      GoRoute(
        path: historyPath,
        builder: (_, _) => const HistoryScreen(),
        routes: [
          GoRoute(
            path: ':id',
            builder: (_, state) => HistoryDetailScreen(
              id: int.tryParse(state.pathParameters['id'] ?? ''),
            ),
          ),
        ],
      ),
      GoRoute(path: scanPath, builder: (_, _) => const ScannerScreen()),
      GoRoute(path: setupPath, builder: (_, _) => const SetupScreen()),
      GoRoute(path: profilePath, builder: (_, _) => const ProfileScreen()),
      GoRoute(path: settingsPath, builder: (_, _) => const SettingsScreen()),
      GoRoute(
        path: settingsEditPath,
        builder: (_, _) => const SetupScreen(editing: true),
      ),
    ],
  );
});
