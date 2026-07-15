import 'package:intl/intl.dart';
import 'dart:ui';

import 'package:logger/logger.dart';

import 'constants.dart';

class Utils {
  /// Initials for user avatar when there is no profile photo.
  ///
  /// - Two or more words (e.g. `"Noman karimi"`) → first letter of the first
  ///   two words → `"NK"`.
  /// - One word (e.g. `"administrator"`) → first two letters → `"AD"`.
  /// - Empty username → `"?"`.
  static String usernameInitials(String? rawUsername) {
    final trimmed = (rawUsername ?? '').trim();
    if (trimmed.isEmpty) return '?';

    final parts =
        trimmed.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';

    if (parts.length >= 2) {
      final a = _firstChar(parts[0]);
      final b = _firstChar(parts[1]);
      return ('$a$b').toUpperCase();
    }

    final word = parts.first;
    if (word.length >= 2) {
      return word.substring(0, 2).toUpperCase();
    }
    return word.toUpperCase();
  }

  static String _firstChar(String s) =>
      s.isEmpty ? '' : s.substring(0, 1);

  /// Automatically formats price based on device locale
  static String formatPrice(double price) {
    String locale = PlatformDispatcher.instance.locale.toString();
    return NumberFormat.currency(
      locale: locale,
      symbol: "", // Dynamically get currency symbol
    ).format(price);
  }

  /// Like formatPrice but omits decimal part when it is .00 (e.g. 2618.0 → "2,618").
  static String formatPriceNoZeroCents(double price) {
    String locale = PlatformDispatcher.instance.locale.toString();
    final hasCents = price != price.truncate();
    return NumberFormat.currency(
      locale: locale,
      symbol: "",
      decimalDigits: hasCents ? 2 : 0,
    ).format(price);
  }
  static double parseDoubleFromTextField(String text){
    return double.parse(text.isEmpty ? "0.0" : text);
  }
  /// Formats date according to the device's locale
  static String formatDateTimeToISO8601(DateTime? dateTime) {
    if (dateTime == null) return "No date selected";
    return DateFormat("yyyy-MM-ddTHH:mm:ss.SSS'Z'").format(dateTime);
  }
  static String formatDate(DateTime date) {
    String locale = PlatformDispatcher.instance.locale.toString();
    return DateFormat.yMd(locale).format(date);
  }
  static String formatDateAndTime(DateTime date) {
    return DateTimeFormat.dateAndTime(date);
  }


  /// Formats currency based on a custom format string (e.g., 'c2' for 2 decimal places)
  static String formatCurrency(String format, double value) {
    int decimalPlaces = 0;
    if (format.startsWith('c')) {
      decimalPlaces = int.tryParse(format.substring(1)) ?? 0;
    }

    String locale = PlatformDispatcher.instance.locale.toString();

    NumberFormat currencyFormat = NumberFormat.currency(
      locale: locale,
      symbol: getCurrencySymbol(locale),
      decimalDigits: decimalPlaces,
    );

    return currencyFormat.format(value);
  }

  /// Helper function to get the currency symbol for a given locale
  static String getCurrencySymbol(String locale) {
    return NumberFormat.simpleCurrency(locale: locale).currencySymbol;
  }
}

// --- Raw sale-order line maps from API (e.g. GetByPositionAndStatus) ---------

/// True when this row is a modifier line, not a top-level sale line.
/// The API may send [is_modifier] as bool, int (0/1), or use alternate keys.
bool isApiOrderLineModifierRow(Map<dynamic, dynamic> row) {
  final v = row['is_modifier'] ?? row['IsModifier'] ?? row['isModifier'];
  if (v == true) return true;
  if (v == false || v == null) return false;
  if (v is num) return v != 0;
  final s = v.toString().trim().toLowerCase();
  return s == 'true' || s == '1' || s == 'yes';
}

/// Whether [parent_order_line_id] is set to a real parent (not the empty GUID).
bool apiOrderLineRowHasParent(Map<dynamic, dynamic> row) {
  final pid = row['parent_order_line_id'] ?? row['parentOrderLineId'];
  if (pid == null) return false;
  final ps = pid.toString().trim();
  if (ps.isEmpty) return false;
  return ps != nullId;
}

/// Stable line id for deduplicating duplicate entries in [lines] arrays.
String? apiOrderLineRowId(Map<dynamic, dynamic> row) {
  final id = row['order_lines_id'] ??
      row['orderLinesId'] ??
      row['order_line_id'] ??
      row['orderLineId'];
  if (id == null) return null;
  final s = id.toString().trim();
  if (s.isEmpty || s == nullId) return null;
  return s;
}

/// Row must not be shown as a root list item (modifier and/or child of another line).
bool isApiModifierOrChildOrderLineRow(Map<dynamic, dynamic> row) {
  return isApiOrderLineModifierRow(row) || apiOrderLineRowHasParent(row);
}
