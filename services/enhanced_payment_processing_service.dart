import '../models/payment_gateway.dart';
import '../config/payment_gateway_configs.dart';
import '../services/payment_gateway_factory.dart';
import '../services/api_key_management_service.dart';
import 'payment_gateway_services/payment_gateway_service_factory.dart';
import 'payment_gateway_services/base_payment_gateway_service.dart';

/// Enhanced Payment Processing Service
/// Handles payment processing with multiple gateways
class EnhancedPaymentProcessingService {
  static final Map<String, BasePaymentGatewayService> _serviceCache = {};

  /// Process payment with selected gateway
  static Future<PaymentResult> processPayment({
    required PaymentRequest request,
    required String gatewayId,
    String? countryCode,
  }) async {
    try {
      // Get gateway configuration
      final gatewayConfig = PaymentGatewayConfigs.getGatewayById(gatewayId);
      if (gatewayConfig == null) {
        return PaymentResult.failure(
          errorCode: 'GATEWAY_NOT_FOUND',
          message: 'Payment gateway not found: $gatewayId',
          gatewayType: PaymentGatewayType.stripe, // fallback
        );
      }

      // Check if gateway is available for the country
      if (countryCode != null) {
        final country = CountryCode.values.firstWhere(
          (c) => c.code == countryCode,
          orElse: () => CountryCode.global,
        );

        if (!gatewayConfig.supportedCountries.contains(country) &&
            !gatewayConfig.supportedCountries.contains(CountryCode.global)) {
          return PaymentResult.failure(
            errorCode: 'GATEWAY_NOT_SUPPORTED',
            message: 'Gateway not supported in country: $countryCode',
            gatewayType: gatewayConfig.type,
          );
        }
      }

      // Load API keys for the gateway
      final apiKeys = await ApiKeyManagementService.getApiKeys(gatewayId);
      if (apiKeys.isEmpty &&
          gatewayConfig.type != PaymentGatewayType.credibanco) {
        return PaymentResult.failure(
          errorCode: 'API_KEYS_NOT_CONFIGURED',
          message: 'API keys not configured for gateway: $gatewayId',
          gatewayType: gatewayConfig.type,
        );
      }

      // Update gateway config with API keys
      final updatedConfig = PaymentGatewayConfig(
        id: gatewayConfig.id,
        name: gatewayConfig.name,
        type: gatewayConfig.type,
        integrationType: gatewayConfig.integrationType,
        supportedCountries: gatewayConfig.supportedCountries,
        isActive: gatewayConfig.isActive,
        isVisible: gatewayConfig.isVisible,
        iconPath: gatewayConfig.iconPath,
        settings: {...gatewayConfig.settings, ...apiKeys},
        requiresDeviceCheck: gatewayConfig.requiresDeviceCheck,
        supportedDevices: gatewayConfig.supportedDevices,
      );

      // Get or create service instance
      final service = await _getOrCreateService(updatedConfig);

      // Check if service is available
      final isAvailable = await service.isAvailable();
      if (!isAvailable) {
        return PaymentResult.failure(
          errorCode: 'SERVICE_UNAVAILABLE',
          message: 'Payment service is currently unavailable',
          gatewayType: gatewayConfig.type,
        );
      }

      // Process the payment
      final result = await service.processPayment(request);

      // Log the payment attempt
      await _logPaymentAttempt(request, gatewayConfig, result);

      return result;
    } catch (e) {
      return PaymentResult.failure(
        errorCode: 'PROCESSING_ERROR',
        message: 'Payment processing error: ${e.toString()}',
        gatewayType: PaymentGatewayType.stripe, // fallback
      );
    }
  }

  /// Void a payment
  static Future<PaymentResult> voidPayment({
    required String transactionId,
    required String gatewayId,
  }) async {
    try {
      final service = await _getServiceById(gatewayId);
      if (service == null) {
        return PaymentResult.failure(
          errorCode: 'GATEWAY_NOT_FOUND',
          message: 'Payment gateway not found: $gatewayId',
          gatewayType: PaymentGatewayType.stripe,
        );
      }

      return await service.voidPayment(transactionId);
    } catch (e) {
      return PaymentResult.failure(
        errorCode: 'VOID_ERROR',
        message: 'Payment void error: ${e.toString()}',
        gatewayType: PaymentGatewayType.stripe,
      );
    }
  }

  /// Refund a payment
  static Future<PaymentResult> refundPayment({
    required String transactionId,
    required String gatewayId,
    required double amount,
  }) async {
    try {
      final service = await _getServiceById(gatewayId);
      if (service == null) {
        return PaymentResult.failure(
          errorCode: 'GATEWAY_NOT_FOUND',
          message: 'Payment gateway not found: $gatewayId',
          gatewayType: PaymentGatewayType.stripe,
        );
      }

      return await service.refundPayment(transactionId, amount);
    } catch (e) {
      return PaymentResult.failure(
        errorCode: 'REFUND_ERROR',
        message: 'Payment refund error: ${e.toString()}',
        gatewayType: PaymentGatewayType.stripe,
      );
    }
  }

  /// Get available payment options for a country
  static Future<List<PaymentGatewayConfig>> getAvailablePaymentOptions({
    String? countryCode,
  }) async {
    try {
      final country = countryCode != null
          ? CountryCode.values.firstWhere(
              (c) => c.code == countryCode,
              orElse: () => CountryCode.global,
            )
          : await PaymentGatewayFactory.getCurrentCountry() ?? CountryCode.usa;

      final gateways =
          PaymentGatewayConfigs.getAvailablePaymentOptions(country);
      final availableGateways = <PaymentGatewayConfig>[];

      for (final gateway in gateways) {
        // Add all gateways, regardless of API key status
        // API keys can be configured later through the settings
        availableGateways.add(gateway);
      }
      return availableGateways;
    } catch (e) {
      print('Error getting available payment options: $e');
      return [];
    }
  }

  /// Test gateway connectivity
  static Future<PaymentResult> testGateway(String gatewayId) async {
    try {
      final service = await _getServiceById(gatewayId);
      if (service == null) {
        return PaymentResult.failure(
          errorCode: 'GATEWAY_NOT_FOUND',
          message: 'Payment gateway not found: $gatewayId',
          gatewayType: PaymentGatewayType.stripe,
        );
      }

      final isAvailable = await service.isAvailable();
      if (isAvailable) {
        return PaymentResult.success(
          transactionId: 'TEST_${DateTime.now().millisecondsSinceEpoch}',
          message: 'Gateway test successful',
          gatewayType: service.config.type,
        );
      } else {
        return PaymentResult.failure(
          errorCode: 'GATEWAY_UNAVAILABLE',
          message: 'Gateway is currently unavailable',
          gatewayType: service.config.type,
        );
      }
    } catch (e) {
      return PaymentResult.failure(
        errorCode: 'TEST_ERROR',
        message: 'Gateway test error: ${e.toString()}',
        gatewayType: PaymentGatewayType.stripe,
      );
    }
  }

  /// Get or create service instance
  static Future<BasePaymentGatewayService> _getOrCreateService(
      PaymentGatewayConfig config) async {
    final cacheKey = '${config.id}_${config.type.name}';

    if (_serviceCache.containsKey(cacheKey)) {
      return _serviceCache[cacheKey]!;
    }

    final service = PaymentGatewayServiceFactory.createService(config);
    _serviceCache[cacheKey] = service;

    return service;
  }

  /// Get service by ID
  static Future<BasePaymentGatewayService?> _getServiceById(
      String gatewayId) async {
    try {
      final config = PaymentGatewayConfigs.getGatewayById(gatewayId);
      if (config == null) return null;

      final apiKeys = await ApiKeyManagementService.getApiKeys(gatewayId);
      final updatedConfig = PaymentGatewayConfig(
        id: config.id,
        name: config.name,
        type: config.type,
        integrationType: config.integrationType,
        supportedCountries: config.supportedCountries,
        isActive: config.isActive,
        isVisible: config.isVisible,
        iconPath: config.iconPath,
        settings: {...config.settings, ...apiKeys},
        requiresDeviceCheck: config.requiresDeviceCheck,
        supportedDevices: config.supportedDevices,
      );

      return await _getOrCreateService(updatedConfig);
    } catch (e) {
      return null;
    }
  }

  /// Log payment attempt
  static Future<void> _logPaymentAttempt(
    PaymentRequest request,
    PaymentGatewayConfig config,
    PaymentResult result,
  ) async {
    try {
      // This would typically log to your backend or local database
      print('Payment Attempt Log:');
      print('Gateway: ${config.name}');
      print('Amount: ${request.amount}');
      print('Currency: ${request.currency}');
      print('Success: ${result.success}');
      print('Message: ${result.message}');
      print('Transaction ID: ${result.transactionId}');
      print('Timestamp: ${DateTime.now().toIso8601String()}');
    } catch (e) {
      print('Error logging payment attempt: $e');
    }
  }

  /// Clear service cache
  static void clearCache() {
    _serviceCache.clear();
  }
}
