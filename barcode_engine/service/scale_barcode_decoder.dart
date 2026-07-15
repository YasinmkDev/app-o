import '../model/barcode_scan_result.dart';
import '../model/scale_config.dart';
import 'ean13_checksum.dart';

/// Service responsible for detecting and decoding EAN‑13 scale barcodes.
class ScaleBarcodeDecoder {
  /// Attempts to decode [s] as a scale barcode according to [config].
  ///
  /// Returns a [ScaleBarcodeResult] if a matching format is found,
  /// otherwise `null`.
  static ScaleBarcodeResult? tryDecode(String s, ScaleConfig config) {
    if (s.length != 13) {
      return null;
    }
    if (!_isNumeric(s)) {
      return null;
    }

    final bool checksumOk = Ean13Checksum.isValid(s);

    final List<ScaleFormat> formats = config.formats;
    int index = 0;
    while (index < formats.length) {
      final ScaleFormat format = formats[index];
      final ScaleBarcodeResult? result =
          _tryDecodeWithFormat(s, format, checksumOk);
      if (result != null) {
        return result;
      }
      index++;
    }

    return null;
  }

  static ScaleBarcodeResult? _tryDecodeWithFormat(
    String s,
    ScaleFormat format,
    bool checksumOk,
  ) {
    if (format.prefixDigits <= 0) {
      return null;
    }
    if (format.prefixDigits > s.length) {
      return null;
    }

    final String prefixStr = s.substring(0, format.prefixDigits);
    if (!_isNumeric(prefixStr)) {
      return null;
    }
    final int prefix = int.parse(prefixStr);
    if (!format.prefixes.contains(prefix)) {
      return null;
    }

    final String plu = _safeSubstring(
      s,
      format.pluStart,
      format.pluLength,
    );
    final String valueDigits = _safeSubstring(
      s,
      format.valueStart,
      format.valueLength,
    );

    if (plu.isEmpty || valueDigits.isEmpty) {
      return null;
    }

    final double decodedValue =
        _decodeFixedDecimal(valueDigits, format.valueDecimals);

    return ScaleBarcodeResult(
      raw: s,
      prefix: prefix,
      plu: plu,
      value: decodedValue,
      valueType: format.valueType,
      checksumOk: checksumOk,
    );
  }

  static String _safeSubstring(String source, int start, int length) {
    if (start < 0 || length <= 0) {
      return '';
    }
    final int endExclusive = start + length;
    if (endExclusive > source.length) {
      return '';
    }
    return source.substring(start, endExclusive);
  }

  static double _decodeFixedDecimal(String digits, int decimals) {
    if (digits.isEmpty) {
      return 0.0;
    }
    if (!_isNumeric(digits)) {
      return 0.0;
    }
    if (decimals <= 0) {
      return double.parse(digits);
    }
    final int integerValue = int.parse(digits);
    final double divisor = _pow10(decimals);
    return integerValue / divisor;
  }

  static double _pow10(int exponent) {
    double result = 1.0;
    int remaining = exponent;
    while (remaining > 0) {
      result *= 10.0;
      remaining--;
    }
    return result;
  }

  static bool _isNumeric(String value) {
    final RegExp pattern = RegExp(r'^[0-9]+$');
    return pattern.hasMatch(value);
  }
}
