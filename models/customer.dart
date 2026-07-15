class Customer {
  String customerId;
  String firstname;
  String surname;
  String company;
  String address;
  bool isCompany;
  String email;
  String contactHomePhone;
  String contactMobilePhone;
  String birthDay;
  int gender;
  bool isActive;
  dynamic photo;
  String username;

  // Audit properties
  String? createdBy;
  String? createdBranchId;
  String? createdCompanyId;
  String? createdOn;
  String? updatedBy;
  String? updatedBranchId;
  String? updatedOn;

  Customer({
    required this.customerId,
    required this.firstname,
    required this.surname,
    this.company = '',
    required this.address,
    required this.isCompany,
    required this.email,
    required this.contactHomePhone,
    required this.contactMobilePhone,
    required this.birthDay,
    required this.gender,
    required this.isActive,
    required this.photo,
    required this.username,
    this.createdBy,
    this.createdBranchId,
    this.createdCompanyId,
    this.createdOn,
    this.updatedBy,
    this.updatedBranchId,
    this.updatedOn,
  });

  factory Customer.fromJson(Map<String, dynamic> json) {
    String _string(List<String> keys, {String fallback = ''}) {
      for (final key in keys) {
        final value = json[key];
        if (value == null) continue;
        final stringValue = value.toString();
        if (stringValue.trim().isNotEmpty) {
          return stringValue;
        }
      }
      return fallback;
    }

    bool _bool(List<String> keys, {bool fallback = false}) {
      for (final key in keys) {
        final value = json[key];
        if (value == null) continue;
        if (value is bool) return value;
        if (value is String) {
          final lower = value.toLowerCase();
          if (lower == 'true' || lower == '1') return true;
          if (lower == 'false' || lower == '0') return false;
        }
        if (value is num) {
          if (value == 1) return true;
          if (value == 0) return false;
        }
      }
      return fallback;
    }

    int _int(List<String> keys, {int fallback = 0}) {
      for (final key in keys) {
        final value = json[key];
        if (value == null) continue;
        if (value is int) return value;
        if (value is num) return value.toInt();
        if (value is String) {
          final parsed = int.tryParse(value);
          if (parsed != null) return parsed;
        }
      }
      return fallback;
    }

    dynamic _value(List<String> keys) {
      for (final key in keys) {
        if (json.containsKey(key)) {
          return json[key];
        }
      }
      return null;
    }

    return Customer(
      customerId: _string(
        ['customerId', 'customer_id', 'customerID', 'id'],
      ),
      firstname: _string(
        ['firstName', 'firstname', 'customerName', 'name', 'first_name'],
      ),
      surname: _string(['surname', 'lastName', 'lastname', 'last_name']),
      company: _string(
        ['company', 'companyName', 'company_name', 'businessName', 'business_name'],
      ),
      address: _string(['address', 'Address']),
      isCompany: _bool(['isCompany', 'is_company']),
      email: _string(['email', 'Email']),
      contactHomePhone:
          _string(['contactHomePhone', 'contact_homephone', 'homePhone']),
      contactMobilePhone: _string(
          ['contactMobilePhone', 'contact_mobilephone', 'mobile', 'phone']),
      birthDay: _string(['birthDay', 'birth_day', 'dob']),
      gender: _int(['gender', 'Gender']),
      isActive: _bool(['isActive', 'is_active'], fallback: true),
      photo: _value(['photo', 'picture', 'image']),
      username: _string(['username', 'userName']),
      createdBy: _string(['createdBy', 'created_by'], fallback: ''),
      createdBranchId:
          _string(['createdBranchId', 'created_branch_id'], fallback: ''),
      createdCompanyId:
          _string(['createdCompanyId', 'created_company_id'], fallback: ''),
      createdOn: _string(['createdOn', 'created_on'], fallback: ''),
      updatedBy: _string(['updatedBy', 'updated_by'], fallback: ''),
      updatedBranchId:
          _string(['updatedBranchId', 'updated_branch_id'], fallback: ''),
      updatedOn: _string(['updatedOn', 'updated_on'], fallback: ''),
    );
  }

  Map<String, dynamic> toJson() => {
        "customer_id": customerId,
        "customerId": customerId,
        "firstName": firstname,
        "firstname": firstname,
        "surname": surname,
        "company": company,
        "companyName": company,
        "address": address,
        "isCompany": isCompany,
        "is_company": isCompany,
        "email": email,
        "Email": email,
        "contactHomePhone": contactHomePhone,
        "contact_homephone": contactHomePhone,
        "contactMobilePhone": contactMobilePhone,
        "contact_mobilephone": contactMobilePhone,
        "birthDay": birthDay,
        "birth_day": birthDay,
        "gender": gender,
        "isActive": isActive,
        "is_active": isActive,
        "photo": photo,
        "username": username,
        "createdBy": createdBy,
        "created_by": createdBy,
        "createdBranchId": createdBranchId,
        "created_branch_id": createdBranchId,
        "createdCompanyId": createdCompanyId,
        "created_company_id": createdCompanyId,
        "createdOn": createdOn,
        "created_on": createdOn,
        "updatedBy": updatedBy,
        "updated_by": updatedBy,
        "updatedBranchId": updatedBranchId,
        "updated_branch_id": updatedBranchId,
        "updatedOn": updatedOn,
        "updated_on": updatedOn,
      };
}
