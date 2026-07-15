import '../services/api_services.dart';
import '../services/dio_services/server_exceptions.dart';
import '../global/global_vars.dart';

class RolesRepository {
  Future<List<dynamic>> getAllRolesByBranch() async {
    const url = '/role/GetAllByBranch';
    try {
      final r = await dio.get(url, queryParameters: q({'branchId': branchId}));
      final result = r.data as Map<String, dynamic>;
      if (result['isSuccessful'] == true) {
        return result['data'] ?? [];
      }
      return [];
    } catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    }
  }

  Future<Map<String, dynamic>> createRole(Map<String, dynamic> body) async {
    const url = '/role/create';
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

  Future<Map<String, dynamic>> updateRole(Map<String, dynamic> body) async {
    const url = '/role/update';
    try {
      final r = await dio.post(url, data: body);
      final result = r.data as Map<String, dynamic>;
      return result;
    } on ServerException catch (e) {
      await saveLog('ERROR', 'PUT $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'PUT $url', e);
      rethrow;
    }
  }

  Future<Map<String, dynamic>> removeRole(String roleId) async {
    const url = '/role/delete';
    try {
      final r = await dio.post(url, data: {'id': roleId});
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
