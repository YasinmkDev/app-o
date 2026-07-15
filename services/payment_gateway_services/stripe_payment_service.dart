import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../models/payment_gateway.dart';
import 'base_payment_gateway_service.dart';

/// Stripe Payment Service Implementation
class StripePaymentService extends BasePaymentGatewayService {
  static const String _baseUrl = 'https://api.stripe.com/v1';

  StripePaymentService({required super.config});

  @override
  Future<PaymentResult> processPayment(PaymentRequest request) async {
    try {
      if (!validatePaymentRequest(request)) {
        return handleError('INVALID_REQUEST', 'Invalid payment request');
      }

      final apiKey = config.settings['secretKey'] as String?;
      if (apiKey == null || apiKey.isEmpty) {
        return handleError('MISSING_API_KEY', 'Stripe API key not configured');
      }

      // Create payment intent
      final paymentIntent = await _createPaymentIntent(request, apiKey);

      if (paymentIntent['status'] == 'succeeded') {
        return createSuccessResult(
          transactionId: paymentIntent['id'],
          authorizationCode: paymentIntent['latest_charge'],
          message: 'Payment successful',
          rawResponse: paymentIntent,
        );
      } else {
        return handleError(
          'PAYMENT_FAILED',
          'Payment failed: ${paymentIntent['last_payment_error']?['message'] ?? 'Unknown error'}',
          rawResponse: paymentIntent,
        );
      }
    } catch (e) {
      return handleError('NETWORK_ERROR', 'Network error: ${e.toString()}');
    }
  }

  @override
  Future<PaymentResult> voidPayment(String transactionId) async {
    try {
      final apiKey = config.settings['secretKey'] as String?;
      if (apiKey == null || apiKey.isEmpty) {
        return handleError('MISSING_API_KEY', 'Stripe API key not configured');
      }

      // Cancel payment intent
      final response = await _makeRequest(
        'POST',
        '/payment_intents/$transactionId/cancel',
        apiKey,
      );

      if (response['status'] == 'canceled') {
        return createSuccessResult(
          transactionId: transactionId,
          message: 'Payment voided successfully',
          rawResponse: response,
        );
      } else {
        return handleError(
          'VOID_FAILED',
          'Failed to void payment: ${response['last_payment_error']?['message'] ?? 'Unknown error'}',
          rawResponse: response,
        );
      }
    } catch (e) {
      return handleError('NETWORK_ERROR', 'Network error: ${e.toString()}');
    }
  }

  @override
  Future<PaymentResult> refundPayment(
      String transactionId, double amount) async {
    try {
      final apiKey = config.settings['secretKey'] as String?;
      if (apiKey == null || apiKey.isEmpty) {
        return handleError('MISSING_API_KEY', 'Stripe API key not configured');
      }

      // Create refund
      final refund = await _makeRequest(
        'POST',
        '/refunds',
        apiKey,
        data: {
          'payment_intent': transactionId,
          'amount': (amount * 100).round(), // Convert to cents
        },
      );

      if (refund['status'] == 'succeeded') {
        return createSuccessResult(
          transactionId: refund['id'],
          message: 'Refund successful',
          rawResponse: refund,
        );
      } else {
        return handleError(
          'REFUND_FAILED',
          'Failed to refund: ${refund['reason'] ?? 'Unknown error'}',
          rawResponse: refund,
        );
      }
    } catch (e) {
      return handleError('NETWORK_ERROR', 'Network error: ${e.toString()}');
    }
  }

  @override
  Future<bool> isAvailable() async {
    try {
      final apiKey = config.settings['secretKey'] as String?;
      if (apiKey == null || apiKey.isEmpty) return false;

      // Test API key by making a simple request
      final response = await _makeRequest('GET', '/account', apiKey);
      return response['id'] != null;
    } catch (e) {
      return false;
    }
  }

  Future<Map<String, dynamic>> _createPaymentIntent(
      PaymentRequest request, String apiKey) async {
    return await _makeRequest(
      'POST',
      '/payment_intents',
      apiKey,
      data: {
        'amount': (request.amount * 100).round(), // Convert to cents
        'currency': request.currency.toLowerCase(),
        'description': request.description ?? 'POS Payment',
        'metadata': {
          'order_id': request.orderId ?? '',
          'customer_id': request.customerId ?? '',
          ...?request.metadata,
        },
      },
    );
  }

  Future<Map<String, dynamic>> _makeRequest(
    String method,
    String endpoint,
    String apiKey, {
    Map<String, dynamic>? data,
  }) async {
    final url = Uri.parse('$_baseUrl$endpoint');

    final headers = {
      'Authorization': 'Bearer $apiKey',
      'Content-Type': 'application/x-www-form-urlencoded',
    };

    http.Response response;

    if (method == 'GET') {
      response = await http.get(url, headers: headers);
    } else if (method == 'POST') {
      final body = data != null ? _encodeFormData(data) : '';
      response = await http.post(url, headers: headers, body: body);
    } else {
      throw Exception('Unsupported HTTP method: $method');
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return json.decode(response.body);
    } else {
      final error = json.decode(response.body);
      throw Exception(
          'Stripe API error: ${error['error']?['message'] ?? response.body}');
    }
  }

  String _encodeFormData(Map<String, dynamic> data) {
    return data.entries
        .map((e) =>
            '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value.toString())}')
        .join('&');
  }
}
