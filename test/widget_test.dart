import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:which_better/ai/ai_provider.dart';
import 'package:which_better/features/profile/nutrition_profile.dart';
import 'package:which_better/features/settings/settings_providers.dart';
import 'package:which_better/features/settings/settings_repository.dart';
import 'package:which_better/main.dart';

import 'support/fakes.dart';

const secret = 'sk-SECRETKEY-abcd';

Future<Widget> app(AppSettings initial, {Dio? dio}) async {
  SharedPreferences.setMockInitialValues({});
  final repo = SettingsRepository(
    memorySecureStorage(),
    await SharedPreferences.getInstance(),
  );
  return ProviderScope(
    overrides: [
      settingsRepositoryProvider.overrideWithValue(repo),
      initialSettingsProvider.overrideWithValue(initial),
      if (dio != null) aiDioProvider.overrideWithValue(dio),
    ],
    child: const WhichBetterApp(),
  );
}

const fullSettings = AppSettings(
  config: ProviderConfig(
    type: AIProviderType.openai,
    model: 'gpt-5-mini',
    apiKey: secret,
  ),
  profile: NutritionProfile.highProtein,
);

void main() {
  testWidgets('sin config muestra la pantalla de configuración', (
    tester,
  ) async {
    await tester.pumpWidget(await app(const AppSettings()));
    await tester.pumpAndSettle();
    expect(find.text('Configurar proveedor de IA'), findsOneWidget);
  });

  testWidgets('con config sin perfil muestra la lista de perfiles', (
    tester,
  ) async {
    await tester.pumpWidget(
      await app(
        const AppSettings(
          config: ProviderConfig(
            type: AIProviderType.openai,
            model: 'gpt-5-mini',
            apiKey: secret,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Elegí tu perfil'), findsOneWidget);
    expect(find.text('Menor precio'), findsOneWidget);
  });

  testWidgets('la pantalla de comparar muestra el perfil activo y accesos', (
    tester,
  ) async {
    await tester.pumpWidget(await app(fullSettings));
    await tester.pumpAndSettle();
    expect(find.text('Alto en proteína'), findsOneWidget);
    expect(find.text('Comparar'), findsOneWidget);
    expect(find.text('Ajustes'), findsOneWidget);
    expect(find.text('Perfil'), findsOneWidget);
  });

  testWidgets('ajustes no muestra la key completa', (tester) async {
    await tester.pumpWidget(await app(fullSettings));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ajustes'));
    await tester.pumpAndSettle();
    expect(find.text('••••••abcd'), findsOneWidget);
    expect(find.textContaining(secret), findsNothing);
  });

  testWidgets('borrar key (con confirmación) vuelve a /setup', (tester) async {
    await tester.pumpWidget(await app(fullSettings));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ajustes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Borrar key').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Borrar'));
    await tester.pumpAndSettle();
    expect(find.text('Configurar proveedor de IA'), findsOneWidget);
  });

  testWidgets('guardar con key inválida ofrece corregir o guardar igual', (
    tester,
  ) async {
    await tester.pumpWidget(
      await app(const AppSettings(), dio: dioWith(FakeAdapter(status: 401))),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('api_key_field')), secret);
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('La key no es válida'), findsOneWidget);
    await tester.tap(find.text('Guardar igual'));
    await tester.pumpAndSettle();
    expect(find.text('Elegí tu perfil'), findsOneWidget);
  });
}
