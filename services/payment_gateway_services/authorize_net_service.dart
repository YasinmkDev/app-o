import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../models/payment_gateway.dart';
import 'base_payment_gateway_service.dart';

/// Authorize.Net Payment Service Implementation
class AuthorizeNetService extends BasePaymentGatewayService {
  static const String _baseUrl = 'https://api.authorize.net/xml/v1/request.api';

  AuthorizeNetService({required super.config});

  @override
  Future<PaymentResult> processPayment(PaymentRequest request) async {
    try {
      if (!validatePaymentRequest(request)) {
        return handleError('INVALID_REQUEST', 'Invalid payment request');
      }

      final apiKey = config.settings['apiKey'] as String?;
      final transactionKey = config.settings['transactionKey'] as String?;

      if (apiKey == null ||
          apiKey.isEmpty ||
          transactionKey == null ||
          transactionKey.isEmpty) {
        return handleError('MISSING_CREDENTIALS',
            'Authorize.Net API credentials not configured');
      }

      // Create charge transaction
      final transaction =
          await _createChargeTransaction(request, apiKey, transactionKey);

      if (transaction['transactionResponse']?['responseCode'] == '1') {
        return createSuccessResult(
          transactionId: transaction['transactionResponse']?['transId'],
          authorizationCode: transaction['transactionResponse']?['authCode'],
          message: 'Payment successful',
          rawResponse: transaction,
        );
      } else {
        return handleError(
          'PAYMENT_FAILED',
          'Payment failed: ${transaction['transactionResponse']?['errors']?[0]?['errorText'] ?? 'Unknown error'}',
          rawResponse: transaction,
        );
      }
    } catch (e) {
      return handleError('NETWORK_ERROR', 'Network error: ${e.toString()}');
    }
  }

  @override
  Future<PaymentResult> voidPayment(String transactionId) async {
    try {
      final apiKey = config.settings['apiKey'] as String?;
      final transactionKey = config.settings['transactionKey'] as String?;

      if (apiKey == null ||
          apiKey.isEmpty ||
          transactionKey == null ||
          transactionKey.isEmpty) {
        return handleError('MISSING_CREDENTIALS',
            'Authorize.Net API credentials not configured');
      }

      // Void transaction
      final transaction =
          await _voidTransaction(transactionId, apiKey, transactionKey);

      if (transaction['transactionResponse']?['responseCode'] == '1') {
        return createSuccessResult(
          transactionId: transactionId,
          message: 'Payment voided successfully',
          rawResponse: transaction,
        );
      } else {
        return handleError(
          'VOID_FAILED',
          'Failed to void payment: ${transaction['transactionResponse']?['errors']?[0]?['errorText'] ?? 'Unknown error'}',
          rawResponse: transaction,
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
      final apiKey = config.settings['apiKey'] as String?;
      final transactionKey = config.settings['transactionKey'] as String?;

      if (apiKey == null ||
          apiKey.isEmpty ||
          transactionKey == null ||
          transactionKey.isEmpty) {
        return handleError('MISSING_CREDENTIALS',
            'Authorize.Net API credentials not configured');
      }

      // Create refund transaction
      final transaction = await _createRefundTransaction(
          transactionId, amount, apiKey, transactionKey);

      if (transaction['transactionResponse']?['responseCode'] == '1') {
        return createSuccessResult(
          transactionId: transaction['transactionResponse']?['transId'],
          message: 'Refund successful',
          rawResponse: transaction,
        );
      } else {
        return handleError(
          'REFUND_FAILED',
          'Failed to refund: ${transaction['transactionResponse']?['errors']?[0]?['errorText'] ?? 'Unknown error'}',
          rawResponse: transaction,
        );
      }
    } catch (e) {
      return handleError('NETWORK_ERROR', 'Network error: ${e.toString()}');
    }
  }

  @override
  Future<bool> isAvailable() async {
    try {
      final apiKey = config.settings['apiKey'] as String?;
      final transactionKey = config.settings['transactionKey'] as String?;

      if (apiKey == null ||
          apiKey.isEmpty ||
          transactionKey == null ||
          transactionKey.isEmpty) {
        return false;
      }

      // Test credentials by making a simple authentication request
      final response = await _makeRequest({
        'authenticateTestRequest': {
          'merchantAuthentication': {
            'name': apiKey,
            'transactionKey': transactionKey,
          }
        }
      });

      return response['messages']?['resultCode'] == 'Ok';
    } catch (e) {
      return false;
    }
  }

  Future<Map<String, dynamic>> _createChargeTransaction(
    PaymentRequest request,
    String apiKey,
    String transactionKey,
  ) async {
    return await _makeRequest({
      'createTransactionRequest': {
        'merchantAuthentication': {
          'name': apiKey,
          'transactionKey': transactionKey,
        },
        'transactionRequest': {
          'transactionType': 'authCaptureTransaction',
          'amount': request.amount.toStringAsFixed(2),
          'currencyCode': request.currency.toUpperCase(),
          'order': {
            'invoiceNumber': request.orderId ??
                DateTime.now().millisecondsSinceEpoch.toString(),
            'description': request.description ?? 'POS Payment',
          },
          'lineItems': {
            'lineItem': {
              'itemId': '1',
              'name': 'Payment',
              'description': request.description ?? 'POS Payment',
              'quantity': '1',
              'unitPrice': request.amount.toStringAsFixed(2),
            }
          }
        }
      }
    });
  }

  Future<Map<String, dynamic>> _voidTransaction(
    String transactionId,
    String apiKey,
    String transactionKey,
  ) async {
    return await _makeRequest({
      'createTransactionRequest': {
        'merchantAuthentication': {
          'name': apiKey,
          'transactionKey': transactionKey,
        },
        'transactionRequest': {
          'transactionType': 'voidTransaction',
          'refTransId': transactionId,
        }
      }
    });
  }

  Future<Map<String, dynamic>> _createRefundTransaction(
    String transactionId,
    double amount,
    String apiKey,
    String transactionKey,
  ) async {
    return await _makeRequest({
      'createTransactionRequest': {
        'merchantAuthentication': {
          'name': apiKey,
          'transactionKey': transactionKey,
        },
        'transactionRequest': {
          'transactionType': 'refundTransaction',
          'refTransId': transactionId,
          'amount': amount.toStringAsFixed(2),
        }
      }
    });
  }

  Future<Map<String, dynamic>> _makeRequest(
      Map<String, dynamic> requestData) async {
    final url = Uri.parse(_baseUrl);

    final headers = {
      'Content-Type': 'application/json',
    };

    final body = json.encode(requestData);

    final response = await http.post(url, headers: headers, body: body);

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception(
          'Authorize.Net API error: ${response.statusCode} - ${response.body}');
    }
  }
}
