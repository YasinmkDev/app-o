import 'dart:convert';
List<Branch> branchesFromJson(String str) =>
    List<Branch>.from(json.decode(str).map((x) => Branch.fromMap(x)));
String branchesToJson(List<Branch> data) =>
    json.encode(List<dynamic>.from(data.map((e) => e.toMap())));

class Branch {
  String? branchId;
  String? name;
  String? companyId;
  Branch(this.branchId,this.name,this.companyId);

  factory Branch.fromMap(Map<String, dynamic> json) =>
      Branch(
          json['branchId'],
          json['name'], json['company_id'],
      );

  Map<String, dynamic> toMap() => {
        'branchId': branchId,
        'name': name,
        'company_id': companyId,
      };
}
