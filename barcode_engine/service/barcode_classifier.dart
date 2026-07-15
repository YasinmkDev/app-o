import '../model/barcode_scan_result.dart';
import '../model/scale_config.dart';
import 'scale_barcode_decoder.dart';

/// Main entry point for classifying scanned barcodes.
///
/// This service is pure Dart and page‑agnostic. It can be shared across
/// different screens and environments.
class BarcodeClassifier {
  final ScaleConfig _config;

  BarcodeClassifier({ScaleConfig? config})
      : _config = config ?? DefaultScaleConfig.build();

  /// Classifies [raw] as either:
  ///  * [NoneBarcodeResult] (empty / whitespace only)
  ///  * [ScaleBarcodeResult] (if it matches a configured scale format)
  ///  * [ProductBarcodeResult] (fallback)
  BarcodeScanResult classify(String raw) {
    final String normalized = _normalize(raw);
    if (normalized.isEmpty) {
      return NoneBarcodeResult(raw);
    }

    final bool isNumeric = _isNumeric(normalized);
    if (isNumeric) {
      final ScaleBarcodeResult? scale =
          ScaleBarcodeDecoder.tryDecode(normalized, _config);
      if (scale != null) {
        return scale;
      }
    }

    return ProductBarcodeResult(raw, normalized);
  }

  String _normalize(String input) {
    if (input.isEmpty) {
      return '';
    }
    String value = input.trim();
    if (value.isEmpty) {
      return '';
    }
    value = value.replaceAll('', '');
    return value;
  }

  bool _isNumeric(String value) {
    final RegExp pattern = RegExp(r'^[0-9]+$');
    return pattern.hasMatch(value);
  }
}
