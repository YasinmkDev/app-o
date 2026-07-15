import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../services/api_services.dart';
import '../../../services/dio_services/server_exceptions.dart';

final resolutionRepositoryProvider = Provider<ResolutionRepository>((ref) {
  return ResolutionRepository();
});

class ResolutionRepository {
  /// Get all resolutions
  ///
  /// Returns a list of resolutions
  Future<List<dynamic>> getAll() async {
    const url = '/resolution/GetAll';

    try {
      final response = await dio.post(url);
      final result = response.data as Map<String, dynamic>?;
      if (result == null) return [];
      if (result['isSuccessful'] == true) {
        final data = result['data'];
        return data is List<dynamic> ? data : [];
      }
      return [];
    } on ServerException catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }

  /// Get all resolutions by branch ID
  ///
  /// [branchId] - The branch ID to filter by
  ///
  /// Returns a list of resolutions
  Future<List<dynamic>> getAllByBranch({
    required String branchId,
  }) async {
    const url = '/resolution/GetAllByBranch';

    try {
      final response = await dio.get(
        url,
        queryParameters: {'branchId': branchId},
      );
      final result = response.data as Map<String, dynamic>?;
      if (result == null) return [];
      if (result['isSuccessful'] == true) {
        final data = result['data'];
        return data is List<dynamic> ? data : [];
      }
      return [];
    } on ServerException catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }

  /// Get resolution by ID
  ///
  /// [id] - The resolution ID
  ///
  /// Returns the resolution data or null if not found
  Future<Map<String, dynamic>?> getById(String id) async {
    const url = '/resolution/GetById';

    try {
      final response = await dio.get(url, queryParameters: {'id': id});
      final result = response.data as Map<String, dynamic>?;
      if (result == null) return null;
      if (result['isSuccessful'] == true) {
        return result['data'] as Map<String, dynamic>?;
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

  /// Get resolutions by dynamic filter
  ///
  /// [conditions] - List of filter conditions, each with:
  ///   - fieldName: string
  ///   - operator: string
  ///   - value: string
  ///   - logicalOperator: string
  /// [offSet] - Offset for pagination (default: 0)
  ///
  /// Returns a list of resolutions matching the filter
  Future<List<dynamic>> getByDynamicFilter({
    required List<Map<String, dynamic>> conditions,
    int offSet = 0,
  }) async {
    const url = '/resolution/GetByDynamicFilter';

    try {
      final requestBody = {
        'conditions': conditions,
      };

      final response = await dio.post(
        url,
        queryParameters: {'offSet': offSet},
        data: requestBody,
      );

      final result = response.data as Map<String, dynamic>?;
      if (result == null) return [];
      if (result['isSuccessful'] == true) {
        final data = result['data'];
        return data is List<dynamic> ? data : [];
      }
      return [];
    } on ServerException catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }

  /// Create a new resolution
  ///
  /// [body] - Map containing resolution data
  ///
  /// Returns the API response
  Future<Map<String, dynamic>> create(Map<String, dynamic> body) async {
    const url = '/resolution/Create';

    try {
      final response = await dio.post(url, data: body);
      final result = response.data as Map<String, dynamic>;
      return result;
    } on ServerException catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }

  /// Update an existing resolution
  ///
  /// [body] - Map containing resolution data (must include resolutionId)
  ///
  /// Returns the API response
  Future<Map<String, dynamic>> update(Map<String, dynamic> body) async {
    const url = '/resolution/Update';

    try {
      final response = await dio.post(url, data: body);
      final result = response.data as Map<String, dynamic>;
      return result;
    } on ServerException catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }

  /// Delete a resolution
  ///
  /// [id] - The resolution ID to delete
  ///
  /// Returns the API response
  Future<Map<String, dynamic>> delete(String id) async {
    const url = '/resolution';

    try {
      final response = await dio.delete(url, data: {'id': id});
      final result = response.data as Map<String, dynamic>;
      return result;
    } on ServerException catch (e) {
      await saveLog('ERROR', 'DELETE $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'DELETE $url', e);
      rethrow;
    }
  }
}
