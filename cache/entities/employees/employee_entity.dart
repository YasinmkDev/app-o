import 'package:isar/isar.dart';
part 'employee_entity.g.dart';

@collection
class EmployeeEntity {
  Id? isarId;

  @Index(unique: true, replace: true)
  late String employeeId; // employeeId (GUID as text)

  @Index()
  String? companyId;

  @Index()
  String? branchId;

  @Index()
  String? transactionEmployeeId;

  // Personal details
  String? firstName;
  String? surname;
  String? profession;
  String? address;
  String? contactMobilePhone;
  String? cityAddress;
  String? stateAddress;
  String? email;
  String? password;
  String? photo;

  // JSON fields
  String? customFields; // JSON string

  // Audit
  String? updatedBy;
  String? createdBy;
  @Index()
  DateTime? updatedOn;
  DateTime? createdOn;
}
