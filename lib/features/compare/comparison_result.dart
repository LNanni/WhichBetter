import 'dart:convert';

import '../../ai/ai_provider.dart';
import 'product.dart';

/// La respuesta de la IA no cumple el contrato JSON.
class InvalidAIResponseException extends AIResponseException {
  const InvalidAIResponseException(super.message);
}

/// Quita los fences ```json que algunos modelos agregan alrededor del JSON.
String stripJsonFences(String text) {
  final t = text.trim();
  final m = RegExp(r'^```[a-zA-Z]*\s*([\s\S]*?)\s*```$').firstMatch(t);
  return (m?.group(1) ?? t).trim();
}

enum Winner {
  a('A'),
  b('B'),
  tie('tie');

  const Winner(this.code);

  final String code;
}

class ProductResult {
  const ProductResult({
    required this.id,
    required this.score,
    required this.priceArsPerUnit,
    required this.unit,
    required this.pros,
    required this.cons,
  });

  final String id;
  final double score;
  final double? priceArsPerUnit;
  final ProductUnit unit;
  final List<String> pros;
  final List<String> cons;

  Map<String, Object?> toJson() => {
    'id': id,
    'score': score,
    'price_ars_per_unit': priceArsPerUnit,
    'unit': unit.code,
    'pros': pros,
    'cons': cons,
  };
}

class ComparisonResult {
  const ComparisonResult({
    required this.winner,
    required this.profile,
    required this.summary,
    required this.productA,
    required this.productB,
    required this.disclaimer,
  });

  final Winner winner;
  final String profile;
  final String summary;
  final ProductResult productA;
  final ProductResult productB;
  final String disclaimer;

  Map<String, Object?> toJson() => {
    'winner': winner.code,
    'profile': profile,
    'summary': summary,
    'products': [productA.toJson(), productB.toJson()],
    'disclaimer': disclaimer,
  };

  /// Parsea y valida el texto del modelo (acepta fences ```json).
  /// Lanza [InvalidAIResponseException] si no cumple el contrato.
  factory ComparisonResult.parse(String text) {
    final Object? decoded;
    try {
      decoded = jsonDecode(_stripFences(text));
    } on FormatException {
      throw const InvalidAIResponseException('La respuesta no es JSON válido');
    }
    return ComparisonResult.fromJson(decoded);
  }

  factory ComparisonResult.fromJson(Object? json) {
    final root = _map(json, 'respuesta');

    final winnerCode = _string(root['winner'], 'winner');
    final winner = Winner.values.where((w) => w.code == winnerCode).firstOrNull;
    if (winner == null) {
      throw const InvalidAIResponseException(
        'winner debe ser "A", "B" o "tie"',
      );
    }
    final profile = _string(root['profile'], 'profile');
    final summary = _string(root['summary'], 'summary');
    if (summary.trim().isEmpty) {
      throw const InvalidAIResponseException('summary está vacío');
    }
    final disclaimer = _string(root['disclaimer'], 'disclaimer');

    final products = root['products'];
    if (products is! List || products.length != 2) {
      throw const InvalidAIResponseException(
        'products debe tener exactamente 2 elementos',
      );
    }
    final parsed = products.map(_product).toList();
    final a = parsed.where((p) => p.id == 'A').firstOrNull;
    final b = parsed.where((p) => p.id == 'B').firstOrNull;
    if (a == null || b == null) {
      throw const InvalidAIResponseException(
        'products debe incluir los ids "A" y "B"',
      );
    }
    return ComparisonResult(
      winner: winner,
      profile: profile,
      summary: summary,
      productA: a,
      productB: b,
      disclaimer: disclaimer,
    );
  }

  static String _stripFences(String text) => stripJsonFences(text);

  static ProductResult _product(Object? raw) {
    final m = _map(raw, 'products[]');
    final id = _string(m['id'], 'products[].id');
    final score = m['score'];
    if (score is! num || score.isNaN || score < 0 || score > 100) {
      throw const InvalidAIResponseException(
        'score debe ser un número entre 0 y 100',
      );
    }
    final price = m['price_ars_per_unit'];
    if (price != null && (price is! num || price.isNaN)) {
      throw const InvalidAIResponseException(
        'price_ars_per_unit debe ser número o null',
      );
    }
    final unit = ProductUnit.fromCode(
      m['unit'] is String ? m['unit'] as String : null,
    );
    if (unit == null) {
      throw const InvalidAIResponseException('unit debe ser "kg" o "l"');
    }
    return ProductResult(
      id: id,
      score: score.toDouble(),
      priceArsPerUnit: (price as num?)?.toDouble(),
      unit: unit,
      pros: _strings(m['pros'], 'pros'),
      cons: _strings(m['cons'], 'cons'),
    );
  }

  static Map<String, Object?> _map(Object? v, String name) {
    if (v is! Map) {
      throw InvalidAIResponseException('$name debe ser un objeto');
    }
    return v.cast<String, Object?>();
  }

  static String _string(Object? v, String name) {
    if (v is! String) {
      throw InvalidAIResponseException('$name debe ser un texto');
    }
    return v;
  }

  static List<String> _strings(Object? v, String name) {
    if (v is! List || v.any((e) => e is! String)) {
      throw InvalidAIResponseException('$name debe ser una lista de textos');
    }
    return v.cast<String>();
  }
}
