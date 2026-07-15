import 'package:dio/dio.dart';

import '../constants.dart';
import '../global/global_vars.dart';
import '../services/api_services.dart';
import '../services/dio_services/server_exceptions.dart';

// ---------------------------------------------------------------------------
// DTOs for the new table-operation endpoints
// ---------------------------------------------------------------------------

/// Response shape returned by CurrentTableState and MergedGroup.
class TableStateResult {
  final bool isSuccessful;
  final String message;
  final Map<String, dynamic>? data;

  const TableStateResult({
    required this.isSuccessful,
    required this.message,
    this.data,
  });

  factory TableStateResult.fromJson(Map<String, dynamic> json) =>
      TableStateResult(
        isSuccessful: json['isSuccessful'] as bool? ?? false,
        message: json['message']?.toString() ?? '',
        data: json['data'] is Map
            ? Map<String, dynamic>.from(json['data'] as Map)
            : null,
      );
}

/// Response shape for mutating table operations (FreeTable, MergeTables, etc.).
class TableOperationResult {
  final bool isSuccessful;
  final String message;
  final int statusCode;
  final List<String> affectedPositionIds;
  final List<String> affectedPositionEntryIds;

  const TableOperationResult({
    required this.isSuccessful,
    required this.message,
    required this.statusCode,
    this.affectedPositionIds = const [],
    this.affectedPositionEntryIds = const [],
  });

  factory TableOperationResult.fromJson(Map<String, dynamic> json) {
    List<String> _toStringList(dynamic v) {
      if (v is List) return v.map((e) => e.toString()).toList();
      return const [];
    }

    final data = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : <String, dynamic>{};

    return TableOperationResult(
      isSuccessful: json['isSuccessful'] as bool? ?? false,
      message: json['message']?.toString() ?? '',
      statusCode: json['statusCode'] as int? ?? 0,
      affectedPositionIds:
          _toStringList(data['affectedPositionIds']),
      affectedPositionEntryIds:
          _toStringList(data['affectedPositionEntryIds']),
    );
  }

  /// Convenience: a failed result with a custom message.
  factory TableOperationResult.failure(String message) =>
      TableOperationResult(
        isSuccessful: false,
        message: message,
        statusCode: 0,
      );
}

class TablesRepository {
  Future getCurrentTableEntries(String branchId, zoneId,
      lastUpdatedPositionEntryDate,
      {Options? options}) async {
    const url = '/position_entry/getCurrentTableEntries';
    try {
      final response = await dio.get(
        url,
        queryParameters: q({
          'branchId': branchId,
          'positionZoneId': zoneId,
          'fromDateTime': lastUpdatedPositionEntryDate,
        }),
        options: options,
      );
      final result = response.data;
      print(response.data);
      print("is the response data");
      if (result?["isSuccessful"] ?? false) {
        return result?["data"];
      } else {
        return null;
      }
    } on ServerException {
      // Dio layer already logged; just rethrow
      rethrow;
    } catch (error) {
      await saveLog('ERROR', 'GET $url', error);
      rethrow;
    }
  }

  Future getAllCurrentTableEntries(String branchId) async {
    const url = '/position_entry/getCurrentTableEntries';
    try {
      final response = await dio.get(
        url,
        queryParameters: q({
          'branchId': branchId,
        }),
      );
      final result = response.data;
      if (result?["isSuccessful"] ?? false) {
        return result?["data"] ?? [];
      } else {
        return [];
      }
    } on ServerException {
      // Dio layer already logged; just rethrow
      rethrow;
    } catch (error) {
      await saveLog('ERROR', 'GET $url', error);
      rethrow;
    }
  }

  Future resetTableEntries(String branchId) async {
    const url = '/position_entry/resetTableEntries';
    try {
      final response = await dio.post(
        url,
        queryParameters: q({
          'branchId': branchId,
        }),
      );
      return response.data;
    } on ServerException {
      // Dio layer already logged; just rethrow
      rethrow;
    } catch (error) {
      await saveLog('ERROR', 'POST $url', error);
      rethrow;
    }
  }

  Future<List<dynamic>> getAllPositions() async {
    const url = '/position/GetByDynamicFilter';
    try {
      return await fetchAllPaginated(url);
    } on ServerException {
      rethrow;
    }
  }

  Future getAllPositionTypes() async {
    String url = "/position/GetAllTypes";
    try {
      final response = await dio.get(
        url,
        queryParameters: q({'showPicture': true}),
      );
      print(response.statusCode);
      var result = (response.data);
      if (result?["isSuccessful"] ?? false) {
        return result?["data"] ?? [];
      } else {
        return [];
      }
    } on ServerException {
      rethrow;
    }
  }

  Future removePosition(positionId) async {
    print(" is removing the position");
    print(positionId);
    print(signedUser?.employeeId);
    const url = '/position/Delete';
    try {
      final response = await dio.post(
        url,
        queryParameters: q({
          'positionId': positionId,
          'employeeId': signedUser?.employeeId ?? nullId,
        }),
      );
      return response.data;
    } on ServerException {
      // Dio layer already logged; just rethrow
      rethrow;
    } catch (error) {
      await saveLog('ERROR', 'POST $url', error);
      rethrow;
    }
  }

  /// Add a new table/position.
  /// Expected payload keys: position_id, employeeId, companyId, branchId,
  /// guest_number, position_type_id, sort_number, position_zone_id, ...
  Future<dynamic> addPosition(Map<String, dynamic> position) async {
    print(position);
    const url = '/position/add';
    try {
      final r = await dio.post(url, data: body(position));
      return r.data;
    } catch (error) {
      await saveLog('ERROR', 'POST $url', error);
      rethrow;
    }
  }

  /// Update an existing table/position (same body shape as add).
  Future<dynamic> editPosition(Map<String, dynamic> position) async {
    const url = '/position/EditPosition';
    try {
      final r = await dio.post(url, data: body(position));
      return r.data;
    } catch (error) {
      await saveLog('ERROR', 'POST $url', error);
      rethrow;
    }
  }

  // -------------------------------------------------------------------------
  // New table-operation endpoints
  // -------------------------------------------------------------------------

  /// GET /position_entry/CurrentTableState?positionId=...
  ///
  /// Returns the live state of a single table (free / occupied / merged).
  Future<TableStateResult> getCurrentTableState(String positionId) async {
    const url = '/position_entry/CurrentTableState';
    try {
      final r = await dio.get(
        url,
        queryParameters: q({'positionId': positionId}),
      );
      final raw = r.data;
      if (raw is Map) {
        return TableStateResult.fromJson(Map<String, dynamic>.from(raw));
      }
      return const TableStateResult(
          isSuccessful: false, message: 'Unexpected response format');
    } on ServerException {
      rethrow;
    } catch (error) {
      await saveLog('ERROR', 'GET $url', error);
      rethrow;
    }
  }

  /// GET /position_entry/MergedGroup?positionId=...
  ///
  /// Returns the merged-group info for a table.
  /// When the table is not merged: isMerged=false, mergedPositionIds=[].
  Future<TableStateResult> getMergedGroup(String positionId) async {
    const url = '/position_entry/MergedGroup';
    try {
      final r = await dio.get(
        url,
        queryParameters: q({'positionId': positionId}),
      );
      final raw = r.data;
      if (raw is Map) {
        return TableStateResult.fromJson(Map<String, dynamic>.from(raw));
      }
      return const TableStateResult(
          isSuccessful: false, message: 'Unexpected response format');
    } on ServerException {
      rethrow;
    } catch (error) {
      await saveLog('ERROR', 'GET $url', error);
      rethrow;
    }
  }

  /// POST /position_entry/FreeTable
  ///
  /// Frees a table (or merged group) in a single call.
  /// Correctly handles both master and merged-source positionIds.
  Future<TableOperationResult> freeTable({
    required String positionId,
    required String employeeId,
    String? expectedUpdatedOn,
  }) async {
    const url = '/position_entry/FreeTable';
    try {
      final r = await dio.post(
        url,
        data: body({
          'positionId': positionId,
          'employeeId': employeeId,
          'branchId': branchId,
          if (expectedUpdatedOn != null) 'expectedUpdatedOn': expectedUpdatedOn,
        }),
      );
      final raw = r.data;
      if (raw is Map) {
        return TableOperationResult.fromJson(Map<String, dynamic>.from(raw));
      }
      return TableOperationResult.failure('Unexpected response format');
    } on ServerException {
      rethrow;
    } catch (error) {
      await saveLog('ERROR', 'POST $url', error);
      rethrow;
    }
  }

  /// POST /position_entry/MergeTables
  ///
  /// Merges [sourcePositionId] into [masterPositionId].
  Future<TableOperationResult> mergeTables({
    required String sourcePositionId,
    required String destinationPositionId,
    required String employeeId,
  }) async {
    const url = '/position_entry/MergeTables';
    try {
      final r = await dio.post(
        url,
        data: body({
          'sourcePositionId': sourcePositionId,
          'destinationPositionId': destinationPositionId,
          'employeeId': employeeId,
          'branchId': branchId,
        }),
      );
      final raw = r.data;
      if (raw is Map) {
        return TableOperationResult.fromJson(Map<String, dynamic>.from(raw));
      }
      return TableOperationResult.failure('Unexpected response format');
    } on ServerException catch (e) {
      if (e.statusCode == 409) return TableOperationResult.failure(e.message);
      rethrow;
    } catch (error) {
      await saveLog('ERROR', 'POST $url', error);
      rethrow;
    }
  }

  Future<TableOperationResult> moveGuest({
    required String sourcePositionId,
    required String destinationPositionId,
    required String employeeId,
  }) async {
    const url = '/position_entry/MoveGuest';
    try {
      final r = await dio.post(
        url,
        data: body({
          'sourcePositionId': sourcePositionId,
          'destinationPositionId': destinationPositionId,
          'employeeId': employeeId,
          'branchId': branchId,
        }),
      );
      final raw = r.data;
      if (raw is Map) {
        return TableOperationResult.fromJson(Map<String, dynamic>.from(raw));
      }
      return TableOperationResult.failure('Unexpected response format');
    } on ServerException catch (e) {
      if (e.statusCode == 409) return TableOperationResult.failure(e.message);
      rethrow;
    } catch (error) {
      await saveLog('ERROR', 'POST $url', error);
      rethrow;
    }
  }

  Future<TableOperationResult> changeTable({
    required String sourcePositionId,
    required String destinationPositionId,
    required String employeeId,
  }) async {
    const url = '/position_entry/ChangeTable';
    try {
      final r = await dio.post(
        url,
        data: body({
          'sourcePositionId': sourcePositionId,
          'destinationPositionId': destinationPositionId,
          'employeeId': employeeId,
          'branchId': branchId,
        }),
      );
      final raw = r.data;
      if (raw is Map) {
        return TableOperationResult.fromJson(Map<String, dynamic>.from(raw));
      }
      return TableOperationResult.failure('Unexpected response format');
    } on ServerException catch (e) {
      if (e.statusCode == 409) return TableOperationResult.failure(e.message);
      rethrow;
    } catch (error) {
      await saveLog('ERROR', 'POST $url', error);
      rethrow;
    }
  }

  /// POST /position_entry/SetWaiter
  ///
  /// Assigns or changes the waiter on an active table session.
  Future<TableOperationResult> setWaiter({
    required String positionId,
    required String employeeId,
  }) async {
    const url = '/position_entry/SetWaiter';
    try {
      final r = await dio.post(
        url,
        data: body({
          'positionId': positionId,
          'employeeId': employeeId,
          'branchId': branchId,
        }),
      );
      final raw = r.data;
      if (raw is Map) {
        return TableOperationResult.fromJson(Map<String, dynamic>.from(raw));
      }
      return TableOperationResult.failure('Unexpected response format');
    } on ServerException {
      rethrow;
    } catch (error) {
      await saveLog('ERROR', 'POST $url', error);
      rethrow;
    }
  }
}
