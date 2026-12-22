import 'dart:convert';

import '../../ai/ai_provider.dart';
import 'comparison_result.dart';
import 'product.dart';

/// Esquema único del JSON de extracción: clave JSON -> campo del formulario.
/// Todos los valores son por 100 g / 100 ml (sodio en mg).
const nutrientJsonKeys = <String, ProductField>{
  'energy_kcal': ProductField.energy,
  'protein_g': ProductField.protein,
  'carbs_g': ProductField.carbs,
  'sugars_g': ProductField.sugars,
  'fat_g': ProductField.fat,
  'saturated_fat_g': ProductField.saturatedFat,
  'fiber_g': ProductField.fiber,
  'sodium_mg': ProductField.sodium,
};

const _fieldByJsonKey = {'name': ProductField.name, ...nutrientJsonKeys};

const extractionSystemPrompt = '''
Sos un asistente que lee tablas nutricionales de fotos de envases de alimentos.
Leé la tabla nutricional de la imagen y extraé los valores.

Reglas:
- Normalizá todo a 100 g (sólidos) o 100 ml (líquidos). Si la tabla viene por porción y figura el tamaño de la porción, convertí los valores a 100 g o 100 ml. Si no se puede convertir con certeza, dejá el valor en null y agregá el campo a "uncertain".
- "unit" es "kg" para productos sólidos (valores por 100 g) y "l" para líquidos (valores por 100 ml). Si no se puede determinar, null.
- La energía va en kcal (si solo figura en kJ, convertí: kcal = kJ / 4,184).
- El sodio va en mg (si figura en g, multiplicá por 1000; si solo figura sal, sodio = sal * 400 mg por cada g).
- Los demás nutrientes van en gramos.
- "name" es el nombre del producto si se lee en la imagen; si no, null.
- Si un valor no se lee o no figura, usá null. No inventes valores.
- En "uncertain" listá los nombres de los campos (las mismas claves del JSON) cuyo valor sea dudoso, borroso, estimado o convertido con incertidumbre.
- Si la imagen no contiene una tabla nutricional, devolvé todos los valores en null.

Respondé SOLO con un objeto JSON, sin texto adicional ni bloques de código, con exactamente esta forma:
{"name": string|null, "unit": "kg"|"l"|null, "energy_kcal": number|null, "protein_g": number|null, "carbs_g": number|null, "sugars_g": number|null, "fat_g": number|null, "saturated_fat_g": number|null, "fiber_g": number|null, "sodium_mg": number|null, "uncertain": ["<campo>", ...]}
''';

const extractionUserPrompt =
    'Leé la tabla nutricional de esta imagen y respondé solo con el JSON.';

/// Datos extraídos de la foto de una tabla nutricional.
class NutritionExtraction {
  const NutritionExtraction({
    this.name,
    this.unit,
    this.values = const {},
    this.uncertain = const {},
  });

  final String? name;
  final ProductUnit? unit;

  /// Solo los nutrientes que se leyeron (valores por 100 g / 100 ml).
  final Map<ProductField, double> values;

  /// Campos dudosos según el modelo.
  final Set<ProductField> uncertain;

  /// No se pudo leer nada útil.
  bool get isEmpty => values.isEmpty;

  /// Parsea y valida el texto del modelo (acepta fences ```json).
  /// Lanza [InvalidAIResponseException] si no cumple el contrato.
  factory NutritionExtraction.parse(String text) {
    final Object? decoded;
    try {
      decoded = jsonDecode(stripJsonFences(text));
    } on FormatException {
      throw const InvalidAIResponseException('La respuesta no es JSON válido');
    }
    if (decoded is! Map) {
      throw const InvalidAIResponseException('La respuesta no es un objeto');
    }

    final rawName = decoded['name'];
    if (rawName != null && rawName is! String) {
      throw const InvalidAIResponseException('name debe ser texto o null');
    }
    final name = (rawName as String?)?.trim();

    final rawUnit = decoded['unit'];
    ProductUnit? unit;
    if (rawUnit != null) {
      unit = rawUnit is String ? ProductUnit.fromCode(rawUnit) : null;
      if (unit == null) {
        throw const InvalidAIResponseException(
          'unit debe ser "kg", "l" o null',
        );
      }
    }

    final values = <ProductField, double>{};
    for (final e in nutrientJsonKeys.entries) {
      final raw = decoded[e.key];
      if (raw == null) continue;
      if (raw is! num || raw.isNaN || raw.isInfinite || raw < 0) {
        throw InvalidAIResponseException(
          '${e.key} debe ser un número mayor o igual a 0 o null',
        );
      }
      values[e.value] = raw.toDouble();
    }

    final rawUncertain = decoded['uncertain'];
    final uncertain = <ProductField>{};
    if (rawUncertain != null) {
      if (rawUncertain is! List) {
        throw const InvalidAIResponseException('uncertain debe ser una lista');
      }
      for (final item in rawUncertain) {
        if (item is! String) {
          throw const InvalidAIResponseException(
            'uncertain debe contener textos',
          );
        }
        // Los nombres desconocidos se ignoran.
        final field = _fieldByJsonKey[item];
        if (field != null) uncertain.add(field);
      }
    }

    return NutritionExtraction(
      name: name == null || name.isEmpty ? null : name,
      unit: unit,
      values: values,
      uncertain: uncertain,
    );
  }
}

class NutritionExtractionService {
  NutritionExtractionService(this._provider);

  final AIProvider _provider;

  /// Un JSON inválido se reintenta UNA vez. Errores de auth, red, visión no
  /// soportada o HTTP no se reintentan. Solo se envía la imagen.
  Future<NutritionExtraction> extract(ImageInput image) async {
    for (var attempt = 1; ; attempt++) {
      final text = await _provider.complete(
        system: extractionSystemPrompt,
        user: extractionUserPrompt,
        image: image,
      );
      try {
        return NutritionExtraction.parse(text);
      } on InvalidAIResponseException {
        if (attempt >= 2) {
          throw const InvalidAIResponseException(
            'La IA no devolvió una respuesta válida después de dos intentos. '
            'Probá con otra foto o elegí otro modelo en Ajustes.',
          );
        }
      }
    }
  }
}
