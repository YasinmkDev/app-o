import '../services/log_service.dart';

/// Safe parsing utilities for order-related operations.
/// These helpers prevent crashes from invalid input and provide default values.
class OrderParsingHelpers {
  /// Safely parse a string to a double, returning a default value on failure.
  ///
  /// [value] - The string to parse
  /// [defaultValue] - The value to return if parsing fails or value is null/empty
  ///
  /// Returns the parsed double, or [defaultValue] if parsing fails.
  static double? safeParseDouble(String? value, {double? defaultValue}) {
    if (value == null || value.isEmpty) return defaultValue;
    try {
      return double.parse(value);
    } catch (e) {
      LogService().log('ERROR', 'Failed to parse double: $value',
          stackTrace: e.toString());
      return defaultValue;
    }
  }

  /// Safely parse a string to an int, returning a default value on failure.
  ///
  /// [value] - The string to parse
  /// [defaultValue] - The value to return if parsing fails or value is null/empty
  ///
  /// Returns the parsed int, or [defaultValue] if parsing fails.
  static int? safeParseInt(String? value, {int? defaultValue}) {
    if (value == null || value.isEmpty) return defaultValue;
    try {
      return int.parse(value);
    } catch (e) {
      LogService().log('ERROR', 'Failed to parse int: $value',
          stackTrace: e.toString());
      return defaultValue;
    }
  }
}
