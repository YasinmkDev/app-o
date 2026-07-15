/// Department (API: `/department/*`).
class Department {
  String? departmentId;
  String? name;
  String? branchId;
  String? companyId;
  String? employeeId;
  String? remark;
  bool? isActive;

  Department({
    this.departmentId,
    this.name,
    this.branchId,
    this.companyId,
    this.employeeId,
    this.remark,
    this.isActive,
  });

  Department.fromMap(Map<String, dynamic> map) {
    departmentId = _s(map, const [
      'departmentId',
      'department_id',
      'DepartmentId',
      'id',
    ]);
    name = _s(map, const ['name', 'departmentName', 'department_name']);
    branchId = _s(map, const ['branchId', 'branch_id']);
    companyId = _s(map, const ['companyId', 'company_id']);
    employeeId = _s(map, const ['employeeId', 'employee_id']);
    remark = _s(map, const ['remark', 'remarks']);
    isActive = _b(map['isActive'] ?? map['is_active']);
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

  Map<String, dynamic> toApiMap() {
    return <String, dynamic>{
      if (departmentId != null && departmentId!.isNotEmpty)
        'departmentId': departmentId,
      'name': name,
      'branchId': branchId,
      'companyId': companyId,
      'employeeId': employeeId,
      'remark': remark,
      'isActive': isActive ?? true,
    };
  }
}
