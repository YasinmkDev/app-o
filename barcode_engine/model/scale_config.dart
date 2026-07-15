import 'barcode_scan_result.dart';

/// Configuration holder for one or more scale barcode formats.
class ScaleConfig {
  final List<ScaleFormat> formats;

  const ScaleConfig({required this.formats});
}

/// Describes how a specific scale barcode format is la id out.
class ScaleFormat {
  final int prefixDigits;
  final Set<int> prefixes;
  final int pluStart;
  final int pluLength;
  final int valueStart;
  final int valueLength;
  final ScaleValueType valueType;
  final int valueDecimals;

   ScaleFormat({
    required this.prefixDigits,
    required this.prefixes,
    required this.pluStart,
    required this.pluLength,
    required this.valueStart,
    required this.valueLength,
    required this.valueType,
    required this.valueDecimals,
  });
}

/// Provides the default scale configuration used by the engine.
class DefaultScaleConfig {
  const DefaultScaleConfig._();

  /// Builds the default configuration (formats are ordered from most
  /// specific to most generic).
  static ScaleConfig build() {
    final List<ScaleFormat> formats = <ScaleFormat>[];

    // Format A: prefix 21, weight with 3 decimals.
    formats.add(
      ScaleFormat(
        prefixDigits: 2,
        prefixes: <int>{21},
        pluStart: 2,
        pluLength: 5,
        valueStart: 7,
        valueLength: 5,
        valueType: ScaleValueType.weight,
        valueDecimals: 3,
      ),
    );

    // Format B: prefix 22, price with 2 decimals.
    formats.add(
      ScaleFormat(
        prefixDigits: 2,
        prefixes: <int>{22},
        pluStart: 2,
        pluLength: 5,
        valueStart: 7,
        valueLength: 5,
        valueType: ScaleValueType.price,
        valueDecimals: 2,
      ),
    );

    // Format C: fallback for 20..29 as weight with 3 decimals.
    final Set<int> fallbackPrefixes = <int>{};
    int current = 20;
    while (current <= 29) {
      fallbackPrefixes.add(current);
      current++;
    }

    formats.add(
      ScaleFormat(
        prefixDigits: 2,
        prefixes: fallbackPrefixes,
        pluStart: 2,
        pluLength: 5,
        valueStart: 7,
        valueLength: 5,
        valueType: ScaleValueType.weight,
        valueDecimals: 3,
      ),
    );

    return ScaleConfig(formats: formats);
  }
}


