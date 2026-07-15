import '../global/global_vars.dart';
import '../services/api_services.dart';
import '../services/dio_services/server_exceptions.dart';

/// REST client for `/supplier/*` (Swagger: SupplierRouter). Does not include `SaveSuppliers`.
class SupplierRepository {
  Future<List<dynamic>> getAll() async {
    const url = '/supplier/GetAll';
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
    const url = '/supplier/GetAllByBranch';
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
    const url = '/supplier/GetById';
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
    const url = '/supplier/GetByDynamicFilter';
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

  Future<Map<String, dynamic>> create(Map<String, dynamic> supplier) async {
    const url = '/supplier/Create';
    try {
      final r = await dio.post(url, data: body(supplier));
      return (r.data as Map).cast<String, dynamic>();
    } on ServerException catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }

  Future<Map<String, dynamic>> update(Map<String, dynamic> supplier) async {
    const url = '/supplier/Update';
    try {
      final r = await dio.post(url, data: body(supplier));
      return (r.data as Map).cast<String, dynamic>();
    } on ServerException catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }

  /// Swagger: `POST /supplier/Delete` with required query param `id` (UUID).
  Future<Map<String, dynamic>> delete(String contactId) async {
    const url = '/supplier/Delete';
    try {
      final r = await dio.post(
        url,
        queryParameters: q({'id': contactId}),
      );
      return (r.data as Map).cast<String, dynamic>();
    } on ServerException catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }
}
