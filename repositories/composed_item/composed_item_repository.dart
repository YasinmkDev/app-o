import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../services/api_services.dart';
import '../../../services/dio_services/server_exceptions.dart';
import '../../utils.dart';

final composedItemRepositoryProvider = Provider<ComposedItemRepository>((ref) {
  return ComposedItemRepository();
});

class ComposedItemRepository {
  /// Get all composed items
  ///
  /// [branchId] - The branch ID to filter by
  /// [parentItemId] - Optional parent item ID to filter by
  /// [productId] - Optional product ID to filter by
  /// [isMust] - Optional boolean to filter by isMust flag
  /// [skip] - Optional skip value for pagination (default: 0)
  /// [take] - Optional take value for pagination (default: 0)
  ///
  /// Returns a list of composed items
  Future<List<dynamic>> getAll({
    required String branchId,
    String? parentItemId,
    String? productId,
    bool? isMust,
    int skip = 0,
    int take = 0,
  }) async {
    const url = '/composed-item/GetAll';

    try {
      // Use the very first date in the world (January 1, 0001)
      final fromDateTime =   Utils.formatDateTimeToISO8601(DateTime(2000, 1, 1));

      final requestBody = <String, dynamic>{
        'fromDateTime': fromDateTime,
        'skip': skip,
        'take': take,
        'branchId': branchId,
        'parentItemId': parentItemId,
        'productId': productId,
        'isMust': isMust,
      };

      final response = await dio.post(
        url,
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

  /// Get all composed items by branch ID
  ///
  /// [branchId] - The branch ID to filter by
  /// [parentItemId] - Optional parent item ID to filter by
  /// [productId] - Optional product ID to filter by
  /// [isMust] - Optional boolean to filter by isMust flag
  /// [skip] - Optional skip value for pagination (default: 0)
  /// [take] - Optional take value for pagination (default: 0)
  ///
  /// Returns a list of composed items
  Future<List<dynamic>> getAllByBranch({
    required String branchId,
    String? parentItemId,
    String? productId,
    bool? isMust,
    int skip = 0,
    int take = 0,
  }) async {
    const url = '/composed-item/GetAllByBranch';

    try {
      // Use the very first date in the world (January 1, 0001)
      final fromDateTime =   Utils.formatDateTimeToISO8601(DateTime(2000, 1, 1));

      final requestBody = <String, dynamic>{
        "fromDateTime": fromDateTime,
        'skip': skip,
        'take': take,
        'branchId': branchId,
        'parentItemId': parentItemId,
        'productId': productId,
        'isMust': isMust,
      };

      final response = await dio.post(
        url,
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

  /// Get all composed items by parent item ID
  ///
  /// [branchId] - The branch ID to filter by
  /// [parentItemId] - The parent item ID to filter by
  /// [productId] - Optional product ID to filter by
  /// [isMust] - Optional boolean to filter by isMust flag
  /// [skip] - Optional skip value for pagination (default: 0)
  /// [take] - Optional take value for pagination (default: 0)
  ///
  /// Returns a list of composed items
  Future<List<dynamic>> getAllByParentItemId({
    required String branchId,
    required String parentItemId,
    String? productId,
    bool? isMust,
    int skip = 0,
    int take = 0,
  }) async {
    const url = '/composed-item/GetAllByParentItemId';

    try {
      // Use the very first date in the world (January 1, 0001)
      final fromDateTime =   Utils.formatDateTimeToISO8601(DateTime(2000, 1, 1));


    final requestBody = <String, dynamic>{
        'fromDateTime': fromDateTime,
        'skip': skip,
        'take': take,
        'branchId': branchId,
        'parentItemId': parentItemId,
      };

      // Add optional fields only if they are provided
      if (productId != null && productId.isNotEmpty) {
        requestBody['productId'] = productId;
      }
      if (isMust != null) {
        requestBody['isMust'] = isMust;
      }

      final response = await dio.post(
        url,
        data: requestBody,
      );

      final result = response.data as Map<String, dynamic>?;
      print(result);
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

  /// Get composed item by ID
  ///
  /// [id] - The composed item ID
  ///
  /// Returns the composed item data or null if not found
  Future<Map<String, dynamic>?> getById(String id) async {
    const url = '/composed-item/GetById';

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

  /// Get composed items by dynamic filter
  ///
  /// [conditions] - List of filter conditions, each with:
  ///   - fieldName: string
  ///   - operator: string
  ///   - value: string
  ///   - logicalOperator: string
  /// [offSet] - Offset for pagination (default: 0)
  ///
  /// Returns a list of composed items matching the filter
  Future<List<dynamic>> getByDynamicFilter({
    required List<Map<String, dynamic>> conditions,
    int offSet = 0,
  }) async {
    const url = '/composed-item/GetByDynamicFilter';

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

  /// Create a new composed item
  ///
  /// [body] - Map containing composed item data:
  ///   - menuProductItemId: string (optional, for updates)
  ///   - parentItemId: string
  ///   - productId: string
  ///   - matrixCode: string
  ///   - rItemMatrixId: string
  ///   - matrixCodeName: string
  ///   - matrixSku: string
  ///   - isMust: bool
  ///   - quantity: int
  ///   - actualQuantity: int
  ///   - plu: string
  ///   - measureId: string
  ///   - employeeId: string
  ///   - branchId: string
  ///   - companyId: string
  ///
  /// Returns the API response
  Future<Map<String, dynamic>> add(Map<String, dynamic> body) async {
    const url = '/composed-item/Add';

    try {
      final response = await dio.post(url, data: body);
      final result = response.data as Map<String, dynamic>;
      print(result);
      return result;
    } on ServerException catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }

  /// Update an existing composed item
  ///
  /// [body] - Map containing composed item data (must include menuProductItemId):
  ///   - menuProductItemId: string (required for update)
  ///   - parentItemId: string
  ///   - productId: string
  ///   - matrixCode: string
  ///   - rItemMatrixId: string
  ///   - matrixCodeName: string
  ///   - matrixSku: string
  ///   - isMust: bool
  ///   - quantity: int
  ///   - actualQuantity: int
  ///   - plu: string
  ///   - measureId: string
  ///   - employeeId: string
  ///   - branchId: string
  ///   - companyId: string
  ///
  /// Returns the API response
  Future<Map<String, dynamic>> update(Map<String, dynamic> body) async {
    const url = '/composed-item/Update';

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

  /// Delete a composed item
  ///
  /// [id] - The composed item ID to delete
  ///
  /// Returns the API response
  Future<Map<String, dynamic>> delete(String id) async {
    const url = '/composed-item/Delete';

    try {
      final response = await dio.post(url, data: {'id': id});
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
}
