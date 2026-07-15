import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/services/api_services.dart';
import 'package:resturantpos/services/dio_services/server_exceptions.dart';

final countryRepositoryProvider = Provider<CountryRepository>((ref) {
  return CountryRepository();
});

class CountryRepository {
  CountryRepository();

  /// Unwraps a raw [List] or `{ isSuccessful, data: [...] }` (and similar) envelopes.
  List<dynamic> _asList(dynamic data) {
    if (data == null) return <dynamic>[];
    if (data is List) return data;
    if (data is Map) {
      final map = Map<String, dynamic>.from(data);
      if (map['isSuccessful'] == true && map['data'] != null) {
        final inner = map['data'];
        if (inner is List) return inner;
      }
      if (map['data'] is List) {
        return List<dynamic>.from(map['data'] as List);
      }
    }
    return <dynamic>[];
  }

  Map<String, dynamic> _asResultMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    return <String, dynamic>{
      'isSuccessful': true,
      'data': data,
      'message': '',
    };
  }

  /// GET `/country/GetAll`
  Future<List<dynamic>> getAll() async {
    const url = '/country/GetAll';
    try {
      final r = await dio.get(url);
      return _asList(r.data);
    } on ServerException catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    }
  }

  /// GET `/country/GetAllByBranch`
  Future<List<dynamic>> getAllByBranch(String branchId) async {
    const url = '/country/GetAllByBranch';
    try {
      final r = await dio.get(
        url,
        queryParameters: q({'branchId': branchId}),
      );
      print(r.data);
      return _asList(r.data);
    } on ServerException catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    }
  }

  /// GET `/country/GetById`
  Future<Map<String, dynamic>> getById(String id) async {
    const url = '/country/GetById';
    try {
      final r = await dio.get(
        url,
        queryParameters: q({'id': id}),
      );
      final raw = r.data;
      if (raw is Map) {
        final map = Map<String, dynamic>.from(raw);
        if (map['isSuccessful'] == true && map['data'] != null) {
          final d = map['data'];
          if (d is Map) return Map<String, dynamic>.from(d);
          return map;
        }
        return map;
      }
      return <String, dynamic>{};
    } on ServerException catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    }
  }

  /// POST `/country/Create`
  Future<Map<String, dynamic>> create(Map<String, dynamic> countryData) async {
    const url = '/country/Create';
    try {
      final r = await dio.post(url, data: body(countryData));
      return _asResultMap(r.data);
    } on ServerException catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }

  /// POST `/country/Update`
  Future<Map<String, dynamic>> update(Map<String, dynamic> countryData) async {
    const url = '/country/Update';
    try {
      final r = await dio.post(url, data: body(countryData));
      return _asResultMap(r.data);
    } on ServerException catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }

  /// POST `/country/GetByDynamicFilter`
  Future<List<dynamic>> getByDynamicFilter(
    Map<String, dynamic> filterBody,
  ) async {
    const url = '/country/GetByDynamicFilter';
    try {
      final r = await dio.post(url, data: body(filterBody));
      return _asList(r.data);
    } on ServerException catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }

  /// DELETE `/country` — ID sent as query parameter (`id`).
  Future<Map<String, dynamic>> delete(String countryId) async {
    const url = '/country';
    try {
      final r = await dio.delete(
        url,
        queryParameters: q({'id': countryId}),
      );
      return _asResultMap(r.data);
    } on ServerException catch (e) {
      await saveLog('ERROR', 'DELETE $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'DELETE $url', e);
      rethrow;
    }
  }
}
