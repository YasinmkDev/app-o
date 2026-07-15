import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/payment_gateway.dart';

/// Country Detection Service
/// Detects user's country for payment gateway selection
class CountryDetectionService {
  static const String _ipGeolocationUrl = 'http://ip-api.com/json';
  static CountryCode? _cachedCountry;
  static DateTime? _lastDetection;

  /// Detect country from IP address
  static Future<CountryCode> detectCountry() async {
    // Return cached result if available and recent (within 1 hour)
    if (_cachedCountry != null &&
        _lastDetection != null &&
        DateTime.now().difference(_lastDetection!).inHours < 1) {
      return _cachedCountry!;
    }

    try {
      final response = await http.get(
        Uri.parse(_ipGeolocationUrl),
        headers: {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final countryCode = data['countryCode'] as String?;

        if (countryCode != null) {
          _cachedCountry = _mapCountryCode(countryCode);
          _lastDetection = DateTime.now();
          return _cachedCountry!;
        }
      }
    } catch (e) {
      print('Error detecting country: $e');
    }

    // Fallback to default country
    _cachedCountry = CountryCode.usa; // Default fallback
    _lastDetection = DateTime.now();
    return _cachedCountry!;
  }

  /// Map country code string to CountryCode enum
  static CountryCode _mapCountryCode(String countryCode) {
    switch (countryCode.toUpperCase()) {
      case 'CO':
        return CountryCode.colombia;
      case 'IL':
        return CountryCode.israel;
      case 'US':
        return CountryCode.usa;
      case 'MX':
        return CountryCode.mexico;
      default:
        return CountryCode.global;
    }
  }

  /// Set country manually (for testing or user selection)
  static void setCountry(CountryCode country) {
    _cachedCountry = country;
    _lastDetection = DateTime.now();
  }

  /// Get current detected country
  static CountryCode? getCurrentCountry() {
    return _cachedCountry;
  }

  /// Clear cached country (force re-detection)
  static void clearCache() {
    _cachedCountry = null;
    _lastDetection = null;
  }

  /// Get country name from CountryCode
  static String getCountryName(CountryCode country) {
    switch (country) {
      case CountryCode.colombia:
        return 'Colombia';
      case CountryCode.israel:
        return 'Israel';
      case CountryCode.usa:
        return 'United States';
      case CountryCode.mexico:
        return 'Mexico';
      case CountryCode.global:
        return 'Global';
    }
  }

  /// Get country flag emoji
  static String getCountryFlag(CountryCode country) {
    switch (country) {
      case CountryCode.colombia:
        return '🇨🇴';
      case CountryCode.israel:
        return '🇮🇱';
      case CountryCode.usa:
        return '🇺🇸';
      case CountryCode.mexico:
        return '🇲🇽';
      case CountryCode.global:
        return '🌍';
    }
  }
}
