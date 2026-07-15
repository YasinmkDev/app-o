import 'package:isar/isar.dart';

part 'production_order_entity.g.dart';

/// Production Order cache entity with custom fields support.
/// 
/// Stores production orders locally with full support for custom fields.
/// Custom fields are persisted as JSON strings for flexibility.
@collection
class ProductionOrderEntity {
  Id? isarId;

  @Index(unique: true, replace: true)
  late String productionOrderId;

  // Core identifiers
  @Index()
  String? billOfMaterialId;
  @Index()
  String? finishItemId;
  @Index()
  String? saleOrderId;
  String? measureUnitId;
  String? contractId;

  // Item details
  String? billMaterialName;
  String? finishItemName;
  String? matrixCodeName;
  String? itemMatrixId;

  // Positions
  String? position;
  String? positionScrape;
  String? wmsScrapePositionId;
  String? inventoryWmsId;
  String? destinationInventoryListId;
  String? scrapSaleInventoryId;

  // Status
  int? type;
  int? orderNo;
  int? productionNo;
  int? orderStatusId;
  int? branchOrderNo;
  bool? modifyByOtherUser;

  // Dates
  String? productionStartDate;
  String? productionFinishDate;
  String? expirationDate;

  // Quantities
  double? plannedProductionQuantity;
  double? bomQuantity;
  double? manufacturedQuantity;
  double? manufacturedScrapsQuantity;
  double? qualityControlQuantity;
  double? qualityControlNotPassQuantity;
  double? finishedProductionQuantity;
  double? multiplicationQuantity;

  // Costs
  double? totalCost;
  double? totalCostWithTax;
  double? totalStandardCost;

  // Identification
  String? lotNo;
  String? assemblyId;
  String? description;
  String? comments;
  String? employeeId;

  // Branch/Company context
  @Index()
  String? entityBranchId;
  @Index()
  String? branchId;
  @Index()
  String? companyId;

  // Custom fields (JSON string for flexibility)
  String? customFields;

  // Audit
  String? updatedBy;
  String? createdBy;
  @Index()
  DateTime? updatedOn;
  DateTime? createdOn;

  // Audit sync
  @Index()
  DateTime? lastSyncedAt;
}
