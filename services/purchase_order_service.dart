import '../constants.dart';
import '../global/global_vars.dart';
import '../services/api_services.dart';
import '../services/dio_services/server_exceptions.dart';
import '../services/log_service.dart';

/// Purchase Order API (`/purchase-order/*`). Returns decoded response maps.
class PurchaseOrderService {
  static String _companyIdFromPo(Map<String, dynamic> po) {
    final v = po['createdCompanyId'] ??
        po['created_company_id'] ??
        po['companyId'] ??
        po['company_id'] ??
        signedBranch?['companyId'];
    final s = v?.toString().trim() ?? '';
    return s.isEmpty ? nullId : s;
  }

  static num _parseNum(dynamic v) {
    if (v == null) return 0;
    if (v is num) return v;
    return num.tryParse(v.toString()) ?? 0;
  }

  /// Builds one [lineDetails] entry for MoveToWarehouse payloads.
  static Map<String, dynamic> lineDetailForMove(Map<String, dynamic> line) {
    final lineId = (line['purchaseOrderLineId'] ??
            line['purchase_order_line_id'] ??
            line['lineId'] ??
            line['line_id'])
        ?.toString();

    final wmsRaw = line['wmsPositions'] ?? line['wms_positions'];
    List<Map<String, dynamic>> wmsPositions;
    if (wmsRaw is List && wmsRaw.isNotEmpty) {
      wmsPositions = wmsRaw.map((e) {
        if (e is! Map) {
          return <String, dynamic>{
            'position': '',
            'wmsPositionId': nullId,
            'quantity': 0,
          };
        }
        final m = Map<String, dynamic>.from(e);
        return <String, dynamic>{
          'position': (m['position'] ?? '').toString(),
          'wmsPositionId':
              (m['wmsPositionId'] ?? m['wms_position_id'] ?? nullId).toString(),
          'quantity': _parseNum(m['quantity']),
        };
      }).toList();
    } else {
      wmsPositions = [
        <String, dynamic>{
          'position':
              (line['position'] ?? line['wmsPosition'] ?? line['wms_position'] ?? '')
                  .toString(),
          'wmsPositionId': (line['wmsPositionId'] ??
                  line['wms_position_id'] ??
                  line['inventoryWmsId'] ??
                  line['inventory_wms_id'] ??
                  nullId)
              .toString(),
          'quantity': _parseNum(line['quantity']),
        },
      ];
    }

    return <String, dynamic>{
      'purchaseOrderLineId': lineId,
      'wmsPositions': wmsPositions,
    };
  }

  static Map<String, dynamic> buildMoveBody(
    Map<String, dynamic> po,
    List<dynamic> lines,
  ) {
    final bid = (po['branchId'] ?? po['branch_id'] ?? signedBranch?['branchId'])
        ?.toString();
    final details = <Map<String, dynamic>>[];
    for (final raw in lines) {
      if (raw is Map) {
        details.add(lineDetailForMove(Map<String, dynamic>.from(raw)));
      }
    }
    return <String, dynamic>{
      'purchaseOrderId': (po['purchaseOrderId'] ?? po['purchase_order_id'])
          ?.toString(),
      'employeeId': signedUser?.employeeId ?? nullId,
      'branchId': bid ?? nullId,
      'companyId': _companyIdFromPo(po),
      'lineDetails': details,
    };
  }

  static Map<String, dynamic> buildMoveLineBody(
    Map<String, dynamic> po,
    Map<String, dynamic> line,
  ) {
    return buildMoveBody(po, [line]);
  }

  Future<Map<String, dynamic>> getByBranch({
    required String branchId,
    String? fromDateTime,
    int offSet = 0,
    bool showLines = true,
  }) async {
    const url = '/purchase-order/GetByBranch';
    try {
      final r = await dio.get(
        url,
        queryParameters: q({
          'branchId': branchId,
          'fromDateTime': fromDateTime,
          'offSet': offSet,
          'showLines': showLines,
        }),
      );
      return (r.data as Map).cast<String, dynamic>();
    } on ServerException catch (e) {
      await LogService().log('ERROR', 'GET $url', stackTrace: e.toString());
      rethrow;
    } catch (e) {
      await LogService().log('ERROR', 'GET $url', stackTrace: e.toString());
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getById(String purchaseOrderId) async {
    const url = '/purchase-order/GetById';
    try {
      final r = await dio.get(
        url,
        queryParameters: q({'purchaseOrderId': purchaseOrderId}),
      );
      return (r.data as Map).cast<String, dynamic>();
    } on ServerException catch (e) {
      await LogService().log('ERROR', 'GET $url', stackTrace: e.toString());
      rethrow;
    } catch (e) {
      await LogService().log('ERROR', 'GET $url', stackTrace: e.toString());
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getAll({int offSet = 0}) async {
    const url = '/purchase-order/GetAll';
    try {
      final r = await dio.get(url, queryParameters: q({'offSet': offSet}));
      return (r.data as Map).cast<String, dynamic>();
    } on ServerException catch (e) {
      await LogService().log('ERROR', 'GET $url', stackTrace: e.toString());
      rethrow;
    } catch (e) {
      await LogService().log('ERROR', 'GET $url', stackTrace: e.toString());
      rethrow;
    }
  }

  Future<Map<String, dynamic>> create(Map<String, dynamic> payload) async {
    const url = '/purchase-order/Create';
    try {
      final r = await dio.post(url, data: body(payload));
      return (r.data as Map).cast<String, dynamic>();
    } on ServerException catch (e) {
      await LogService().log('ERROR', 'POST $url', stackTrace: e.toString());
      rethrow;
    } catch (e) {
      await LogService().log('ERROR', 'POST $url', stackTrace: e.toString());
      rethrow;
    }
  }

  Future<Map<String, dynamic>> update(Map<String, dynamic> bodyMap) async {
    const url = '/purchase-order/Update';
    try {
      final r = await dio.post(url, data: body(bodyMap));
      return (r.data as Map).cast<String, dynamic>();
    } on ServerException catch (e) {
      await LogService().log('ERROR', 'POST $url', stackTrace: e.toString());
      rethrow;
    } catch (e) {
      await LogService().log('ERROR', 'POST $url', stackTrace: e.toString());
      rethrow;
    }
  }

  Future<Map<String, dynamic>> addFlatLine(Map<String, dynamic> line) async {
    const url = '/purchase-order/AddFlatLine';
    try {
      final r = await dio.post(url, data: body(line));
      return (r.data as Map).cast<String, dynamic>();
    } on ServerException catch (e) {
      await LogService().log('ERROR', 'POST $url', stackTrace: e.toString());
      rethrow;
    } catch (e) {
      await LogService().log('ERROR', 'POST $url', stackTrace: e.toString());
      rethrow;
    }
  }

  Future<Map<String, dynamic>> updateExistingLine(
      Map<String, dynamic> line) async {
    const url = '/purchase-order/UpdateExistingItemToPurchaseOrder';
    try {
      final r = await dio.post(url, data: body(line));
      return (r.data as Map).cast<String, dynamic>();
    } on ServerException catch (e) {
      await LogService().log('ERROR', 'POST $url', stackTrace: e.toString());
      rethrow;
    } catch (e) {
      await LogService().log('ERROR', 'POST $url', stackTrace: e.toString());
      rethrow;
    }
  }

  Future<Map<String, dynamic>> addNewItem(Map<String, dynamic> line) async {
    const url = '/purchase-order/AddNewItemToPurchaseOrder';
    try {
      final r = await dio.post(url, data: body(line));
      return (r.data as Map).cast<String, dynamic>();
    } on ServerException catch (e) {
      await LogService().log('ERROR', 'POST $url', stackTrace: e.toString());
      rethrow;
    } catch (e) {
      await LogService().log('ERROR', 'POST $url', stackTrace: e.toString());
      rethrow;
    }
  }

  Future<Map<String, dynamic>> removeLine({
    required String purchaseOrderId,
    required String purchaseOrderLineId,
  }) async {
    const url = '/purchase-order/RemoveItemFromPO';
    try {
      final r = await dio.post(
        url,
        data: body({
          'purchaseOrderId': purchaseOrderId,
          'purchaseOrderLineId': purchaseOrderLineId,
        }),
      );
      return (r.data as Map).cast<String, dynamic>();
    } on ServerException catch (e) {
      await LogService().log('ERROR', 'POST $url', stackTrace: e.toString());
      rethrow;
    } catch (e) {
      await LogService().log('ERROR', 'POST $url', stackTrace: e.toString());
      rethrow;
    }
  }

  Future<Map<String, dynamic>> addDiscount({
    required String purchaseOrderId,
    required num discount,
  }) async {
    const url = '/purchase-order/AddDiscount';
    try {
      final r = await dio.post(
        url,
        queryParameters: q({
          'purchaseOrderId': purchaseOrderId,
          'discount': discount,
        }),
      );
      return (r.data as Map).cast<String, dynamic>();
    } on ServerException catch (e) {
      await LogService().log('ERROR', 'POST $url', stackTrace: e.toString());
      rethrow;
    } catch (e) {
      await LogService().log('ERROR', 'POST $url', stackTrace: e.toString());
      rethrow;
    }
  }

  Future<Map<String, dynamic>> moveToWarehouse(
      Map<String, dynamic> bodyMap) async {
    const url = '/purchase-order/MoveToWarehouse';
    try {
      final r = await dio.post(url, data: body(bodyMap));
      return (r.data as Map).cast<String, dynamic>();
    } on ServerException catch (e) {
      await LogService().log('ERROR', 'POST $url', stackTrace: e.toString());
      rethrow;
    } catch (e) {
      await LogService().log('ERROR', 'POST $url', stackTrace: e.toString());
      rethrow;
    }
  }

  Future<Map<String, dynamic>> moveLineToWarehouse(
      Map<String, dynamic> bodyMap) async {
    const url = '/purchase-order/MoveOrderLineToWarehouse';
    try {
      final r = await dio.post(url, data: body(bodyMap));
      return (r.data as Map).cast<String, dynamic>();
    } on ServerException catch (e) {
      await LogService().log('ERROR', 'POST $url', stackTrace: e.toString());
      rethrow;
    } catch (e) {
      await LogService().log('ERROR', 'POST $url', stackTrace: e.toString());
      rethrow;
    }
  }

  Future<Map<String, dynamic>> acceptOrder({
    required String purchaseOrderId,
    required String employeeId,
  }) async {
    const url = '/purchase-order/SetPurchaseOrderAsAccepted';
    try {
      final r = await dio.post(
        url,
        queryParameters: q({
          'purchaseOrderId': purchaseOrderId,
          'employeeId': employeeId,
        }),
      );
      return (r.data as Map).cast<String, dynamic>();
    } on ServerException catch (e) {
      await LogService().log('ERROR', 'POST $url', stackTrace: e.toString());
      rethrow;
    } catch (e) {
      await LogService().log('ERROR', 'POST $url', stackTrace: e.toString());
      rethrow;
    }
  }

  Future<Map<String, dynamic>> acceptLine({
    required String purchaseOrderLineId,
    required String employeeId,
  }) async {
    const url = '/purchase-order/SetPurchaseOrderLineAsAccepted';
    try {
      final r = await dio.post(
        url,
        queryParameters: q({
          'purchaseOrderLineId': purchaseOrderLineId,
          'employeeId': employeeId,
        }),
      );
      return (r.data as Map).cast<String, dynamic>();
    } on ServerException catch (e) {
      await LogService().log('ERROR', 'POST $url', stackTrace: e.toString());
      rethrow;
    } catch (e) {
      await LogService().log('ERROR', 'POST $url', stackTrace: e.toString());
      rethrow;
    }
  }

  Future<Map<String, dynamic>> cancelOrder({
    required String purchaseOrderId,
    required String employeeId,
  }) async {
    const url = '/purchase-order/CancelPurchaseOrder';
    try {
      final r = await dio.post(
        url,
        queryParameters: q({
          'purchaseOrderId': purchaseOrderId,
          'employeeId': employeeId,
        }),
      );
      return (r.data as Map).cast<String, dynamic>();
    } on ServerException catch (e) {
      await LogService().log('ERROR', 'POST $url', stackTrace: e.toString());
      rethrow;
    } catch (e) {
      await LogService().log('ERROR', 'POST $url', stackTrace: e.toString());
      rethrow;
    }
  }

  Future<Map<String, dynamic>> deletePO(String purchaseOrderId) async {
    const url = '/purchase-order/DeletePO';
    try {
      final r = await dio.delete(
        url,
        queryParameters: q({'purchaseOrderId': purchaseOrderId}),
      );
      return (r.data as Map).cast<String, dynamic>();
    } on ServerException catch (e) {
      await LogService().log('ERROR', 'DELETE $url', stackTrace: e.toString());
      rethrow;
    } catch (e) {
      await LogService().log('ERROR', 'DELETE $url', stackTrace: e.toString());
      rethrow;
    }
  }

  /// GET `/items/GetItemsByBarcode?barcode=&showPicture=true` — first item in `data`.
  Future<Map<String, dynamic>?> getItemByBarcode(String barcode) async {
    const url = '/items/GetItemsByBarcode';
    try {
      final r = await dio.get(
        url,
        queryParameters: q({
          'barcode': barcode,
          'showPicture': true,
        }),
      );
      final raw = r.data;
      if (raw is List && raw.isNotEmpty) {
        final first = raw.first;
        if (first is Map) return Map<String, dynamic>.from(first);
        return null;
      }
      if (raw is Map) {
        final m = Map<String, dynamic>.from(raw);
        if (m['isSuccessful'] == true && m['data'] != null) {
          final d = m['data'];
          if (d is List && d.isNotEmpty) {
            final first = d.first;
            if (first is Map) return Map<String, dynamic>.from(first);
          }
          if (d is Map) return Map<String, dynamic>.from(d);
        }
        if (m.isNotEmpty && m['item_id'] != null) return m;
      }
      return null;
    } on ServerException catch (e) {
      await LogService().log('ERROR', 'GET $url', stackTrace: e.toString());
      rethrow;
    } catch (e) {
      await LogService().log('ERROR', 'GET $url', stackTrace: e.toString());
      rethrow;
    }
  }
}
