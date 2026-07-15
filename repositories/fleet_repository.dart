import '../global/global_vars.dart';
import '../services/api_services.dart';
import '../services/dio_services/server_exceptions.dart';

/// REST client for `/fleet/*` (Swagger: FleetRouter).
class FleetRepository {
  Future<List<dynamic>> getAll() async {
    const url = '/fleet/GetAll';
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
    const url = '/fleet/GetAllByBranch';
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
    const url = '/fleet/GetById';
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

  Future<List<dynamic>> getByDriver(String driverId) async {
    const url = '/fleet/GetByDriver';
    try {
      final r = await dio.get(url, queryParameters: q({'driverId': driverId}));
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

  Future<List<dynamic>> getByDynamicFilter({
    required List<Map<String, dynamic>> conditions,
    int offSet = 0,
  }) async {
    const url = '/fleet/GetByDynamicFilter';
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

  Future<Map<String, dynamic>> create(Map<String, dynamic> fleet) async {
    const url = '/fleet/Create';
    try {
      final r = await dio.post(url, data: body(fleet));
      return (r.data as Map).cast<String, dynamic>();
    } on ServerException catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }

  Future<Map<String, dynamic>> update(Map<String, dynamic> fleet) async {
    const url = '/fleet/Update';
    try {
      final r = await dio.post(url, data: body(fleet));
      return (r.data as Map).cast<String, dynamic>();
    } on ServerException catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }

  Future<Map<String, dynamic>> delete(String fleetId) async {
    const url = '/fleet';
    try {
      final r = await dio.delete(
        url,
        data: body({
          'id': fleetId,
          'fleetId': fleetId,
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

