import 'package:isar/isar.dart';

part 'money_count_entity.g.dart';

@collection
class MoneyCountEntity {
  Id? isarId;

  @Index(unique: true, replace: true)
  late String moneyCountId;

  @Index()
  int? moneyCountNO;
  @Index()
  int? moneyCountBranchNO;

  DateTime? date;
  DateTime? startingTime;
  DateTime? endTime;

  double? totalStarted;
  double? totalAmount;
  double? takeOutAmount;
  double? totalFinishCountedAmount;
  double? totalFinishPhysical;
  double? totalOffice;
  double? difference;

  int? status;

  @Index()
  String? stationId;
  @Index()
  String? cashTray;
  @Index()
  String? branchId;

  int? openingCashTray;
  int? cashTrayNoSale;

  // Audit
  String? updatedBy;
  String? createdBy;
  @Index()
  DateTime? updatedOn;
  DateTime? createdOn;
}
