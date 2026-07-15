import '../../models/payment_gateway.dart';
import '../../services/credibanco_payment_service.dart';
import 'base_payment_gateway_service.dart';

/// Enhanced Credibanco Service Implementation
/// Integrates with your existing Credibanco implementation
class EnhancedCredibancoService extends BasePaymentGatewayService {
  EnhancedCredibancoService({required super.config});

  @override
  Future<PaymentResult> processPayment(PaymentRequest request) async {
    try {
      if (!validatePaymentRequest(request)) {
        return handleError('INVALID_REQUEST', 'Invalid payment request');
      }

      // Use your existing Credibanco service
      final result = await CredibanCoPaymentService.processCardSale(
        amount: request.amount.toStringAsFixed(2),
        tax: '0.00',
        tip: '0.00',
        iac: '0.00',
      );

      if (result['success'] == true) {
        return createSuccessResult(
          transactionId: result['authorizationCode'] ??
              DateTime.now().millisecondsSinceEpoch.toString(),
          authorizationCode: result['authorizationCode'],
          message: result['message'] ?? 'Credibanco payment successful',
          rawResponse: result,
        );
      } else {
        return handleError(
          result['error'] ?? 'PAYMENT_FAILED',
          result['message'] ?? 'Credibanco payment failed',
          rawResponse: result,
        );
      }
    } catch (e) {
      return handleError('NETWORK_ERROR', 'Network error: ${e.toString()}');
    }
  }

  @override
  Future<PaymentResult> voidPayment(String transactionId) async {
    try {
      // Use your existing Credibanco void service
      final result = await CredibanCoPaymentService.processVoid(
        receiptId: transactionId,
      );

      if (result['success'] == true) {
        return createSuccessResult(
          transactionId: transactionId,
          message: result['message'] ?? 'Credibanco void successful',
          rawResponse: result,
        );
      } else {
        return handleError(
          result['error'] ?? 'VOID_FAILED',
          result['message'] ?? 'Credibanco void failed',
          rawResponse: result,
        );
      }
    } catch (e) {
      return handleError('NETWORK_ERROR', 'Network error: ${e.toString()}');
    }
  }

  @override
  Future<PaymentResult> refundPayment(
      String transactionId, double amount) async {
    // Credibanco doesn't support direct refunds, use void instead
    return await voidPayment(transactionId);
  }

  @override
  Future<bool> isAvailable() async {
    try {
      // Check if Credibanco SDK is available
      final result = await CredibanCoPaymentService.checkBluetooth();
      return result['success'] == true;
    } catch (e) {
      return false;
    }
  }

  /// Process QR payment using existing Credibanco service
  Future<PaymentResult> processQRPayment(PaymentRequest request) async {
    try {
      if (!validatePaymentRequest(request)) {
        return handleError('INVALID_REQUEST', 'Invalid payment request');
      }

      final result = await CredibanCoPaymentService.processQRSale(
        amount: request.amount.toStringAsFixed(2),
        tax: '0.00',
        tip: '0.00',
        iac: '0.00',
      );

      if (result['success'] == true) {
        return createSuccessResult(
          transactionId: result['authorizationCode'] ??
              DateTime.now().millisecondsSinceEpoch.toString(),
          authorizationCode: result['authorizationCode'],
          message: result['message'] ?? 'Credibanco QR payment successful',
          rawResponse: result,
        );
      } else {
        return handleError(
          result['error'] ?? 'QR_PAYMENT_FAILED',
          result['message'] ?? 'Credibanco QR payment failed',
          rawResponse: result,
        );
      }
    } catch (e) {
      return handleError('NETWORK_ERROR', 'Network error: ${e.toString()}');
    }
  }

  /// Start scanner using existing Credibanco service
  Future<PaymentResult> startScanner() async {
    try {
      final result = await CredibanCoPaymentService.startScanner();

      if (result['success'] == true) {
        return createSuccessResult(
          transactionId: DateTime.now().millisecondsSinceEpoch.toString(),
          message: result['message'] ?? 'Scanner started successfully',
          rawResponse: result,
        );
      } else {
        return handleError(
          result['error'] ?? 'SCANNER_FAILED',
          result['message'] ?? 'Failed to start scanner',
          rawResponse: result,
        );
      }
    } catch (e) {
      return handleError('NETWORK_ERROR', 'Network error: ${e.toString()}');
    }
  }

  /// Start NFC using existing Credibanco service
  Future<PaymentResult> startNFC() async {
    try {
      final result = await CredibanCoPaymentService.startNFC();

      if (result['success'] == true) {
        return createSuccessResult(
          transactionId: DateTime.now().millisecondsSinceEpoch.toString(),
          message: result['message'] ?? 'NFC started successfully',
          rawResponse: result,
        );
      } else {
        return handleError(
          result['error'] ?? 'NFC_FAILED',
          result['message'] ?? 'Failed to start NFC',
          rawResponse: result,
        );
      }
    } catch (e) {
      return handleError('NETWORK_ERROR', 'Network error: ${e.toString()}');
    }
  }

  /// Print receipt using existing Credibanco service
  Future<PaymentResult> printReceipt(List<String> receiptLines) async {
    try {
      final result = await CredibanCoPaymentService.printReceipt(
        receiptLines: receiptLines,
      );

      if (result['success'] == true) {
        return createSuccessResult(
          transactionId: DateTime.now().millisecondsSinceEpoch.toString(),
          message: result['message'] ?? 'Receipt printed successfully',
          rawResponse: result,
        );
      } else {
        return handleError(
          result['error'] ?? 'PRINT_FAILED',
          result['message'] ?? 'Failed to print receipt',
          rawResponse: result,
        );
      }
    } catch (e) {
      return handleError('NETWORK_ERROR', 'Network error: ${e.toString()}');
    }
  }

  /// Process close/report using existing Credibanco service
  Future<PaymentResult> processClose() async {
    try {
      final result = await CredibanCoPaymentService.processClose();

      if (result['success'] == true) {
        return createSuccessResult(
          transactionId: DateTime.now().millisecondsSinceEpoch.toString(),
          message: result['message'] ?? 'Close/report processed successfully',
          rawResponse: result,
        );
      } else {
        return handleError(
          result['error'] ?? 'CLOSE_FAILED',
          result['message'] ?? 'Failed to process close/report',
          rawResponse: result,
        );
      }
    } catch (e) {
      return handleError('NETWORK_ERROR', 'Network error: ${e.toString()}');
    }
  }
}
