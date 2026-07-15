/// Supplier contact (API: `/supplier/*`).
class Supplier {
  String? contactId;
  String? employeeId;
  String? companyId;
  String? branchId;
  int? contactNO;
  int? contactBranchNO;
  String? title;
  String? name;
  String? contactPerson;
  String? contactHomephone;
  String? contactOfficephone;
  String? contactMobilephone;
  String? contactFaxphone;
  String? address;
  String? remark;
  String? contactHours;
  String? description;
  String? profession;
  String? website;
  String? email;
  String? groups;
  String? taxIdNumber;
  String? taxExemptNumber;
  bool? isActive;
  bool? isPreferred;
  bool? isSupplier;
  String? departmentId;
  String? fiscalId;
  num? rate;
  String? stateAddress;
  String? cityAddress;
  String? countryIdAddress;
  String? postalCodeAddress;
  bool? taxExtempt;
  String? photo;
  String? refBranches;

  Supplier({
    this.contactId,
    this.employeeId,
    this.companyId,
    this.branchId,
    this.contactNO,
    this.contactBranchNO,
    this.title,
    this.name,
    this.contactPerson,
    this.contactHomephone,
    this.contactOfficephone,
    this.contactMobilephone,
    this.contactFaxphone,
    this.address,
    this.remark,
    this.contactHours,
    this.description,
    this.profession,
    this.website,
    this.email,
    this.groups,
    this.taxIdNumber,
    this.taxExemptNumber,
    this.isActive,
    this.isPreferred,
    this.isSupplier,
    this.departmentId,
    this.fiscalId,
    this.rate,
    this.stateAddress,
    this.cityAddress,
    this.countryIdAddress,
    this.postalCodeAddress,
    this.taxExtempt,
    this.photo,
    this.refBranches,
  });

  Supplier.fromMap(Map<String, dynamic> map) {
    contactId = _s(map, const ['contactId', 'contact_id', 'id']);
    employeeId = _s(map, const ['employeeId', 'employee_id']);
    companyId = _s(map, const ['companyId', 'company_id']);
    branchId = _s(map, const ['branchId', 'branch_id']);
    contactNO = _i(map['contactNO'] ?? map['contact_no']);
    contactBranchNO = _i(map['contactBranchNO'] ?? map['contact_branch_no']);
    title = _s(map, const ['title']);
    name = _s(map, const ['name']);
    contactPerson = _s(map, const ['contactPerson', 'contact_person']);
    contactHomephone =
        _s(map, const ['contactHomephone', 'contact_homephone', 'contactHomePhone']);
    contactOfficephone =
        _s(map, const ['contactOfficephone', 'contact_officephone', 'contactOfficePhone']);
    contactMobilephone =
        _s(map, const ['contactMobilephone', 'contact_mobilephone', 'contactMobilePhone']);
    contactFaxphone =
        _s(map, const ['contactFaxphone', 'contact_faxphone', 'contactFaxPhone']);
    address = _s(map, const ['address']);
    remark = _s(map, const ['remark', 'remarks']);
    contactHours = _s(map, const ['contactHours', 'contact_hours']);
    description = _s(map, const ['description']);
    profession = _s(map, const ['profession']);
    website = _s(map, const ['website']);
    email = _s(map, const ['email']);
    groups = _s(map, const ['groups']);
    taxIdNumber = _s(map, const ['taxIdNumber', 'tax_id_number']);
    taxExemptNumber = _s(map, const ['taxExemptNumber', 'tax_exempt_number']);
    isActive = _b(map['isActive'] ?? map['is_active']);
    isPreferred = _b(map['isPreferred'] ?? map['is_preferred']);
    isSupplier = _b(map['isSupplier'] ?? map['is_supplier']);
    departmentId = _s(map, const ['departmentId', 'department_id']);
    fiscalId = _s(map, const ['fiscalId', 'fiscal_id']);
    rate = _n(map['rate']);
    stateAddress = _s(map, const ['stateAddress', 'state_address']);
    cityAddress = _s(map, const ['cityAddress', 'city_address']);
    countryIdAddress =
        _s(map, const ['countryIdAddress', 'country_id_address', 'countryId']);
    postalCodeAddress =
        _s(map, const ['postalCodeAddress', 'postal_code_address', 'postalCode']);
    taxExtempt = _b(
      map['taxExtempt'] ??
          map['tax_extempt'] ??
          map['taxExempt'] ??
          map['tax_exempt'],
    );
    photo = _s(map, const ['photo']);
    refBranches = _s(map, const ['refBranches', 'ref_branches']);
  }

  static String? _s(Map<String, dynamic> map, List<String> keys) {
    for (final k in keys) {
      final v = map[k];
      if (v != null && v.toString().trim().isNotEmpty) return v.toString();
    }
    return null;
  }

  static bool? _b(dynamic v) {
    if (v == null) return null;
    if (v is bool) return v;
    return v == 1 || v == '1' || v.toString().trim().toLowerCase() == 'true';
  }

  static int? _i(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString());
  }

  static num? _n(dynamic v) {
    if (v == null) return null;
    if (v is num) return v;
    return num.tryParse(v.toString());
  }

  /// Payload for `POST /supplier/Create` and `POST /supplier/Update`.
  Map<String, dynamic> toApiMap() {
    return <String, dynamic>{
      'contactId': contactId,
      'employeeId': employeeId,
      'companyId': companyId,
      'branchId': branchId,
      'contactNO': contactNO ?? 0,
      'contactBranchNO': contactBranchNO ?? 0,
      'title': title ?? '',
      'name': name ?? '',
      'contactPerson': contactPerson ?? '',
      'contactHomephone': contactHomephone ?? '',
      'contactOfficephone': contactOfficephone ?? '',
      'contactMobilephone': contactMobilephone ?? '',
      'contactFaxphone': contactFaxphone ?? '',
      'address': address ?? '',
      'remark': remark ?? '',
      'contactHours': contactHours ?? '',
      'description': description ?? '',
      'profession': profession ?? '',
      'website': website ?? '',
      'email': email ?? '',
      'groups': groups ?? '',
      'taxIdNumber': taxIdNumber ?? '',
      'taxExemptNumber': taxExemptNumber ?? '',
      'isActive': isActive ?? true,
      'isPreferred': isPreferred ?? false,
      'isSupplier': isSupplier ?? true,
      'departmentId': departmentId,
      'fiscalId': fiscalId ?? '',
      'rate': rate ?? 0,
      'stateAddress': stateAddress ?? '',
      'cityAddress': cityAddress ?? '',
      'countryIdAddress': countryIdAddress,
      'postalCodeAddress': postalCodeAddress ?? '',
      'taxExtempt': taxExtempt ?? false,
      'photo': photo ?? '',
      'refBranches': refBranches ?? '',
    };
  }
}
