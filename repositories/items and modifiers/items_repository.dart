import 'package:dio/dio.dart';
import 'package:resturantpos/services/api_services.dart';
import 'package:resturantpos/models/item.dart';
import 'package:resturantpos/services/dio_services/server_exceptions.dart';

class ItemRepository {
  Future<List<dynamic>> getAllItems() async {
    const url = '/items/getAll/';
    try {
      final r = await dio.get(url, queryParameters: q({'ShowPicture': true}));
      return (r.data is List) ? r.data as List : <dynamic>[];
    } catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    }
  }

  Future<List<dynamic>> getAllItemsLight() async {
    const url = '/items/GetAllLight';
    try {
      final r = await dio.get(url, queryParameters: q({'ShowPicture': false}));
      return (r.data is List) ? r.data as List : <dynamic>[];
    } catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    }
  }

  /// Get items using GetAllLight with skip/take pagination.
  /// [skip] - number of records to skip
  /// [take] - number of records to take
  /// [showPicture] - whether to include pictures (default: true)
  Future<List<dynamic>> getAllItemsLightPaginated({
    required int skip,
    required int take,
    bool showPicture = true,
  }) async {
    const url = '/items/GetAllLight';
    try {
      final r = await dio.get(
        url,
        queryParameters: q({
          'skip': skip,
          'take': take,
          'ShowPicture': showPicture,
          "includeHasModifiers":true,
          "includeModifiers":true,
        }),
      );

      // Handle API response structure: {isSuccessful: true, data: [...]}
      if (r.data is Map<String, dynamic>) {
        final response = r.data as Map<String, dynamic>;
        if (response["isSuccessful"] == true && response["data"] != null) {
          final data = response["data"];
          if (data is List) {
            return data;
          }
        }
      }

      // Fallback: if response is directly a List
      if (r.data is List) return r.data as List;

      return <dynamic>[];
    } catch (e) {
      await saveLog('ERROR', 'GET $url (skip: $skip, take: $take)', e);
      rethrow;
    }
  }

  /// Get items paginated using /items/GetItems endpoint
  /// [offset] - the offset for pagination
  /// [showPicture] - whether to include pictures (default: true)
  /// Returns a page of items
  Future<List<dynamic>> getItemsPaginated({
    required int offset,
    bool showPicture = true,
  }) async {
    const url = '/items/GetItems';
    try {
      final r = await dio.get(
        url,
        queryParameters: q({
          'offSet': offset,
          'ShowPicture': showPicture,
        }),
      );
      print("API Response for offset $offset: ${r.data}");

      // Handle API response structure: {isSuccessful: true, data: [...]}
      if (r.data is Map<String, dynamic>) {
        final response = r.data as Map<String, dynamic>;
        if (response["isSuccessful"] == true && response["data"] != null) {
          final data = response["data"];
          if (data is List) {
            print("Returning ${data.length} items from offset $offset");
            return data;
          }
        }
      }

      // Fallback: if response is directly a List
      if (r.data is List) {
        final list = r.data as List;
        print(
            "Returning ${list.length} items from offset $offset (direct list)");
        return list;
      }

      print("No items found for offset $offset, returning empty list");
      return <dynamic>[];
    } catch (e) {
      await saveLog('ERROR', 'GET $url (offset: $offset)', e);
      rethrow;
    }
  }

  Future<List<dynamic>> getAllItemsFromDate(String fromDateTime,
      {Options? options}) async {
    const url = '/items/getAll/';
    try {
      final r = await dio.get(url,
          queryParameters:
              q({'ShowPicture': true, 'fromDateTime': fromDateTime}),
          options: options);
      return (r.data is List) ? r.data as List : <dynamic>[];
    } catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    }
  }

  Future<Map<String, dynamic>> addProduct(Map product) async {
    print(product);
    final url = '/items/AddItem';
    try {
      final r = await dio.post(url, data: body(product));
      final result = r.data as Map<String, dynamic>;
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

  Future<Map<String, dynamic>> updateProduct(Product product) async {
    final url = '/items/EditItem';
    try {
      final r = await dio.put(url, data: body(product.toJson()));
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

  /// Get product images gallery by itemId.
  ///
  /// Calls `/item-image/GetByItemId?itemId={itemId}` and returns a
  /// **service‑result map** in the shape:
  /// `{ "isSuccessful": bool, "data": List<dynamic> or null, "message": String }`.
  Future<Map<String, dynamic>> getItemImagesByItemId(String itemId) async {
    const url = '/item-image/GetByItemId';
    try {
      final r = await dio.get(
        url,
        queryParameters: q({'itemId': itemId}),
      );

      // API already returns a service result map, but we normalize it to be safe.
      final raw = r.data;
      print(raw);
      if (raw is Map<String, dynamic>) {
        final bool isSuccessful = raw['isSuccessful'] == true;
        final dynamic data = raw['data'];
        final String message = (raw['message'] ?? '').toString();

        return <String, dynamic>{
          'isSuccessful': isSuccessful,
          'data': data,
          'message': message,
        };
      }

      // Fallback: unexpected shape – wrap into a standard service result.
      return <String, dynamic>{
        'isSuccessful': true,
        'data': raw,
        'message': '',
      };
    } on ServerException catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      return <String, dynamic>{
        'isSuccessful': false,
        'data': null,
        'message': e.message.isNotEmpty
            ? e.message
            : 'Failed to load item images',
      };
    } catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      return <String, dynamic>{
        'isSuccessful': false,
        'data': null,
        'message': e.toString(),
      };
    }
  }
}
