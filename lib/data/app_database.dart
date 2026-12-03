import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

class Comparisons extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get createdAt => dateTime()();

  /// Producto serializado como JSON.
  TextColumn get productA => text()();
  TextColumn get productB => text()();

  /// Nombre del enum NutritionProfile.
  TextColumn get profile => text()();

  /// Nombre del enum AIProviderType.
  TextColumn get providerType => text()();
  TextColumn get model => text()();
  BoolColumn get pricesComparable => boolean()();

  /// Respuesta de la IA ya validada (JSON).
  TextColumn get rawResponse => text()();

  /// 'A' | 'B' | 'tie'
  TextColumn get winner => text()();
}

@DriftDatabase(tables: [Comparisons])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  AppDatabase.persistent() : super(driftDatabase(name: 'which_better'));

  @override
  int get schemaVersion => 1;
}
