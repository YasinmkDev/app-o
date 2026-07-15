import 'package:flutter/services.dart';

/// CredibanCo Payment Service
/// Handles all CredibanCo SDK integration through method channels
class CredibanCoPaymentService {
  static const MethodChannel _channel = MethodChannel('credibanco_payment');

  // CredibanCo configuration
  static const String _hashCode = 'c7LgS+k=';

  /// Process a card sale through CredibanCo SDK
  ///
  /// [amount] - Transaction amount (max 9 characters)
  /// [tax] - Tax amount (max 9 characters, must not exceed amount)
  /// [tip] - Tip amount (max 9 characters)
  /// [iac] - IAC amount (max 9 characters, must not exceed amount)
  ///
  /// Returns a map with payment result data
  static Future<Map<String, dynamic>> processCardSale({
    required String amount,
    String tax = '0',
    String tip = '0',
    String iac = '0',
  }) async {
    try {
      // Validate inputs
      if (amount.isEmpty || double.tryParse(amount) == null) {
        throw Exception('Invalid amount: $amount');
      }

      final amountValue = double.parse(amount);
      final taxValue = double.parse(tax);
      final iacValue = double.parse(iac);

      // Validate that tax + IAC doesn't exceed amount
      if (taxValue + iacValue > amountValue) {
        throw Exception('Tax + IAC cannot exceed amount');
      }

      final result = await _channel.invokeMethod('processCardSale', {
        'amount': amount,
        'tax': tax,
        'tip': tip,
        'iac': iac,
      });

      return Map<String, dynamic>.from(result);
    } on PlatformException catch (e) {
      return {
        'success': false,
        'error': e.code,
        'message': e.message ?? 'Platform error occurred',
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'UNKNOWN_ERROR',
        'message': e.toString(),
      };
    }
  }

  /// Process a void/annulment through CredibanCo SDK
  ///
  /// [receiptId] - Receipt ID to void
  ///
  /// Returns a map with void result data
  static Future<Map<String, dynamic>> processVoid({
    required String receiptId,
  }) async {
    try {
      if (receiptId.isEmpty) {
        throw Exception('Receipt ID cannot be empty');
      }

      final result = await _channel.invokeMethod('processVoid', {
        'receiptId': receiptId,
      });

      return Map<String, dynamic>.from(result);
    } on PlatformException catch (e) {
      return {
        'success': false,
        'error': e.code,
        'message': e.message ?? 'Platform error occurred',
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'UNKNOWN_ERROR',
        'message': e.toString(),
      };
    }
  }

  /// Process a QR sale through CredibanCo SDK
  ///
  /// [amount] - Transaction amount (max 9 characters)
  /// [tax] - Tax amount (max 9 characters, must not exceed amount)
  /// [tip] - Tip amount (max 9 characters)
  /// [iac] - IAC amount (max 9 characters, must not exceed amount)
  ///
  /// Returns a map with QR payment result data
  static Future<Map<String, dynamic>> processQRSale({
    required String amount,
    String tax = '0',
    String tip = '0',
    String iac = '0',
  }) async {
    try {
      // Validate inputs
      if (amount.isEmpty || double.tryParse(amount) == null) {
        throw Exception('Invalid amount: $amount');
      }

      final amountValue = double.parse(amount);
      final taxValue = double.parse(tax);
      final iacValue = double.parse(iac);

      // Validate that tax + IAC doesn't exceed amount
      if (taxValue + iacValue > amountValue) {
        throw Exception('Tax + IAC cannot exceed amount');
      }

      final result = await _channel.invokeMethod('processQRSale', {
        'amount': amount,
        'tax': tax,
        'tip': tip,
        'iac': iac,
      });

      return Map<String, dynamic>.from(result);
    } on PlatformException catch (e) {
      return {
        'success': false,
        'error': e.code,
        'message': e.message ?? 'Platform error occurred',
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'UNKNOWN_ERROR',
        'message': e.toString(),
      };
    }
  }

  /// Process close/reports through CredibanCo SDK
  ///
  /// Returns a map with closing information
  static Future<Map<String, dynamic>> processClose() async {
    try {
      final result = await _channel.invokeMethod('processClose');
      return Map<String, dynamic>.from(result);
    } on PlatformException catch (e) {
      return {
        'success': false,
        'error': e.code,
        'message': e.message ?? 'Platform error occurred',
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'UNKNOWN_ERROR',
        'message': e.toString(),
      };
    }
  }

  /// Start barcode/QR scanner
  ///
  /// Returns a map with scanned data
  static Future<Map<String, dynamic>> startScanner() async {
    try {
      final result = await _channel.invokeMethod('startScanner');
      return Map<String, dynamic>.from(result);
    } on PlatformException catch (e) {
      return {
        'success': false,
        'error': e.code,
        'message': e.message ?? 'Platform error occurred',
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'UNKNOWN_ERROR',
        'message': e.toString(),
      };
    }
  }

  /// Start NFC reading
  ///
  /// Returns a map with NFC data
  static Future<Map<String, dynamic>> startNFC() async {
    try {
      final result = await _channel.invokeMethod('startNFC');
      return Map<String, dynamic>.from(result);
    } on PlatformException catch (e) {
      return {
        'success': false,
        'error': e.code,
        'message': e.message ?? 'Platform error occurred',
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'UNKNOWN_ERROR',
        'message': e.toString(),
      };
    }
  }

  /// Print receipt using CredibanCo SDK
  ///
  /// [receiptLines] - List of receipt lines in CredibanCo format
  /// Format: ["TEXT,Line 1,FONT_NORMAL,ALIGN_LEFT", "TEXT,Line 2,FONT_BIG,ALIGN_CENTER"]
  ///
  /// Returns a map with print result
  static Future<Map<String, dynamic>> printReceipt({
    required List<String> receiptLines,
  }) async {
    try {
      if (receiptLines.isEmpty) {
        throw Exception('Receipt lines cannot be empty');
      }

      final result = await _channel.invokeMethod('printReceipt', {
        'receiptData': receiptLines,
      });

      return Map<String, dynamic>.from(result);
    } on PlatformException catch (e) {
      return {
        'success': false,
        'error': e.code,
        'message': e.message ?? 'Platform error occurred',
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'UNKNOWN_ERROR',
        'message': e.toString(),
      };
    }
  }

  /// Check Bluetooth status
  ///
  /// Returns a map with Bluetooth status
  static Future<Map<String, dynamic>> checkBluetooth() async {
    try {
      final result = await _channel.invokeMethod('checkBluetooth');
      return Map<String, dynamic>.from(result);
    } on PlatformException catch (e) {
      return {
        'success': false,
        'error': e.code,
        'message': e.message ?? 'Platform error occurred',
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'UNKNOWN_ERROR',
        'message': e.toString(),
      };
    }
  }

  /// Helper method to format amount for CredibanCo SDK
  /// Ensures amount is within 9 character limit and properly formatted
  static String formatAmount(double amount) {
    // Convert to cents if needed, or keep as currency units
    // For now, we'll use currency units as per your existing system
    final formatted = amount.toStringAsFixed(2);
    if (formatted.length > 9) {
      throw Exception('Amount too large for CredibanCo SDK (max 9 characters)');
    }
    return formatted;
  }

  /// Helper method to build receipt lines for CredibanCo printing
  ///
  /// [title] - Receipt title
  /// [items] - List of items with name and price
  /// [total] - Total amount
  /// [paymentInfo] - Payment information (authorization, RRN, etc.)
  ///
  /// Returns list of formatted receipt lines
  static List<String> buildReceiptLines({
    required String title,
    required List<Map<String, dynamic>> items,
    required double total,
    Map<String, dynamic>? paymentInfo,
  }) {
    final lines = <String>[];

    // Title
    lines.add('TEXT,$title,FONT_BIG,ALIGN_CENTER');
    lines.add('TEXT,========================,FONT_NORMAL,ALIGN_CENTER');

    // Items
    for (final item in items) {
      final name = item['name']?.toString() ?? '';
      final price = item['price']?.toString() ?? '0.00';
      lines.add('TEXT,$name,FONT_NORMAL,ALIGN_LEFT');
      lines.add('TEXT,\$$price,FONT_NORMAL,ALIGN_RIGHT');
    }

    lines.add('TEXT,========================,FONT_NORMAL,ALIGN_CENTER');

    // Total
    lines
        .add('TEXT,Total: \$${total.toStringAsFixed(2)},FONT_BIG,ALIGN_CENTER');

    // Payment info
    if (paymentInfo != null) {
      if (paymentInfo['authorizationCode'] != null) {
        lines.add(
            'TEXT,Auth: ${paymentInfo['authorizationCode']},FONT_NORMAL,ALIGN_LEFT');
      }
      if (paymentInfo['rrn'] != null) {
        lines.add('TEXT,RRN: ${paymentInfo['rrn']},FONT_NORMAL,ALIGN_LEFT');
      }
      if (paymentInfo['last4'] != null) {
        lines.add(
            'TEXT,Card: ****${paymentInfo['last4']},FONT_NORMAL,ALIGN_LEFT');
      }
    }

    lines.add('TEXT,========================,FONT_NORMAL,ALIGN_CENTER');
    lines.add('TEXT,Thank you for your business!,FONT_NORMAL,ALIGN_CENTER');

    return lines;
  }

  /// Helper method to parse CredibanCo payment response
  ///
  /// [response] - Raw response from CredibanCo SDK
  ///
  /// Returns structured payment data
  static Map<String, dynamic> parsePaymentResponse(
      Map<String, dynamic> response) {
    return {
      'success': response['success'] ?? false,
      'authorizationCode': response['authorizationCode'],
      'amount': response['amount'],
      'tax': response['tax'],
      'receipt': response['receipt'],
      'rrn': response['rrn'],
      'terminalId': response['terminalId'],
      'timeDate': response['timeDate'],
      'responseCode': response['responseCode'],
      'franchise': response['franchise'],
      'accountType': response['accountType'],
      'quotas': response['quotas'],
      'last4': response['last4'],
      'merchantPosId': response['merchantPosId'],
      'message': response['message'],
      'error': response['error'],
    };
  }
}
