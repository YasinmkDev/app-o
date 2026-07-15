import 'package:dio/dio.dart';
import '../../models/category.dart';
import '../../services/api_services.dart';
import '../../services/dio_services/server_exceptions.dart';

class CategoryRepository {
// categories list

  Future<List<dynamic>> getAllCategories(
      {bool? showOnlyAssigned, bool? showPictures}) async {
    print("reading categories online");
    const url = '/item_categories/GetAll';
    try {
      final r = await dio.get(url,
          queryParameters: q({
            'ShowPicture': showPictures ?? false,
            'ShowOnlyAssigned': showOnlyAssigned ?? false,
          }));
      print(r.data);
      print("is the categories");
      return (r.data["isSuccessful"] == true) ? (r.data?["data"] ?? []) : [];
    } catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    }
  }

  /// Get categories filtered by branch.
  ///
  /// API (per swagger): `GET /item_categories/GetAllByBranch`
  /// Query supports: fromDateTime, branchId, offSet, showDeleted, ShowPicture, ShowOnlyAssigned.
  Future<List<dynamic>> getCategoriesByBranch(
    String branchId, {
    bool? showOnlyAssigned,
    bool? showPictures,
    bool? showDeleted,
    int? offSet,
    String? fromDateTime,
  }) async {
    const url = '/item_categories/GetAllByBranch';
    try {
      final r = await dio.get(
        url,
        queryParameters: q({
          'branchId': branchId,
          if (fromDateTime != null) 'fromDateTime': fromDateTime,
          if (offSet != null) 'offSet': offSet,
          if (showDeleted != null) 'showDeleted': showDeleted,
          'ShowPicture': showPictures ?? false,
          'ShowOnlyAssigned': showOnlyAssigned ?? false,
        }),
      );

      final data = r.data;
      if (data is Map) {
        return (data["isSuccessful"] == true) ? (data["data"] ?? []) : [];
      }
      // Some older endpoints return list directly
      return (data is List) ? data : <dynamic>[];
    } catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    }
  }

  Future<Map<String, dynamic>> addCategory(ItemCategory category) async {
    const url = '/item_categories/add';
    try {
      final r = await dio.post(url, data: body(category.toJson()));
      final result = r.data as Map<String, dynamic>;
      // Ensure service result format
      final isSuccessful = result['isSuccessful'] == true;
      final message = result['message'] != null
          ? result['message'].toString()
          : (isSuccessful
              ? 'Category created successfully'
              : 'Failed to create category');
      return {
        'isSuccessful': isSuccessful,
        'message': message,
        'data': result['data'],
      };
    } on ServerException catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      return {
        'isSuccessful': false,
        'message':
            e.message.isNotEmpty ? e.message : 'Failed to create category',
      };
    } catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      return {
        'isSuccessful': false,
        'message': e.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> updateCategory(ItemCategory category) async {
    const url = '/item_categories/update';
    try {
      final r = await dio.post(url, data: body(category.toJson()));
      final result = r.data as Map<String, dynamic>;
      // Ensure service result format
      final isSuccessful = result['isSuccessful'] == true;
      final message = result['message'] != null
          ? result['message'].toString()
          : (isSuccessful
              ? 'Category updated successfully'
              : 'Failed to update category');
      return {
        'isSuccessful': isSuccessful,
        'message': message,
        'data': result['data'],
      };
    } on ServerException catch (e) {
      await saveLog('ERROR', 'PUT $url', e);
      return {
        'isSuccessful': false,
        'message':
            e.message.isNotEmpty ? e.message : 'Failed to update category',
      };
    } catch (e) {
      await saveLog('ERROR', 'PUT $url', e);
      return {
        'isSuccessful': false,
        'message': e.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> deleteCategory(String categoryId) async {
    const url = '/item_categories/delete';
    try {
      final r = await dio.post(url, data: body({'id': categoryId}));
      final result = r.data as Map<String, dynamic>;
      return result;
    } on ServerException catch (e) {
      await saveLog('ERROR', 'DELETE $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'DELETE $url', e);
      rethrow;
    }
  }

  Future<List<dynamic>> getAllCategoriesFromDate(String iso,
      {Options? options}) async {
    final url = '/item_categories/getAll';
    try {
      final r = await dio.get(url,
          queryParameters: q({"fromDateTime": iso}), options: options);
      return (r.data is List) ? r.data as List : <dynamic>[];
    } catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    }
  }
}
