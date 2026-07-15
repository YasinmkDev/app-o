/// Public exports for the barcode engine module.
///
/// Example (page‑agnostic) usage:
///
/// ```dart
/// final classifier = BarcodeClassifier();
/// final BarcodeScanResult result = classifier.classify(scannedString);
/// if (result.type == BarcodeType.scale) {
///   final ScaleBarcodeResult scale = result as ScaleBarcodeResult;
///   // Use scale.plu and scale.value here.
/// } else if (result.type == BarcodeType.product) {
///   final ProductBarcodeResult product = result as ProductBarcodeResult;
///   // Use product.code for normal lookup.
/// }
/// ```
library barcode_engine;

export 'model/barcode_scan_result.dart';
export 'model/scale_config.dart';
export 'service/barcode_classifier.dart';
export 'service/ean13_checksum.dart';
export 'service/scale_barcode_decoder.dart';
