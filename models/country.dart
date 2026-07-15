import 'dart:convert';

/// Country entity returned by `/country/*` endpoints.
class Country {
  final String? countryId;
  final String? nationality;
  final String? name;
  final String? cultureName;
  final String? nameIso;
  final String? alfaCode;
  /// Numeric or string code from API; exposed as string for [countryCode] on branch.
  final dynamic code;
  final String? employeeId;
  final String? branchId;
  final String? companyId;
  final Map<String, dynamic>? customFields;

  const Country({
    this.countryId,
    this.nationality,
    this.name,
    this.cultureName,
    this.nameIso,
    this.alfaCode,
    this.code,
    this.employeeId,
    this.branchId,
    this.companyId,
    this.customFields,
  });

  factory Country.fromJson(Map<String, dynamic> json) {


    return Country(
      countryId: _str(json['countryId'] ?? json['country_id']),
      nationality: _str(json['nationality']),
      name: _str(json['name']),
      cultureName: _str(json['cultureName'] ?? json['culture_name']),
      nameIso: _str(json['nameIso'] ?? json['name_iso']),
      alfaCode: _str(json['alfaCode'] ?? json['alfa_code']),
      code: json['code'],
      employeeId: _str(json['employeeId'] ?? json['employee_id']),
      branchId: _str(json['branchId'] ?? json['branch_id']),
      companyId: _str(json['companyId'] ?? json['company_id']),
    );
  }

  static String? _str(dynamic v) {
    if (v == null) return null;
    final s = v.toString().trim();
    return s.isEmpty ? null : s;
  }

  Map<String, dynamic> toJsonAsMap() => {
        'countryId': countryId,
        'nationality': nationality,
        'name': name,
        'cultureName': cultureName,
        'nameIso': nameIso,
        'alfaCode': alfaCode,
        'code': code,
        'employeeId': employeeId,
        'branchId': branchId,
        'companyId': companyId,
        'customFields': customFields ?? <String, dynamic>{},
      };

  /// User-visible label for pickers (best available field).
  String get displayLabel {
    if (name != null && name!.isNotEmpty) return name!;
    if (nameIso != null && nameIso!.isNotEmpty) return nameIso!;
    if (nationality != null && nationality!.isNotEmpty) return nationality!;
    if (cultureName != null && cultureName!.isNotEmpty) return cultureName!;
    if (alfaCode != null && alfaCode!.isNotEmpty) return alfaCode!;
    return countryId ?? '';
  }

  /// String sent as branch `countryCode` (from API [code] field).
  String get codeAsString {
    if (code == null) return '';
    return code.toString();
  }

  /// Lowercase haystack for search (label + codes).
  String get searchHaystack {
    final parts = <String?>[
      displayLabel,
      name,
      nameIso,
      nationality,
      cultureName,
      alfaCode,
      codeAsString,
      countryId,
    ];
    return parts
        .whereType<String>()
        .map((s) => s.toLowerCase())
        .join(' ');
  }
}

String countryToJsonString(Country c) => json.encode(c.toJsonAsMap());

Country countryFromJsonString(String s) =>
    Country.fromJson(json.decode(s) as Map<String, dynamic>);
