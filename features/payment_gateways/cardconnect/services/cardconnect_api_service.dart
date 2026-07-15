import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/cardconnect_credentials.dart';

/// CardConnect API Service
/// Handles all CardConnect API integration
class CardConnectApiService {
  final CardConnectCredentials credentials;

  CardConnectApiService({required this.credentials});

  /// Test connection to CardConnect API
  Future<CardConnectConnectionStatus> testConnection() async {
    try {
      if (!credentials.isValid()) {
        return CardConnectConnectionStatus.disconnected(
          message: 'Invalid credentials provided',
        );
      }

      // Test with a simple inquire call
      final response = await _makeRequest(
        method: 'GET',
        endpoint: '/inquire/${credentials.merchantId}/1234567890',
      );

      if (response.statusCode == 200 || response.statusCode == 404) {
        // 404 is fine - it means API is accessible but transaction not found
        return CardConnectConnectionStatus.connected(
          message: 'Connection successful',
        );
      } else {
        return CardConnectConnectionStatus.disconnected(
          message: 'Connection failed: ${response.statusCode}',
        );
      }
    } catch (e) {
      return CardConnectConnectionStatus.disconnected(
        message: 'Connection error: ${e.toString()}',
      );
    }
  }

  /// Process authorization (card payment)
  Future<CardConnectTransactionResponse> processAuthorization({
    required double amount,
    required String cardNumber,
    required String expiryDate,
    required String cvv,
    String? cardholderName,
    String? orderId,
  }) async {
    try {
      final requestBody = {
        'merchid': credentials.merchantId,
        'account': cardNumber,
        'expiry': expiryDate,
        'amount': (amount * 100).toStringAsFixed(0), // Amount in cents
        'cvv2': cvv,
        'name': cardholderName ?? '',
        'orderid': orderId ?? DateTime.now().millisecondsSinceEpoch.toString(),
        'capture': 'Y', // Capture immediately
      };

      final response = await _makeRequest(
        method: 'POST',
        endpoint: '/auth',
        body: requestBody,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return CardConnectTransactionResponse.fromMap(data);
      } else {
        return CardConnectTransactionResponse.error(
          'Authorization failed: ${response.statusCode}',
        );
      }
    } catch (e) {
      return CardConnectTransactionResponse.error(
        'Authorization error: ${e.toString()}',
      );
    }
  }

  /// Process void/cancellation
  Future<CardConnectTransactionResponse> processVoid({
    required String transactionId,
  }) async {
    try {
      final requestBody = {
        'merchid': credentials.merchantId,
        'retref': transactionId,
      };

      final response = await _makeRequest(
        method: 'POST',
        endpoint: '/void',
        body: requestBody,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return CardConnectTransactionResponse.fromMap(data);
      } else {
        return CardConnectTransactionResponse.error(
          'Void failed: ${response.statusCode}',
        );
      }
    } catch (e) {
      return CardConnectTransactionResponse.error(
        'Void error: ${e.toString()}',
      );
    }
  }

  /// Process refund
  Future<CardConnectTransactionResponse> processRefund({
    required String transactionId,
    required double amount,
  }) async {
    try {
      final requestBody = {
        'merchid': credentials.merchantId,
        'retref': transactionId,
        'amount': (amount * 100).toStringAsFixed(0),
      };

      final response = await _makeRequest(
        method: 'POST',
        endpoint: '/refund',
        body: requestBody,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return CardConnectTransactionResponse.fromMap(data);
      } else {
        return CardConnectTransactionResponse.error(
          'Refund failed: ${response.statusCode}',
        );
      }
    } catch (e) {
      return CardConnectTransactionResponse.error(
        'Refund error: ${e.toString()}',
      );
    }
  }

  /// Inquire transaction status
  Future<CardConnectTransactionResponse> inquireTransaction({
    required String transactionId,
  }) async {
    try {
      final response = await _makeRequest(
        method: 'GET',
        endpoint: '/inquire/${credentials.merchantId}/$transactionId',
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return CardConnectTransactionResponse.fromMap(data);
      } else {
        return CardConnectTransactionResponse.error(
          'Inquire failed: ${response.statusCode}',
        );
      }
    } catch (e) {
      return CardConnectTransactionResponse.error(
        'Inquire error: ${e.toString()}',
      );
    }
  }

  /// Make HTTP request to CardConnect API
  Future<http.Response> _makeRequest({
    required String method,
    required String endpoint,
    Map<String, dynamic>? body,
  }) async {
    final url = Uri.parse('${credentials.baseUrl}$endpoint');

    // Create basic auth header
    final auth = base64Encode(
      utf8.encode('${credentials.apiUsername}:${credentials.apiPassword}'),
    );

    final headers = {
      'Authorization': 'Basic $auth',
      'Content-Type': 'application/json',
    };

    if (method == 'GET') {
      return await http.get(url, headers: headers);
    } else if (method == 'POST') {
      return await http.post(
        url,
        headers: headers,
        body: body != null ? json.encode(body) : null,
      );
    } else {
      throw Exception('Unsupported HTTP method: $method');
    }
  }
}
