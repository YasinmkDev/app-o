class Employee {
  String? employeeId;
  String? companyId;
  String? branchId;
  String? transactionEmployeeId;
  String? firstName;
  String? surName;
  String? profession;
  String? address;
  String? contactMobilePhone;
  String? cityAddress;
  String? stateAddress;
  String? email;
  String? password;
  String? photo;
  String? birthDay;
  bool? isActive;
  bool? isSalesman;

  Employee({
    this.employeeId,
    this.companyId,
    this.branchId,
    this.transactionEmployeeId,
    this.firstName,
    this.surName,
    this.profession,
    this.address,
    this.contactMobilePhone,
    this.cityAddress,
    this.stateAddress,
    this.email,
    this.password,
    this.photo,
    this.birthDay,
    this.isActive,
    this.isSalesman,
  });

  Map<String, dynamic> toJson() => {
        "employeeId": employeeId,
        "companyId": companyId,
        "branchId": branchId,
        "transactionEmployeeId": transactionEmployeeId,
        "firstName": firstName,
        "surname": surName,
        "profession": profession,
        "address": address,
        "contactMobilePhone": contactMobilePhone,
        "cityAddress": cityAddress,
        "stateAddress": stateAddress,
        "email": email,
        "password": password,
        "photo": photo,
        "isActive": isActive,
        "isSalesman": isSalesman,
      };

  Employee.fromJson(Map<String, dynamic> map) {
    employeeId = map['employeeId'];
    companyId = map['companyId'];
    branchId = map['branchId'] ?? map['branch_id'];
    transactionEmployeeId = map['transactionEmployeeId'];
    firstName = map['firstName'];
    surName = map['surName'] ?? map['surname'];
    profession = map['profession'];
    address = map['address'];
    contactMobilePhone = map['contactMobilePhone'] ?? "";
    cityAddress = map['cityAddress'];
    stateAddress = map['stateAddress'];
    email = map['email'];
    password = map['password'];
    photo = map['photo'] ?? "";
    birthDay = map['BirthDay'] ?? map['birthDay'] ?? "";
    isActive = _coerceBool(map['isActive'] ?? map['is_active']);
    isSalesman = _coerceBool(map['isSalesman'] ?? map['is_salesman']);
  }

  /// Get full employee name (firstName + surName)
  String? get employeeName {
    final first = (firstName ?? '').trim();
    final last = (surName ?? '').trim();
    if (first.isEmpty && last.isEmpty) return null;
    if (first.isEmpty) return last;
    if (last.isEmpty) return first;
    return '$first $last';
  }

  static bool? _coerceBool(dynamic v) {
    if (v == null) return null;
    if (v is bool) return v;
    if (v is num) return v != 0;
    final s = v.toString().trim().toLowerCase();
    if (s == 'true' || s == '1') return true;
    if (s == 'false' || s == '0') return false;
    return null;
  }
}
