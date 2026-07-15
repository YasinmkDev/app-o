/// Barcode classification types.
enum BarcodeType { none, product, scale }

/// Base class for all barcode classification results.
///
/// This is intentionally simple and immutable to keep it reusable and
/// page‑agnostic.
abstract class BarcodeScanResult {
  final String raw;
  final BarcodeType type;

  const BarcodeScanResult(this.raw, this.type);

  @override
  String toString() {
    return 'BarcodeScanResult(type: $type, raw: $raw)';
  }
}

/// Result used for empty or ignorable scans.
class NoneBarcodeResult extends BarcodeScanResult {
  const NoneBarcodeResult(String raw) : super(raw, BarcodeType.none);

  @override
  String toString() {
    return 'NoneBarcodeResult(raw: $raw)';
  }
}

/// Result for a normal product barcode (non‑scale).
class ProductBarcodeResult extends BarcodeScanResult {
  final String code;

  const ProductBarcodeResult(String raw, this.code)
      : super(raw, BarcodeType.product);

  @override
  String toString() {
    return 'ProductBarcodeResult(code: $code, raw: $raw)';
  }
}

/// Kind of numeric value encoded by a scale barcode.
enum ScaleValueType { weight, price }

/// Result for a successfully decoded scale barcode (EAN‑13).
class ScaleBarcodeResult extends BarcodeScanResult {
  final int prefix;
  final String plu;
  final double value;
  final ScaleValueType valueType;
  final bool checksumOk;

  const ScaleBarcodeResult({
    required String raw,
    required this.prefix,
    required this.plu,
    required this.value,
    required this.valueType,
    required this.checksumOk,
  }) : super(raw, BarcodeType.scale);

  @override
  String toString() {
    return 'ScaleBarcodeResult(prefix: $prefix, plu: $plu, value: $value, '
        'valueType: $valueType, checksumOk: $checksumOk, raw: $raw)';
  }
}


