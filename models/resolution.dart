import '../global/global_vars.dart';

class Resolution {
  String? resolutionId;
  String? resolutionName;
  String? resolutionNumber;
  String? receiptSeries;
  int? requestType;
  int? startNo;
  int? endNo;
  DateTime? startDate;
  DateTime? endDate;
  String? branchId;
  int? resolutionType;
  int? resolutionApplicability;
  String? refBranches;
  String? refRoles;
  String? employeeId;
  String? companyId;
  String? transactionEmployeeId;

  Resolution({
    this.resolutionId,
    this.resolutionName,
    this.resolutionNumber,
    this.receiptSeries,
    this.requestType,
    this.startNo,
    this.endNo,
    this.startDate,
    this.endDate,
    this.branchId,
    this.resolutionType,
    this.resolutionApplicability,
    this.refBranches,
    this.refRoles,
    this.employeeId,
    this.companyId,
    this.transactionEmployeeId,
  });

  Resolution.fromMap(Map<String, dynamic> map) {
    resolutionId = map['resolutionId']?.toString();
    resolutionName = map['resolutionName']?.toString();
    resolutionNumber = map['resolutionNumber']?.toString();
    receiptSeries = map['receiptSeries']?.toString();
    
    requestType = map['requestType'] is int
        ? map['requestType']
        : (map['requestType'] is num
            ? map['requestType'].toInt()
            : int.tryParse(map['requestType']?.toString() ?? ''));
    
    startNo = map['startNo'] is int
        ? map['startNo']
        : (map['startNo'] is num
            ? map['startNo'].toInt()
            : int.tryParse(map['startNo']?.toString() ?? ''));
    
    endNo = map['endNo'] is int
        ? map['endNo']
        : (map['endNo'] is num
            ? map['endNo'].toInt()
            : int.tryParse(map['endNo']?.toString() ?? ''));
    
    startDate = map['startDate'] != null
        ? DateTime.tryParse(map['startDate'].toString())
        : null;
    
    endDate = map['endDate'] != null
        ? DateTime.tryParse(map['endDate'].toString())
        : null;
    
    branchId = map['branchId']?.toString();
    
    resolutionType = map['resolutionType'] is int
        ? map['resolutionType']
        : (map['resolutionType'] is num
            ? map['resolutionType'].toInt()
            : int.tryParse(map['resolutionType']?.toString() ?? ''));
    
    resolutionApplicability = map['resolutionApplicability'] is int
        ? map['resolutionApplicability']
        : (map['resolutionApplicability'] is num
            ? map['resolutionApplicability'].toInt()
            : int.tryParse(map['resolutionApplicability']?.toString() ?? ''));
    
    refBranches = map['refBranches']?.toString();
    refRoles = map['refRoles']?.toString();
    employeeId = map['employeeId']?.toString();
    companyId = map['companyId']?.toString();
    transactionEmployeeId = map['transactionEmployeeId']?.toString();
  }

  Map<String, dynamic> toMap() {
    return {
      'resolutionId': resolutionId,
      'resolutionName': resolutionName,
      'resolutionNumber': resolutionNumber,
      'receiptSeries': receiptSeries,
      'requestType': requestType,
      'startNo': startNo,
      'endNo': endNo,
      'startDate': startDate?.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'branchId': branchId,
      'resolutionType': resolutionType,
      'resolutionApplicability': resolutionApplicability,
      'refBranches': refBranches,
      'refRoles': refRoles,
      'employeeId': employeeId,
      'companyId': companyId,
      'transactionEmployeeId': transactionEmployeeId,
    };
  }

  // Helper getters for enum values
  ResolutionType? get resolutionTypeEnum => ResolutionType.fromValue(resolutionType);
  ResolutionApplicability? get resolutionApplicabilityEnum => ResolutionApplicability.fromValue(resolutionApplicability);
  RequestType? get requestTypeEnum => RequestType.fromValue(requestType);
}
