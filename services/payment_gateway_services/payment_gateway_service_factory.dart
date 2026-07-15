import '../../models/payment_gateway.dart';
import 'base_payment_gateway_service.dart';
import 'stripe_payment_service.dart';
import 'authorize_net_service.dart';
import 'enhanced_credibanco_service.dart';

/// Payment Gateway Service Factory
/// Creates appropriate service instances based on gateway type
class PaymentGatewayServiceFactory {
  static BasePaymentGatewayService createService(PaymentGatewayConfig config) {
    switch (config.type) {
      case PaymentGatewayType.stripe:
        return StripePaymentService(config: config);

      case PaymentGatewayType.authorizeNet:
        return AuthorizeNetService(config: config);

      case PaymentGatewayType.credibanco:
        return EnhancedCredibancoService(config: config);

      // Add other gateway implementations as needed
      case PaymentGatewayType.nmi:
        return _createMockService(config, 'NMI');

      case PaymentGatewayType.cardconnect:
        return _createMockService(config, 'CardConnect');

      case PaymentGatewayType.paya:
        return _createMockService(config, 'Paya');

      case PaymentGatewayType.redebank:
        return _createMockService(config, 'Redebank');

      case PaymentGatewayType.cardcom:
        return _createMockService(config, 'CardCom');
    }
  }

  /// Create a mock service for gateways that aren't implemented yet
  static BasePaymentGatewayService _createMockService(
      PaymentGatewayConfig config, String name) {
    return _MockPaymentService(config: config, name: name);
  }
}

/// Mock Payment Service for unimplemented gateways
class _MockPaymentService extends BasePaymentGatewayService {
  final String name;

  _MockPaymentService({required super.config, required this.name});

  @override
  Future<PaymentResult> processPayment(PaymentRequest request) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 2));

    return createSuccessResult(
      transactionId: 'MOCK_${DateTime.now().millisecondsSinceEpoch}',
      authorizationCode: 'MOCK_AUTH_${DateTime.now().millisecondsSinceEpoch}',
      message: 'Mock $name payment successful',
      rawResponse: {
        'gateway': name,
        'amount': request.amount,
        'currency': request.currency,
        'timestamp': DateTime.now().toIso8601String(),
      },
    );
  }

  @override
  Future<PaymentResult> voidPayment(String transactionId) async {
    await Future.delayed(const Duration(seconds: 1));

    return createSuccessResult(
      transactionId: transactionId,
      message: 'Mock $name void successful',
      rawResponse: {
        'gateway': name,
        'action': 'void',
        'transactionId': transactionId,
        'timestamp': DateTime.now().toIso8601String(),
      },
    );
  }

  @override
  Future<PaymentResult> refundPayment(
      String transactionId, double amount) async {
    await Future.delayed(const Duration(seconds: 1));

    return createSuccessResult(
      transactionId: 'REFUND_${DateTime.now().millisecondsSinceEpoch}',
      message: 'Mock $name refund successful',
      rawResponse: {
        'gateway': name,
        'action': 'refund',
        'originalTransactionId': transactionId,
        'amount': amount,
        'timestamp': DateTime.now().toIso8601String(),
      },
    );
  }

  @override
  Future<bool> isAvailable() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return true; // Mock gateways are always "available"
  }

  @override
  String getGatewayName() => name;
}
