import 'package:flutter/material.dart';
import 'package:resturantpos/constants.dart';

BoxDecoration inventoryCardBoxDecoration(BuildContext context) {
  final s = Theme.of(context).colorScheme;
  return BoxDecoration(
    color: s.surfaceContainerHighest,
    borderRadius: BorderRadius.circular(12),
    border: Border.all(
      color: s.outlineVariant.withValues(alpha: 0.65),
    ),
    boxShadow: [
      BoxShadow(
        color: kBlackColor.withValues(alpha: 0.05),
        blurRadius: 10,
        offset: const Offset(0, 2),
      ),
    ],
  );
}

/// Tappable inventory-style list card (theme-aware, no gradients).
class InventoryThemedListCard extends StatelessWidget {
  const InventoryThemedListCard({
    super.key,
    required this.child,
    this.onTap,
    this.margin = const EdgeInsets.only(bottom: 10),
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry margin;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: margin,
      child: Material(
        color: kTransparentColor,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Ink(
            decoration: inventoryCardBoxDecoration(context),
            child: Padding(
              padding: padding,
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Non-tappable surface (e.g. pivot / quantity summary).
class InventoryThemedPanel extends StatelessWidget {
  const InventoryThemedPanel({
    super.key,
    required this.child,
    this.margin = const EdgeInsets.only(bottom: 10),
    this.padding = const EdgeInsets.all(14),
  });

  final Widget child;
  final EdgeInsetsGeometry margin;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: margin,
      child: DecoratedBox(
        decoration: inventoryCardBoxDecoration(context),
        child: Padding(
          padding: padding,
          child: child,
        ),
      ),
    );
  }
}

Widget inventoryKeyValueRow(
  BuildContext context,
  String label,
  String value, {
  int? maxLines,
}) {
  if (value.isEmpty) return const SizedBox.shrink();
  final s = Theme.of(context).colorScheme;
  return Padding(
    padding: EdgeInsets.only(bottom: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 108,
          child: Text(
            label,
            style: TextStyle(
              fontSize: textSmallStyle.fontSize,
              fontWeight: FontWeight.w600,
              color: s.onSurfaceVariant,
              letterSpacing: 0.2,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            maxLines: maxLines,
            overflow: maxLines != null ? TextOverflow.ellipsis : null,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: s.onSurface,
            ),
          ),
        ),
      ],
    ),
  );
}

Color inventoryQuantityColor(ColorScheme scheme, double q) {
  if (q > 0) return const Color(0xFF2E7D32);
  if (q < 0) return const Color(0xFFC62828);
  return scheme.onSurfaceVariant;
}

/// Strong green / red chips (readable in light and dark mode).
/// [displayText] optional formatted label (e.g. number format); sign still from [quantity].
Widget inventoryQuantityPill(
  BuildContext context,
  double quantity, {
  String? displayText,
}) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  final label = displayText ?? quantity.toString();

  if (quantity > 0) {
    final bg = dark ? const Color(0xFF1B5E20) : const Color(0xFFE8F5E9);
    final fg = dark ? const Color(0xFFE8F5E9) : const Color(0xFF1B5E20);
    final border = dark ? const Color(0xFF4CAF50) : const Color(0xFF43A047);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border, width: 1.2),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w800,
          color: fg,
        ),
      ),
    );
  }

  if (quantity < 0) {
    final bg = dark ? const Color(0xFFB71C1C) : const Color(0xFFFFEBEE);
    final fg = dark ? kWhiteColor : const Color(0xFFB71C1C);
    final border = dark ? const Color(0xFFEF5350) : const Color(0xFFE53935);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border, width: 1.2),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w800,
          color: fg,
        ),
      ),
    );
  }

  final scheme = Theme.of(context).colorScheme;
  return Container(
    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 7),
    decoration: BoxDecoration(
      color: scheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(
        color: scheme.outlineVariant.withValues(alpha: 0.7),
      ),
    ),
    child: Text(
      label,
      style: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w800,
        color: scheme.onSurfaceVariant,
      ),
    ),
  );
}
