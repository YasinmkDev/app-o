/// Payment Gateway Types
enum PaymentGatewayType {
  // Local Payment Processors (by country)
  credibanco,
  redebank,
  cardcom,
  cardconnect,
  paya,

  // Global Gateways
  nmi,
  authorizeNet,
  stripe,
}

/// Payment Integration Types
enum PaymentIntegrationType {
  paymentProcessor, // Local processors by country
  globalGateway, // Global gateways
}

/// Country codes for payment processor mapping
enum CountryCode {
  colombia('CO'),
  israel('IL'),
  usa('US'),
  mexico('MX'),
  global('GLOBAL');

  const CountryCode(this.code);
  final String code;
}

/// Payment Gateway Configuration
class PaymentGatewayConfig {
  final String id;
  final String name;
  final PaymentGatewayType type;
  final PaymentIntegrationType integrationType;
  final List<CountryCode> supportedCountries;
  final bool isActive;
  final bool isVisible;
  final String? iconPath;
  final Map<String, dynamic> settings;
  final bool requiresDeviceCheck;
  final List<String>? supportedDevices;

  const PaymentGatewayConfig({
    required this.id,
    required this.name,
    required this.type,
    required this.integrationType,
    required this.supportedCountries,
    this.isActive = true,
    this.isVisible = true,
    this.iconPath,
    this.settings = const {},
    this.requiresDeviceCheck = false,
    this.supportedDevices,
  });

  factory PaymentGatewayConfig.fromMap(Map<String, dynamic> map) {
    return PaymentGatewayConfig(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      type: PaymentGatewayType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => PaymentGatewayType.stripe,
      ),
      integrationType: PaymentIntegrationType.values.firstWhere(
        (e) => e.name == map['integrationType'],
        orElse: () => PaymentIntegrationType.globalGateway,
      ),
      supportedCountries: (map['supportedCountries'] as List<dynamic>?)
              ?.map((e) => CountryCode.values.firstWhere(
                    (c) => c.code == e,
                    orElse: () => CountryCode.global,
                  ))
              .toList() ??
          [CountryCode.global],
      isActive: map['isActive'] ?? true,
      isVisible: map['isVisible'] ?? true,
      iconPath: map['iconPath'],
      settings: Map<String, dynamic>.from(map['settings'] ?? {}),
      requiresDeviceCheck: map['requiresDeviceCheck'] ?? false,
      supportedDevices: (map['supportedDevices'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type.name,
      'integrationType': integrationType.name,
      'supportedCountries': supportedCountries.map((e) => e.code).toList(),
      'isActive': isActive,
      'isVisible': isVisible,
      'iconPath': iconPath,
      'settings': settings,
      'requiresDeviceCheck': requiresDeviceCheck,
      'supportedDevices': supportedDevices,
    };
  }
}

/// Payment Request Model
class PaymentRequest {
  final double amount;
  final String currency;
  final String? description;
  final Map<String, dynamic>? metadata;
  final String? customerId;
  final String? orderId;

  const PaymentRequest({
    required this.amount,
    this.currency = 'USD',
    this.description,
    this.metadata,
    this.customerId,
    this.orderId,
  });

  Map<String, dynamic> toMap() {
    return {
      'amount': amount,
      'currency': currency,
      'description': description,
      'metadata': metadata,
      'customerId': customerId,
      'orderId': orderId,
    };
  }
}

/// Payment Result Model
class PaymentResult {
  final bool success;
  final String? transactionId;
  final String? authorizationCode;
  final String? message;
  final String? errorCode;
  final Map<String, dynamic>? rawResponse;
  final PaymentGatewayType gatewayType;

  const PaymentResult({
    required this.success,
    this.transactionId,
    this.authorizationCode,
    this.message,
    this.errorCode,
    this.rawResponse,
    required this.gatewayType,
  });

  factory PaymentResult.success({
    required String transactionId,
    String? authorizationCode,
    String? message,
    Map<String, dynamic>? rawResponse,
    required PaymentGatewayType gatewayType,
  }) {
    return PaymentResult(
      success: true,
      transactionId: transactionId,
      authorizationCode: authorizationCode,
      message: message,
      rawResponse: rawResponse,
      gatewayType: gatewayType,
    );
  }

  factory PaymentResult.failure({
    required String errorCode,
    String? message,
    Map<String, dynamic>? rawResponse,
    required PaymentGatewayType gatewayType,
  }) {
    return PaymentResult(
      success: false,
      errorCode: errorCode,
      message: message,
      rawResponse: rawResponse,
      gatewayType: gatewayType,
    );
  }
}
