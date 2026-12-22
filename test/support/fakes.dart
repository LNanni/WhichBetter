import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mocktail/mocktail.dart';
import 'package:which_better/ai/ai_provider.dart';
import 'package:which_better/features/compare/product.dart';

/// Adapter falso: captura la request y responde con [status] o falla con [error].
class FakeAdapter implements HttpClientAdapter {
  FakeAdapter({this.status = 200, this.error, this.body = '{}'});

  final String body;
  int calls = 0;

  final int status;
  final DioExceptionType? error;
  RequestOptions? last;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    last = options;
    calls++;
    if (error != null) {
      throw DioException(requestOptions: options, type: error!);
    }
    return ResponseBody.fromString(
      body,
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Dio dioWith(FakeAdapter adapter) => Dio()..httpClientAdapter = adapter;

class MockSecureStorage extends Mock implements FlutterSecureStorage {}

/// Secure storage en memoria sobre mocktail.
MockSecureStorage memorySecureStorage([Map<String, String>? store]) {
  final data = store ?? <String, String>{};
  final m = MockSecureStorage();
  when(
    () => m.write(
      key: any(named: 'key'),
      value: any(named: 'value'),
    ),
  ).thenAnswer((i) async {
    data[i.namedArguments[#key] as String] = i.namedArguments[#value] as String;
  });
  when(() => m.read(key: any(named: 'key')))
      .thenAnswer((i) async => data[i.namedArguments[#key] as String]);
  when(() => m.delete(key: any(named: 'key'))).thenAnswer((i) async {
    data.remove(i.namedArguments[#key] as String);
  });
  return m;
}

// ---- Comparación ----

const validProductJson = {
  'id': 'A',
  'score': 80,
  'price_ars_per_unit': 4500.5,
  'unit': 'kg',
  'pros': ['Más proteína'],
  'cons': ['Más caro'],
};

Map<String, Object?> validResultMap({String winner = 'A'}) => {
  'winner': winner,
  'profile': 'Balanceado',
  'summary': 'A es mejor.',
  'products': [
    validProductJson,
    {...validProductJson, 'id': 'B', 'score': 55.5, 'price_ars_per_unit': null},
  ],
  'disclaimer': 'No es consejo médico.',
};

String validResultText({String winner = 'A'}) =>
    jsonEncode(validResultMap(winner: winner));

Product sampleProduct({
  String name = 'Yogur',
  ProductUnit unit = ProductUnit.kg,
}) => Product(
  name: name,
  unit: unit,
  priceArs: 4500.5,
  energyKcal: 60,
  proteinG: 3.5,
  carbsG: 8,
  sugarsG: 6,
  fatG: 1.5,
  sodiumMg: 50,
);

/// Proveedor falso que responde con textos o errores en secuencia.
class ScriptedProvider extends AIProvider {
  ScriptedProvider(this.script);

  final List<Object> script; // String o excepción
  final prompts = <({String system, String user})>[];
  final images = <ImageInput?>[];
  int get calls => prompts.length;

  @override
  AIProviderType get type => AIProviderType.openai;

  @override
  String get model => 'fake-model';

  @override
  Future<KeyValidationResult> validateKey() async =>
      const KeyValidationResult(KeyValidationStatus.valid);

  @override
  Future<String> complete({
    required String system,
    required String user,
    ImageInput? image,
  }) async {
    prompts.add((system: system, user: user));
    images.add(image);
    final next = script[(calls - 1).clamp(0, script.length - 1)];
    if (next is String) return next;
    throw next;
  }
}
