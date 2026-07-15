import '../constants.dart';

class User {
  // IDs
  String? userId;
  String? employeeId;
  String? branchId;
  String? companyId;
  String? driverId;
  String? roleId;
  String? languageId;

  // User details
  String? username;
  String? phone;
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
  bool? isActive;
  bool? isDisabled;
  bool? showUsersSales;
  bool? showUsersCustomers;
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
  bool? isSalesmen;

  // Numeric fields
  int? posStartingForm;
  int? fingerprintLength;
  int? userType;

  // JSON/List fields
  dynamic closedForms; // Can be List, Map, or null
  dynamic favoriteForms; // Can be List, Map, or null
  String? branches; // Comma-separated string
  Map<String, dynamic>? customFields;

  // Backward compatibility - alias for posAdministrator
  bool? get isAdministrator => posAdministrator;
  set isAdministrator(bool? value) => posAdministrator = value;

  User({
    this.userId,
    this.employeeId,
    this.branchId,
    this.companyId,
    this.driverId,
    this.roleId,
    this.languageId,
    this.username,
    this.phone,
    this.password,
    this.posPassword,
    this.internalNO,
    this.emailAccounts,
    this.dashboardUsername,
    this.dashboardPassword,
    this.fingerprint,
    this.implementPrivilege,
    this.dateLastLogin,
    this.dateChangedPassword,
    this.isActive,
    this.isDisabled,
    this.showUsersSales,
    this.showUsersCustomers,
    this.isOrder,
    this.showGridMenu,
    this.cashTrayUser,
    this.showPOSGridMenu,
    this.posAdministrator,
    this.inventoryManager,
    this.backOfficeWebUser,
    this.useOnlineDashboards,
    this.uniqueBackOffice,
    this.uniquePos,
    this.uniqueOrder,
    this.isSalesmen,
    this.posStartingForm,
    this.fingerprintLength,
    this.userType,
    this.closedForms,
    this.favoriteForms,
    this.branches,
    this.customFields,
  });

  User.fromMap(Map<String, dynamic> map) {
    // IDs (support camelCase + common API variants)
    userId = map['userId']?.toString() ?? map['User_Id']?.toString();
    employeeId = map['employeeId']?.toString() ??
        map['employee_id']?.toString() ??
        map['Employee_Id']?.toString() ??
        nullId;
    branchId = map['branchId']?.toString() ?? map['branch_id']?.toString();
    companyId = map['companyId']?.toString() ?? map['company_id']?.toString();
    driverId =
        map['driverId']?.toString() ?? map['driver_id']?.toString();
    roleId = map['roleId']?.toString() ?? map['role_id']?.toString();
    languageId = map['languageId']?.toString() ??
        map['language_id']?.toString();

    // User details
    username = map['username']?.toString();
    phone = map['contactMobilePhone']?.toString() ?? map['phone']?.toString();
    password = map['password']?.toString();
    posPassword = map['posPassword']?.toString();
    internalNO = map['internalNO']?.toString();
    emailAccounts = map['emailAccounts']?.toString();
    dashboardUsername = map['dashboardUsername']?.toString();
    dashboardPassword = map['dashboardPassword']?.toString();
    fingerprint = map['fingerprint']?.toString();
    implementPrivilege = map['implementPrivilege']?.toString();

    // Dates
    dateLastLogin = map['dateLastLogin'] != null
        ? DateTime.tryParse(map['dateLastLogin'].toString())
        : null;
    dateChangedPassword = map['dateChangedPassword'] != null
        ? DateTime.tryParse(map['dateChangedPassword'].toString())
        : null;

    // Boolean flags
    isActive = map['isActive'] is bool
        ? map['isActive']
        : (map['isActive'] == 1 ||
            map['isActive'] == '1' ||
            map['isActive'] == 'true');
    isDisabled = map['isDisabled'] is bool
        ? map['isDisabled']
        : (map['isDisabled'] == 1 ||
            map['isDisabled'] == '1' ||
            map['isDisabled'] == 'true');
    showUsersSales = map['showUsersSales'] is bool
        ? map['showUsersSales']
        : (map['showUsersSales'] == 1 ||
            map['showUsersSales'] == '1' ||
            map['showUsersSales'] == 'true');
    showUsersCustomers = map['showUsersCustomers'] is bool
        ? map['showUsersCustomers']
        : (map['showUsersCustomers'] == 1 ||
            map['showUsersCustomers'] == '1' ||
            map['showUsersCustomers'] == 'true');
    isOrder = map['isOrder'] is bool
        ? map['isOrder']
        : (map['isOrder'] == 1 ||
            map['isOrder'] == '1' ||
            map['isOrder'] == 'true');
    showGridMenu = map['showGridMenu'] is bool
        ? map['showGridMenu']
        : (map['showGridMenu'] == 1 ||
            map['showGridMenu'] == '1' ||
            map['showGridMenu'] == 'true');
    cashTrayUser = map['cashTrayUser'] is bool
        ? map['cashTrayUser']
        : (map['cashTrayUser'] == 1 ||
            map['cashTrayUser'] == '1' ||
            map['cashTrayUser'] == 'true');
    showPOSGridMenu = map['showPOSGridMenu'] is bool
        ? map['showPOSGridMenu']
        : (map['showPOSGridMenu'] == 1 ||
            map['showPOSGridMenu'] == '1' ||
            map['showPOSGridMenu'] == 'true');
    posAdministrator = map['posAdministrator'] is bool
        ? map['posAdministrator']
        : (map['posAdministrator'] == 1 ||
            map['posAdministrator'] == '1' ||
            map['posAdministrator'] == 'true');
    inventoryManager = map['inventoryManager'] is bool
        ? map['inventoryManager']
        : (map['inventoryManager'] == 1 ||
            map['inventoryManager'] == '1' ||
            map['inventoryManager'] == 'true');
    backOfficeWebUser = map['backOfficeWebUser'] is bool
        ? map['backOfficeWebUser']
        : (map['backOfficeWebUser'] == 1 ||
            map['backOfficeWebUser'] == '1' ||
            map['backOfficeWebUser'] == 'true');
    useOnlineDashboards = map['useOnlineDashboards'] is bool
        ? map['useOnlineDashboards']
        : (map['useOnlineDashboards'] == 1 ||
            map['useOnlineDashboards'] == '1' ||
            map['useOnlineDashboards'] == 'true');
    uniqueBackOffice = map['uniqueBackOffice'] is bool
        ? map['uniqueBackOffice']
        : (map['uniqueBackOffice'] == 1 ||
            map['uniqueBackOffice'] == '1' ||
            map['uniqueBackOffice'] == 'true');
    uniquePos = map['uniquePos'] is bool
        ? map['uniquePos']
        : (map['uniquePos'] == 1 ||
            map['uniquePos'] == '1' ||
            map['uniquePos'] == 'true');
    uniqueOrder = map['uniqueOrder'] is bool
        ? map['uniqueOrder']
        : (map['uniqueOrder'] == 1 ||
            map['uniqueOrder'] == '1' ||
            map['uniqueOrder'] == 'true');
    final rawSalesmen =
        map['isSalesmen'] ?? map['Is_Salesmen'] ?? map['is_salesmen'];
    if (rawSalesmen == null) {
      isSalesmen = null;
    } else {
      isSalesmen = rawSalesmen is bool
          ? rawSalesmen
          : (rawSalesmen == 1 ||
              rawSalesmen == '1' ||
              rawSalesmen.toString().trim().toLowerCase() == 'true');
    }

    // Numeric fields
    posStartingForm = map['posStartingForm'] is int
        ? map['posStartingForm']
        : (map['posStartingForm'] is num
            ? map['posStartingForm'].toInt()
            : int.tryParse(map['posStartingForm']?.toString() ?? ''));
    fingerprintLength = map['fingerprintLength'] is int
        ? map['fingerprintLength']
        : (map['fingerprintLength'] is num
            ? map['fingerprintLength'].toInt()
            : int.tryParse(map['fingerprintLength']?.toString() ?? ''));
    final rawUserType = map['userType'] ?? map['user_type'] ?? map['User_Type'];
    userType = rawUserType is int
        ? rawUserType
        : (rawUserType is num
            ? rawUserType.toInt()
            : int.tryParse(rawUserType?.toString() ?? ''));

    // JSON/List fields
    closedForms = map['closedForms'];
    favoriteForms = map['favoriteForms'];
    branches = map['branches']?.toString();
    customFields = map['customFields'] is Map
        ? Map<String, dynamic>.from(map['customFields'])
        : (map['customFields'] != null ? {} : null);
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'employeeId': employeeId,
      'branchId': branchId,
      'companyId': companyId,
      'driverId': driverId,
      'roleId': roleId,
      'languageId': languageId,
      'isActive': isActive,
      'isDisabled': isDisabled,
      'showUsersSales': showUsersSales,
      'showUsersCustomers': showUsersCustomers,
      'dateLastLogin': dateLastLogin?.toIso8601String(),
      'dateChangedPassword': dateChangedPassword?.toIso8601String(),
      'username': username,
      'password': password,
      'posPassword': posPassword,
      'internalNO': internalNO,
      'isOrder': isOrder,
      'showGridMenu': showGridMenu,
      'cashTrayUser': cashTrayUser,
      'showPOSGridMenu': showPOSGridMenu,
      'posAdministrator': posAdministrator,
      'inventoryManager': inventoryManager,
      'backOfficeWebUser': backOfficeWebUser,
      'posStartingForm': posStartingForm,
      'closedForms': closedForms,
      'favoriteForms': favoriteForms,
      'branches': branches,
      'emailAccounts': emailAccounts,
      'dashboardUsername': dashboardUsername,
      'dashboardPassword': dashboardPassword,
      'useOnlineDashboards': useOnlineDashboards,
      'uniqueBackOffice': uniqueBackOffice,
      'uniquePos': uniquePos,
      'uniqueOrder': uniqueOrder,
      'isSalesmen': isSalesmen,
      'implementPrivilege': implementPrivilege,
      'fingerprint': fingerprint,
      'fingerprintLength': fingerprintLength,
      'userType': userType,
    };
  }
}
