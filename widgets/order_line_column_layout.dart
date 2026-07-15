import 'package:flutter/material.dart';

/// Shared column model for order-line table header + [OrderLineCard] rows so
/// product / qty / price / total stay aligned at any width (flex + trailing bar).
class OrderLineColumnLayout {
  OrderLineColumnLayout._();

  // Finer-grained flex: Qty needs little room ("×12"), while Price/Total hold
  // large currency values — so give Qty less and Price/Total more. This keeps
  // the numbers from scattering and avoids inconsistent FittedBox down-scaling.
  static const int flexProduct = 5;
  static const int flexQty = 2;
  static const int flexPrice = 3;
  static const int flexTotal = 3;

  /// Space for − / + (two 44px controls + gap).
  static const double trailingQtyControlsWidth = 100;

  /// Fixed column for product info (i) — keeps table aligned with header.
  static const double trailingInfoIconWidth = 44;

  /// Qty-only trailing width (legacy name, same as [trailingQtyControlsWidth]).
  static const double trailingActionsSlotWidth = trailingQtyControlsWidth;

  /// Qty row + info icon (use for header + row when info column is shown).
  static const double trailingQtyAndInfoWidth =
      trailingQtyControlsWidth + trailingInfoIconWidth;

  /// Trailing slot: centered action buttons or empty space for alignment.
  static Widget trailingSlot({
    required double width,
    Widget? child,
  }) {
    if (width <= 0) return const SizedBox.shrink();
    return SizedBox(
      width: width,
      child: child != null ? Center(child: child) : null,
    );
  }

  /// Header spacer matching the row trailing bar (empty [qty] + empty [info] cells).
  static Widget tableHeaderTrailingBar({required bool showInfoColumn}) {
    if (!showInfoColumn) {
      return const SizedBox(width: trailingQtyControlsWidth);
    }
    return const SizedBox(
      width: trailingQtyAndInfoWidth,
      child: Row(
        children: [
          SizedBox(width: trailingQtyControlsWidth),
          SizedBox(width: trailingInfoIconWidth),
        ],
      ),
    );
  }
}
