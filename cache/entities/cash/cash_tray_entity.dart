import 'package:isar/isar.dart';

part 'cash_tray_entity.g.dart';

@collection
class CashTrayEntity {
  Id? isarId;

  @Index(unique: true, replace: true)
  late String cashTrayId;

  @Index()
  String? locationId;

  String? name;
  String? serialNumber;

  bool? isActive;

  @Index()
  String? employeeId;
  @Index()
  String? branchId;
  @Index()
  String? companyId;

  String? customFields; // JSON string

  // Audit
  String? updatedBy;
  String? createdBy;
  @Index()
  DateTime? updatedOn;
  DateTime? createdOn;
}
