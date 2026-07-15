import '../global/global_vars.dart';
import '../services/api_services.dart';
import '../services/dio_services/server_exceptions.dart';

/// REST client for `/route/*` (Swagger: RouteRouter).
class RouteRepository {
  Future<List<dynamic>> getAll() async {
    const url = '/route/GetAll';
    try {
      final r = await dio.get(url);
      final m = r.data;
      return m is Map && m['isSuccessful'] == true
          ? (m['data'] as List? ?? [])
          : <dynamic>[];
    } on ServerException catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    }
  }

  Future<List<dynamic>> getAllByBranch({String? branchIdValue}) async {
    const url = '/route/GetAllByBranch';
    final b =
        (branchIdValue ?? signedBranch?['branchId'] ?? branchId).toString();
    try {
      final r = await dio.get(url, queryParameters: q({'branchId': b}));
      final m = r.data;
      return m is Map && m['isSuccessful'] == true
          ? (m['data'] as List? ?? [])
          : <dynamic>[];
    } on ServerException catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> getById(String id) async {
    const url = '/route/GetById';
    try {
      final r = await dio.get(url, queryParameters: q({'id': id}));
      final m = r.data;
      if (m is Map && m['isSuccessful'] == true) {
        final d = m['data'];
        return d is Map ? d.cast<String, dynamic>() : null;
      }
      return null;
    } on ServerException catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    }
  }

  /// Same contract as [DriverRepository.getByDynamicFilter].
  Future<List<dynamic>> getByDynamicFilter({
    required List<Map<String, dynamic>> conditions,
    int offSet = 0,
  }) async {
    const url = '/route/GetByDynamicFilter';
    try {
      final r = await dio.post(
        url,
        queryParameters: q({'offSet': offSet}),
        data: body({'conditions': conditions}),
      );
      final m = r.data;
      return m is Map && m['isSuccessful'] == true
          ? (m['data'] as List? ?? [])
          : <dynamic>[];
    } on ServerException catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }

  Future<Map<String, dynamic>> add(Map<String, dynamic> route) async {
    const url = '/route/Add';
    try {
      final r = await dio.post(url, data: body(route));
      return (r.data as Map).cast<String, dynamic>();
    } on ServerException catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }

  Future<Map<String, dynamic>> update(Map<String, dynamic> route) async {
    const url = '/route/Update';
    try {
      final r = await dio.put(url, data: body(route));
      return (r.data as Map).cast<String, dynamic>();
    } on ServerException catch (e) {
      await saveLog('ERROR', 'PUT $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'PUT $url', e);
      rethrow;
    }
  }

  Future<Map<String, dynamic>> delete(String routesId) async {
    const url = '/route';
    try {
      final r = await dio.delete(
        url,
        data: body({
          'id': routesId,
          'routesId': routesId,
        }),
      );
      return (r.data as Map).cast<String, dynamic>();
    } on ServerException catch (e) {
      await saveLog('ERROR', 'DELETE $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'DELETE $url', e);
      rethrow;
    }
  }
}
