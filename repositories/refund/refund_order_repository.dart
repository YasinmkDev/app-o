import 'dart:convert';
import 'package:dio/dio.dart';
import '../../services/dio_services/dio_client.dart';
import '../../services/log_service.dart';

/// Repository responsible for all refund-related API operations.
///
/// This repository centralizes all refund API calls, following the repository pattern
/// used throughout the codebase.
class RefundOrderRepository {
  final DioClient _dio = DioClient();

  /// Helper function to create request body (for readability)
  dynamic _body(dynamic mapOrList) => mapOrList;

  /// Options for same-payment refunds.
  ///
  /// Same-payment refunds can be feature-gated on the backend (e.g. HTTP 422
  /// "Same-payment refunds are deferred in Phase 1."). Accepting any status
  /// below 500 lets the structured `{ message }` body reach the caller so the
  /// real backend message is shown, instead of Dio throwing and surfacing a
  /// generic network error.
  Options get _samePaymentOptions =>
      Options(validateStatus: (s) => s != null && s < 500);

  /// Helper to parse JSON response
  T _asJson<T>(dynamic data) {
    if (data is T) return data;
    if (data is String && data.isNotEmpty) {
      return jsonDecode(data) as T;
    }
    return data as T;
  }

  /// Helper to save logs
  Future<void> _saveLog(String level, String msg, Object e) =>
      LogService().log(level, msg, stackTrace: e.toString());

  // ============================================================================
  // REFUND OPERATIONS
  // ============================================================================

  /// Refunds an entire order using the same payment method.
  ///
  /// [requestBody] - Map containing all refund parameters:
  ///   - orderId: String (UUID)
  ///   - employeeId: String (UUID)
  ///   - stationId: String (UUID)
  ///   - cashtrayId: String (UUID)
  ///   - returnInventoryId: String (UUID)
  ///   - isCashRefund: bool
  ///   - electronicResolution: bool
  ///   - throwOutProducts: bool
  ///   - addChildItemsWhenSellPackageProduct: bool
  ///   - updateInventory: bool
  ///   - useSamePayment: bool
  ///   - useResolution: bool (from administration parameter)
  ///   - exportOrderAsJson: bool
  ///   - printReport: bool
  ///   - saveInServer: bool
  ///   - returnReport: bool
  ///   - printInServer: bool
  ///   - compressReport: bool
  ///   - convertImagesToJpeg: bool
  ///   - reportFormat: String (e.g., "Pdf")
  ///   - pdfJpegImageQuality: String (e.g., "Lowest")
  ///
  /// Returns the API response as a Map.
  Future<Map<String, dynamic>> refundEntireOrderSamePayment(
      Map<String, dynamic> requestBody) async {
    const url = '/refund/RefundEntireOrderSamePayment';
    try {
      final r = await _dio.post(url,
          data: _body(requestBody), options: _samePaymentOptions);
      final m = _asJson<Map<String, dynamic>>(r.data);
      return m;
    } catch (e) {
      await _saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }

  /// Refunds an entire order as a cash order.
  ///
  /// [requestBody] - Map containing all refund parameters (same as refundEntireOrderSamePayment)
  ///
  /// Returns the API response as a Map.
  Future<Map<String, dynamic>> refundEntireOrderAsCashOrder(
      Map<String, dynamic> requestBody) async {
    const url = '/refund/RefundEntireOrderAsCash';
    try {
      final r = await _dio.post(url, data: _body(requestBody));
      final m = _asJson<Map<String, dynamic>>(r.data);
      return m;
    } catch (e) {
      await _saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }
  /// Refunds an entire order as credit note.
  Future<Map<String, dynamic>> refundEntireOrderAsCreditNote(
      Map<String, dynamic> requestBody) async {
    const url = '/refund/RefundEntireOrderAsCreditNote';
    try {
      final r = await _dio.post(url, data: _body(requestBody));
      final m = _asJson<Map<String, dynamic>>(r.data);
      return m;
    } catch (e) {
      await _saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }

  /// Refunds a partial order as cash.
  Future<Map<String, dynamic>> refundPartialOrderAsCash(
      Map<String, dynamic> requestBody) async {
    const url = '/refund/RefundPartialOrderAsCash';
    try {
      final r = await _dio.post(url, data: _body(requestBody));
      final m = _asJson<Map<String, dynamic>>(r.data);
      return m;
    } catch (e) {
      await _saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }

  /// Refunds a partial order as credit note.
  Future<Map<String, dynamic>> refundPartialOrderAsCreditNote(
      Map<String, dynamic> requestBody) async {
    const url = '/refund/RefundPartialOrderAsCreditNote';
    try {
      final r = await _dio.post(url, data: _body(requestBody));
      final m = _asJson<Map<String, dynamic>>(r.data);
      return m;
    } catch (e) {
      await _saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }

  /// Refunds the selected lines of an order back to the original payment
  /// method(s) used on the order (same-payment refund).
  ///
  /// [requestBody] - Map containing all refund parameters (same as
  /// [refundEntireOrderSamePayment]) plus `orderLineIds: List<String>`.
  Future<Map<String, dynamic>> refundPartialOrderSamePayment(
      Map<String, dynamic> requestBody) async {
    const url = '/refund/RefundPartialOrderSamePayment';
    try {
      final r = await _dio.post(url,
          data: _body(requestBody), options: _samePaymentOptions);
      final m = _asJson<Map<String, dynamic>>(r.data);
      return m;
    } catch (e) {
      await _saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }
}
