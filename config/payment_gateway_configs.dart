import '../models/payment_gateway.dart';

/// Payment Gateway Configuration Manager
/// Implements the exact logic from the boss design
class PaymentGatewayConfigs {
  // Integration with Payment Process (Local Processors by Country)
  static const bool _integrationWithPaymentProcess = true;

  // Integration with Global Gateways
  static const bool _integrationWithGlobalGateways = true;

  /// Get all payment gateway configurations
  static List<PaymentGatewayConfig> getAllConfigs() {
    return [
      ...getLocalPaymentProcessors(),
      ...getGlobalGateways(),
    ];
  }

  /// Get local payment processors (by country)
  static List<PaymentGatewayConfig> getLocalPaymentProcessors() {
    return [
      // Colombia -> Credibanco, Redebank
      PaymentGatewayConfig(
        id: 'credibanco',
        name: 'Credibanco',
        type: PaymentGatewayType.credibanco,
        integrationType: PaymentIntegrationType.paymentProcessor,
        supportedCountries: [CountryCode.colombia],
        isActive: true,
        isVisible: false, // Special case: Don't show but obligate to have
        iconPath: 'assets/images/credibanco.jpg',
        requiresDeviceCheck: true,
        supportedDevices: ['Nexgo N86', 'Nexgo N6'],
        settings: {
          'hashCode': 'c7LgS+k=',
          'isDefaultForColombia': true,
          'isMandatory': true,
        },
      ),
      PaymentGatewayConfig(
        id: 'redebank',
        name: 'Redebank',
        type: PaymentGatewayType.redebank,
        integrationType: PaymentIntegrationType.paymentProcessor,
        supportedCountries: [CountryCode.colombia],
        isActive: true,
        isVisible: true,
        iconPath: 'assets/images/redebank.png',
        settings: {
          'apiKey': '',
          'merchantId': '',
        },
      ),

      // Israel -> CardCom
      PaymentGatewayConfig(
        id: 'cardcom',
        name: 'CardCom',
        type: PaymentGatewayType.cardcom,
        integrationType: PaymentIntegrationType.paymentProcessor,
        supportedCountries: [CountryCode.israel],
        isActive: true,
        isVisible: true,
        iconPath: 'assets/images/cardcom.png',
        settings: {
          'terminalId': '',
          'username': '',
          'password': '',
        },
      ),

      // USA -> CardConnect, Paya
      PaymentGatewayConfig(
        id: 'cardconnect',
        name: 'CardConnect',
        type: PaymentGatewayType.cardconnect,
        integrationType: PaymentIntegrationType.paymentProcessor,
        supportedCountries: [CountryCode.usa],
        isActive: true,
        isVisible: true,
        iconPath: 'assets/images/cardconnect.png',
        settings: {
          'apiKey': '',
          'merchantId': '',
          'siteId': '',
        },
      ),
      PaymentGatewayConfig(
        id: 'paya',
        name: 'Paya',
        type: PaymentGatewayType.paya,
        integrationType: PaymentIntegrationType.paymentProcessor,
        supportedCountries: [CountryCode.usa],
        isActive: true,
        isVisible: true,
        iconPath: 'assets/images/paya.png',
        settings: {
          'apiKey': '',
          'merchantId': '',
        },
      ),
    ];
  }

  /// Get global gateways (NMI, Authorize.net, Stripe)
  static List<PaymentGatewayConfig> getGlobalGateways() {
    return [
      PaymentGatewayConfig(
        id: 'nmi',
        name: 'NMI',
        type: PaymentGatewayType.nmi,
        integrationType: PaymentIntegrationType.globalGateway,
        supportedCountries: [CountryCode.global],
        isActive: true,
        isVisible: true,
        iconPath: 'assets/images/nmi.png',
        settings: {
          'apiKey': '',
          'merchantId': '',
        },
      ),
      PaymentGatewayConfig(
        id: 'authorize_net',
        name: 'Authorize.net',
        type: PaymentGatewayType.authorizeNet,
        integrationType: PaymentIntegrationType.globalGateway,
        supportedCountries: [CountryCode.global],
        isActive: true,
        isVisible: true,
        iconPath: 'assets/images/authorize_net.png',
        settings: {
          'apiKey': '',
          'transactionKey': '',
          'merchantId': '',
        },
      ),
      PaymentGatewayConfig(
        id: 'stripe',
        name: 'Stripe',
        type: PaymentGatewayType.stripe,
        integrationType: PaymentIntegrationType.globalGateway,
        supportedCountries: [CountryCode.global],
        isActive: true,
        isVisible: true,
        iconPath: 'assets/images/stripe.png',
        settings: {
          'publishableKey': '',
          'secretKey': '',
        },
      ),
    ];
  }

  /// Get payment processors for a specific country
  static List<PaymentGatewayConfig> getPaymentProcessorsForCountry(
      CountryCode country) {
    return getLocalPaymentProcessors()
        .where((config) => config.supportedCountries.contains(country))
        .toList();
  }

  /// Get global gateways
  static List<PaymentGatewayConfig> getGlobalGatewaysForCountry() {
    return getGlobalGateways()
        .where((config) => config.isActive && config.isVisible)
        .toList();
  }

  /// Check if integration with payment process is enabled
  static bool isPaymentProcessIntegrationEnabled() {
    return _integrationWithPaymentProcess;
  }

  /// Check if integration with global gateways is enabled
  static bool isGlobalGatewayIntegrationEnabled() {
    return _integrationWithGlobalGateways;
  }

  /// Get available payment options for a country
  static List<PaymentGatewayConfig> getAvailablePaymentOptions(
      CountryCode country) {
    List<PaymentGatewayConfig> options = [];

    // Add local payment processors if enabled
    if (isPaymentProcessIntegrationEnabled()) {
      final localProcessors = getPaymentProcessorsForCountry(country);

      // Special logic for Credibanco: Don't show if device is Nexgo N86 or N6
      // but it's mandatory by default
      for (final processor in localProcessors) {
        if (processor.type == PaymentGatewayType.credibanco) {
          // Check if device is supported
          if (processor.requiresDeviceCheck) {
            // This will be handled by device detection service
            // For now, add it as mandatory but not visible
            if (processor.settings['isMandatory'] == true) {
              options.add(processor);
            }
          } else {
            options.add(processor);
          }
        } else {
          options.add(processor);
        }
      }
    }

    // Add global gateways if enabled
    if (isGlobalGatewayIntegrationEnabled()) {
      options.addAll(getGlobalGatewaysForCountry());
    }

    return options;
  }

  /// Get default payment processor for a country
  static PaymentGatewayConfig? getDefaultPaymentProcessor(CountryCode country) {
    final processors = getPaymentProcessorsForCountry(country);

    // Check for mandatory processors first (like Credibanco for Colombia)
    final mandatory =
        processors.where((p) => p.settings['isMandatory'] == true).toList();
    if (mandatory.isNotEmpty) {
      return mandatory.first;
    }

    // Return first available processor
    return processors.isNotEmpty ? processors.first : null;
  }

  /// Check if a device is supported for Credibanco
  static bool isDeviceSupportedForCredibanco(String deviceModel) {
    const supportedDevices = ['Nexgo N86', 'Nexgo N6'];
    return supportedDevices.contains(deviceModel);
  }

  /// Get payment gateway by ID
  static PaymentGatewayConfig? getGatewayById(String id) {
    return getAllConfigs().where((config) => config.id == id).firstOrNull;
  }

  /// Get payment gateway by type
  static PaymentGatewayConfig? getGatewayByType(PaymentGatewayType type) {
    return getAllConfigs().where((config) => config.type == type).firstOrNull;
  }
}
