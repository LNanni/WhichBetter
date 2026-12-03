import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/router.dart';
import 'features/settings/settings_providers.dart';
import 'features/settings/settings_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repo = SettingsRepository(
    const FlutterSecureStorage(),
    await SharedPreferences.getInstance(),
  );
  final initial = await repo.load();
  runApp(
    ProviderScope(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(repo),
        initialSettingsProvider.overrideWithValue(initial),
      ],
      child: const WhichBetterApp(),
    ),
  );
}

class WhichBetterApp extends ConsumerWidget {
  const WhichBetterApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'WhichBetter',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.green),
      locale: const Locale('es'),
      routerConfig: ref.watch(routerProvider),
    );
  }
}
