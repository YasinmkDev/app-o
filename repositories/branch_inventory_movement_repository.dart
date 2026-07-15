import 'dart:convert';

import 'package:dio/dio.dart';

import '../constants.dart';
import '../services/api_services.dart';
import '../services/dio_services/server_exceptions.dart';
import '../services/log_service.dart';

/// Dio API for inventory movements (`/inventory_movement/*`) and branch transfers (`/branch-inventory/*`).
class BranchInventoryMovementRepository {
  static String? movementId(Map<String, dynamic> m) {
    final id = (m['inventoryMovementId'] ??
            m['inventory_movement_id'] ??
            m['movementId'] ??
            m['movement_id'])
        ?.toString()
        .trim();
    if (id == null || id.isEmpty || id == nullId) return null;
    return id;
  }

  /// `TransferToBranch` / `TransferFromBranch` expect [movementOrderId] — same as movement id from API.
  static String movementOrderIdForTransfer(Map<String, dynamic> m) =>
      movementId(m) ?? '';

  /// Resolves server line id for [lineDetails] / branch transfer APIs.
  static String? movementLineIdOf(Map<String, dynamic> line) {
    const keys = [
      'lineId',
      'LineId',
      'inventoryMovementLineId',
      'inventory_movement_line_id',
      'inventory_movement_lines_id',
      'inventoryMovementLinesId',
      'inventoryMovementLinesID',
      'line_id',
    ];
    for (final k in keys) {
      final v = line[k]?.toString().trim();
      if (v != null && v.isNotEmpty && v != nullId) return v;
    }
    return null;
  }

  /// One entry for `lineDetails` in transfer payloads (`TransferToBranch` / `TransferFromBranch`).
  static Map<String, dynamic> lineDetailFromMovementLine(
      Map<String, dynamic> line) {
    final lineId = movementLineIdOf(line);

    return <String, dynamic>{
      'lineId': lineId ?? nullId,
      'wmsPosition':
          (line['wmsPosition'] ?? line['wms_position'] ?? line['position'] ?? '')
              .toString(),
      'wmsPositionId': (line['wmsPositionId'] ??
              line['wms_position_id'] ??
              line['inventoryWmsId'] ??
              line['inventory_wms_id'] ??
              nullId)
          .toString(),
      'serial': (line['serial'] ?? line['serialNo'] ?? line['serial_no'] ?? '')
          .toString(),
    };
  }

  /// Unwraps snake_case / nested `item` shapes from GetLines / EF payloads.
  static Map<String, dynamic> normalizeMovementLineMap(
      Map<String, dynamic> m) {
    final out = Map<String, dynamic>.from(m);
    bool scalarNonEmpty(dynamic v) {
      if (v == null) return false;
      if (v is Map) return false;
      final s = v.toString().trim();
      return s.isNotEmpty && s != nullId;
    }

    void setIfMissing(String target, List<String> keys) {
      if (scalarNonEmpty(out[target])) return;
      for (final k in keys) {
        final v = out[k];
        if (scalarNonEmpty(v)) {
          out[target] = v;
          return;
        }
      }
    }

    setIfMissing('itemId', ['itemId', 'item_id', 'r_item_id', 'r_Item_id']);
    setIfMissing('itemName', ['itemName', 'item_name', 'name']);

    for (final nestedKey in ['item', 'Item', 'r_item']) {
      final n = m[nestedKey];
      if (n is! Map) continue;
      final nm = Map<String, dynamic>.from(n);
      if (!scalarNonEmpty(out['itemId'])) {
        final id = nm['itemId'] ?? nm['item_id'] ?? nm['id'];
        if (scalarNonEmpty(id)) out['itemId'] = id;
      }
      if (!scalarNonEmpty(out['itemName'])) {
        final name = nm['name'] ??
            nm['itemName'] ??
            nm['item_name'] ??
            nm['description'];
        if (scalarNonEmpty(name)) out['itemName'] = name;
      }
    }
    return out;
  }

  static List<Map<String, dynamic>> lineMapsFromDynamic(dynamic raw) {
    if (raw is! List) return [];
    return raw
        .whereType<Map>()
        .map((e) => normalizeMovementLineMap(Map<String, dynamic>.from(e)))
        .toList();
  }

  /// Lines embedded on movement, or empty if not loaded.
  static List<Map<String, dynamic>> linesFromMovement(
      Map<String, dynamic> movement) {
    final raw = movement['lines'] ??
        movement['lineDetails'] ??
        movement['line_details'];
    return lineMapsFromDynamic(raw);
  }

  /// Parses `data` (or root) of a GetLines / movement payload into line maps.
  static List<Map<String, dynamic>> linesPayloadToList(dynamic root) {
    if (root is List) return lineMapsFromDynamic(root);
    if (root is! Map) return [];
    final m = Map<String, dynamic>.from(root);
    final data = m['data'];
    if (data is List) return lineMapsFromDynamic(data);
    if (data is Map) {
      final dm = Map<String, dynamic>.from(data);
      for (final k in [
        'lines',
        'lineDetails',
        'line_details',
        'data',
        'items',
        'Items',
        'result',
        'value',
      ]) {
        final parsed = lineMapsFromDynamic(dm[k]);
        if (parsed.isNotEmpty) return parsed;
      }
    }
    for (final k in ['lines', 'lineDetails', 'line_details']) {
      final parsed = lineMapsFromDynamic(m[k]);
      if (parsed.isNotEmpty) return parsed;
    }
    return [];
  }

  /// Loads lines from `GET /inventory_movement/GetLines` when movement payload
  /// has no embedded lines.
  Future<List<Map<String, dynamic>>> fetchLinesForMovement(
      String movementId) async {
    if (movementId.isEmpty) return [];
    try {
      final res = await getLines(movementId);
      if (res['isSuccessful'] != true) {
        final msg = res['message']?.toString().trim();
        if (msg != null && msg.isNotEmpty) throw Exception(msg);
        return [];
      }
      final list = linesPayloadToList(res);
      return list;
    } catch (e) {
      await LogService()
          .log('ERROR', 'GetLines', stackTrace: e.toString());
      rethrow;
    }
  }

  static Map<String, dynamic> buildTransferToBranchBody({
    required String movementOrderId,
    required String employeeId,
    required bool updateQtySendBack,
    required List<dynamic> lines,
  }) {
    final details = <Map<String, dynamic>>[];
    for (final raw in lines) {
      if (raw is Map) {
        details.add(lineDetailFromMovementLine(Map<String, dynamic>.from(raw)));
      }
    }
    return <String, dynamic>{
      'movementOrderId': movementOrderId,
      'employeeId': employeeId,
      'updateQtySendBack': updateQtySendBack,
      'lineDetails': details,
    };
  }

  static Map<String, dynamic> buildTransferFromBranchBody({
    required String movementOrderId,
    required String employeeId,
    required List<dynamic> lines,
  }) {
    final details = <Map<String, dynamic>>[];
    for (final raw in lines) {
      if (raw is Map) {
        details.add(lineDetailFromMovementLine(Map<String, dynamic>.from(raw)));
      }
    }
    return <String, dynamic>{
      'movementOrderId': movementOrderId,
      'employeeId': employeeId,
      'lineDetails': details,
    };
  }

  Future<Map<String, dynamic>> getAllByBranch({
    required String branchId,
  }) async {
    const url = '/inventory_movement/GetAllByBranch';
    try {
      final r = await dio.get(
        url,
        queryParameters: q({
          'branchId': branchId,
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

  Future<Map<String, dynamic>> getById(String inventoryMovementId) async {
    const url = '/inventory_movement/GetById';
    try {
      final r = await dio.get(
        url,
        queryParameters: q({'inventoryMovementId': inventoryMovementId}),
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

  /// Swagger: `GET /inventory_movement/GetLines?movementId=` (uuid).
  ///
  /// Uses [DioClient.raw] so a **500** response with a JSON body where
  /// `isSuccessful == true` (misconfigured gateway) can still be parsed.
  Future<Map<String, dynamic>> getLines(String movementId) async {
    const url = '/inventory_movement/GetLines';
    Map<String, dynamic>? mapFromResponseData(dynamic raw) {
      if (raw is Map) {
        final m = Map<String, dynamic>.from(raw);
        if (m['isSuccessful'] == true) return m;
      }
      if (raw is String && raw.trim().isNotEmpty) {
        try {
          final decoded = jsonDecode(raw);
          if (decoded is Map) {
            final m = Map<String, dynamic>.from(decoded);
            if (m['isSuccessful'] == true) return m;
          }
        } catch (_) {}
      }
      return null;
    }

    try {
      final r = await dio.raw.get(
        url,
        queryParameters: q({'movementId': movementId}),
      );
      final ok = mapFromResponseData(r.data);
      if (ok != null) return ok;
      if (r.data is Map) return Map<String, dynamic>.from(r.data as Map);
      throw StateError('GetLines: unexpected response shape');
    } on DioException catch (e) {
      final recovered = mapFromResponseData(e.response?.data);
      if (recovered != null) return recovered;
      await LogService()
          .log('ERROR', 'GET $url', stackTrace: e.toString());
      throw ServerException(e);
    } catch (e) {
      if (e is ServerException) rethrow;
      await LogService().log('ERROR', 'GET $url', stackTrace: e.toString());
      rethrow;
    }
  }

  Future<Map<String, dynamic>> create(Map<String, dynamic> payload) async {
    const url = '/inventory_movement/Create';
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

  Future<Map<String, dynamic>> update(Map<String, dynamic> payload) async {
    const url = '/inventory_movement/Update';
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

  /// Payload for `POST /inventory_movement/Addline` (snake_case keys per API).
  static Map<String, dynamic> buildAddLineBody({
    required String inventoryMovementId,
    required int orderStatusId,
    required String itemName,
    required String itemBarcode,
    required String itemId,
    required String sku,
    required double price,
    required double priceWithTax,
    required String matrixCode,
    required String rItemMatrixId,
    required String matrixCodeName,
    required String lotNO,
    required String comments,
    required String reasonQuantityNotArrived,
    required double actualQuantity,
  }) {
    final tax = priceWithTax - price;
    return <String, dynamic>{
      'inventory_movement_id': inventoryMovementId,
      'item_name': itemName,
      'item_barcode': itemBarcode,
      'item_id': itemId,
      'sku': sku,
      'price': price,
      'pricewTax': priceWithTax,
      'tax': tax < 0 ? 0.0 : tax,
      'matrixCode': matrixCode,
      'r_item_matrix_id': rItemMatrixId,
      'matrixCodeName': matrixCodeName,
      'lotNO': lotNO,
      'comments': comments,
      'reason_quantity_not_arrived': reasonQuantityNotArrived,
      'actual_quantity': actualQuantity,
      'order_status_id': orderStatusId,
    };
  }

  Future<Map<String, dynamic>> addLine(Map<String, dynamic> line) async {
    const url = '/inventory_movement/Addline';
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

  Future<Map<String, dynamic>> addItemToBranchTransfer(
      Map<String, dynamic> payload) async {
    const url = '/branch-inventory/AddItemToBranchTransfer';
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

  Future<Map<String, dynamic>> requestBranchTransfer(
      Map<String, dynamic> payload) async {
    const url = '/branch-inventory/RequestBranchTransfer';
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

  Future<Map<String, dynamic>> acceptBranchTransfer(
      Map<String, dynamic> payload) async {
    const url = '/branch-inventory/AcceptBranchTransfer';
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

  Future<Map<String, dynamic>> transferToBranch(
      Map<String, dynamic> payload) async {
    const url = '/branch-inventory/TransferToBranch';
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

  Future<Map<String, dynamic>> transferFromBranch(
      Map<String, dynamic> payload) async {
    const url = '/branch-inventory/TransferFromBranch';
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
}
