import 'dart:convert';

import 'package:resturantpos/constants.dart';
import 'package:resturantpos/global/global_vars.dart';

import '../services/dio_services/dio_client.dart';
import '../services/dio_services/server_exceptions.dart';
import '../services/log_service.dart';

final DioClient dio = DioClient();

T _asJson<T>(dynamic data) {
  if (data is T) return data;
  if (data is String && data.isNotEmpty) return jsonDecode(data) as T;
  return data as T;
}

Future<void> saveLog(String level, String msg, Object e) =>
    LogService().log(level, msg, stackTrace: e.toString());

/// Quick helpers
Map<String, dynamic> q(Map<String, dynamic> m) =>
    m..removeWhere((k, v) => v == null);
dynamic body(dynamic mapOrList) => mapOrList; // for readability

class ModifiersRepository {
  Future<List<dynamic>> getAllModifiers() async {
    final url = '/modifiers/getAllByBranch?branchId=$branchId';
    try {
      final r = await dio.get(url);
      final result = _asJson<Map<String, dynamic>>(r.data);
      print(result);
      if (result['isSuccessful'] == true) {
        return result['data'] ?? [];
      }
      return [];
    } on ServerException catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    }
  }

  /// Load modifiers for a single item (by item id). Returns list with correct modifier_group_name for groups.
  Future<List<dynamic>> getModifiersByItemId(String? itemId) async {
    if (itemId == null || itemId.toString().trim().isEmpty) return [];
    const url = '/modifiers/GetModifiersByItemId';
    try {
      final r = await dio.get(url, queryParameters: q({'itemId': itemId.toString().trim()}));
      final result = _asJson<Map<String, dynamic>>(r.data);
      if (result['isSuccessful'] == true) {
        final data = result['data'];
        if (data is List) return List<dynamic>.from(data);
        return [];
      }
      return [];
    } on ServerException catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    }
  }

  Future<List<dynamic>> getAllModifierGroups() async {
    final url = '/modifier-group/getAllByBranch?branchId=$branchId';
    try {
      final r = await dio.get(url);
      final result = r.data;
      if (result['isSuccessful'] == true) {
        return result['data'] ?? [];
      }
      return[];
    } on ServerException catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    }
  }

  Future<Map<String, dynamic>> createModifier(Map body) async {
    print(body);
    const url = '/modifiers/create';
    try {
      final r = await dio.post(url, data: body);
      final result = r.data as Map<String, dynamic>;
      return result;
    } on ServerException catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }

  Future<Map<String, dynamic>> updateModifier(Map body) async {
    const url = '/modifiers/Update';
    try {
      final r = await dio.post(url, data: body);
      final result = r.data as Map<String, dynamic>;
      return result;
    } on ServerException catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }

  /// POST `/modifiers/Delete?modifierId=&employeeId=` (query params per API).
  Future<Map<String, dynamic>> removeModifier(dynamic modifierId) async {
    const url = '/modifiers/Delete';
    try {
      final r = await dio.post(
        url,
        queryParameters: q({
          'modifierId': modifierId,
          'employeeId': signedUser?.employeeId ?? nullId,
        }),
      );
      final result = r.data as Map<String, dynamic>;
      return result;
    } on ServerException catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }
}
