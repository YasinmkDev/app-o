import 'dart:convert';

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

class TaxMeasureRepository {
  Future<List<dynamic>> getAllTaxes() async {
    const url = '/tax/GetAll';
    try {
      final r = await dio.get(url);
      final result = _asJson<Map<String, dynamic>>(r.data);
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

  Future<List<dynamic>> getAllMeasures() async {
    const url = '/measure/GetAll/0';
    try {
      final r = await dio.get(url);
      final result = (r.data);

      return result;
    } on ServerException catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    }
  }
}
