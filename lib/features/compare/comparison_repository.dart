import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../ai/ai_provider.dart';
import '../../data/app_database.dart';
import '../profile/nutrition_profile.dart';
import 'comparison_result.dart';
import 'product.dart';

class SavedComparison {
  const SavedComparison({
    required this.id,
    required this.createdAt,
    required this.productA,
    required this.productB,
    required this.profile,
    required this.providerType,
    required this.model,
    required this.pricesComparable,
    required this.result,
  });

  final int id;
  final DateTime createdAt;
  final Product productA;
  final Product productB;
  final NutritionProfile profile;
  final AIProviderType providerType;
  final String model;
  final bool pricesComparable;
  final ComparisonResult result;

  Winner get winner => result.winner;
}

class ComparisonRepository {
  ComparisonRepository(this._db);

  final AppDatabase _db;

  Future<int> save({
    required Product productA,
    required Product productB,
    required NutritionProfile profile,
    required AIProviderType providerType,
    required String model,
    required bool pricesComparable,
    required ComparisonResult result,
    DateTime? createdAt,
  }) {
    return _db
        .into(_db.comparisons)
        .insert(
          ComparisonsCompanion.insert(
            createdAt: createdAt ?? DateTime.now(),
            productA: jsonEncode(productA.toJson()),
            productB: jsonEncode(productB.toJson()),
            profile: profile.name,
            providerType: providerType.name,
            model: model,
            pricesComparable: pricesComparable,
            rawResponse: jsonEncode(result.toJson()),
            winner: result.winner.code,
          ),
        );
  }

  /// Más reciente primero.
  Future<List<SavedComparison>> list() async {
    final rows =
        await (_db.select(_db.comparisons)..orderBy([
              (t) => OrderingTerm.desc(t.createdAt),
              (t) => OrderingTerm.desc(t.id),
            ]))
            .get();
    return rows.map(_toSaved).toList();
  }

  Future<SavedComparison?> getById(int id) async {
    final row = await (_db.select(
      _db.comparisons,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : _toSaved(row);
  }

  SavedComparison _toSaved(Comparison r) => SavedComparison(
    id: r.id,
    createdAt: r.createdAt,
    productA: Product.fromJson(
      (jsonDecode(r.productA) as Map).cast<String, Object?>(),
    ),
    productB: Product.fromJson(
      (jsonDecode(r.productB) as Map).cast<String, Object?>(),
    ),
    profile: NutritionProfile.fromName(r.profile) ?? NutritionProfile.balanced,
    providerType:
        AIProviderType.fromName(r.providerType) ?? AIProviderType.openai,
    model: r.model,
    pricesComparable: r.pricesComparable,
    result: ComparisonResult.fromJson(jsonDecode(r.rawResponse)),
  );
}

/// Sobrescribible en tests con una base en memoria.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase.persistent();
  ref.onDispose(db.close);
  return db;
});

final comparisonRepositoryProvider = Provider<ComparisonRepository>(
  (ref) => ComparisonRepository(ref.watch(appDatabaseProvider)),
);
