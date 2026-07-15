// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'money_count_entity.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetMoneyCountEntityCollection on Isar {
  IsarCollection<MoneyCountEntity> get moneyCountEntitys => this.collection();
}

const MoneyCountEntitySchema = CollectionSchema(
  name: r'MoneyCountEntity',
  id: 890645626169884937,
  properties: {
    r'branchId': PropertySchema(
      id: 0,
      name: r'branchId',
      type: IsarType.string,
    ),
    r'cashTray': PropertySchema(
      id: 1,
      name: r'cashTray',
      type: IsarType.string,
    ),
    r'cashTrayNoSale': PropertySchema(
      id: 2,
      name: r'cashTrayNoSale',
      type: IsarType.long,
    ),
    r'createdBy': PropertySchema(
      id: 3,
      name: r'createdBy',
      type: IsarType.string,
    ),
    r'createdOn': PropertySchema(
      id: 4,
      name: r'createdOn',
      type: IsarType.dateTime,
    ),
    r'date': PropertySchema(
      id: 5,
      name: r'date',
      type: IsarType.dateTime,
    ),
    r'difference': PropertySchema(
      id: 6,
      name: r'difference',
      type: IsarType.double,
    ),
    r'endTime': PropertySchema(
      id: 7,
      name: r'endTime',
      type: IsarType.dateTime,
    ),
    r'moneyCountBranchNO': PropertySchema(
      id: 8,
      name: r'moneyCountBranchNO',
      type: IsarType.long,
    ),
    r'moneyCountId': PropertySchema(
      id: 9,
      name: r'moneyCountId',
      type: IsarType.string,
    ),
    r'moneyCountNO': PropertySchema(
      id: 10,
      name: r'moneyCountNO',
      type: IsarType.long,
    ),
    r'openingCashTray': PropertySchema(
      id: 11,
      name: r'openingCashTray',
      type: IsarType.long,
    ),
    r'startingTime': PropertySchema(
      id: 12,
      name: r'startingTime',
      type: IsarType.dateTime,
    ),
    r'stationId': PropertySchema(
      id: 13,
      name: r'stationId',
      type: IsarType.string,
    ),
    r'status': PropertySchema(
      id: 14,
      name: r'status',
      type: IsarType.long,
    ),
    r'takeOutAmount': PropertySchema(
      id: 15,
      name: r'takeOutAmount',
      type: IsarType.double,
    ),
    r'totalAmount': PropertySchema(
      id: 16,
      name: r'totalAmount',
      type: IsarType.double,
    ),
    r'totalFinishCountedAmount': PropertySchema(
      id: 17,
      name: r'totalFinishCountedAmount',
      type: IsarType.double,
    ),
    r'totalFinishPhysical': PropertySchema(
      id: 18,
      name: r'totalFinishPhysical',
      type: IsarType.double,
    ),
    r'totalOffice': PropertySchema(
      id: 19,
      name: r'totalOffice',
      type: IsarType.double,
    ),
    r'totalStarted': PropertySchema(
      id: 20,
      name: r'totalStarted',
      type: IsarType.double,
    ),
    r'updatedBy': PropertySchema(
      id: 21,
      name: r'updatedBy',
      type: IsarType.string,
    ),
    r'updatedOn': PropertySchema(
      id: 22,
      name: r'updatedOn',
      type: IsarType.dateTime,
    )
  },
  estimateSize: _moneyCountEntityEstimateSize,
  serialize: _moneyCountEntitySerialize,
  deserialize: _moneyCountEntityDeserialize,
  deserializeProp: _moneyCountEntityDeserializeProp,
  idName: r'isarId',
  indexes: {
    r'moneyCountId': IndexSchema(
      id: 6798223188220841812,
      name: r'moneyCountId',
      unique: true,
      replace: true,
      properties: [
        IndexPropertySchema(
          name: r'moneyCountId',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    ),
    r'moneyCountNO': IndexSchema(
      id: -3135503056559398234,
      name: r'moneyCountNO',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'moneyCountNO',
          type: IndexType.value,
          caseSensitive: false,
        )
      ],
    ),
    r'moneyCountBranchNO': IndexSchema(
      id: 5051612725584941662,
      name: r'moneyCountBranchNO',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'moneyCountBranchNO',
          type: IndexType.value,
          caseSensitive: false,
        )
      ],
    ),
    r'stationId': IndexSchema(
      id: 4702835299779894007,
      name: r'stationId',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'stationId',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    ),
    r'cashTray': IndexSchema(
      id: 7316236360415619343,
      name: r'cashTray',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'cashTray',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    ),
    r'branchId': IndexSchema(
      id: 2037049677925728410,
      name: r'branchId',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'branchId',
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
  getId: _moneyCountEntityGetId,
  getLinks: _moneyCountEntityGetLinks,
  attach: _moneyCountEntityAttach,
  version: '3.1.0+1',
);

int _moneyCountEntityEstimateSize(
  MoneyCountEntity object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final value = object.branchId;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.cashTray;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.createdBy;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.moneyCountId.length * 3;
  {
    final value = object.stationId;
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

void _moneyCountEntitySerialize(
  MoneyCountEntity object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.branchId);
  writer.writeString(offsets[1], object.cashTray);
  writer.writeLong(offsets[2], object.cashTrayNoSale);
  writer.writeString(offsets[3], object.createdBy);
  writer.writeDateTime(offsets[4], object.createdOn);
  writer.writeDateTime(offsets[5], object.date);
  writer.writeDouble(offsets[6], object.difference);
  writer.writeDateTime(offsets[7], object.endTime);
  writer.writeLong(offsets[8], object.moneyCountBranchNO);
  writer.writeString(offsets[9], object.moneyCountId);
  writer.writeLong(offsets[10], object.moneyCountNO);
  writer.writeLong(offsets[11], object.openingCashTray);
  writer.writeDateTime(offsets[12], object.startingTime);
  writer.writeString(offsets[13], object.stationId);
  writer.writeLong(offsets[14], object.status);
  writer.writeDouble(offsets[15], object.takeOutAmount);
  writer.writeDouble(offsets[16], object.totalAmount);
  writer.writeDouble(offsets[17], object.totalFinishCountedAmount);
  writer.writeDouble(offsets[18], object.totalFinishPhysical);
  writer.writeDouble(offsets[19], object.totalOffice);
  writer.writeDouble(offsets[20], object.totalStarted);
  writer.writeString(offsets[21], object.updatedBy);
  writer.writeDateTime(offsets[22], object.updatedOn);
}

MoneyCountEntity _moneyCountEntityDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = MoneyCountEntity();
  object.branchId = reader.readStringOrNull(offsets[0]);
  object.cashTray = reader.readStringOrNull(offsets[1]);
  object.cashTrayNoSale = reader.readLongOrNull(offsets[2]);
  object.createdBy = reader.readStringOrNull(offsets[3]);
  object.createdOn = reader.readDateTimeOrNull(offsets[4]);
  object.date = reader.readDateTimeOrNull(offsets[5]);
  object.difference = reader.readDoubleOrNull(offsets[6]);
  object.endTime = reader.readDateTimeOrNull(offsets[7]);
  object.isarId = id;
  object.moneyCountBranchNO = reader.readLongOrNull(offsets[8]);
  object.moneyCountId = reader.readString(offsets[9]);
  object.moneyCountNO = reader.readLongOrNull(offsets[10]);
  object.openingCashTray = reader.readLongOrNull(offsets[11]);
  object.startingTime = reader.readDateTimeOrNull(offsets[12]);
  object.stationId = reader.readStringOrNull(offsets[13]);
  object.status = reader.readLongOrNull(offsets[14]);
  object.takeOutAmount = reader.readDoubleOrNull(offsets[15]);
  object.totalAmount = reader.readDoubleOrNull(offsets[16]);
  object.totalFinishCountedAmount = reader.readDoubleOrNull(offsets[17]);
  object.totalFinishPhysical = reader.readDoubleOrNull(offsets[18]);
  object.totalOffice = reader.readDoubleOrNull(offsets[19]);
  object.totalStarted = reader.readDoubleOrNull(offsets[20]);
  object.updatedBy = reader.readStringOrNull(offsets[21]);
  object.updatedOn = reader.readDateTimeOrNull(offsets[22]);
  return object;
}

P _moneyCountEntityDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readStringOrNull(offset)) as P;
    case 1:
      return (reader.readStringOrNull(offset)) as P;
    case 2:
      return (reader.readLongOrNull(offset)) as P;
    case 3:
      return (reader.readStringOrNull(offset)) as P;
    case 4:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 5:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 6:
      return (reader.readDoubleOrNull(offset)) as P;
    case 7:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 8:
      return (reader.readLongOrNull(offset)) as P;
    case 9:
      return (reader.readString(offset)) as P;
    case 10:
      return (reader.readLongOrNull(offset)) as P;
    case 11:
      return (reader.readLongOrNull(offset)) as P;
    case 12:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 13:
      return (reader.readStringOrNull(offset)) as P;
    case 14:
      return (reader.readLongOrNull(offset)) as P;
    case 15:
      return (reader.readDoubleOrNull(offset)) as P;
    case 16:
      return (reader.readDoubleOrNull(offset)) as P;
    case 17:
      return (reader.readDoubleOrNull(offset)) as P;
    case 18:
      return (reader.readDoubleOrNull(offset)) as P;
    case 19:
      return (reader.readDoubleOrNull(offset)) as P;
    case 20:
      return (reader.readDoubleOrNull(offset)) as P;
    case 21:
      return (reader.readStringOrNull(offset)) as P;
    case 22:
      return (reader.readDateTimeOrNull(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _moneyCountEntityGetId(MoneyCountEntity object) {
  return object.isarId ?? Isar.autoIncrement;
}

List<IsarLinkBase<dynamic>> _moneyCountEntityGetLinks(MoneyCountEntity object) {
  return [];
}

void _moneyCountEntityAttach(
    IsarCollection<dynamic> col, Id id, MoneyCountEntity object) {
  object.isarId = id;
}

extension MoneyCountEntityByIndex on IsarCollection<MoneyCountEntity> {
  Future<MoneyCountEntity?> getByMoneyCountId(String moneyCountId) {
    return getByIndex(r'moneyCountId', [moneyCountId]);
  }

  MoneyCountEntity? getByMoneyCountIdSync(String moneyCountId) {
    return getByIndexSync(r'moneyCountId', [moneyCountId]);
  }

  Future<bool> deleteByMoneyCountId(String moneyCountId) {
    return deleteByIndex(r'moneyCountId', [moneyCountId]);
  }

  bool deleteByMoneyCountIdSync(String moneyCountId) {
    return deleteByIndexSync(r'moneyCountId', [moneyCountId]);
  }

  Future<List<MoneyCountEntity?>> getAllByMoneyCountId(
      List<String> moneyCountIdValues) {
    final values = moneyCountIdValues.map((e) => [e]).toList();
    return getAllByIndex(r'moneyCountId', values);
  }

  List<MoneyCountEntity?> getAllByMoneyCountIdSync(
      List<String> moneyCountIdValues) {
    final values = moneyCountIdValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'moneyCountId', values);
  }

  Future<int> deleteAllByMoneyCountId(List<String> moneyCountIdValues) {
    final values = moneyCountIdValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'moneyCountId', values);
  }

  int deleteAllByMoneyCountIdSync(List<String> moneyCountIdValues) {
    final values = moneyCountIdValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'moneyCountId', values);
  }

  Future<Id> putByMoneyCountId(MoneyCountEntity object) {
    return putByIndex(r'moneyCountId', object);
  }

  Id putByMoneyCountIdSync(MoneyCountEntity object, {bool saveLinks = true}) {
    return putByIndexSync(r'moneyCountId', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByMoneyCountId(List<MoneyCountEntity> objects) {
    return putAllByIndex(r'moneyCountId', objects);
  }

  List<Id> putAllByMoneyCountIdSync(List<MoneyCountEntity> objects,
      {bool saveLinks = true}) {
    return putAllByIndexSync(r'moneyCountId', objects, saveLinks: saveLinks);
  }
}

extension MoneyCountEntityQueryWhereSort
    on QueryBuilder<MoneyCountEntity, MoneyCountEntity, QWhere> {
  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterWhere> anyIsarId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterWhere>
      anyMoneyCountNO() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'moneyCountNO'),
      );
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterWhere>
      anyMoneyCountBranchNO() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'moneyCountBranchNO'),
      );
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterWhere> anyUpdatedOn() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'updatedOn'),
      );
    });
  }
}

extension MoneyCountEntityQueryWhere
    on QueryBuilder<MoneyCountEntity, MoneyCountEntity, QWhereClause> {
  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterWhereClause>
      isarIdEqualTo(Id isarId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: isarId,
        upper: isarId,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterWhereClause>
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

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterWhereClause>
      isarIdGreaterThan(Id isarId, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: isarId, includeLower: include),
      );
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterWhereClause>
      isarIdLessThan(Id isarId, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: isarId, includeUpper: include),
      );
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterWhereClause>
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

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterWhereClause>
      moneyCountIdEqualTo(String moneyCountId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'moneyCountId',
        value: [moneyCountId],
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterWhereClause>
      moneyCountIdNotEqualTo(String moneyCountId) {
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

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterWhereClause>
      moneyCountNOIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'moneyCountNO',
        value: [null],
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterWhereClause>
      moneyCountNOIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'moneyCountNO',
        lower: [null],
        includeLower: false,
        upper: [],
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterWhereClause>
      moneyCountNOEqualTo(int? moneyCountNO) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'moneyCountNO',
        value: [moneyCountNO],
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterWhereClause>
      moneyCountNONotEqualTo(int? moneyCountNO) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'moneyCountNO',
              lower: [],
              upper: [moneyCountNO],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'moneyCountNO',
              lower: [moneyCountNO],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'moneyCountNO',
              lower: [moneyCountNO],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'moneyCountNO',
              lower: [],
              upper: [moneyCountNO],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterWhereClause>
      moneyCountNOGreaterThan(
    int? moneyCountNO, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'moneyCountNO',
        lower: [moneyCountNO],
        includeLower: include,
        upper: [],
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterWhereClause>
      moneyCountNOLessThan(
    int? moneyCountNO, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'moneyCountNO',
        lower: [],
        upper: [moneyCountNO],
        includeUpper: include,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterWhereClause>
      moneyCountNOBetween(
    int? lowerMoneyCountNO,
    int? upperMoneyCountNO, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'moneyCountNO',
        lower: [lowerMoneyCountNO],
        includeLower: includeLower,
        upper: [upperMoneyCountNO],
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterWhereClause>
      moneyCountBranchNOIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'moneyCountBranchNO',
        value: [null],
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterWhereClause>
      moneyCountBranchNOIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'moneyCountBranchNO',
        lower: [null],
        includeLower: false,
        upper: [],
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterWhereClause>
      moneyCountBranchNOEqualTo(int? moneyCountBranchNO) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'moneyCountBranchNO',
        value: [moneyCountBranchNO],
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterWhereClause>
      moneyCountBranchNONotEqualTo(int? moneyCountBranchNO) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'moneyCountBranchNO',
              lower: [],
              upper: [moneyCountBranchNO],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'moneyCountBranchNO',
              lower: [moneyCountBranchNO],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'moneyCountBranchNO',
              lower: [moneyCountBranchNO],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'moneyCountBranchNO',
              lower: [],
              upper: [moneyCountBranchNO],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterWhereClause>
      moneyCountBranchNOGreaterThan(
    int? moneyCountBranchNO, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'moneyCountBranchNO',
        lower: [moneyCountBranchNO],
        includeLower: include,
        upper: [],
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterWhereClause>
      moneyCountBranchNOLessThan(
    int? moneyCountBranchNO, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'moneyCountBranchNO',
        lower: [],
        upper: [moneyCountBranchNO],
        includeUpper: include,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterWhereClause>
      moneyCountBranchNOBetween(
    int? lowerMoneyCountBranchNO,
    int? upperMoneyCountBranchNO, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'moneyCountBranchNO',
        lower: [lowerMoneyCountBranchNO],
        includeLower: includeLower,
        upper: [upperMoneyCountBranchNO],
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterWhereClause>
      stationIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'stationId',
        value: [null],
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterWhereClause>
      stationIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'stationId',
        lower: [null],
        includeLower: false,
        upper: [],
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterWhereClause>
      stationIdEqualTo(String? stationId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'stationId',
        value: [stationId],
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterWhereClause>
      stationIdNotEqualTo(String? stationId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'stationId',
              lower: [],
              upper: [stationId],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'stationId',
              lower: [stationId],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'stationId',
              lower: [stationId],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'stationId',
              lower: [],
              upper: [stationId],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterWhereClause>
      cashTrayIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'cashTray',
        value: [null],
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterWhereClause>
      cashTrayIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'cashTray',
        lower: [null],
        includeLower: false,
        upper: [],
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterWhereClause>
      cashTrayEqualTo(String? cashTray) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'cashTray',
        value: [cashTray],
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterWhereClause>
      cashTrayNotEqualTo(String? cashTray) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'cashTray',
              lower: [],
              upper: [cashTray],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'cashTray',
              lower: [cashTray],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'cashTray',
              lower: [cashTray],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'cashTray',
              lower: [],
              upper: [cashTray],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterWhereClause>
      branchIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'branchId',
        value: [null],
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterWhereClause>
      branchIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'branchId',
        lower: [null],
        includeLower: false,
        upper: [],
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterWhereClause>
      branchIdEqualTo(String? branchId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'branchId',
        value: [branchId],
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterWhereClause>
      branchIdNotEqualTo(String? branchId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'branchId',
              lower: [],
              upper: [branchId],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'branchId',
              lower: [branchId],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'branchId',
              lower: [branchId],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'branchId',
              lower: [],
              upper: [branchId],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterWhereClause>
      updatedOnIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'updatedOn',
        value: [null],
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterWhereClause>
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

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterWhereClause>
      updatedOnEqualTo(DateTime? updatedOn) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'updatedOn',
        value: [updatedOn],
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterWhereClause>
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

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterWhereClause>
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

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterWhereClause>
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

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterWhereClause>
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

extension MoneyCountEntityQueryFilter
    on QueryBuilder<MoneyCountEntity, MoneyCountEntity, QFilterCondition> {
  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      branchIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'branchId',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      branchIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'branchId',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      branchIdEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'branchId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      branchIdGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'branchId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      branchIdLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'branchId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      branchIdBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'branchId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      branchIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'branchId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      branchIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'branchId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      branchIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'branchId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      branchIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'branchId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      branchIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'branchId',
        value: '',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      branchIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'branchId',
        value: '',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      cashTrayIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'cashTray',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      cashTrayIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'cashTray',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      cashTrayEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'cashTray',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      cashTrayGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'cashTray',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      cashTrayLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'cashTray',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      cashTrayBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'cashTray',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      cashTrayStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'cashTray',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      cashTrayEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'cashTray',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      cashTrayContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'cashTray',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      cashTrayMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'cashTray',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      cashTrayIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'cashTray',
        value: '',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      cashTrayIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'cashTray',
        value: '',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      cashTrayNoSaleIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'cashTrayNoSale',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      cashTrayNoSaleIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'cashTrayNoSale',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      cashTrayNoSaleEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'cashTrayNoSale',
        value: value,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      cashTrayNoSaleGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'cashTrayNoSale',
        value: value,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      cashTrayNoSaleLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'cashTrayNoSale',
        value: value,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      cashTrayNoSaleBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'cashTrayNoSale',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      createdByIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'createdBy',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      createdByIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'createdBy',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      createdByEqualTo(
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

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      createdByGreaterThan(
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

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      createdByLessThan(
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

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      createdByBetween(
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

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      createdByStartsWith(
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

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      createdByEndsWith(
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

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      createdByContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'createdBy',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      createdByMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'createdBy',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      createdByIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'createdBy',
        value: '',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      createdByIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'createdBy',
        value: '',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      createdOnIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'createdOn',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      createdOnIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'createdOn',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      createdOnEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'createdOn',
        value: value,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      createdOnGreaterThan(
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

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      createdOnLessThan(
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

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      createdOnBetween(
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

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      dateIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'date',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      dateIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'date',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      dateEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'date',
        value: value,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      dateGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'date',
        value: value,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      dateLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'date',
        value: value,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      dateBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'date',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      differenceIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'difference',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      differenceIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'difference',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      differenceEqualTo(
    double? value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'difference',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      differenceGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'difference',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      differenceLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'difference',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      differenceBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'difference',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      endTimeIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'endTime',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      endTimeIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'endTime',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      endTimeEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'endTime',
        value: value,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      endTimeGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'endTime',
        value: value,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      endTimeLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'endTime',
        value: value,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      endTimeBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'endTime',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      isarIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'isarId',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      isarIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'isarId',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      isarIdEqualTo(Id? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isarId',
        value: value,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      isarIdGreaterThan(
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

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      isarIdLessThan(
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

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      isarIdBetween(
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

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      moneyCountBranchNOIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'moneyCountBranchNO',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      moneyCountBranchNOIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'moneyCountBranchNO',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      moneyCountBranchNOEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'moneyCountBranchNO',
        value: value,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      moneyCountBranchNOGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'moneyCountBranchNO',
        value: value,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      moneyCountBranchNOLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'moneyCountBranchNO',
        value: value,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      moneyCountBranchNOBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'moneyCountBranchNO',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      moneyCountIdEqualTo(
    String value, {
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

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      moneyCountIdGreaterThan(
    String value, {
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

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      moneyCountIdLessThan(
    String value, {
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

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      moneyCountIdBetween(
    String lower,
    String upper, {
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

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      moneyCountIdStartsWith(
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

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      moneyCountIdEndsWith(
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

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      moneyCountIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'moneyCountId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      moneyCountIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'moneyCountId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      moneyCountIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'moneyCountId',
        value: '',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      moneyCountIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'moneyCountId',
        value: '',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      moneyCountNOIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'moneyCountNO',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      moneyCountNOIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'moneyCountNO',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      moneyCountNOEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'moneyCountNO',
        value: value,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      moneyCountNOGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'moneyCountNO',
        value: value,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      moneyCountNOLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'moneyCountNO',
        value: value,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      moneyCountNOBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'moneyCountNO',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      openingCashTrayIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'openingCashTray',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      openingCashTrayIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'openingCashTray',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      openingCashTrayEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'openingCashTray',
        value: value,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      openingCashTrayGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'openingCashTray',
        value: value,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      openingCashTrayLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'openingCashTray',
        value: value,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      openingCashTrayBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'openingCashTray',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      startingTimeIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'startingTime',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      startingTimeIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'startingTime',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      startingTimeEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'startingTime',
        value: value,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      startingTimeGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'startingTime',
        value: value,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      startingTimeLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'startingTime',
        value: value,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      startingTimeBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'startingTime',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      stationIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'stationId',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      stationIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'stationId',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      stationIdEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'stationId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      stationIdGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'stationId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      stationIdLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'stationId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      stationIdBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'stationId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      stationIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'stationId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      stationIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'stationId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      stationIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'stationId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      stationIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'stationId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      stationIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'stationId',
        value: '',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      stationIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'stationId',
        value: '',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      statusIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'status',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      statusIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'status',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      statusEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'status',
        value: value,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      statusGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'status',
        value: value,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      statusLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'status',
        value: value,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      statusBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'status',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      takeOutAmountIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'takeOutAmount',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      takeOutAmountIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'takeOutAmount',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      takeOutAmountEqualTo(
    double? value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'takeOutAmount',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      takeOutAmountGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'takeOutAmount',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      takeOutAmountLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'takeOutAmount',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      takeOutAmountBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'takeOutAmount',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      totalAmountIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'totalAmount',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      totalAmountIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'totalAmount',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      totalAmountEqualTo(
    double? value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'totalAmount',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      totalAmountGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'totalAmount',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      totalAmountLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'totalAmount',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      totalAmountBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'totalAmount',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      totalFinishCountedAmountIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'totalFinishCountedAmount',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      totalFinishCountedAmountIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'totalFinishCountedAmount',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      totalFinishCountedAmountEqualTo(
    double? value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'totalFinishCountedAmount',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      totalFinishCountedAmountGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'totalFinishCountedAmount',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      totalFinishCountedAmountLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'totalFinishCountedAmount',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      totalFinishCountedAmountBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'totalFinishCountedAmount',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      totalFinishPhysicalIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'totalFinishPhysical',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      totalFinishPhysicalIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'totalFinishPhysical',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      totalFinishPhysicalEqualTo(
    double? value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'totalFinishPhysical',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      totalFinishPhysicalGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'totalFinishPhysical',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      totalFinishPhysicalLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'totalFinishPhysical',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      totalFinishPhysicalBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'totalFinishPhysical',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      totalOfficeIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'totalOffice',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      totalOfficeIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'totalOffice',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      totalOfficeEqualTo(
    double? value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'totalOffice',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      totalOfficeGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'totalOffice',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      totalOfficeLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'totalOffice',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      totalOfficeBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'totalOffice',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      totalStartedIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'totalStarted',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      totalStartedIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'totalStarted',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      totalStartedEqualTo(
    double? value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'totalStarted',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      totalStartedGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'totalStarted',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      totalStartedLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'totalStarted',
        value: value,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      totalStartedBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'totalStarted',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        epsilon: epsilon,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      updatedByIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'updatedBy',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      updatedByIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'updatedBy',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      updatedByEqualTo(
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

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      updatedByGreaterThan(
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

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      updatedByLessThan(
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

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      updatedByBetween(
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

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      updatedByStartsWith(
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

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      updatedByEndsWith(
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

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      updatedByContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'updatedBy',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      updatedByMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'updatedBy',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      updatedByIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'updatedBy',
        value: '',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      updatedByIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'updatedBy',
        value: '',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      updatedOnIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'updatedOn',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      updatedOnIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'updatedOn',
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      updatedOnEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'updatedOn',
        value: value,
      ));
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      updatedOnGreaterThan(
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

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      updatedOnLessThan(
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

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterFilterCondition>
      updatedOnBetween(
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

extension MoneyCountEntityQueryObject
    on QueryBuilder<MoneyCountEntity, MoneyCountEntity, QFilterCondition> {}

extension MoneyCountEntityQueryLinks
    on QueryBuilder<MoneyCountEntity, MoneyCountEntity, QFilterCondition> {}

extension MoneyCountEntityQuerySortBy
    on QueryBuilder<MoneyCountEntity, MoneyCountEntity, QSortBy> {
  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      sortByBranchId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'branchId', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      sortByBranchIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'branchId', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      sortByCashTray() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cashTray', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      sortByCashTrayDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cashTray', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      sortByCashTrayNoSale() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cashTrayNoSale', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      sortByCashTrayNoSaleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cashTrayNoSale', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      sortByCreatedBy() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdBy', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      sortByCreatedByDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdBy', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      sortByCreatedOn() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdOn', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      sortByCreatedOnDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdOn', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy> sortByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      sortByDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      sortByDifference() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'difference', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      sortByDifferenceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'difference', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      sortByEndTime() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'endTime', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      sortByEndTimeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'endTime', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      sortByMoneyCountBranchNO() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'moneyCountBranchNO', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      sortByMoneyCountBranchNODesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'moneyCountBranchNO', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      sortByMoneyCountId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'moneyCountId', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      sortByMoneyCountIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'moneyCountId', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      sortByMoneyCountNO() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'moneyCountNO', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      sortByMoneyCountNODesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'moneyCountNO', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      sortByOpeningCashTray() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'openingCashTray', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      sortByOpeningCashTrayDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'openingCashTray', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      sortByStartingTime() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'startingTime', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      sortByStartingTimeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'startingTime', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      sortByStationId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stationId', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      sortByStationIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stationId', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      sortByStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      sortByStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      sortByTakeOutAmount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'takeOutAmount', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      sortByTakeOutAmountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'takeOutAmount', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      sortByTotalAmount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalAmount', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      sortByTotalAmountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalAmount', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      sortByTotalFinishCountedAmount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalFinishCountedAmount', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      sortByTotalFinishCountedAmountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalFinishCountedAmount', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      sortByTotalFinishPhysical() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalFinishPhysical', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      sortByTotalFinishPhysicalDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalFinishPhysical', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      sortByTotalOffice() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalOffice', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      sortByTotalOfficeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalOffice', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      sortByTotalStarted() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalStarted', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      sortByTotalStartedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalStarted', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      sortByUpdatedBy() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedBy', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      sortByUpdatedByDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedBy', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      sortByUpdatedOn() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedOn', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      sortByUpdatedOnDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedOn', Sort.desc);
    });
  }
}

extension MoneyCountEntityQuerySortThenBy
    on QueryBuilder<MoneyCountEntity, MoneyCountEntity, QSortThenBy> {
  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      thenByBranchId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'branchId', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      thenByBranchIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'branchId', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      thenByCashTray() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cashTray', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      thenByCashTrayDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cashTray', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      thenByCashTrayNoSale() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cashTrayNoSale', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      thenByCashTrayNoSaleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cashTrayNoSale', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      thenByCreatedBy() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdBy', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      thenByCreatedByDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdBy', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      thenByCreatedOn() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdOn', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      thenByCreatedOnDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdOn', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy> thenByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      thenByDateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'date', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      thenByDifference() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'difference', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      thenByDifferenceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'difference', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      thenByEndTime() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'endTime', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      thenByEndTimeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'endTime', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      thenByIsarId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isarId', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      thenByIsarIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isarId', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      thenByMoneyCountBranchNO() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'moneyCountBranchNO', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      thenByMoneyCountBranchNODesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'moneyCountBranchNO', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      thenByMoneyCountId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'moneyCountId', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      thenByMoneyCountIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'moneyCountId', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      thenByMoneyCountNO() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'moneyCountNO', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      thenByMoneyCountNODesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'moneyCountNO', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      thenByOpeningCashTray() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'openingCashTray', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      thenByOpeningCashTrayDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'openingCashTray', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      thenByStartingTime() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'startingTime', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      thenByStartingTimeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'startingTime', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      thenByStationId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stationId', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      thenByStationIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stationId', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      thenByStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      thenByStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      thenByTakeOutAmount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'takeOutAmount', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      thenByTakeOutAmountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'takeOutAmount', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      thenByTotalAmount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalAmount', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      thenByTotalAmountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalAmount', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      thenByTotalFinishCountedAmount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalFinishCountedAmount', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      thenByTotalFinishCountedAmountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalFinishCountedAmount', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      thenByTotalFinishPhysical() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalFinishPhysical', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      thenByTotalFinishPhysicalDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalFinishPhysical', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      thenByTotalOffice() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalOffice', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      thenByTotalOfficeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalOffice', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      thenByTotalStarted() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalStarted', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      thenByTotalStartedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalStarted', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      thenByUpdatedBy() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedBy', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      thenByUpdatedByDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedBy', Sort.desc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      thenByUpdatedOn() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedOn', Sort.asc);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QAfterSortBy>
      thenByUpdatedOnDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedOn', Sort.desc);
    });
  }
}

extension MoneyCountEntityQueryWhereDistinct
    on QueryBuilder<MoneyCountEntity, MoneyCountEntity, QDistinct> {
  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QDistinct>
      distinctByBranchId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'branchId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QDistinct>
      distinctByCashTray({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'cashTray', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QDistinct>
      distinctByCashTrayNoSale() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'cashTrayNoSale');
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QDistinct>
      distinctByCreatedBy({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'createdBy', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QDistinct>
      distinctByCreatedOn() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'createdOn');
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QDistinct> distinctByDate() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'date');
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QDistinct>
      distinctByDifference() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'difference');
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QDistinct>
      distinctByEndTime() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'endTime');
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QDistinct>
      distinctByMoneyCountBranchNO() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'moneyCountBranchNO');
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QDistinct>
      distinctByMoneyCountId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'moneyCountId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QDistinct>
      distinctByMoneyCountNO() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'moneyCountNO');
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QDistinct>
      distinctByOpeningCashTray() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'openingCashTray');
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QDistinct>
      distinctByStartingTime() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'startingTime');
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QDistinct>
      distinctByStationId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'stationId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QDistinct>
      distinctByStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'status');
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QDistinct>
      distinctByTakeOutAmount() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'takeOutAmount');
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QDistinct>
      distinctByTotalAmount() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'totalAmount');
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QDistinct>
      distinctByTotalFinishCountedAmount() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'totalFinishCountedAmount');
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QDistinct>
      distinctByTotalFinishPhysical() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'totalFinishPhysical');
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QDistinct>
      distinctByTotalOffice() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'totalOffice');
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QDistinct>
      distinctByTotalStarted() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'totalStarted');
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QDistinct>
      distinctByUpdatedBy({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'updatedBy', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<MoneyCountEntity, MoneyCountEntity, QDistinct>
      distinctByUpdatedOn() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'updatedOn');
    });
  }
}

extension MoneyCountEntityQueryProperty
    on QueryBuilder<MoneyCountEntity, MoneyCountEntity, QQueryProperty> {
  QueryBuilder<MoneyCountEntity, int, QQueryOperations> isarIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isarId');
    });
  }

  QueryBuilder<MoneyCountEntity, String?, QQueryOperations> branchIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'branchId');
    });
  }

  QueryBuilder<MoneyCountEntity, String?, QQueryOperations> cashTrayProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'cashTray');
    });
  }

  QueryBuilder<MoneyCountEntity, int?, QQueryOperations>
      cashTrayNoSaleProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'cashTrayNoSale');
    });
  }

  QueryBuilder<MoneyCountEntity, String?, QQueryOperations>
      createdByProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'createdBy');
    });
  }

  QueryBuilder<MoneyCountEntity, DateTime?, QQueryOperations>
      createdOnProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'createdOn');
    });
  }

  QueryBuilder<MoneyCountEntity, DateTime?, QQueryOperations> dateProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'date');
    });
  }

  QueryBuilder<MoneyCountEntity, double?, QQueryOperations>
      differenceProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'difference');
    });
  }

  QueryBuilder<MoneyCountEntity, DateTime?, QQueryOperations>
      endTimeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'endTime');
    });
  }

  QueryBuilder<MoneyCountEntity, int?, QQueryOperations>
      moneyCountBranchNOProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'moneyCountBranchNO');
    });
  }

  QueryBuilder<MoneyCountEntity, String, QQueryOperations>
      moneyCountIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'moneyCountId');
    });
  }

  QueryBuilder<MoneyCountEntity, int?, QQueryOperations>
      moneyCountNOProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'moneyCountNO');
    });
  }

  QueryBuilder<MoneyCountEntity, int?, QQueryOperations>
      openingCashTrayProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'openingCashTray');
    });
  }

  QueryBuilder<MoneyCountEntity, DateTime?, QQueryOperations>
      startingTimeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'startingTime');
    });
  }

  QueryBuilder<MoneyCountEntity, String?, QQueryOperations>
      stationIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'stationId');
    });
  }

  QueryBuilder<MoneyCountEntity, int?, QQueryOperations> statusProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'status');
    });
  }

  QueryBuilder<MoneyCountEntity, double?, QQueryOperations>
      takeOutAmountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'takeOutAmount');
    });
  }

  QueryBuilder<MoneyCountEntity, double?, QQueryOperations>
      totalAmountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'totalAmount');
    });
  }

  QueryBuilder<MoneyCountEntity, double?, QQueryOperations>
      totalFinishCountedAmountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'totalFinishCountedAmount');
    });
  }

  QueryBuilder<MoneyCountEntity, double?, QQueryOperations>
      totalFinishPhysicalProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'totalFinishPhysical');
    });
  }

  QueryBuilder<MoneyCountEntity, double?, QQueryOperations>
      totalOfficeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'totalOffice');
    });
  }

  QueryBuilder<MoneyCountEntity, double?, QQueryOperations>
      totalStartedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'totalStarted');
    });
  }

  QueryBuilder<MoneyCountEntity, String?, QQueryOperations>
      updatedByProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'updatedBy');
    });
  }

  QueryBuilder<MoneyCountEntity, DateTime?, QQueryOperations>
      updatedOnProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'updatedOn');
    });
  }
}
