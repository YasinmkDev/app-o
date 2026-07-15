import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/global/global_functions.dart';

import '../../../constants.dart';
import '../../../controllers/scale_reader_provider.dart';
import '../../../global/global_vars.dart';

// ---- tweak these to your app styles if needed ----

class OrderControlsBar extends StatelessWidget {
  const OrderControlsBar({
    super.key,
    required this.selectedQuantity,
    required this.onQuantityChanged,
    required this.customQtyController,
  });

  final double selectedQuantity;
  final ValueChanged<double> onQuantityChanged;
  final TextEditingController customQtyController;

  // Keep the strip to the common quantities (Hick's Law ≤7). 0 = "QTY" label,
  // 11 = custom entry field; larger amounts go through the custom field / numpad.
  static const List<int> _qtyOptions = [0, 1, 2, 3, 4, 5, 11];


  @override
  Widget build(BuildContext context) {
     bool validateWeight = (getLocalAdministrationByName(posWeightValidationKey)?["administrationValue"] == "true");
  bool showQuantityStrip = (getLocalAdministrationByName(showProductQuantityListKey)?["administrationValue"] == "true");
  bool showScalePanel =  (getLocalAdministrationByName(showScaleKey)?["administrationValue"] == "true");
  final int deltaBelow = int.parse(getLocalAdministrationByName(scaleWeightDeltaErrorRangeBelowKey)?["administrationValue"] ?? "0");
     final int deltaAbove =  int.parse(getLocalAdministrationByName(scaleWeightDeltaErrorRangeAboveKey)?["administrationValue"] ?? "0");
    return Container(
      width: double.infinity, // full width bar
      padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (showQuantityStrip)
            Expanded(
              flex: 3, // ✅ Qty = 3x Scale
              child: _QtyStrip(
                options: _qtyOptions,
                selected: selectedQuantity,
                onChanged: onQuantityChanged,
                customQtyController: customQtyController,
              ),
            ),
          if (showScalePanel)
            const SizedBox(width: 8),
          if (showScalePanel)
             Expanded(
              flex: 1, // ✅ Scale = 1
              child: _ScalePanel(validateWeight: validateWeight, deltaBelow: deltaBelow, deltaAbove: deltaAbove,), // unchanged from your side
            ),
        ],
      ),
    );
  }
}

/// Qty strip (single line; scrolls horizontally if tight)
class _QtyStrip extends StatelessWidget {
  const _QtyStrip({
    required this.options,
    required this.selected,
    required this.onChanged,
    required this.customQtyController,
  });

  final List<int> options;
  final double selected;
  final ValueChanged<double> onChanged;
  final TextEditingController customQtyController;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: Row(
        children: [
          // Horizontally scrollable buttons so they NEVER wrap
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: options.map((n) {
                  final theme = Theme.of(context);
                  final colorScheme = theme.colorScheme;
                  if (n == 0) {
                    return _chipBox(
                      context: context,
                      width: 74,
                      child: Center(
                        child: Text(
                          "QTY",
                          style: TextStyle(
                            fontSize: 12,
                            color: colorScheme.onSurface,
                          ),
                        ),
                      ),
                      active: selected == n,
                      onTap: () => onChanged(n.toDouble()),
                    );
                  } else if (n == 11) {
                    return _chipBox(
                      context: context,
                      width: 92,
                      active: selected == n,
                      onTap: () => onChanged(n.toDouble()),
                      child: Center(
                        child: TextField(
                          controller: customQtyController,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            color: colorScheme.onSurface,
                          ),
                          onChanged:(v)=> onChanged(double.tryParse(v)??1),
                          decoration: InputDecoration(
                            isDense: true,
                            hintText: "Custom",
                            hintStyle: TextStyle(color: colorScheme.onSurface.withValues(alpha: 0.6)),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            errorBorder: InputBorder.none,
                            disabledBorder: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                            filled: false,
                          ),
                        ),
                      ),
                    );
                  }
                  return _chipBox(
                    context: context,
                    width: 60,
                    child: Center(
                      child: Text(
                        "$n",
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ),
                    active: selected == n,
                    onTap: () => onChanged(n.toDouble()),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chipBox({
    required BuildContext context,
    required Widget child,
    required bool active,
    required VoidCallback onTap,
    double width = 60,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.only(right: 6),
      child: Material(
        color: kTransparentColor,
        child: InkWell(
          onTap: onTap,
          borderRadius: appButtonRadius,
          child: Container(
            width: width,
            height: 44,
            decoration: BoxDecoration(
              color: active ? colorScheme.surfaceContainerHighest : colorScheme.surface,
              borderRadius: appButtonRadius,
              border: Border.all(
                color: colorScheme.outline.withValues(alpha: 0.3),
              ),
            ),
            padding: EdgeInsets.symmetric(horizontal: kPaddingSmall),
            child: child,
          ),
        ),
      ),
    );
  }
}

// Your existing _ScalePanel stays as-is in your project.
// (Kept as a const Expanded child above to preserve your logic / providers.)


// ---------- SCALE panel (uses your Riverpod provider inside) ----------
class _ScalePanel extends ConsumerWidget {
  const _ScalePanel({
    required this.validateWeight,
    required this.deltaBelow,
    required this.deltaAbove,
  });

  final bool validateWeight;
  final int deltaBelow;
  final int deltaAbove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weightAsync = ref.watch(scaleWeightProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: appButtonRadius,
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.3),
        ),
      ),
      padding: EdgeInsets.symmetric(horizontal: kPaddingSmall),
      child: Row(
        children: [
          Text(
            "Scale",
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
            ),
          ),
          Text(
            ":  ",
            style: TextStyle(color: colorScheme.onSurface),
          ),
          weightAsync.when(
            loading: () => SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: colorScheme.onSurface,
              ),
            ),
            error: (e, _) => Text(
              "No device",
              style: TextStyle(color: colorScheme.error),
            ),
            data: (value) {
              // Robust parsing: handles int or decimal strings
              final double weight = _parseWeight(value);
              final bool inRange = weight >= deltaBelow && weight <= deltaAbove;

              // Visual chip for the numeric value
              final Widget weightChip = Container(
                padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 4),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: appButtonRadius,
                  border: Border.all(
                    color: colorScheme.outline.withValues(alpha: 0.3),
                  ),
                ),
                child: Text(
                  _fmt(weight),
                  style: TextStyle(fontSize: 16, color: colorScheme.onSurface),
                ),
              );

              if (validateWeight) {
                return Row(
                  children: [
                    Text(
                      "Weight",
                      style: TextStyle(color: colorScheme.onSurface),
                    ),
                    Text(": ", style: TextStyle(color: colorScheme.onSurface)),
                    weightChip,
                    const SizedBox(width: 8),
                    // Status badge (theme-aware)
                    Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: kPaddingSmall, vertical: 4),
                      decoration: BoxDecoration(
                        color: inRange
                            ? colorScheme.surfaceContainerHighest
                            : colorScheme.errorContainer,
                        border: Border.all(
                          color: inRange
                              ? colorScheme.outline
                              : colorScheme.error,
                          width: 1,
                        ),
                        borderRadius: appButtonRadius,
                      ),
                      child: Text(
                        inRange ? "OK" : "Out of range",
                        style: TextStyle(
                          fontSize: 12,
                          color: inRange
                              ? colorScheme.onSurface
                              : colorScheme.onErrorContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                );
              } else {
                return Row(
                  children: [
                    Text(
                      "Weight",
                      style: TextStyle(color: colorScheme.onSurface),
                    ),
                    Text(": ", style: TextStyle(color: colorScheme.onSurface)),
                    weightChip,
                  ],
                );
              }
            },
          ),
        ],
      ),
    );
  }

  // Parses weight from dynamic provider outputs (string/int/double)
  static double _parseWeight(dynamic v) {
    if (v == null) return 0;
    if (v is num) return v.toDouble();
    final s = v.toString().trim();
    // Allow commas from some locales
    final sNorm = s.replaceAll(',', '.');
    return double.tryParse(sNorm) ?? 0;
  }

  // Format without trailing zeros (e.g., 12, 12.3)
  static String _fmt(double x) {
    if (x == x.roundToDouble()) return x.toInt().toString();
    // keep up to 3 decimals if needed
    final s = x.toStringAsFixed(3);
    return s.replaceFirst(RegExp(r'\.?0+$'), '');
  }
}
