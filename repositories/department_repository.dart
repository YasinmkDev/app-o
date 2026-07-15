import '../global/global_vars.dart';
import '../services/api_services.dart';
import '../services/dio_services/server_exceptions.dart';

/// REST client for `/department/*` (Swagger: DepartmentRouter).
class DepartmentRepository {
  Future<List<dynamic>> getAll() async {
    const url = '/department/GetAll';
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
    const url = '/department/GetAllByBranch';
    final b =
        (branchIdValue ?? signedBranch?['branchId'] ?? branchId).toString();
    try {
      final r = await dio.get(url, queryParameters: q({'branchId': b}));
      final m = r.data;
      print(m);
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
    const url = '/department/GetById';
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

  Future<List<dynamic>> getByDynamicFilter({
    required List<Map<String, dynamic>> conditions,
    int offSet = 0,
  }) async {
    final url = '/department/GetByDynamicFilter/$offSet';
    try {
      final r = await dio.post(
        url,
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

  Future<Map<String, dynamic>> create(Map<String, dynamic> department) async {
    const url = '/department/Create';
    try {
      final r = await dio.post(url, data: body(department));
      return (r.data as Map).cast<String, dynamic>();
    } on ServerException catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }

  Future<Map<String, dynamic>> update(Map<String, dynamic> department) async {
    const url = '/department/Update';
    try {
      final r = await dio.post(url, data: body(department));
      return (r.data as Map).cast<String, dynamic>();
    } on ServerException catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }

  Future<Map<String, dynamic>> delete(String departmentId) async {
    const url = '/department';
    try {
      final r = await dio.delete(
        url,
        data: body({
          'id': departmentId,
          'departmentId': departmentId,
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
