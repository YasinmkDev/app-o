import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/cardconnect_credentials.dart';
import '../../../../services/api_key_management_service.dart';

/// CardConnect Configuration Manager
/// Handles secure storage and retrieval of CardConnect credentials
class CardConnectConfigManager {
  static const String _configKey = 'cardconnect_config';

  /// Save CardConnect credentials securely
  static Future<bool> saveCredentials(
      CardConnectCredentials credentials) async {
    try {
      // Store each credential securely
      await ApiKeyManagementService.storeApiKeys('cardconnect', {
        'merchantId': credentials.merchantId,
        'apiUsername': credentials.apiUsername,
        'apiPassword': credentials.apiPassword,
        'siteId': credentials.siteId,
        'terminalId': credentials.terminalId,
        'isProduction': credentials.isProduction.toString(),
      });

      // Also store configuration metadata
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
          _configKey,
          json.encode({
            'configured': true,
            'configuredAt': DateTime.now().toIso8601String(),
            'environment': credentials.isProduction ? 'production' : 'sandbox',
          }));

      return true;
    } catch (e) {
      print('Error saving CardConnect credentials: $e');
      return false;
    }
  }

  /// Load CardConnect credentials
  static Future<CardConnectCredentials?> loadCredentials() async {
    try {
      final keys = await ApiKeyManagementService.getApiKeys('cardconnect');

      if (keys.isEmpty) {
        return null;
      }

      return CardConnectCredentials(
        merchantId: keys['merchantId'] ?? '',
        apiUsername: keys['apiUsername'] ?? '',
        apiPassword: keys['apiPassword'] ?? '',
        siteId: keys['siteId'] ?? '',
        terminalId: keys['terminalId'] ?? '',
        isProduction: keys['isProduction'] == 'true',
      );
    } catch (e) {
      print('Error loading CardConnect credentials: $e');
      return null;
    }
  }

  /// Check if CardConnect is configured
  static Future<bool> isConfigured() async {
    try {
      final credentials = await loadCredentials();
      return credentials != null && credentials.isValid();
    } catch (e) {
      return false;
    }
  }

  /// Clear CardConnect configuration
  static Future<bool> clearConfiguration() async {
    try {
      final keys = [
        'merchantId',
        'apiUsername',
        'apiPassword',
        'siteId',
        'terminalId',
        'isProduction'
      ];

      for (final key in keys) {
        await ApiKeyManagementService.removeApiKey('cardconnect', key);
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_configKey);

      return true;
    } catch (e) {
      print('Error clearing CardConnect configuration: $e');
      return false;
    }
  }

  /// Get configuration metadata
  static Future<Map<String, dynamic>> getConfigMetadata() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final configStr = prefs.getString(_configKey);

      if (configStr == null) {
        return {
          'configured': false,
          'configuredAt': null,
          'environment': 'none',
        };
      }

      return json.decode(configStr);
    } catch (e) {
      return {
        'configured': false,
        'configuredAt': null,
        'environment': 'none',
      };
    }
  }

  /// Validate credentials format
  static Map<String, String> validateCredentials(
      CardConnectCredentials credentials) {
    final errors = <String, String>{};

    if (credentials.merchantId.isEmpty) {
      errors['merchantId'] = 'Merchant ID is required';
    } else if (credentials.merchantId.length < 3) {
      errors['merchantId'] = 'Merchant ID must be at least 3 characters';
    }

    if (credentials.apiUsername.isEmpty) {
      errors['apiUsername'] = 'API Username is required';
    } else if (credentials.apiUsername.length < 3) {
      errors['apiUsername'] = 'API Username must be at least 3 characters';
    }

    if (credentials.apiPassword.isEmpty) {
      errors['apiPassword'] = 'API Password is required';
    } else if (credentials.apiPassword.length < 6) {
      errors['apiPassword'] = 'API Password must be at least 6 characters';
    }

    if (credentials.siteId.isEmpty) {
      errors['siteId'] = 'Site ID is required';
    }

    if (credentials.terminalId.isEmpty) {
      errors['terminalId'] = 'Terminal ID is required';
    }

    return errors;
  }
}
