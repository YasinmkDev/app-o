import 'package:isar/isar.dart';

part 'money_count_list_entity.g.dart';

@collection
class MoneyCountListEntity {
  Id? isarId;

  @Index(unique: true, replace: true)
  late String moneyCountListId;

  @Index()
  String? moneyCountId;
  @Index()
  String? paymentsTypeId;

  double? startedAmount;
  double? physicalAmount;
  double? physicalAmountOffice;
  double? theoreticalAmount;
  String? reason;

  // Audit
  String? updatedBy;
  String? createdBy;
  @Index()
  DateTime? updatedOn;
  DateTime? createdOn;
}
