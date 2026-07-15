/// CardConnect Credentials Model
/// Represents the credentials needed for CardConnect API integration
class CardConnectCredentials {
  final String merchantId;
  final String apiUsername;
  final String apiPassword;
  final String siteId;
  final String terminalId;
  final bool isProduction;

  const CardConnectCredentials({
    required this.merchantId,
    required this.apiUsername,
    required this.apiPassword,
    required this.siteId,
    required this.terminalId,
    this.isProduction = false,
  });

  /// Validate if all credentials are provided
  bool isValid() {
    return merchantId.isNotEmpty &&
        apiUsername.isNotEmpty &&
        apiPassword.isNotEmpty &&
        siteId.isNotEmpty &&
        terminalId.isNotEmpty;
  }

  /// Get base URL based on environment
  String get baseUrl {
    return isProduction
        ? 'https://fts.cardconnect.com/cardconnect/rest'
        : 'https://fts-uat.cardconnect.com/cardconnect/rest';
  }

  /// Convert to map for storage
  Map<String, dynamic> toMap() {
    return {
      'merchantId': merchantId,
      'apiUsername': apiUsername,
      'apiPassword': apiPassword,
      'siteId': siteId,
      'terminalId': terminalId,
      'isProduction': isProduction,
    };
  }

  /// Create from map
  factory CardConnectCredentials.fromMap(Map<String, dynamic> map) {
    return CardConnectCredentials(
      merchantId: map['merchantId'] ?? '',
      apiUsername: map['apiUsername'] ?? '',
      apiPassword: map['apiPassword'] ?? '',
      siteId: map['siteId'] ?? '',
      terminalId: map['terminalId'] ?? '',
      isProduction: map['isProduction'] ?? false,
    );
  }

  /// Create empty credentials
  factory CardConnectCredentials.empty() {
    return const CardConnectCredentials(
      merchantId: '',
      apiUsername: '',
      apiPassword: '',
      siteId: '',
      terminalId: '',
      isProduction: false,
    );
  }

  /// Copy with modifications
  CardConnectCredentials copyWith({
    String? merchantId,
    String? apiUsername,
    String? apiPassword,
    String? siteId,
    String? terminalId,
    bool? isProduction,
  }) {
    return CardConnectCredentials(
      merchantId: merchantId ?? this.merchantId,
      apiUsername: apiUsername ?? this.apiUsername,
      apiPassword: apiPassword ?? this.apiPassword,
      siteId: siteId ?? this.siteId,
      terminalId: terminalId ?? this.terminalId,
      isProduction: isProduction ?? this.isProduction,
    );
  }
}

/// CardConnect Transaction Response
class CardConnectTransactionResponse {
  final bool success;
  final String? transactionId;
  final String? authorizationCode;
  final String? responseCode;
  final String? responseMessage;
  final double? amount;
  final String? last4;
  final String? cardType;
  final Map<String, dynamic>? rawResponse;

  const CardConnectTransactionResponse({
    required this.success,
    this.transactionId,
    this.authorizationCode,
    this.responseCode,
    this.responseMessage,
    this.amount,
    this.last4,
    this.cardType,
    this.rawResponse,
  });

  factory CardConnectTransactionResponse.fromMap(Map<String, dynamic> map) {
    final respstat = map['respstat'] ?? '';
    final success = respstat == 'A'; // 'A' = Approved

    return CardConnectTransactionResponse(
      success: success,
      transactionId: map['retref'],
      authorizationCode: map['authcode'],
      responseCode: map['respcode'],
      responseMessage: map['resptext'],
      amount: map['amount'] != null
          ? double.tryParse(map['amount'].toString())
          : null,
      last4: map['token']
          ?.toString()
          .substring(map['token'].toString().length - 4),
      cardType: map['account'],
      rawResponse: map,
    );
  }

  factory CardConnectTransactionResponse.error(String message) {
    return CardConnectTransactionResponse(
      success: false,
      responseMessage: message,
    );
  }
}

/// CardConnect Connection Status
class CardConnectConnectionStatus {
  final bool isConnected;
  final String message;
  final DateTime? lastTested;
  final Map<String, dynamic>? details;

  const CardConnectConnectionStatus({
    required this.isConnected,
    required this.message,
    this.lastTested,
    this.details,
  });

  factory CardConnectConnectionStatus.connected({String? message}) {
    return CardConnectConnectionStatus(
      isConnected: true,
      message: message ?? 'Connected successfully',
      lastTested: DateTime.now(),
    );
  }

  factory CardConnectConnectionStatus.disconnected({required String message}) {
    return CardConnectConnectionStatus(
      isConnected: false,
      message: message,
      lastTested: DateTime.now(),
    );
  }
}
