import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Proveedores de IA soportados.
enum AIProviderType {
  openai('OpenAI', 'gpt-5-mini'),
  anthropic('Anthropic', 'claude-haiku-5-5'),
  gemini('Gemini', 'gemini-2.5-flash'),
  openaiCompatible('Compatible con OpenAI', '');

  const AIProviderType(this.label, this.defaultModel);

  final String label;
  final String defaultModel;

  /// En el proveedor compatible la key es opcional (p. ej. Ollama local).
  bool get apiKeyRequired => this != AIProviderType.openaiCompatible;

  bool get needsBaseUrl => this == AIProviderType.openaiCompatible;

  static AIProviderType? fromName(String? name) {
    for (final t in values) {
      if (t.name == name) return t;
    }
    return null;
  }
}

/// Configuración del proveedor. La [apiKey] nunca aparece en [toString].
class ProviderConfig {
  const ProviderConfig({
    required this.type,
    required this.model,
    this.baseUrl,
    this.apiKey,
  });

  final AIProviderType type;
  final String model;
  final String? baseUrl;
  final String? apiKey;

  bool get hasKey => apiKey != null && apiKey!.isNotEmpty;

  /// Configurado = proveedor + modelo (+ key, o baseUrl en el compatible).
  bool get isComplete {
    if (model.trim().isEmpty) return false;
    if (type.needsBaseUrl) {
      return baseUrl != null && baseUrl!.trim().isNotEmpty;
    }
    return hasKey;
  }

  @override
  String toString() =>
      'ProviderConfig(type: ${type.name}, model: $model, baseUrl: $baseUrl)';
}

enum KeyValidationStatus { valid, invalid, unreachable, unexpected }

class KeyValidationResult {
  const KeyValidationResult(this.status, {this.statusCode});

  final KeyValidationStatus status;
  final int? statusCode;

  bool get isValid => status == KeyValidationStatus.valid;

  String get message => switch (status) {
    KeyValidationStatus.valid => 'La key funciona correctamente',
    KeyValidationStatus.invalid => 'La key no es válida',
    KeyValidationStatus.unreachable => 'No se pudo conectar',
    KeyValidationStatus.unexpected =>
      'El servicio respondió con un error inesperado',
  };
}

const aiRequestTimeout = Duration(seconds: 15);

/// Recepción de la comparación: la meta de 15 s es objetivo, no corte duro.
const aiCompletionReceiveTimeout = Duration(seconds: 60);

/// Error de IA. Los mensajes nunca incluyen la key ni headers.
class AIException implements Exception {
  const AIException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// 401/403: la key es inválida o no tiene permisos.
class AIAuthException extends AIException {
  const AIAuthException([
    super.message = 'La key fue rechazada por el proveedor',
  ]);
}

/// Sin conexión, timeout o fallo de transporte.
class AINetworkException extends AIException {
  const AINetworkException([
    super.message = 'No se pudo conectar con el proveedor de IA',
  ]);
}

/// Otro código HTTP o formato de respuesta inesperado.
class AIResponseException extends AIException {
  const AIResponseException(super.message, {this.statusCode});

  final int? statusCode;
}

/// El modelo configurado no acepta imágenes.
class AIVisionUnsupportedException extends AIResponseException {
  const AIVisionUnsupportedException([
    super.message = 'El modelo configurado no acepta imágenes',
  ]) : super(statusCode: 400);
}

/// Imagen a enviar al modelo. Solo vive en memoria durante la llamada.
class ImageInput {
  const ImageInput({required this.bytes, required this.mimeType});

  final Uint8List bytes;
  final String mimeType;

  String get base64Data => base64Encode(bytes);

  @override
  String toString() => 'ImageInput($mimeType, ${bytes.length} bytes)';
}

/// ¿El cuerpo de un 400 indica que el modelo no admite imágenes?
bool looksLikeVisionUnsupported(Object? data) {
  String text;
  try {
    text = data is String ? data : jsonEncode(data);
  } catch (_) {
    return false;
  }
  final t = text.toLowerCase();
  return t.contains('image') ||
      t.contains('vision') ||
      t.contains('multimodal');
}

Dio defaultAiDio() => Dio(
  BaseOptions(
    connectTimeout: aiRequestTimeout,
    receiveTimeout: aiRequestTimeout,
    sendTimeout: aiRequestTimeout,
  ),
);

abstract class AIProvider {
  AIProvider({Dio? dio}) : dio = dio ?? defaultAiDio();

  final Dio dio;

  AIProviderType get type;
  String get model;

  /// Llamada de prueba gratuita que confirma si la key funciona.
  Future<KeyValidationResult> validateKey();

  /// Genera texto con el modelo y devuelve el texto de la respuesta.
  /// Con [image] la envía junto al texto (modelos con visión).
  /// Lanza [AIAuthException], [AINetworkException], [AIResponseException] o,
  /// si el modelo no acepta imágenes, [AIVisionUnsupportedException].
  Future<String> complete({
    required String system,
    required String user,
    ImageInput? image,
  });

  /// POST JSON común: mapea errores a excepciones tipadas (sin key ni
  /// headers en los mensajes) y extrae el texto con [extract].
  Future<String> postForText(
    String url,
    Map<String, String> headers,
    Map<String, Object?> body,
    String? Function(Object? data) extract, {
    bool withImage = false,
  }) async {
    final Response<Object?> response;
    try {
      response = await dio.post<Object?>(
        url,
        data: body,
        options: Options(
          headers: headers,
          contentType: Headers.jsonContentType,
          validateStatus: (_) => true,
          sendTimeout: aiRequestTimeout,
          receiveTimeout: aiCompletionReceiveTimeout,
        ),
      );
    } on DioException {
      throw const AINetworkException();
    } catch (_) {
      throw const AINetworkException();
    }
    final code = response.statusCode ?? 0;
    if (code == 401 || code == 403) throw const AIAuthException();
    if (withImage && code == 400 && looksLikeVisionUnsupported(response.data)) {
      throw const AIVisionUnsupportedException();
    }
    if (code < 200 || code >= 300) {
      throw AIResponseException(
        'El proveedor respondió con un error (HTTP $code)',
        statusCode: code,
      );
    }
    const unexpected = AIResponseException(
      'El proveedor devolvió una respuesta con formato inesperado',
    );
    try {
      var data = response.data;
      if (data is String) data = jsonDecode(data);
      final text = extract(data);
      if (text == null || text.trim().isEmpty) throw unexpected;
      return text;
    } on AIException {
      rethrow;
    } catch (_) {
      throw unexpected;
    }
  }

  /// GET de prueba: 200 -> válida, 401/403 -> inválida, red -> unreachable.
  /// Nunca incluye la key en mensajes ni logs.
  Future<KeyValidationResult> probe(
    String url,
    Map<String, String> headers,
  ) async {
    try {
      final response = await dio.get<Object?>(
        url,
        options: Options(
          headers: headers,
          validateStatus: (_) => true,
          sendTimeout: aiRequestTimeout,
          receiveTimeout: aiRequestTimeout,
        ),
      );
      final code = response.statusCode ?? 0;
      if (code >= 200 && code < 300) {
        return KeyValidationResult(KeyValidationStatus.valid, statusCode: code);
      }
      if (code == 401 || code == 403) {
        return KeyValidationResult(
          KeyValidationStatus.invalid,
          statusCode: code,
        );
      }
      return KeyValidationResult(
        KeyValidationStatus.unexpected,
        statusCode: code,
      );
    } on DioException {
      return const KeyValidationResult(KeyValidationStatus.unreachable);
    } catch (_) {
      return const KeyValidationResult(KeyValidationStatus.unreachable);
    }
  }
}
