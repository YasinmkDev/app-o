import 'dart:convert';

List<Administration> branchesFromJson(String str) => List<Administration>.from(
    json.decode(str).map((x) => Administration.fromMap(x)));

String branchesToJson(List<Administration> data) =>
    json.encode(List<dynamic>.from(data.map((e) => e.toMap())));

class Administration {
  String? administrationId;
  String? branchId;
  String? administrationName;
  String? administrationValue;
  String? companyId;
  String? employeeId;
  String? createdBranchId;
  Administration(
      {this.administrationId,
      this.administrationName,
      this.administrationValue,
      this.branchId,
        this.companyId,
        this.employeeId,
        this.createdBranchId
      });

  factory Administration.fromMap(Map<String, dynamic> json) => Administration(
        administrationId: json['administration_id'],
        branchId: json['branchId'], administrationValue: json['administration_value'],
    administrationName: json['administration_name']
      );
  Map<String, dynamic> toMap() => {
        'administrationName': administrationName,
        'administrationValue': administrationValue,
        'employeeId': employeeId??"00000000-0000-0000-0000-000000000000",
        'branchId': branchId,
        'companyId': companyId,
        'createdBranchId': createdBranchId,
      };
}
