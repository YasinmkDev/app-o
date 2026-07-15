import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/api_services.dart';
import '../../services/dio_services/server_exceptions.dart';

final paymentTypesRepositoryProvider = Provider<PaymentTypesRepository>((ref) {
  return PaymentTypesRepository();
});

class PaymentTypesRepository {
  /// Get all payment types using pagination.
  Future<List<dynamic>> getPaymentTypes() async {
    const url = '/payment-type/GetByDynamicFilter';
    try {
      return await fetchAllPaginated(url);
    } on ServerException catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }

  /// Get payment type by ID
  Future<Map<String, dynamic>?> getPaymentTypeById(String id) async {
    final url = '/payment-type/GetById?paymentTypeId=$id';

    try {
      final response = await dio.get(url);
      final result = response.data as Map<String, dynamic>;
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

  /// Create new payment type
  Future<Map<String, dynamic>> createPaymentType(
      Map<String, dynamic> body) async {
    const url = '/payment-type';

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

  /// Update existing payment type
  Future<Map<String, dynamic>> updatePaymentType(Map<String, dynamic> body) async {
    const url = '/payment-type';

    try {
      final response = await dio.put(url, data: body);
      final result = response.data as Map<String, dynamic>;
      return result;
    } on ServerException catch (e) {
      await saveLog('ERROR', 'PUT $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'PUT $url', e);
      rethrow;
    }
  }

  /// Delete payment type
  Future<Map<String, dynamic>> deletePaymentType(String paymentTypeId) async {
    const url = '/payment-type/delete';

    try {
      final response = await dio.post(url, data: {'id': paymentTypeId});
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

  /// Toggle payment type active status
  Future<Map<String, dynamic>> toggleActiveStatus(
      String paymentTypeId, bool isActive) async {
    const url = '/payment-type/toggle-status';

    try {
      final response = await dio.post(url, data: {
        'paymentTypeId': paymentTypeId,
        'isActive': isActive,
      });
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
