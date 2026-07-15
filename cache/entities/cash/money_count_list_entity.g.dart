// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'money_count_list_entity.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetMoneyCountListEntityCollection on Isar {
  IsarCollection<MoneyCountListEntity> get moneyCountListEntitys =>
      this.collection();
}

const MoneyCountListEntitySchema = CollectionSchema(
  name: r'MoneyCountListEntity',
  id: 198173391626192100,
  properties: {
    r'createdBy': PropertySchema(
      id: 0,
      name: r'createdBy',
      type: IsarType.string,
    ),
    r'createdOn': PropertySchema(
      id: 1,
      name: r'createdOn',
      type: IsarType.dateTime,
    ),
    r'moneyCountId': PropertySchema(
      id: 2,
      name: r'moneyCountId',
      type: IsarType.string,
    ),
    r'moneyCountListId': PropertySchema(
      id: 3,
      name: r'moneyCountListId',
      type: IsarType.string,
    ),
    r'paymentsTypeId': PropertySchema(
      id: 4,
      name: r'paymentsTypeId',
      type: IsarType.string,
    ),
    r'physicalAmount': PropertySchema(
      id: 5,
      name: r'physicalAmount',
      type: IsarType.double,
    ),
    r'physicalAmountOffice': PropertySchema(
      id: 6,
      name: r'physicalAmountOffice',
      type: IsarType.double,
    ),
    r'reason': PropertySchema(
      id: 7,
      name: r'reason',
      type: IsarType.string,
    ),
    r'startedAmount': PropertySchema(
      id: 8,
      name: r'startedAmount',
      type: IsarType.double,
    ),
    r'theoreticalAmount': PropertySchema(
      id: 9,
      name: r'theoreticalAmount',
      type: IsarType.double,
    ),
    r'updatedBy': PropertySchema(
      id: 10,
      name: r'updatedBy',
      type: IsarType.string,
    ),
    r'updatedOn': PropertySchema(
      id: 11,
      name: r'updatedOn',
      type: IsarType.dateTime,
    )
  },
  estimateSize: _moneyCountListEntityEstimateSize,
  serialize: _moneyCountListEntitySerialize,
  deserialize: _moneyCountListEntityDeserialize,
  deserializeProp: _moneyCountListEntityDeserializeProp,
  idName: r'isarId',
  indexes: {
    r'moneyCountListId': IndexSchema(
      id: -1371367756417033013,
      name: r'moneyCountListId',
      unique: true,
      replace: true,
      properties: [
        IndexPropertySchema(
          name: r'moneyCountListId',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    ),
    r'moneyCountId': IndexSchema(
      id: 6798223188220841812,
      name: r'moneyCountId',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'moneyCountId',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    ),
    r'paymentsTypeId': IndexSchema(
      id: 7956858201726269248,
      name: r'paymentsTypeId',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'paymentsTypeId',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    ),
    r'updatedOn': IndexSchema(
      id: 322748741172823531,
      name: r'updatedOn',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'updatedOn',
          type: IndexType.value,
          caseSensitive: false,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {},
  getId: _moneyCountListEntityGetId,
  getLinks: _moneyCountListEntityGetLinks,
  attach: _moneyCountListEntityAttach,
  version: '3.1.0+1',
);

int _moneyCountListEntityEstimateSize(
  MoneyCountListEntity object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final value = object.createdBy;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.moneyCountId;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.moneyCountListId.length * 3;
  {
    final value = object.paymentsTypeId;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.reason;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.updatedBy;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  return bytesCount;
}

void _moneyCountListEntitySerialize(
  MoneyCountListEntity object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.createdBy);
  writer.writeDateTime(offsets[1], object.createdOn);
  writer.writeString(offsets[2], object.moneyCountId);
  writer.writeString(offsets[3], object.moneyCountListId);
  writer.writeString(offsets[4], object.paymentsTypeId);
  writer.writeDouble(offsets[5], object.physicalAmount);
  writer.writeDouble(offsets[6], object.physicalAmountOffice);
  writer.writeString(offsets[7], object.reason);
  writer.writeDouble(offsets[8], object.startedAmount);
  writer.writeDouble(offsets[9], object.theoreticalAmount);
  writer.writeString(offsets[10], object.updatedBy);
  writer.writeDateTime(offsets[11], object.updatedOn);
}

MoneyCountListEntity _moneyCountListEntityDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = MoneyCountListEntity();
  object.createdBy = reader.readStringOrNull(offsets[0]);
  object.createdOn = reader.readDateTimeOrNull(offsets[1]);
  object.isarId = id;
  object.moneyCountId = reader.readStringOrNull(offsets[2]);
  object.moneyCountListId = reader.readString(offsets[3]);
  object.paymentsTypeId = reader.readStringOrNull(offsets[4]);
  object.physicalAmount = reader.readDoubleOrNull(offsets[5]);
  object.physicalAmountOffice = reader.readDoubleOrNull(offsets[6]);
  object.reason = reader.readStringOrNull(offsets[7]);
  object.startedAmount = reader.readDoubleOrNull(offsets[8]);
  object.theoreticalAmount = reader.readDoubleOrNull(offsets[9]);
  object.updatedBy = reader.readStringOrNull(offsets[10]);
  object.updatedOn = reader.readDateTimeOrNull(offsets[11]);
  return object;
}

P _moneyCountListEntityDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readStringOrNull(offset)) as P;
    case 1:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 2:
      return (reader.readStringOrNull(offset)) as P;
    case 3:
      return (reader.readString(offset)) as P;
    case 4:
      return (reader.readStringOrNull(offset)) as P;
    case 5:
      return (reader.readDoubleOrNull(offset)) as P;
    case 6:
      return (reader.readDoubleOrNull(offset)) as P;
    case 7:
      return (reader.readStringOrNull(offset)) as P;
    case 8:
      return (reader.readDoubleOrNull(offset)) as P;
    case 9:
      return (reader.readDoubleOrNull(offset)) as P;
    case 10:
      return (reader.readStringOrNull(offset)) as P;
    case 11:
      return (reader.readDateTimeOrNull(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _moneyCountListEntityGetId(MoneyCountListEntity object) {
  return object.isarId ?? Isar.autoIncrement;
}

List<IsarLinkBase<dynamic>> _moneyCountListEntityGetLinks(
    MoneyCountListEntity object) {
  return [];
}

void _moneyCountListEntityAttach(
    IsarCollection<dynamic> col, Id id, MoneyCountListEntity object) {
  object.isarId = id;
}

extension MoneyCountListEntityByIndex on IsarCollection<MoneyCountListEntity> {
  Future<MoneyCountListEntity?> getByMoneyCountListId(String moneyCountListId) {
    return getByIndex(r'moneyCountListId', [moneyCountListId]);
  }

  MoneyCountListEntity? getByMoneyCountListIdSync(String moneyCountListId) {
    return getByIndexSync(r'moneyCountListId', [moneyCountListId]);
  }

  Future<bool> deleteByMoneyCountListId(String moneyCountListId) {
    return deleteByIndex(r'moneyCountListId', [moneyCountListId]);
  }

  bool deleteByMoneyCountListIdSync(String moneyCountListId) {
    return deleteByIndexSync(r'moneyCountListId', [moneyCountListId]);
  }

  Future<List<MoneyCountListEntity?>> getAllByMoneyCountListId(
      List<String> moneyCountListIdValues) {
    final values = moneyCountListIdValues.map((e) => [e]).toList();
    return getAllByIndex(r'moneyCountListId', values);
  }

  List<MoneyCountListEntity?> getAllByMoneyCountListIdSync(
      List<String> moneyCountListIdValues) {
    final values = moneyCountListIdValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'moneyCountListId', values);
  }

  Future<int> deleteAllByMoneyCountListId(List<String> moneyCountListIdValues) {
    final values = moneyCountListIdValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'moneyCountListId', values);
  }

  int deleteAllByMoneyCountListIdSync(List<String> moneyCountListIdValues) {
    final values = moneyCountListIdValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'moneyCountListId', values);
  }

  Future<Id> putByMoneyCountListId(MoneyCountListEntity object) {
    return putByIndex(r'moneyCountListId', object);
  }

  Id putByMoneyCountListIdSync(MoneyCountListEntity object,
      {bool saveLinks = true}) {
    return putByIndexSync(r'moneyCountListId', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByMoneyCountListId(
      List<MoneyCountListEntity> objects) {
    return putAllByIndex(r'moneyCountListId', objects);
  }

  List<Id> putAllByMoneyCountListIdSync(List<MoneyCountListEntity> objects,
      {bool saveLinks = true}) {
    return putAllByIndexSync(r'moneyCountListId', objects,
        saveLinks: saveLinks);
  }
}

extension MoneyCountListEntityQueryWhereSort
    on QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QWhere> {
  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterWhere>
      anyIsarId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterWhere>
      anyUpdatedOn() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'updatedOn'),
      );
    });
  }
}

extension MoneyCountListEntityQueryWhere
    on QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QWhereClause> {
  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterWhereClause>
      isarIdEqualTo(Id isarId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: isarId,
        upper: isarId,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterWhereClause>
      isarIdNotEqualTo(Id isarId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: isarId, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: isarId, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: isarId, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: isarId, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterWhereClause>
      isarIdGreaterThan(Id isarId, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: isarId, includeLower: include),
      );
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterWhereClause>
      isarIdLessThan(Id isarId, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: isarId, includeUpper: include),
      );
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterWhereClause>
      isarIdBetween(
    Id lowerIsarId,
    Id upperIsarId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: lowerIsarId,
        includeLower: includeLower,
        upper: upperIsarId,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterWhereClause>
      moneyCountListIdEqualTo(String moneyCountListId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'moneyCountListId',
        value: [moneyCountListId],
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterWhereClause>
      moneyCountListIdNotEqualTo(String moneyCountListId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'moneyCountListId',
              lower: [],
              upper: [moneyCountListId],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'moneyCountListId',
              lower: [moneyCountListId],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'moneyCountListId',
              lower: [moneyCountListId],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'moneyCountListId',
              lower: [],
              upper: [moneyCountListId],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterWhereClause>
      moneyCountIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'moneyCountId',
        value: [null],
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterWhereClause>
      moneyCountIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'moneyCountId',
        lower: [null],
        includeLower: false,
        upper: [],
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterWhereClause>
      moneyCountIdEqualTo(String? moneyCountId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'moneyCountId',
        value: [moneyCountId],
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterWhereClause>
      moneyCountIdNotEqualTo(String? moneyCountId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'moneyCountId',
              lower: [],
              upper: [moneyCountId],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'moneyCountId',
              lower: [moneyCountId],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'moneyCountId',
              lower: [moneyCountId],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'moneyCountId',
              lower: [],
              upper: [moneyCountId],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterWhereClause>
      paymentsTypeIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'paymentsTypeId',
        value: [null],
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterWhereClause>
      paymentsTypeIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'paymentsTypeId',
        lower: [null],
        includeLower: false,
        upper: [],
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterWhereClause>
      paymentsTypeIdEqualTo(String? paymentsTypeId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'paymentsTypeId',
        value: [paymentsTypeId],
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterWhereClause>
      paymentsTypeIdNotEqualTo(String? paymentsTypeId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'paymentsTypeId',
              lower: [],
              upper: [paymentsTypeId],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'paymentsTypeId',
              lower: [paymentsTypeId],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'paymentsTypeId',
              lower: [paymentsTypeId],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'paymentsTypeId',
              lower: [],
              upper: [paymentsTypeId],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterWhereClause>
      updatedOnIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'updatedOn',
        value: [null],
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterWhereClause>
      updatedOnIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'updatedOn',
        lower: [null],
        includeLower: false,
        upper: [],
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterWhereClause>
      updatedOnEqualTo(DateTime? updatedOn) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'updatedOn',
        value: [updatedOn],
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterWhereClause>
      updatedOnNotEqualTo(DateTime? updatedOn) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'updatedOn',
              lower: [],
              upper: [updatedOn],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'updatedOn',
              lower: [updatedOn],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'updatedOn',
              lower: [updatedOn],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'updatedOn',
              lower: [],
              upper: [updatedOn],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterWhereClause>
      updatedOnGreaterThan(
    DateTime? updatedOn, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'updatedOn',
        lower: [updatedOn],
        includeLower: include,
        upper: [],
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterWhereClause>
      updatedOnLessThan(
    DateTime? updatedOn, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'updatedOn',
        lower: [],
        upper: [updatedOn],
        includeUpper: include,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterWhereClause>
      updatedOnBetween(
    DateTime? lowerUpdatedOn,
    DateTime? upperUpdatedOn, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'updatedOn',
        lower: [lowerUpdatedOn],
        includeLower: includeLower,
        upper: [upperUpdatedOn],
        includeUpper: includeUpper,
      ));
    });
  }
}

extension MoneyCountListEntityQueryFilter on QueryBuilder<MoneyCountListEntity,
    MoneyCountListEntity, QFilterCondition> {
  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> createdByIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'createdBy',
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> createdByIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'createdBy',
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> createdByEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'createdBy',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> createdByGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'createdBy',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> createdByLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'createdBy',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> createdByBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'createdBy',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> createdByStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'createdBy',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> createdByEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'createdBy',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
          QAfterFilterCondition>
      createdByContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'createdBy',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
          QAfterFilterCondition>
      createdByMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'createdBy',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> createdByIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'createdBy',
        value: '',
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> createdByIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'createdBy',
        value: '',
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> createdOnIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'createdOn',
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> createdOnIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'createdOn',
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> createdOnEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'createdOn',
        value: value,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> createdOnGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'createdOn',
        value: value,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> createdOnLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'createdOn',
        value: value,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> createdOnBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'createdOn',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> isarIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'isarId',
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> isarIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'isarId',
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> isarIdEqualTo(Id? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isarId',
        value: value,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> isarIdGreaterThan(
    Id? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'isarId',
        value: value,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> isarIdLessThan(
    Id? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'isarId',
        value: value,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> isarIdBetween(
    Id? lower,
    Id? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'isarId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> moneyCountIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'moneyCountId',
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> moneyCountIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'moneyCountId',
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> moneyCountIdEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'moneyCountId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> moneyCountIdGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'moneyCountId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> moneyCountIdLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'moneyCountId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> moneyCountIdBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'moneyCountId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> moneyCountIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'moneyCountId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> moneyCountIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'moneyCountId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
          QAfterFilterCondition>
      moneyCountIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'moneyCountId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
          QAfterFilterCondition>
      moneyCountIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'moneyCountId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> moneyCountIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'moneyCountId',
        value: '',
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> moneyCountIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'moneyCountId',
        value: '',
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> moneyCountListIdEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'moneyCountListId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> moneyCountListIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'moneyCountListId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> moneyCountListIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'moneyCountListId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> moneyCountListIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'moneyCountListId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> moneyCountListIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'moneyCountListId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> moneyCountListIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'moneyCountListId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
          QAfterFilterCondition>
      moneyCountListIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'moneyCountListId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
          QAfterFilterCondition>
      moneyCountListIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'moneyCountListId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> moneyCountListIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'moneyCountListId',
        value: '',
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> moneyCountListIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'moneyCountListId',
        value: '',
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> paymentsTypeIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'paymentsTypeId',
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> paymentsTypeIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'paymentsTypeId',
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> paymentsTypeIdEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'paymentsTypeId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> paymentsTypeIdGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'paymentsTypeId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> paymentsTypeIdLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'paymentsTypeId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> paymentsTypeIdBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'paymentsTypeId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> paymentsTypeIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'paymentsTypeId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> paymentsTypeIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'paymentsTypeId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
          QAfterFilterCondition>
      paymentsTypeIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'paymentsTypeId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
          QAfterFilterCondition>
      paymentsTypeIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'paymentsTypeId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> paymentsTypeIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'paymentsTypeId',
        value: '',
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> paymentsTypeIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'paymentsTypeId',
        value: '',
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> physicalAmountIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'physicalAmount',
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> physicalAmountIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'physicalAmount',
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> physicalAmountEqualTo(
    double? value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'physicalAmount',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> physicalAmountGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'physicalAmount',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> physicalAmountLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'physicalAmount',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> physicalAmountBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'physicalAmount',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> physicalAmountOfficeIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'physicalAmountOffice',
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> physicalAmountOfficeIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'physicalAmountOffice',
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> physicalAmountOfficeEqualTo(
    double? value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'physicalAmountOffice',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> physicalAmountOfficeGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'physicalAmountOffice',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> physicalAmountOfficeLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'physicalAmountOffice',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> physicalAmountOfficeBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'physicalAmountOffice',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> reasonIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'reason',
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> reasonIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'reason',
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> reasonEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'reason',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> reasonGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'reason',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> reasonLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'reason',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> reasonBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'reason',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> reasonStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'reason',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> reasonEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'reason',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
          QAfterFilterCondition>
      reasonContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'reason',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
          QAfterFilterCondition>
      reasonMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'reason',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> reasonIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'reason',
        value: '',
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> reasonIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'reason',
        value: '',
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> startedAmountIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'startedAmount',
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> startedAmountIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'startedAmount',
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> startedAmountEqualTo(
    double? value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'startedAmount',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> startedAmountGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'startedAmount',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> startedAmountLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'startedAmount',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> startedAmountBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'startedAmount',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> theoreticalAmountIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'theoreticalAmount',
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> theoreticalAmountIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'theoreticalAmount',
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> theoreticalAmountEqualTo(
    double? value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'theoreticalAmount',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> theoreticalAmountGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'theoreticalAmount',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> theoreticalAmountLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'theoreticalAmount',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> theoreticalAmountBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'theoreticalAmount',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> updatedByIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'updatedBy',
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> updatedByIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'updatedBy',
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> updatedByEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'updatedBy',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> updatedByGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'updatedBy',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> updatedByLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'updatedBy',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> updatedByBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'updatedBy',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> updatedByStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'updatedBy',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> updatedByEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'updatedBy',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
          QAfterFilterCondition>
      updatedByContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'updatedBy',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
          QAfterFilterCondition>
      updatedByMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'updatedBy',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> updatedByIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'updatedBy',
        value: '',
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> updatedByIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'updatedBy',
        value: '',
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> updatedOnIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'updatedOn',
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> updatedOnIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'updatedOn',
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> updatedOnEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'updatedOn',
        value: value,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> updatedOnGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'updatedOn',
        value: value,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> updatedOnLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'updatedOn',
        value: value,
      ));
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity,
      QAfterFilterCondition> updatedOnBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'updatedOn',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension MoneyCountListEntityQueryObject on QueryBuilder<MoneyCountListEntity,
    MoneyCountListEntity, QFilterCondition> {}

extension MoneyCountListEntityQueryLinks on QueryBuilder<MoneyCountListEntity,
    MoneyCountListEntity, QFilterCondition> {}

extension MoneyCountListEntityQuerySortBy
    on QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QSortBy> {
  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterSortBy>
      sortByCreatedBy() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdBy', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterSortBy>
      sortByCreatedByDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdBy', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterSortBy>
      sortByCreatedOn() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdOn', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterSortBy>
      sortByCreatedOnDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdOn', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterSortBy>
      sortByMoneyCountId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'moneyCountId', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterSortBy>
      sortByMoneyCountIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'moneyCountId', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterSortBy>
      sortByMoneyCountListId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'moneyCountListId', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterSortBy>
      sortByMoneyCountListIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'moneyCountListId', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterSortBy>
      sortByPaymentsTypeId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'paymentsTypeId', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterSortBy>
      sortByPaymentsTypeIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'paymentsTypeId', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterSortBy>
      sortByPhysicalAmount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'physicalAmount', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterSortBy>
      sortByPhysicalAmountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'physicalAmount', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterSortBy>
      sortByPhysicalAmountOffice() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'physicalAmountOffice', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterSortBy>
      sortByPhysicalAmountOfficeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'physicalAmountOffice', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterSortBy>
      sortByReason() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reason', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterSortBy>
      sortByReasonDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reason', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterSortBy>
      sortByStartedAmount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'startedAmount', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterSortBy>
      sortByStartedAmountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'startedAmount', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterSortBy>
      sortByTheoreticalAmount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'theoreticalAmount', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterSortBy>
      sortByTheoreticalAmountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'theoreticalAmount', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterSortBy>
      sortByUpdatedBy() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedBy', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterSortBy>
      sortByUpdatedByDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedBy', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterSortBy>
      sortByUpdatedOn() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedOn', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterSortBy>
      sortByUpdatedOnDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedOn', Sort.desc);
    });
  }
}

extension MoneyCountListEntityQuerySortThenBy
    on QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QSortThenBy> {
  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterSortBy>
      thenByCreatedBy() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdBy', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterSortBy>
      thenByCreatedByDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdBy', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterSortBy>
      thenByCreatedOn() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdOn', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterSortBy>
      thenByCreatedOnDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdOn', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterSortBy>
      thenByIsarId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isarId', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterSortBy>
      thenByIsarIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isarId', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterSortBy>
      thenByMoneyCountId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'moneyCountId', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterSortBy>
      thenByMoneyCountIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'moneyCountId', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterSortBy>
      thenByMoneyCountListId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'moneyCountListId', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterSortBy>
      thenByMoneyCountListIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'moneyCountListId', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterSortBy>
      thenByPaymentsTypeId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'paymentsTypeId', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterSortBy>
      thenByPaymentsTypeIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'paymentsTypeId', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterSortBy>
      thenByPhysicalAmount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'physicalAmount', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterSortBy>
      thenByPhysicalAmountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'physicalAmount', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterSortBy>
      thenByPhysicalAmountOffice() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'physicalAmountOffice', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterSortBy>
      thenByPhysicalAmountOfficeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'physicalAmountOffice', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterSortBy>
      thenByReason() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reason', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterSortBy>
      thenByReasonDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reason', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterSortBy>
      thenByStartedAmount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'startedAmount', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterSortBy>
      thenByStartedAmountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'startedAmount', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterSortBy>
      thenByTheoreticalAmount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'theoreticalAmount', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterSortBy>
      thenByTheoreticalAmountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'theoreticalAmount', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterSortBy>
      thenByUpdatedBy() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedBy', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterSortBy>
      thenByUpdatedByDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedBy', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterSortBy>
      thenByUpdatedOn() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedOn', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QAfterSortBy>
      thenByUpdatedOnDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedOn', Sort.desc);
    });
  }
}

extension MoneyCountListEntityQueryWhereDistinct
    on QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QDistinct> {
  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QDistinct>
      distinctByCreatedBy({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'createdBy', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QDistinct>
      distinctByCreatedOn() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'createdOn');
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QDistinct>
      distinctByMoneyCountId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'moneyCountId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QDistinct>
      distinctByMoneyCountListId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'moneyCountListId',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QDistinct>
      distinctByPaymentsTypeId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'paymentsTypeId',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QDistinct>
      distinctByPhysicalAmount() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'physicalAmount');
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QDistinct>
      distinctByPhysicalAmountOffice() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'physicalAmountOffice');
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QDistinct>
      distinctByReason({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'reason', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QDistinct>
      distinctByStartedAmount() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'startedAmount');
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QDistinct>
      distinctByTheoreticalAmount() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'theoreticalAmount');
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QDistinct>
      distinctByUpdatedBy({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'updatedBy', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<MoneyCountListEntity, MoneyCountListEntity, QDistinct>
      distinctByUpdatedOn() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'updatedOn');
    });
  }
}

extension MoneyCountListEntityQueryProperty on QueryBuilder<
    MoneyCountListEntity, MoneyCountListEntity, QQueryProperty> {
  QueryBuilder<MoneyCountListEntity, int, QQueryOperations> isarIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isarId');
    });
  }

  QueryBuilder<MoneyCountListEntity, String?, QQueryOperations>
      createdByProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'createdBy');
    });
  }

  QueryBuilder<MoneyCountListEntity, DateTime?, QQueryOperations>
      createdOnProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'createdOn');
    });
  }

  QueryBuilder<MoneyCountListEntity, String?, QQueryOperations>
      moneyCountIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'moneyCountId');
    });
  }

  QueryBuilder<MoneyCountListEntity, String, QQueryOperations>
      moneyCountListIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'moneyCountListId');
    });
  }

  QueryBuilder<MoneyCountListEntity, String?, QQueryOperations>
      paymentsTypeIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'paymentsTypeId');
    });
  }

  QueryBuilder<MoneyCountListEntity, double?, QQueryOperations>
      physicalAmountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'physicalAmount');
    });
  }

  QueryBuilder<MoneyCountListEntity, double?, QQueryOperations>
      physicalAmountOfficeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'physicalAmountOffice');
    });
  }

  QueryBuilder<MoneyCountListEntity, String?, QQueryOperations>
      reasonProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'reason');
    });
  }

  QueryBuilder<MoneyCountListEntity, double?, QQueryOperations>
      startedAmountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'startedAmount');
    });
  }

  QueryBuilder<MoneyCountListEntity, double?, QQueryOperations>
      theoreticalAmountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'theoreticalAmount');
    });
  }

  QueryBuilder<MoneyCountListEntity, String?, QQueryOperations>
      updatedByProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'updatedBy');
    });
  }

  QueryBuilder<MoneyCountListEntity, DateTime?, QQueryOperations>
      updatedOnProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'updatedOn');
    });
  }
}
