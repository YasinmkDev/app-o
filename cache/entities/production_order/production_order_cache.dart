import 'dart:convert';
import 'package:isar/isar.dart';
import '../../../services/isar_services/isar_services.dart';
import 'production_order_entity.dart';

/// Cache operations for production orders with custom fields support.
class ProductionOrderCache {
  // -------- Write --------

  /// Write/overwrite all production orders to cache.
  /// Parses custom fields from API response and persists as JSON.
  Future<void> writeAllProductionOrders(List<dynamic> list) async {
    final ents = <ProductionOrderEntity>[];
    DateTime? _dt(v) => v == null ? null : DateTime.tryParse('$v');
    double? _num(n) => (n is num) ? n.toDouble() : double.tryParse('$n');
    int? _int(v) => (v is num) ? v.toInt() : int.tryParse('$v');

    for (final m in list) {
      if (m is! Map) continue;

      ents.add(ProductionOrderEntity()
        ..productionOrderId = '${m['productionOrderId']}'
        ..billOfMaterialId = m['billOfMaterialId']?.toString()
        ..finishItemId = m['finishItemId']?.toString()
        ..saleOrderId = m['saleOrderId']?.toString()
        ..measureUnitId = m['measureUnitId']?.toString()
        ..contractId = m['contractId']?.toString()
        ..billMaterialName = m['billMaterialName'] as String?
        ..finishItemName = m['finishItemName'] as String?
        ..matrixCodeName = m['matrixCodeName'] as String?
        ..itemMatrixId = m['itemMatrixId']?.toString()
        ..position = m['position'] as String?
        ..positionScrape = m['positionScrape'] as String?
        ..wmsScrapePositionId = m['wmsScrapePositionId']?.toString()
        ..inventoryWmsId = m['inventoryWmsId']?.toString()
        ..destinationInventoryListId =
            m['destinationInventoryListId']?.toString()
        ..scrapSaleInventoryId = m['scrapSaleInventoryId']?.toString()
        ..type = _int(m['type'])
        ..orderNo = _int(m['orderNo'])
        ..productionNo = _int(m['productionNo'])
        ..orderStatusId = _int(m['orderStatusId'])
        ..branchOrderNo = _int(m['branchOrderNo'])
        ..modifyByOtherUser = (m['modifyByOtherUser'] == true ||
            m['modifyByOtherUser'] == 'true' ||
            m['modifyByOtherUser'] == 1)
        ..productionStartDate = m['productionStartDate']?.toString()
        ..productionFinishDate = m['productionFinishDate']?.toString()
        ..expirationDate = m['expirationDate']?.toString()
        ..plannedProductionQuantity = _num(m['plannedProductionQuantity'])
        ..bomQuantity = _num(m['bomQuantity'])
        ..manufacturedQuantity = _num(m['manufacturedQuantity'])
        ..manufacturedScrapsQuantity = _num(m['manufacturedScrapsQuantity'])
        ..qualityControlQuantity = _num(m['qualityControlQuantity'])
        ..qualityControlNotPassQuantity =
            _num(m['qualityControlNotPassQuantity'])
        ..finishedProductionQuantity = _num(m['finishedProductionQuantity'])
        ..multiplicationQuantity = _num(m['multiplicationQuantity'])
        ..totalCost = _num(m['totalCost'])
        ..totalCostWithTax = _num(m['totalCostWithTax'])
        ..totalStandardCost = _num(m['totalStandardCost'])
        ..lotNo = m['lotNo'] as String?
        ..assemblyId = m['assemblyId']?.toString()
        ..description = m['description'] as String?
        ..comments = m['comments'] as String?
        ..employeeId = m['employeeId']?.toString()
        ..entityBranchId = m['entityBranchId']?.toString()
        ..branchId = m['branchId']?.toString()
        ..companyId = m['companyId']?.toString()
        // Custom fields: encode Map to JSON string
        ..customFields =
            m['customFields'] != null ? jsonEncode(m['customFields']) : null
        ..updatedBy = m['updatedBy']?.toString()
        ..createdBy = m['createdBy']?.toString()
        ..updatedOn = _dt(m['updatedOn'] ?? m['updated_on'])
        ..createdOn = _dt(m['createdOn'] ?? m['created_on'])
        ..lastSyncedAt = DateTime.now());
    }

    await isar.writeTxn(() async {
      await isar.productionOrderEntitys.putAll(ents);
    });
  }

  // -------- Read --------

  /// Read all production orders from cache.
  /// Decodes custom fields from JSON strings back to Map.
  Future<List<Map<String, dynamic>>> readAllProductionOrders() async {
    final ents = await isar.productionOrderEntitys.where().findAll();
    return ents
        .map((e) => {
              'productionOrderId': e.productionOrderId,
              'billOfMaterialId': e.billOfMaterialId,
              'finishItemId': e.finishItemId,
              'saleOrderId': e.saleOrderId,
              'measureUnitId': e.measureUnitId,
              'contractId': e.contractId,
              'billMaterialName': e.billMaterialName,
              'finishItemName': e.finishItemName,
              'matrixCodeName': e.matrixCodeName,
              'itemMatrixId': e.itemMatrixId,
              'position': e.position,
              'positionScrape': e.positionScrape,
              'wmsScrapePositionId': e.wmsScrapePositionId,
              'inventoryWmsId': e.inventoryWmsId,
              'destinationInventoryListId': e.destinationInventoryListId,
              'scrapSaleInventoryId': e.scrapSaleInventoryId,
              'type': e.type,
              'orderNo': e.orderNo,
              'productionNo': e.productionNo,
              'orderStatusId': e.orderStatusId,
              'branchOrderNo': e.branchOrderNo,
              'modifyByOtherUser': e.modifyByOtherUser ?? false,
              'productionStartDate': e.productionStartDate,
              'productionFinishDate': e.productionFinishDate,
              'expirationDate': e.expirationDate,
              'plannedProductionQuantity': e.plannedProductionQuantity,
              'bomQuantity': e.bomQuantity,
              'manufacturedQuantity': e.manufacturedQuantity,
              'manufacturedScrapsQuantity': e.manufacturedScrapsQuantity,
              'qualityControlQuantity': e.qualityControlQuantity,
              'qualityControlNotPassQuantity':
                  e.qualityControlNotPassQuantity,
              'finishedProductionQuantity': e.finishedProductionQuantity,
              'multiplicationQuantity': e.multiplicationQuantity,
              'totalCost': e.totalCost,
              'totalCostWithTax': e.totalCostWithTax,
              'totalStandardCost': e.totalStandardCost,
              'lotNo': e.lotNo,
              'assemblyId': e.assemblyId,
              'description': e.description,
              'comments': e.comments,
              'employeeId': e.employeeId,
              'entityBranchId': e.entityBranchId,
              'branchId': e.branchId,
              'companyId': e.companyId,
              // Custom fields: decode JSON string back to Map
              'customFields':
                  e.customFields != null ? jsonDecode(e.customFields!) : {},
              'updatedBy': e.updatedBy,
              'createdBy': e.createdBy,
              'updatedOn': e.updatedOn?.toIso8601String(),
              'createdOn': e.createdOn?.toIso8601String(),
              'lastSyncedAt': e.lastSyncedAt?.toIso8601String(),
            })
        .toList();
  }

  /// Read a single production order by ID.
  Future<Map<String, dynamic>?> readProductionOrderById(
      String productionOrderId) async {
    final ent = await isar.productionOrderEntitys
        .where()
        .productionOrderIdEqualTo(productionOrderId)
        .findFirst();
    if (ent == null) return null;

    return {
      'productionOrderId': ent.productionOrderId,
      'billOfMaterialId': ent.billOfMaterialId,
      'finishItemId': ent.finishItemId,
      'saleOrderId': ent.saleOrderId,
      'measureUnitId': ent.measureUnitId,
      'contractId': ent.contractId,
      'billMaterialName': ent.billMaterialName,
      'finishItemName': ent.finishItemName,
      'matrixCodeName': ent.matrixCodeName,
      'itemMatrixId': ent.itemMatrixId,
      'position': ent.position,
      'positionScrape': ent.positionScrape,
      'wmsScrapePositionId': ent.wmsScrapePositionId,
      'inventoryWmsId': ent.inventoryWmsId,
      'destinationInventoryListId': ent.destinationInventoryListId,
      'scrapSaleInventoryId': ent.scrapSaleInventoryId,
      'type': ent.type,
      'orderNo': ent.orderNo,
      'productionNo': ent.productionNo,
      'orderStatusId': ent.orderStatusId,
      'branchOrderNo': ent.branchOrderNo,
      'modifyByOtherUser': ent.modifyByOtherUser ?? false,
      'productionStartDate': ent.productionStartDate,
      'productionFinishDate': ent.productionFinishDate,
      'expirationDate': ent.expirationDate,
      'plannedProductionQuantity': ent.plannedProductionQuantity,
      'bomQuantity': ent.bomQuantity,
      'manufacturedQuantity': ent.manufacturedQuantity,
      'manufacturedScrapsQuantity': ent.manufacturedScrapsQuantity,
      'qualityControlQuantity': ent.qualityControlQuantity,
      'qualityControlNotPassQuantity': ent.qualityControlNotPassQuantity,
      'finishedProductionQuantity': ent.finishedProductionQuantity,
      'multiplicationQuantity': ent.multiplicationQuantity,
      'totalCost': ent.totalCost,
      'totalCostWithTax': ent.totalCostWithTax,
      'totalStandardCost': ent.totalStandardCost,
      'lotNo': ent.lotNo,
      'assemblyId': ent.assemblyId,
      'description': ent.description,
      'comments': ent.comments,
      'employeeId': ent.employeeId,
      'entityBranchId': ent.entityBranchId,
      'branchId': ent.branchId,
      'companyId': ent.companyId,
      'customFields':
          ent.customFields != null ? jsonDecode(ent.customFields!) : {},
      'updatedBy': ent.updatedBy,
      'createdBy': ent.createdBy,
      'updatedOn': ent.updatedOn?.toIso8601String(),
      'createdOn': ent.createdOn?.toIso8601String(),
      'lastSyncedAt': ent.lastSyncedAt?.toIso8601String(),
    };
  }

  /// Clear all production orders from cache.
  Future<void> clearAllProductionOrders() async {
    await isar.writeTxn(() async {
      await isar.productionOrderEntitys.clear();
    });
  }
}
