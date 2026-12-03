import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/compare/product.dart';

const offBaseUrl = 'https://world.openfoodfacts.org/api/v2/product';
const offFields =
    'code,product_name,product_name_es,brands,quantity,'
    'product_quantity_unit,nutrition_data_per,nutriments';
const offUserAgent = 'WhichBetter/0.1 (Android app)';

/// Datos de un producto de Open Food Facts (por 100 g / 100 ml).
/// Los campos que OFF no trae quedan en null.
class OffProduct {
  const OffProduct({
    required this.code,
    required this.unit,
    this.name,
    this.energyKcal,
    this.proteinG,
    this.carbsG,
    this.sugarsG,
    this.fatG,
    this.saturatedFatG,
    this.sodiumMg,
    this.fiberG,
  });

  final String code;
  final String? name;
  final ProductUnit unit;
  final double? energyKcal;
  final double? proteinG;
  final double? carbsG;
  final double? sugarsG;
  final double? fatG;
  final double? saturatedFatG;
  final double? sodiumMg;
  final double? fiberG;
}

sealed class OffResult {
  const OffResult();
}

class OffFound extends OffResult {
  const OffFound(this.product);
  final OffProduct product;
}

class OffNotFound extends OffResult {
  const OffNotFound();
}

class OffNetworkError extends OffResult {
  const OffNetworkError([this.message]);
  final String? message;
}

class OpenFoodFactsClient {
  OpenFoodFactsClient([Dio? dio]) : _dio = dio ?? Dio();

  final Dio _dio;

  Future<OffResult> fetch(String code) async {
    final clean = code.trim();
    if (!RegExp(r'^\d{6,14}$').hasMatch(clean)) return const OffNotFound();
    try {
      final res = await _dio.get<Object?>(
        '$offBaseUrl/$clean',
        queryParameters: {'fields': offFields},
        options: Options(
          headers: {'User-Agent': offUserAgent},
          sendTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
          validateStatus: (s) => s != null && (s < 300 || s == 404),
        ),
      );
      if (res.statusCode == 404) return const OffNotFound();
      return parseOffResponse(res.data, clean);
    } on DioException catch (e) {
      return OffNetworkError(e.message);
    } catch (e) {
      return OffNetworkError(e.toString());
    }
  }
}

/// Interpreta el JSON de OFF. Exportada para tests.
OffResult parseOffResponse(Object? data, String code) {
  if (data is! Map) return const OffNetworkError('Respuesta inválida');
  final status = data['status'];
  final product = data['product'];
  if (status == 0 || status == '0' || product is! Map) {
    return const OffNotFound();
  }
  return OffFound(_mapProduct(product, code));
}

double? _num(Object? v) {
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v.trim().replaceAll(',', '.'));
  return null;
}

String? _str(Object? v) {
  if (v is! String) return null;
  final t = v.trim();
  return t.isEmpty ? null : t;
}

final _liquidQuantity = RegExp(
  r'\d\s*(ml|cl|dl|l|lt|lts|litros?)\b',
  caseSensitive: false,
);

ProductUnit _unitOf(Map p) {
  final u = _str(p['product_quantity_unit'])?.toLowerCase();
  if (u == 'ml' || u == 'l' || u == 'cl') return ProductUnit.l;
  if (_str(p['nutrition_data_per'])?.toLowerCase() == '100ml') {
    return ProductUnit.l;
  }
  final q = _str(p['quantity']);
  if (q != null && _liquidQuantity.hasMatch(q)) return ProductUnit.l;
  return ProductUnit.kg;
}

OffProduct _mapProduct(Map p, String code) {
  final n = p['nutriments'] is Map ? p['nutriments'] as Map : const {};
  double? g(String k) => _num(n[k]);

  var kcal = g('energy-kcal_100g');
  if (kcal == null) {
    final kj = g('energy-kj_100g');
    if (kj != null) kcal = kj / 4.184;
  }
  var sodiumMg = g('sodium_100g') == null ? null : g('sodium_100g')! * 1000;
  if (sodiumMg == null) {
    final salt = g('salt_100g');
    if (salt != null) sodiumMg = salt / 2.5 * 1000;
  }

  final baseName = _str(p['product_name_es']) ?? _str(p['product_name']);
  final brand = _str(p['brands'])?.split(',').first.trim();
  final name = [
    ?baseName,
    if (brand != null && brand.isNotEmpty) brand,
  ].join(' - ');

  return OffProduct(
    code: _str(p['code']) ?? code,
    name: name.isEmpty ? null : name,
    unit: _unitOf(p),
    energyKcal: kcal,
    proteinG: g('proteins_100g'),
    carbsG: g('carbohydrates_100g'),
    sugarsG: g('sugars_100g'),
    fatG: g('fat_100g'),
    saturatedFatG: g('saturated-fat_100g'),
    sodiumMg: sodiumMg,
    fiberG: g('fiber_100g'),
  );
}

/// Cliente inyectable; los tests lo sobreescriben.
final offClientProvider = Provider<OpenFoodFactsClient>(
  (ref) => OpenFoodFactsClient(),
);
