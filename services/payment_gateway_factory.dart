import '../models/payment_gateway.dart';
import '../config/payment_gateway_configs.dart';
import 'country_detection_service.dart';
import 'device_detection_service.dart';

/// Payment Gateway Factory
/// Handles payment gateway selection based on country and device
class PaymentGatewayFactory {
  static CountryCode? _currentCountry;
  static List<PaymentGatewayConfig>? _availableGateways;

  /// Initialize the factory with country detection
  static Future<void> initialize() async {
    _currentCountry = await CountryDetectionService.detectCountry();
    _availableGateways = _getAvailableGateways();
  }

  /// Get available payment gateways for current country
  static List<PaymentGatewayConfig> getAvailableGateways() {
    if (_availableGateways == null) {
      _availableGateways = _getAvailableGateways();
    }
    return _availableGateways!;
  }

  /// Get available gateways based on current country and device
  static List<PaymentGatewayConfig> _getAvailableGateways() {
    final country = _currentCountry ?? CountryCode.usa;
    final gateways = PaymentGatewayConfigs.getAvailablePaymentOptions(country);

    // Filter based on device capabilities
    return _filterByDeviceCapabilities(gateways);
  }

  /// Filter gateways based on device capabilities
  static List<PaymentGatewayConfig> _filterByDeviceCapabilities(
    List<PaymentGatewayConfig> gateways,
  ) {
    return gateways.where((gateway) {
      // Special handling for Credibanco
      if (gateway.type == PaymentGatewayType.credibanco) {
        // Credibanco should be available if device supports it
        // or if it's mandatory for the country
        return gateway.settings['isMandatory'] == true;
      }

      // For other gateways, check if they're visible and active
      return gateway.isActive && gateway.isVisible;
    }).toList();
  }

  /// Get payment processors for current country
  static List<PaymentGatewayConfig> getPaymentProcessors() {
    final country = _currentCountry ?? CountryCode.usa;
    return PaymentGatewayConfigs.getPaymentProcessorsForCountry(country);
  }

  /// Get global gateways
  static List<PaymentGatewayConfig> getGlobalGateways() {
    return PaymentGatewayConfigs.getGlobalGatewaysForCountry();
  }

  /// Get default payment processor for current country
  static PaymentGatewayConfig? getDefaultPaymentProcessor() {
    final country = _currentCountry ?? CountryCode.usa;
    return PaymentGatewayConfigs.getDefaultPaymentProcessor(country);
  }

  /// Check if payment process integration is enabled
  static bool isPaymentProcessIntegrationEnabled() {
    return PaymentGatewayConfigs.isPaymentProcessIntegrationEnabled();
  }

  /// Check if global gateway integration is enabled
  static bool isGlobalGatewayIntegrationEnabled() {
    return PaymentGatewayConfigs.isGlobalGatewayIntegrationEnabled();
  }

  /// Get current country
  static CountryCode? getCurrentCountry() {
    return _currentCountry;
  }

  /// Set country manually
  static void setCountry(CountryCode country) {
    CountryDetectionService.setCountry(country);
    _currentCountry = country;
    _availableGateways = _getAvailableGateways();
  }

  /// Get payment gateway by ID
  static PaymentGatewayConfig? getGatewayById(String id) {
    return PaymentGatewayConfigs.getGatewayById(id);
  }

  /// Get payment gateway by type
  static PaymentGatewayConfig? getGatewayByType(PaymentGatewayType type) {
    return PaymentGatewayConfigs.getGatewayByType(type);
  }

  /// Check if Credibanco is available and mandatory
  static Future<bool> isCredibancoMandatory() async {
    final country = _currentCountry ?? CountryCode.usa;
    final processors =
        PaymentGatewayConfigs.getPaymentProcessorsForCountry(country);

    final credibanco = processors
        .where((p) => p.type == PaymentGatewayType.credibanco)
        .firstOrNull;

    if (credibanco == null) return false;

    // Check if device supports Credibanco
    final deviceSupported =
        await DeviceDetectionService.isCredibancoSupported();

    // Credibanco is mandatory if it's configured as mandatory for the country
    // and device supports it
    return credibanco.settings['isMandatory'] == true && deviceSupported;
  }

  /// Get payment options summary
  static Future<Map<String, dynamic>> getPaymentOptionsSummary() async {
    final country = _currentCountry ?? CountryCode.usa;
    final deviceInfo = await DeviceDetectionService.getDeviceInfo();
    final availableGateways = getAvailableGateways();
    final paymentProcessors = getPaymentProcessors();
    final globalGateways = getGlobalGateways();
    final credibancoMandatory = await isCredibancoMandatory();

    // Get configured gateways (simplified for now)
    final configuredGateways = <PaymentGatewayConfig>[];

    return {
      'country': {
        'code': country.code,
        'name': CountryDetectionService.getCountryName(country),
        'flag': CountryDetectionService.getCountryFlag(country),
      },
      'device': deviceInfo,
      'integration': {
        'paymentProcess': isPaymentProcessIntegrationEnabled(),
        'globalGateways': isGlobalGatewayIntegrationEnabled(),
      },
      'availableOptions': {
        'total': availableGateways.length,
        'configured': configuredGateways.length,
        'paymentProcessors': paymentProcessors.length,
        'globalGateways': globalGateways.length,
        'credibancoMandatory': credibancoMandatory,
      },
      'gateways': availableGateways.map((g) => g.toMap()).toList(),
      'configuredGateways': configuredGateways.map((g) => g.toMap()).toList(),
    };
  }

  /// Refresh available gateways
  static Future<void> refresh() async {
    await initialize();
  }
}
