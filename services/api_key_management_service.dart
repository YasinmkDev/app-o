import 'package:shared_preferences/shared_preferences.dart';
import 'package:encrypt/encrypt.dart';

/// API Key Management Service
/// Handles secure storage and retrieval of payment gateway API keys
class ApiKeyManagementService {
  static const String _storagePrefix = 'payment_gateway_keys_';
  static const String _encryptionKey =
      'YourSecretEncryptionKey123456789012345678901234'; // 32 chars

  static final _encrypter = Encrypter(AES(Key.fromBase64(_encryptionKey)));

  /// Store API key securely for a gateway
  static Future<bool> storeApiKey(
      String gatewayId, String keyName, String keyValue) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Encrypt the key value
      final encrypted =
          _encrypter.encrypt(keyValue, iv: IV.fromSecureRandom(16));

      // Store encrypted key
      final key = '$_storagePrefix${gatewayId}_$keyName';
      return await prefs.setString(key, encrypted.base64);
    } catch (e) {
      print('Error storing API key: $e');
      return false;
    }
  }

  /// Retrieve API key for a gateway
  static Future<String?> getApiKey(String gatewayId, String keyName) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = '$_storagePrefix${gatewayId}_$keyName';
      final encryptedValue = prefs.getString(key);

      if (encryptedValue == null) return null;

      // Decrypt the key value
      final encrypted = Encrypted.fromBase64(encryptedValue);
      final decrypted =
          _encrypter.decrypt(encrypted, iv: IV.fromSecureRandom(16));

      return decrypted;
    } catch (e) {
      print('Error retrieving API key: $e');
      return null;
    }
  }

  /// Remove API key for a gateway
  static Future<bool> removeApiKey(String gatewayId, String keyName) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = '$_storagePrefix${gatewayId}_$keyName';
      return await prefs.remove(key);
    } catch (e) {
      print('Error removing API key: $e');
      return false;
    }
  }

  /// Store multiple API keys for a gateway
  static Future<bool> storeApiKeys(
      String gatewayId, Map<String, String> keys) async {
    try {
      bool allSuccess = true;
      for (final entry in keys.entries) {
        final success = await storeApiKey(gatewayId, entry.key, entry.value);
        if (!success) allSuccess = false;
      }
      return allSuccess;
    } catch (e) {
      print('Error storing API keys: $e');
      return false;
    }
  }

  /// Retrieve all API keys for a gateway
  static Future<Map<String, String>> getApiKeys(String gatewayId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs
          .getKeys()
          .where((key) => key.startsWith('$_storagePrefix${gatewayId}_'));

      final result = <String, String>{};
      for (final key in keys) {
        final keyName = key.replaceFirst('$_storagePrefix${gatewayId}_', '');
        final value = await getApiKey(gatewayId, keyName);
        if (value != null) {
          result[keyName] = value;
        }
      }

      return result;
    } catch (e) {
      print('Error retrieving API keys: $e');
      return {};
    }
  }

  /// Check if API keys are configured for a gateway
  static Future<bool> hasApiKeys(String gatewayId) async {
    try {
      final keys = await getApiKeys(gatewayId);
      return keys.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  /// Get gateway configuration with API keys
  static Future<Map<String, dynamic>> getGatewayConfigWithKeys(
      String gatewayId) async {
    try {
      final apiKeys = await getApiKeys(gatewayId);
      return {
        'gatewayId': gatewayId,
        'hasKeys': apiKeys.isNotEmpty,
        'keys': apiKeys,
        'configured': apiKeys.isNotEmpty,
      };
    } catch (e) {
      return {
        'gatewayId': gatewayId,
        'hasKeys': false,
        'keys': {},
        'configured': false,
      };
    }
  }

  /// Validate API key format for different gateways
  static bool validateApiKey(
      String gatewayId, String keyName, String keyValue) {
    switch (gatewayId.toLowerCase()) {
      case 'stripe':
        return _validateStripeKey(keyName, keyValue);
      case 'authorize_net':
        return _validateAuthorizeNetKey(keyName, keyValue);
      case 'credibanco':
        return _validateCredibancoKey(keyName, keyValue);
      default:
        return keyValue.isNotEmpty;
    }
  }

  static bool _validateStripeKey(String keyName, String keyValue) {
    if (keyName == 'publishableKey') {
      return keyValue.startsWith('pk_');
    } else if (keyName == 'secretKey') {
      return keyValue.startsWith('sk_');
    }
    return keyValue.isNotEmpty;
  }

  static bool _validateAuthorizeNetKey(String keyName, String keyValue) {
    if (keyName == 'apiKey') {
      return keyValue.length >=
          20; // Authorize.Net API keys are typically longer
    } else if (keyName == 'transactionKey') {
      return keyValue.length >= 16; // Transaction keys are typically 16+ chars
    }
    return keyValue.isNotEmpty;
  }

  static bool _validateCredibancoKey(String keyName, String keyValue) {
    if (keyName == 'hashCode') {
      return keyValue.isNotEmpty; // Credibanco hash codes vary
    }
    return keyValue.isNotEmpty;
  }

  /// Clear all stored API keys (for testing or reset)
  static Future<bool> clearAllApiKeys() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys =
          prefs.getKeys().where((key) => key.startsWith(_storagePrefix));

      for (final key in keys) {
        await prefs.remove(key);
      }

      return true;
    } catch (e) {
      print('Error clearing API keys: $e');
      return false;
    }
  }
}
