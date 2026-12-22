import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:which_better/ai/ai_provider.dart';
import 'package:which_better/data/open_food_facts_client.dart';
import 'package:which_better/features/compare/entry_methods.dart';
import 'package:which_better/features/compare/photo_picker.dart';
import 'package:which_better/features/profile/nutrition_profile.dart';
import 'package:which_better/features/settings/settings_repository.dart';

import 'compare_flow_test.dart' as base;
import 'support/fakes.dart';

class FakePicker implements PhotoPicker {
  FakePicker(this.make, {this.denied = false});

  final Future<XFile?> Function() make;
  final bool denied;
  int calls = 0;
  ImageSource? lastSource;

  @override
  Future<XFile?> pick(ImageSource source) async {
    calls++;
    lastSource = source;
    if (denied) throw const PhotoPermissionDenied();
    return make();
  }
}

const extraction = {
  'name': 'Galletitas',
  'unit': 'kg',
  'energy_kcal': 450,
  'protein_g': 7.5,
  'carbs_g': 70,
  'sugars_g': 20,
  'fat_g': 15,
  'saturated_fat_g': 6,
  'fiber_g': null,
  'sodium_mg': 400,
  'uncertain': ['protein_g'],
};

late Directory tmp;

Future<File> makeFile(WidgetTester t) async {
  return (await t.runAsync(() async {
    final f = File(
      '${tmp.path}/foto_${DateTime.now().microsecondsSinceEpoch}.jpg',
    );
    await f.writeAsBytes([1, 2, 3, 4]);
    return f;
  }))!;
}

Future<Widget> photoApp(
  WidgetTester t,
  FakeAdapter ai,
  FakePicker picker, {
  String model = 'gpt-5-mini',
}) async {
  final w = await base.app(
    ai,
    initial: AppSettings(
      config: ProviderConfig(
        type: AIProviderType.openai,
        model: model,
        apiKey: 'sk-SECRETKEY-abcd',
      ),
      profile: NutritionProfile.balanced,
    ),
  ) as ProviderScope;
  return ProviderScope(
    overrides: [...w.overrides, photoPickerProvider.overrideWithValue(picker)],
    child: w.child,
  );
}

/// Deja avanzar el I/O real (archivos) y las animaciones.
Future<void> settle(WidgetTester t) async {
  for (var i = 0; i < 40; i++) {
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await t.pump(const Duration(milliseconds: 50));
  }
  await t.pumpAndSettle();
}

Future<void> openPhoto(WidgetTester t, {String id = 'a'}) async {
  await t.ensureVisible(find.byKey(Key('${id}_photo')));
  await t.tap(find.byKey(Key('${id}_photo')));
  await t.pumpAndSettle();
}

Future<void> pickCamera(WidgetTester t) async {
  await t.tap(find.byKey(const Key('source_camera')));
  await settle(t);
}

String field(WidgetTester t, String k) =>
    t.widget<TextField>(find.byKey(Key(k))).controller!.text;

void main() {
  setUp(() => tmp = Directory.systemTemp.createTempSync('wb_photo_test'));
  tearDown(() => tmp.deleteSync(recursive: true));

  testWidgets('foto -> formulario relleno, precio vacío, dudosos marcados', (
    t,
  ) async {
    final file = await makeFile(t);
    final ai = FakeAdapter(body: base.openAiBody(jsonEncode(extraction)));
    final picker = FakePicker(() async => XFile(file.path));
    await t.pumpWidget(await photoApp(t, ai, picker));
    await t.pumpAndSettle();

    await openPhoto(t);
    expect(find.text('Sacar foto'), findsOneWidget);
    await pickCamera(t);

    expect(picker.lastSource, ImageSource.camera);
    expect(field(t, 'a_name'), 'Galletitas');
    expect(field(t, 'a_energy'), '450');
    expect(field(t, 'a_protein'), '7,5');
    expect(field(t, 'a_sodium'), '400');
    expect(field(t, 'a_saturatedFat'), '6');
    expect(field(t, 'a_fiber'), '');
    expect(field(t, 'a_price'), '');
    // uncertain
    expect(find.text('Revisá este valor'), findsOneWidget);
    expect(find.textContaining('Datos leídos de la foto'), findsOneWidget);
    expect(find.byKey(const Key('a_photo_retry')), findsOneWidget);
    // Producto B intacto
    expect(field(t, 'b_name'), '');

    // La imagen fue al proveedor como data URL, y el temporal se borró.
    final content =
        (((ai.last!.data as Map)['messages'] as List)[1] as Map)['content']
            as List;
    expect(
      content[1]['image_url']['url'],
      startsWith('data:image/jpeg;base64,'),
    );
    expect(file.existsSync(), isFalse);
  });

  testWidgets('obligatorios que faltan quedan marcados como pendientes', (
    t,
  ) async {
    final file = await makeFile(t);
    final ai = FakeAdapter(
      body: base.openAiBody(
        jsonEncode({...extraction, 'sodium_mg': null, 'name': null}),
      ),
    );
    await t.pumpWidget(
      await photoApp(t, ai, FakePicker(() async => XFile(file.path))),
    );
    await t.pumpAndSettle();
    await openPhoto(t);
    await pickCamera(t);
    expect(find.text('No se leyó en la foto: completalo'), findsNWidgets(2));
    expect(field(t, 'a_sodium'), '');
  });

  testWidgets('todo null: mensaje con Repetir foto y Cargar a mano', (t) async {
    final file = await makeFile(t);
    final ai = FakeAdapter(
      body: base.openAiBody(
        jsonEncode({'name': null, 'unit': null, 'uncertain': []}),
      ),
    );
    final picker = FakePicker(() async => XFile(file.path));
    await t.pumpWidget(await photoApp(t, ai, picker));
    await t.pumpAndSettle();
    await openPhoto(t);
    await pickCamera(t);

    expect(find.text('No pudimos leer la tabla'), findsOneWidget);
    expect(find.byKey(const Key('photo_retry')), findsOneWidget);
    expect(find.byKey(const Key('photo_manual')), findsOneWidget);
    expect(field(t, 'a_energy'), '');
    expect(file.existsSync(), isFalse);

    await t.tap(find.byKey(const Key('photo_manual')));
    await t.pumpAndSettle();
    expect(find.text('No pudimos leer la tabla'), findsNothing);
    expect(picker.calls, 1);
  });

  testWidgets('Repetir foto vuelve a abrir la captura', (t) async {
    final ai = FakeAdapter(
      body: base.openAiBody(jsonEncode({'name': null, 'uncertain': []})),
    );
    final file = await makeFile(t);
    final picker = FakePicker(() async => XFile(file.path));
    await t.pumpWidget(await photoApp(t, ai, picker));
    await t.pumpAndSettle();
    await openPhoto(t);
    await pickCamera(t);
    await t.tap(find.byKey(const Key('photo_retry')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('source_camera')), findsOneWidget);
  });

  testWidgets('modelo sin visión: aviso con Cambiar modelo / Cargar a mano', (
    t,
  ) async {
    final ai = FakeAdapter();
    final picker = FakePicker(() async => null);
    await t.pumpWidget(await photoApp(t, ai, picker, model: 'gpt-3.5-turbo'));
    await t.pumpAndSettle();
    await openPhoto(t);
    expect(
      find.text('Tu modelo (gpt-3.5-turbo) no acepta imágenes'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('vision_change')), findsOneWidget);
    expect(find.byKey(const Key('vision_manual')), findsOneWidget);
    expect(find.text('Continuar'), findsNothing);
    await t.tap(find.byKey(const Key('vision_manual')));
    await t.pumpAndSettle();
    expect(picker.calls, 0);
    expect(ai.calls, 0);
  });

  testWidgets('modelo desconocido avisa y permite continuar', (t) async {
    final ai = FakeAdapter(body: base.openAiBody(jsonEncode(extraction)));
    final file = await makeFile(t);
    final picker = FakePicker(() async => XFile(file.path));
    await t.pumpWidget(await photoApp(t, ai, picker, model: 'mi-modelo'));
    await t.pumpAndSettle();
    await openPhoto(t);
    expect(find.textContaining('puede no funcionar'), findsOneWidget);
    await t.tap(find.byKey(const Key('vision_continue')));
    await t.pumpAndSettle();
    await pickCamera(t);
    expect(field(t, 'a_name'), 'Galletitas');
  });

  testWidgets('AIVisionUnsupportedException en runtime muestra el aviso', (
    t,
  ) async {
    final file = await makeFile(t);
    final ai = FakeAdapter(
      status: 400,
      body: jsonEncode({
        'error': {'message': 'model does not support image input'},
      }),
    );
    await t.pumpWidget(
      await photoApp(t, ai, FakePicker(() async => XFile(file.path))),
    );
    await t.pumpAndSettle();
    await openPhoto(t);
    await pickCamera(t);
    expect(
      find.text('Tu modelo (gpt-5-mini) no acepta imágenes'),
      findsOneWidget,
    );
    expect(file.existsSync(), isFalse);
  });

  testWidgets('error de auth y de red', (t) async {
    final file = await makeFile(t);
    await t.pumpWidget(
      await photoApp(
        t,
        FakeAdapter(status: 401),
        FakePicker(() async => XFile(file.path)),
      ),
    );
    await t.pumpAndSettle();
    await openPhoto(t);
    await pickCamera(t);
    expect(find.text('La key fue rechazada por el proveedor'), findsOneWidget);
    expect(find.text('Ir a Ajustes'), findsOneWidget);
    await t.tap(find.text('Cerrar'));
    await t.pumpAndSettle();

    final file2 = await makeFile(t);
    await t.pumpWidget(
      await photoApp(
        t,
        FakeAdapter(error: DioExceptionType.connectionError),
        FakePicker(() async => XFile(file2.path)),
      ),
    );
    await t.pumpAndSettle();
    await openPhoto(t, id: 'b');
    await pickCamera(t);
    expect(
      find.text('No se pudo conectar con el proveedor de IA'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('photo_retry')), findsOneWidget);
    expect(file2.existsSync(), isFalse);
  });

  testWidgets('permiso de cámara denegado explica cómo habilitarlo', (t) async {
    await t.pumpWidget(
      await photoApp(
        t,
        FakeAdapter(),
        FakePicker(() async => null, denied: true),
      ),
    );
    await t.pumpAndSettle();
    await openPhoto(t);
    await t.tap(find.byKey(const Key('source_camera')));
    await t.pumpAndSettle();
    expect(find.text('Falta el permiso de cámara'), findsOneWidget);
    expect(find.text('Abrir ajustes'), findsOneWidget);
    expect(find.textContaining('"Permisos"'), findsOneWidget);
  });

  testWidgets('desde "producto no encontrado" se puede fotografiar', (t) async {
    final file = await makeFile(t);
    final ai = FakeAdapter(body: base.openAiBody(jsonEncode(extraction)));
    final w = await photoApp(
      t,
      ai,
      FakePicker(() async => XFile(file.path)),
    ) as ProviderScope;
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          ...w.overrides,
          offClientProvider.overrideWithValue(
            OpenFoodFactsClient(
              dioWith(FakeAdapter(status: 404, body: '{"status":0}')),
            ),
          ),
          barcodeScannerProvider.overrideWithValue(
            (_) async => '7790001234567',
          ),
        ],
        child: w.child,
      ),
    );
    await t.pumpAndSettle();
    await t.ensureVisible(find.byKey(const Key('a_scan')));
    await t.tap(find.byKey(const Key('a_scan')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('notfound_photo')));
    await t.pumpAndSettle();
    await pickCamera(t);
    expect(field(t, 'a_name'), 'Galletitas');
  });
}
