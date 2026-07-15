import '../../models/payment_gateway.dart';

/// Base Payment Gateway Service
/// All payment gateway services should extend this class
abstract class BasePaymentGatewayService {
  final PaymentGatewayConfig config;

  BasePaymentGatewayService({required this.config});

  /// Process a payment
  Future<PaymentResult> processPayment(PaymentRequest request);

  /// Void/refund a payment
  Future<PaymentResult> voidPayment(String transactionId);

  /// Refund a payment
  Future<PaymentResult> refundPayment(String transactionId, double amount);

  /// Check if the gateway is available
  Future<bool> isAvailable();

  /// Get gateway name
  String getGatewayName() => config.name;

  /// Validate payment request
  bool validatePaymentRequest(PaymentRequest request) {
    if (request.amount <= 0) return false;
    if (request.currency.isEmpty) return false;
    return true;
  }

  /// Handle common errors
  PaymentResult handleError(String error, String message,
      {Map<String, dynamic>? rawResponse}) {
    return PaymentResult.failure(
      errorCode: error,
      message: message,
      rawResponse: rawResponse,
      gatewayType: config.type,
    );
  }

  /// Create success result
  PaymentResult createSuccessResult({
    required String transactionId,
    String? authorizationCode,
    String? message,
    Map<String, dynamic>? rawResponse,
  }) {
    return PaymentResult.success(
      transactionId: transactionId,
      authorizationCode: authorizationCode,
      message: message,
      rawResponse: rawResponse,
      gatewayType: config.type,
    );
  }
}
