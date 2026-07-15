import 'package:isar/isar.dart';
part 'user_entity.g.dart';

@collection
class UserEntity {
  Id? isarId;

  @Index(unique: true, replace: true)
  late String userId; // userId (GUID as text)

  @Index()
  String? employeeId;

  @Index()
  String? branchId;

  @Index()
  String? companyId;

  @Index()
  String? driverId;

  @Index()
  String? roleId;

  @Index()
  String? languageId;

  // User details
  String? username;
  String? password;
  String? posPassword;
  String? internalNO;
  String? emailAccounts;
  String? dashboardUsername;
  String? dashboardPassword;
  String? fingerprint;
  String? implementPrivilege;

  // Dates
  DateTime? dateLastLogin;
  DateTime? dateChangedPassword;

  // Boolean flags
  bool? isOrder;
  bool? showGridMenu;
  bool? cashTrayUser;
  bool? showPOSGridMenu;
  bool? posAdministrator;
  bool? inventoryManager;
  bool? backOfficeWebUser;
  bool? useOnlineDashboards;
  bool? uniqueBackOffice;
  bool? uniquePos;
  bool? uniqueOrder;

  // Numeric fields
  int? posStartingForm;
  int? fingerprintLength;
  int? userType;

  // JSON fields
  String? closedForms; // JSON string
  String? favoriteForms; // JSON string
  String? branches; // JSON string
  String? customFields; // JSON string

  // Audit
  String? updatedBy;
  String? createdBy;
  @Index()
  DateTime? updatedOn;
  DateTime? createdOn;
}
