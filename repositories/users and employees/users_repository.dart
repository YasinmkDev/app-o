import 'package:dio/dio.dart';
import '../../global/global_vars.dart';
import '../../services/api_services.dart';
import '../../services/dio_services/server_exceptions.dart';

class UsersRepository {
  Future<Map<String, dynamic>> addUser(Map user) async {
    final url = '/user/create';
    try {
      final r = await dio.post(url, data: body(user));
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

  Future<Map<String, dynamic>> updateUser(Map user) async {
    print(user);
    print("is the user data");
    final url = '/user/update';
    try {
      final r = await dio.post(url, data: body(user));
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

  Future<List<dynamic>> getAllUsers() async {
    const url = '/user/GetAll';
    try {
      final r = await dio.get(url, );
      final m = r.data;
      return m['isSuccessful'] == true
          ? (m['data'] as List? ?? [])
          : <dynamic>[];
    } catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    }
  }
  Future<List<dynamic>> getAllUsersByBranchId() async {
    const url = '/user/GetAll';
    try {
      final r = await dio.get(url, queryParameters: q({"branchId": branchId, }));
      final m = r.data;
      print(m);
      return m['isSuccessful'] == true
          ? (m['data'] as List? ?? [])
          : <dynamic>[];
    } catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    }
  }

  Future<List<dynamic>> getAllUsersFromDate(String date,
      {Options? options}) async {
    final url = '/user/from-date/$date';
    try {
      final r = await dio.get(url, options: options);
      final result = r.data as List<dynamic>;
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
