import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/services/api_services.dart';
import 'package:resturantpos/models/item.dart';
import 'package:resturantpos/services/dio_services/server_exceptions.dart';

class CustomerDocumentsRepository {
  Future<List<dynamic>> getAllCustomerDocumentsType() async {
    const url = '/customer-document-type/getAllByBranch';
    try {
      final r = await dio.get(url, queryParameters: q({'branchId': branchId}));
      final result = r.data;
      print(result);
      if (result?["isSuccessful"] ?? false) {
        return result?["data"] ?? [];
      } else {
        return [];
      }       } catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    }
  }
  Future<List<dynamic>> getCustomerDocumentsTypeById(String id) async {
    const url = '/customer-document-type/getAllById';
    try {
      final r = await dio.get(url, queryParameters: q({'id': id}));
      final result = r.data;
      if (result?["isSuccessful"] ?? false) {
        return result?["data"] ?? [];
      } else {
        return [];
      }       } catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    }
  }



  Future<Map<String, dynamic>> addCustomerDocumentType(Map product) async {
    final url = '/customer-document-type/Add';
    try {
      final r = await dio.post(url, data: body(product));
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

  Future<Map<String, dynamic>> updateProduct(Product product) async {
    final url = '/customer-document-type/Update';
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
Future<Map<String, dynamic>> deleteCustomerDocumentType(String id) async {
    final url = '/customer-document-type/delete';
    try {
      final r = await dio.delete(url, queryParameters: q({'id': id}));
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
}
