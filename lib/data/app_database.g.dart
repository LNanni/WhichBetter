// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ComparisonsTable extends Comparisons
    with TableInfo<$ComparisonsTable, Comparison> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ComparisonsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productAMeta = const VerificationMeta(
    'productA',
  );
  @override
  late final GeneratedColumn<String> productA = GeneratedColumn<String>(
    'product_a',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productBMeta = const VerificationMeta(
    'productB',
  );
  @override
  late final GeneratedColumn<String> productB = GeneratedColumn<String>(
    'product_b',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _profileMeta = const VerificationMeta(
    'profile',
  );
  @override
  late final GeneratedColumn<String> profile = GeneratedColumn<String>(
    'profile',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _providerTypeMeta = const VerificationMeta(
    'providerType',
  );
  @override
  late final GeneratedColumn<String> providerType = GeneratedColumn<String>(
    'provider_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modelMeta = const VerificationMeta('model');
  @override
  late final GeneratedColumn<String> model = GeneratedColumn<String>(
    'model',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pricesComparableMeta = const VerificationMeta(
    'pricesComparable',
  );
  @override
  late final GeneratedColumn<bool> pricesComparable = GeneratedColumn<bool>(
    'prices_comparable',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("prices_comparable" IN (0, 1))',
    ),
  );
  static const VerificationMeta _rawResponseMeta = const VerificationMeta(
    'rawResponse',
  );
  @override
  late final GeneratedColumn<String> rawResponse = GeneratedColumn<String>(
    'raw_response',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _winnerMeta = const VerificationMeta('winner');
  @override
  late final GeneratedColumn<String> winner = GeneratedColumn<String>(
    'winner',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    productA,
    productB,
    profile,
    providerType,
    model,
    pricesComparable,
    rawResponse,
    winner,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'comparisons';
  @override
  VerificationContext validateIntegrity(
    Insertable<Comparison> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('product_a')) {
      context.handle(
        _productAMeta,
        productA.isAcceptableOrUnknown(data['product_a']!, _productAMeta),
      );
    } else if (isInserting) {
      context.missing(_productAMeta);
    }
    if (data.containsKey('product_b')) {
      context.handle(
        _productBMeta,
        productB.isAcceptableOrUnknown(data['product_b']!, _productBMeta),
      );
    } else if (isInserting) {
      context.missing(_productBMeta);
    }
    if (data.containsKey('profile')) {
      context.handle(
        _profileMeta,
        profile.isAcceptableOrUnknown(data['profile']!, _profileMeta),
      );
    } else if (isInserting) {
      context.missing(_profileMeta);
    }
    if (data.containsKey('provider_type')) {
      context.handle(
        _providerTypeMeta,
        providerType.isAcceptableOrUnknown(
          data['provider_type']!,
          _providerTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_providerTypeMeta);
    }
    if (data.containsKey('model')) {
      context.handle(
        _modelMeta,
        model.isAcceptableOrUnknown(data['model']!, _modelMeta),
      );
    } else if (isInserting) {
      context.missing(_modelMeta);
    }
    if (data.containsKey('prices_comparable')) {
      context.handle(
        _pricesComparableMeta,
        pricesComparable.isAcceptableOrUnknown(
          data['prices_comparable']!,
          _pricesComparableMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_pricesComparableMeta);
    }
    if (data.containsKey('raw_response')) {
      context.handle(
        _rawResponseMeta,
        rawResponse.isAcceptableOrUnknown(
          data['raw_response']!,
          _rawResponseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_rawResponseMeta);
    }
    if (data.containsKey('winner')) {
      context.handle(
        _winnerMeta,
        winner.isAcceptableOrUnknown(data['winner']!, _winnerMeta),
      );
    } else if (isInserting) {
      context.missing(_winnerMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Comparison map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Comparison(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      productA: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_a'],
      )!,
      productB: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_b'],
      )!,
      profile: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile'],
      )!,
      providerType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provider_type'],
      )!,
      model: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model'],
      )!,
      pricesComparable: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}prices_comparable'],
      )!,
      rawResponse: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw_response'],
      )!,
      winner: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}winner'],
      )!,
    );
  }

  @override
  $ComparisonsTable createAlias(String alias) {
    return $ComparisonsTable(attachedDatabase, alias);
  }
}

class Comparison extends DataClass implements Insertable<Comparison> {
  final int id;
  final DateTime createdAt;

  /// Producto serializado como JSON.
  final String productA;
  final String productB;

  /// Nombre del enum NutritionProfile.
  final String profile;

  /// Nombre del enum AIProviderType.
  final String providerType;
  final String model;
  final bool pricesComparable;

  /// Respuesta de la IA ya validada (JSON).
  final String rawResponse;

  /// 'A' | 'B' | 'tie'
  final String winner;
  const Comparison({
    required this.id,
    required this.createdAt,
    required this.productA,
    required this.productB,
    required this.profile,
    required this.providerType,
    required this.model,
    required this.pricesComparable,
    required this.rawResponse,
    required this.winner,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['product_a'] = Variable<String>(productA);
    map['product_b'] = Variable<String>(productB);
    map['profile'] = Variable<String>(profile);
    map['provider_type'] = Variable<String>(providerType);
    map['model'] = Variable<String>(model);
    map['prices_comparable'] = Variable<bool>(pricesComparable);
    map['raw_response'] = Variable<String>(rawResponse);
    map['winner'] = Variable<String>(winner);
    return map;
  }

  ComparisonsCompanion toCompanion(bool nullToAbsent) {
    return ComparisonsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      productA: Value(productA),
      productB: Value(productB),
      profile: Value(profile),
      providerType: Value(providerType),
      model: Value(model),
      pricesComparable: Value(pricesComparable),
      rawResponse: Value(rawResponse),
      winner: Value(winner),
    );
  }

  factory Comparison.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Comparison(
      id: serializer.fromJson<int>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      productA: serializer.fromJson<String>(json['productA']),
      productB: serializer.fromJson<String>(json['productB']),
      profile: serializer.fromJson<String>(json['profile']),
      providerType: serializer.fromJson<String>(json['providerType']),
      model: serializer.fromJson<String>(json['model']),
      pricesComparable: serializer.fromJson<bool>(json['pricesComparable']),
      rawResponse: serializer.fromJson<String>(json['rawResponse']),
      winner: serializer.fromJson<String>(json['winner']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'productA': serializer.toJson<String>(productA),
      'productB': serializer.toJson<String>(productB),
      'profile': serializer.toJson<String>(profile),
      'providerType': serializer.toJson<String>(providerType),
      'model': serializer.toJson<String>(model),
      'pricesComparable': serializer.toJson<bool>(pricesComparable),
      'rawResponse': serializer.toJson<String>(rawResponse),
      'winner': serializer.toJson<String>(winner),
    };
  }

  Comparison copyWith({
    int? id,
    DateTime? createdAt,
    String? productA,
    String? productB,
    String? profile,
    String? providerType,
    String? model,
    bool? pricesComparable,
    String? rawResponse,
    String? winner,
  }) => Comparison(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    productA: productA ?? this.productA,
    productB: productB ?? this.productB,
    profile: profile ?? this.profile,
    providerType: providerType ?? this.providerType,
    model: model ?? this.model,
    pricesComparable: pricesComparable ?? this.pricesComparable,
    rawResponse: rawResponse ?? this.rawResponse,
    winner: winner ?? this.winner,
  );
  Comparison copyWithCompanion(ComparisonsCompanion data) {
    return Comparison(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      productA: data.productA.present ? data.productA.value : this.productA,
      productB: data.productB.present ? data.productB.value : this.productB,
      profile: data.profile.present ? data.profile.value : this.profile,
      providerType: data.providerType.present
          ? data.providerType.value
          : this.providerType,
      model: data.model.present ? data.model.value : this.model,
      pricesComparable: data.pricesComparable.present
          ? data.pricesComparable.value
          : this.pricesComparable,
      rawResponse: data.rawResponse.present
          ? data.rawResponse.value
          : this.rawResponse,
      winner: data.winner.present ? data.winner.value : this.winner,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Comparison(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('productA: $productA, ')
          ..write('productB: $productB, ')
          ..write('profile: $profile, ')
          ..write('providerType: $providerType, ')
          ..write('model: $model, ')
          ..write('pricesComparable: $pricesComparable, ')
          ..write('rawResponse: $rawResponse, ')
          ..write('winner: $winner')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    productA,
    productB,
    profile,
    providerType,
    model,
    pricesComparable,
    rawResponse,
    winner,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Comparison &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.productA == this.productA &&
          other.productB == this.productB &&
          other.profile == this.profile &&
          other.providerType == this.providerType &&
          other.model == this.model &&
          other.pricesComparable == this.pricesComparable &&
          other.rawResponse == this.rawResponse &&
          other.winner == this.winner);
}

class ComparisonsCompanion extends UpdateCompanion<Comparison> {
  final Value<int> id;
  final Value<DateTime> createdAt;
  final Value<String> productA;
  final Value<String> productB;
  final Value<String> profile;
  final Value<String> providerType;
  final Value<String> model;
  final Value<bool> pricesComparable;
  final Value<String> rawResponse;
  final Value<String> winner;
  const ComparisonsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.productA = const Value.absent(),
    this.productB = const Value.absent(),
    this.profile = const Value.absent(),
    this.providerType = const Value.absent(),
    this.model = const Value.absent(),
    this.pricesComparable = const Value.absent(),
    this.rawResponse = const Value.absent(),
    this.winner = const Value.absent(),
  });
  ComparisonsCompanion.insert({
    this.id = const Value.absent(),
    required DateTime createdAt,
    required String productA,
    required String productB,
    required String profile,
    required String providerType,
    required String model,
    required bool pricesComparable,
    required String rawResponse,
    required String winner,
  }) : createdAt = Value(createdAt),
       productA = Value(productA),
       productB = Value(productB),
       profile = Value(profile),
       providerType = Value(providerType),
       model = Value(model),
       pricesComparable = Value(pricesComparable),
       rawResponse = Value(rawResponse),
       winner = Value(winner);
  static Insertable<Comparison> custom({
    Expression<int>? id,
    Expression<DateTime>? createdAt,
    Expression<String>? productA,
    Expression<String>? productB,
    Expression<String>? profile,
    Expression<String>? providerType,
    Expression<String>? model,
    Expression<bool>? pricesComparable,
    Expression<String>? rawResponse,
    Expression<String>? winner,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (productA != null) 'product_a': productA,
      if (productB != null) 'product_b': productB,
      if (profile != null) 'profile': profile,
      if (providerType != null) 'provider_type': providerType,
      if (model != null) 'model': model,
      if (pricesComparable != null) 'prices_comparable': pricesComparable,
      if (rawResponse != null) 'raw_response': rawResponse,
      if (winner != null) 'winner': winner,
    });
  }

  ComparisonsCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? createdAt,
    Value<String>? productA,
    Value<String>? productB,
    Value<String>? profile,
    Value<String>? providerType,
    Value<String>? model,
    Value<bool>? pricesComparable,
    Value<String>? rawResponse,
    Value<String>? winner,
  }) {
    return ComparisonsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      productA: productA ?? this.productA,
      productB: productB ?? this.productB,
      profile: profile ?? this.profile,
      providerType: providerType ?? this.providerType,
      model: model ?? this.model,
      pricesComparable: pricesComparable ?? this.pricesComparable,
      rawResponse: rawResponse ?? this.rawResponse,
      winner: winner ?? this.winner,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (productA.present) {
      map['product_a'] = Variable<String>(productA.value);
    }
    if (productB.present) {
      map['product_b'] = Variable<String>(productB.value);
    }
    if (profile.present) {
      map['profile'] = Variable<String>(profile.value);
    }
    if (providerType.present) {
      map['provider_type'] = Variable<String>(providerType.value);
    }
    if (model.present) {
      map['model'] = Variable<String>(model.value);
    }
    if (pricesComparable.present) {
      map['prices_comparable'] = Variable<bool>(pricesComparable.value);
    }
    if (rawResponse.present) {
      map['raw_response'] = Variable<String>(rawResponse.value);
    }
    if (winner.present) {
      map['winner'] = Variable<String>(winner.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ComparisonsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('productA: $productA, ')
          ..write('productB: $productB, ')
          ..write('profile: $profile, ')
          ..write('providerType: $providerType, ')
          ..write('model: $model, ')
          ..write('pricesComparable: $pricesComparable, ')
          ..write('rawResponse: $rawResponse, ')
          ..write('winner: $winner')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ComparisonsTable comparisons = $ComparisonsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [comparisons];
}

typedef $$ComparisonsTableCreateCompanionBuilder =
    ComparisonsCompanion Function({
      Value<int> id,
      required DateTime createdAt,
      required String productA,
      required String productB,
      required String profile,
      required String providerType,
      required String model,
      required bool pricesComparable,
      required String rawResponse,
      required String winner,
    });
typedef $$ComparisonsTableUpdateCompanionBuilder =
    ComparisonsCompanion Function({
      Value<int> id,
      Value<DateTime> createdAt,
      Value<String> productA,
      Value<String> productB,
      Value<String> profile,
      Value<String> providerType,
      Value<String> model,
      Value<bool> pricesComparable,
      Value<String> rawResponse,
      Value<String> winner,
    });

class $$ComparisonsTableFilterComposer
    extends Composer<_$AppDatabase, $ComparisonsTable> {
  $$ComparisonsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productA => $composableBuilder(
    column: $table.productA,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productB => $composableBuilder(
    column: $table.productB,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get profile => $composableBuilder(
    column: $table.profile,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get providerType => $composableBuilder(
    column: $table.providerType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pricesComparable => $composableBuilder(
    column: $table.pricesComparable,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rawResponse => $composableBuilder(
    column: $table.rawResponse,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get winner => $composableBuilder(
    column: $table.winner,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ComparisonsTableOrderingComposer
    extends Composer<_$AppDatabase, $ComparisonsTable> {
  $$ComparisonsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productA => $composableBuilder(
    column: $table.productA,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productB => $composableBuilder(
    column: $table.productB,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get profile => $composableBuilder(
    column: $table.profile,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get providerType => $composableBuilder(
    column: $table.providerType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pricesComparable => $composableBuilder(
    column: $table.pricesComparable,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rawResponse => $composableBuilder(
    column: $table.rawResponse,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get winner => $composableBuilder(
    column: $table.winner,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ComparisonsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ComparisonsTable> {
  $$ComparisonsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get productA =>
      $composableBuilder(column: $table.productA, builder: (column) => column);

  GeneratedColumn<String> get productB =>
      $composableBuilder(column: $table.productB, builder: (column) => column);

  GeneratedColumn<String> get profile =>
      $composableBuilder(column: $table.profile, builder: (column) => column);

  GeneratedColumn<String> get providerType => $composableBuilder(
    column: $table.providerType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get model =>
      $composableBuilder(column: $table.model, builder: (column) => column);

  GeneratedColumn<bool> get pricesComparable => $composableBuilder(
    column: $table.pricesComparable,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rawResponse => $composableBuilder(
    column: $table.rawResponse,
    builder: (column) => column,
  );

  GeneratedColumn<String> get winner =>
      $composableBuilder(column: $table.winner, builder: (column) => column);
}

class $$ComparisonsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ComparisonsTable,
          Comparison,
          $$ComparisonsTableFilterComposer,
          $$ComparisonsTableOrderingComposer,
          $$ComparisonsTableAnnotationComposer,
          $$ComparisonsTableCreateCompanionBuilder,
          $$ComparisonsTableUpdateCompanionBuilder,
          (
            Comparison,
            BaseReferences<_$AppDatabase, $ComparisonsTable, Comparison>,
          ),
          Comparison,
          PrefetchHooks Function()
        > {
  $$ComparisonsTableTableManager(_$AppDatabase db, $ComparisonsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ComparisonsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ComparisonsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ComparisonsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> productA = const Value.absent(),
                Value<String> productB = const Value.absent(),
                Value<String> profile = const Value.absent(),
                Value<String> providerType = const Value.absent(),
                Value<String> model = const Value.absent(),
                Value<bool> pricesComparable = const Value.absent(),
                Value<String> rawResponse = const Value.absent(),
                Value<String> winner = const Value.absent(),
              }) => ComparisonsCompanion(
                id: id,
                createdAt: createdAt,
                productA: productA,
                productB: productB,
                profile: profile,
                providerType: providerType,
                model: model,
                pricesComparable: pricesComparable,
                rawResponse: rawResponse,
                winner: winner,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime createdAt,
                required String productA,
                required String productB,
                required String profile,
                required String providerType,
                required String model,
                required bool pricesComparable,
                required String rawResponse,
                required String winner,
              }) => ComparisonsCompanion.insert(
                id: id,
                createdAt: createdAt,
                productA: productA,
                productB: productB,
                profile: profile,
                providerType: providerType,
                model: model,
                pricesComparable: pricesComparable,
                rawResponse: rawResponse,
                winner: winner,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ComparisonsTable, Comparison>(table),
                  BaseReferences<_$AppDatabase, $ComparisonsTable, Comparison>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ComparisonsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ComparisonsTable,
      Comparison,
      $$ComparisonsTableFilterComposer,
      $$ComparisonsTableOrderingComposer,
      $$ComparisonsTableAnnotationComposer,
      $$ComparisonsTableCreateCompanionBuilder,
      $$ComparisonsTableUpdateCompanionBuilder,
      (
        Comparison,
        BaseReferences<_$AppDatabase, $ComparisonsTable, Comparison>,
      ),
      Comparison,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ComparisonsTableTableManager get comparisons =>
      $$ComparisonsTableTableManager(_db, _db.comparisons);
}
