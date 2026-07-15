import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:resturantpos/utils.dart';
import '../constants.dart';
import '../models/order_line.dart';
import 'order_line_column_layout.dart';

class OrderLineCard extends StatefulWidget {
  OrderLineCard({
    Key? key,
    required this.orderLine,
    this.color,
    this.accentColor,
    this.onQuantityIncrease,
    this.onQuantityDecrease,
    this.onRemoveOrderLine,
    this.isUpdating = false,
    this.embedded = false,
    /// When > 0, reserves trailing width for ± (and optional info column) so
    /// columns match [ReusableOrderLineComponent] headers. Use
    /// [OrderLineColumnLayout.trailingQtyAndInfoWidth] when [onProductInfoTap] is set.
    this.columnTableTrailingWidth = 0,
    this.onProductInfoTap,
  }) : super(key: key);

  final OrderLine orderLine;
  final Color? color;

  /// When non-null, used for selected state (bar, background tint, text) instead of theme primary.
  /// Pass e.g. [Theme.of(context).colorScheme.inverseSurface] for neutral selected look in order flow.
  final Color? accentColor;

  /// When true, no outer card container or margin; use when parent wraps this + modifiers in one card.
  final bool embedded;

  final VoidCallback? onQuantityIncrease;
  final VoidCallback? onQuantityDecrease;

  /// Opens product details (e.g. [showProductInfoDialog]). Shown in the fixed info column
  /// when [columnTableTrailingWidth] >= [OrderLineColumnLayout.trailingQtyAndInfoWidth].
  final VoidCallback? onProductInfoTap;

  /// When set, "Remove" in the confirm dialog voids the order line (e.g. removeOrderLine API).
  /// When null, "Remove" falls back to onQuantityDecrease (legacy).
  final VoidCallback? onRemoveOrderLine;
  final bool isUpdating;

  /// Trailing bar width (qty-only or qty+info). Match the header row.
  final double columnTableTrailingWidth;

  @override
  State<OrderLineCard> createState() => _OrderLineCardState();
}

class _OrderLineCardState extends State<OrderLineCard> {
  bool _showRemoveConfirm = false;

  bool get _isQuantityOne =>
      widget.orderLine.quantity != null &&
      (widget.orderLine.quantity! - 1.0).abs() < 0.001;

  void _onMinusPressed() {
    if (_isQuantityOne) {
      setState(() => _showRemoveConfirm = true);
    } else {
      widget.onQuantityDecrease?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isSelected = widget.color != null;
    final orderLine = widget.orderLine;
    final embedded = widget.embedded;
    Color selectedAccent = widget.accentColor ?? colorScheme.primary;
    if (theme.brightness == Brightness.dark && selectedAccent == kPrimaryColor) {
      selectedAccent = const Color(0xFFB388FF); // Lighter purple for dark mode contrast
    }

    // Selected: accent or primary tint; otherwise surface. Print-to-kitchen: error tint.
    Color? cardColor;
    if (orderLine.isPrintToKitchen) {
      cardColor = colorScheme.error.withValues(alpha: 0.08);
    } else if (isSelected) {
      cardColor = selectedAccent.withValues(alpha: 0.08);
    }

    final primaryTextColor =
        isSelected ? selectedAccent : colorScheme.onSurface;
    final secondaryTextColor =
        isSelected ? selectedAccent.withValues(alpha: 0.9) : colorScheme.onSurfaceVariant;

    final hasQuantityControls =
        widget.onQuantityIncrease != null || widget.onQuantityDecrease != null;

    Widget normalContent = Padding(
      key: const ValueKey<bool>(false),
      padding: EdgeInsets.symmetric(
        horizontal: embedded ? 8 : 10,
        vertical: embedded ? 10 : 10,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (!embedded)
                Container(
                  width: 3,
                  height: 28,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? selectedAccent
                        : orderLine.isPrintToKitchen
                            ? colorScheme.error
                            : colorScheme.outline.withValues(alpha: 0.3),
                    borderRadius: appButtonRadius,
                  ),
                ),
              if (!embedded) const SizedBox(width: 8),
              Expanded(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 42),
                  child: _buildOrderLineGridRow(
                    context,
                    theme,
                    orderLine,
                    primaryTextColor,
                    secondaryTextColor,
                    hasQuantityControls,
                  ),
                ),
              ),
            ],
          ),
          if (orderLine.displayNote.isNotEmpty) ...[
            const SizedBox(height: 4),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.7),
                borderRadius: appButtonRadius,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Note: ",
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontSize: textSmallStyle.fontSize,
                    ) ??
                        TextStyle(
                          color: colorScheme.onSurfaceVariant,
                          fontSize: textSmallStyle.fontSize,
                        ),
                  ),
                  Expanded(
                    child: Text(
                      orderLine.displayNote,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontSize: textSmallStyle.fontSize,
                      ) ??
                          TextStyle(
                            color: colorScheme.onSurfaceVariant,
                            fontSize: textSmallStyle.fontSize,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );

    Widget confirmContent = _buildRemoveConfirmContent(context, theme, colorScheme, embedded);

    Widget content = AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (Widget child, Animation<double> animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, -0.25),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
            child: child,
          ),
        );
      },
      child: _showRemoveConfirm ? confirmContent : normalContent,
    );

    if (embedded) return content;

    return Container(
      margin: EdgeInsets.only(bottom: 2),
      decoration: BoxDecoration(
        color: _showRemoveConfirm ? colorScheme.error.withValues(alpha: 0.15) : (cardColor ?? colorScheme.surface),
        borderRadius: appSurfaceRadius,
        border: Border.all(
          color: _showRemoveConfirm
              ? colorScheme.error
              : isSelected
                  ? colorScheme.primary
                  : orderLine.isPrintToKitchen
                      ? colorScheme.error.withValues(alpha: 0.5)
                      : colorScheme.outline.withValues(alpha: 0.2),
          width: isSelected && !_showRemoveConfirm ? 1.5 : 1,
        ),
      ),
      child: content,
    );
  }

  Widget _buildRemoveConfirmContent(
    BuildContext context,
    ThemeData theme,
    ColorScheme colorScheme,
    bool embedded,
  ) {
    final isDark = theme.brightness == Brightness.dark;
    // Dark mode: use a solid dark red so the dialog doesn't look pale
    final panelColor = isDark
        ? const Color(0xFFB71C1C) // Material red 900
        : colorScheme.error.withValues(alpha: 0.95);
    final removeAction = widget.onRemoveOrderLine ?? widget.onQuantityDecrease;
    return Padding(
      key: const ValueKey<bool>(true),
      padding: EdgeInsets.symmetric(
        horizontal: embedded ? 6 : 8,
        vertical: embedded ? 10 : 12,
      ),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: kPaddingSmall),
        decoration: BoxDecoration(
          color: panelColor,
          borderRadius: appButtonRadius,
          boxShadow: [
            BoxShadow(
              color: (isDark ? kBlackColor : colorScheme.error).withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              Locales.string(context, 'order_line_remove_confirm_title'),
              style: theme.textTheme.titleMedium?.copyWith(
                color: kWhiteColor,
                fontWeight: FontWeight.w700,
                fontSize: 16,
                letterSpacing: 0.5,
              ) ?? const TextStyle(
                color: kWhiteColor,
                fontWeight: FontWeight.w700,
                fontSize: 16,
                letterSpacing: 0.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Material(
                  color: kWhiteColor,
                  borderRadius: appButtonRadius,
                  child: InkWell(
                    onTap: () {
                      setState(() => _showRemoveConfirm = false);
                      removeAction?.call();
                    },
                    borderRadius: appButtonRadius,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: kPaddingMedium, vertical: kPaddingSmall),
                      child: Text(
                        Locales.string(
                            context, 'order_line_remove_confirm_action'),
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: isDark ? panelColor : colorScheme.error,
                          fontWeight: FontWeight.w600,
                        ) ?? TextStyle(
                          color: isDark ? panelColor : colorScheme.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Material(
                  color: colorScheme.surfaceContainerHighest,
                  borderRadius: appButtonRadius,
                  child: InkWell(
                    onTap: () {
                      setState(() => _showRemoveConfirm = false);
                    },
                    borderRadius: appButtonRadius,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: kPaddingMedium, vertical: kPaddingSmall),
                      child: Text(
                        Locales.string(context, 'cancel'),
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: colorScheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ) ?? TextStyle(
                          color: colorScheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Same flex proportions as [ReusableOrderLineComponent._buildColumnHeaders]
  /// (2 : 1 : 1 : 1) + optional trailing slot for ± controls.
  Widget _buildOrderLineGridRow(
    BuildContext context,
    ThemeData theme,
    OrderLine orderLine,
    Color primaryTextColor,
    Color secondaryTextColor,
    bool hasQuantityControls,
  ) {
    final nameStyle = theme.textTheme.bodyMedium?.copyWith(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: primaryTextColor,
        ) ??
        TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: primaryTextColor,
        );
    final numStyle = theme.textTheme.bodySmall?.copyWith(
          fontSize: 13,
          color: secondaryTextColor,
        ) ??
        TextStyle(
          fontSize: 13,
          color: secondaryTextColor,
        );
    final totalStyle = theme.textTheme.bodySmall?.copyWith(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: secondaryTextColor,
        ) ??
        TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: secondaryTextColor,
        );

    final qtyText = orderLine.quantity! == orderLine.quantity!.truncate()
        ? "×${orderLine.quantity!.toInt()}"
        : "×${orderLine.quantity!.toStringAsFixed(1)}";

    Widget numericText(String text, TextStyle style) {
      return FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerRight,
        child: Text(
          text,
          style: style,
          textAlign: TextAlign.right,
          maxLines: 1,
          overflow: TextOverflow.clip,
        ),
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          flex: OrderLineColumnLayout.flexProduct,
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              orderLine.name ?? "",
              style: nameStyle,
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
          ),
        ),
        Expanded(
          flex: OrderLineColumnLayout.flexQty,
          child: Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 2),
              child: numericText(qtyText, numStyle),
            ),
          ),
        ),
        Expanded(
          flex: OrderLineColumnLayout.flexPrice,
          child: Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 2),
              child: numericText(
                "\$${Utils.formatPriceNoZeroCents(orderLine.price!)}",
                numStyle,
              ),
            ),
          ),
        ),
        Expanded(
          flex: OrderLineColumnLayout.flexTotal,
          child: Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 2),
              child: numericText(
                "\$${Utils.formatPriceNoZeroCents(orderLine.price! * orderLine.quantity!)}",
                totalStyle,
              ),
            ),
          ),
        ),
        _buildTableTrailingBar(
          context,
          primaryTextColor,
          hasQuantityControls,
        ),
      ],
    );
  }

  /// Qty controls in a fixed-width column; optional [i] icon in a second fixed column.
  Widget _buildTableTrailingBar(
    BuildContext context,
    Color primaryTextColor,
    bool hasQuantityControls,
  ) {
    final tw = widget.columnTableTrailingWidth;
    if (tw <= 0) return const SizedBox.shrink();

    final useInfoColumn =
        tw + 0.5 >= OrderLineColumnLayout.trailingQtyAndInfoWidth;

    if (!useInfoColumn) {
      return OrderLineColumnLayout.trailingSlot(
        width: tw,
        child: hasQuantityControls
            ? _buildQuantityControls(context, primaryTextColor)
            : null,
      );
    }

    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      width: OrderLineColumnLayout.trailingQtyAndInfoWidth,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: OrderLineColumnLayout.trailingQtyControlsWidth,
            child: Center(
              child: hasQuantityControls
                  ? _buildQuantityControls(context, primaryTextColor)
                  : const SizedBox.shrink(),
            ),
          ),
          SizedBox(
            width: OrderLineColumnLayout.trailingInfoIconWidth,
            child: Center(
              child: widget.onProductInfoTap != null
                  ? IconButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints.tightFor(
                        width: 32,
                        height: 32,
                      ),
                      tooltip: Locales.string(context, 'product_details'),
                      style: IconButton.styleFrom(
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        visualDensity: VisualDensity.compact,
                      ),
                      onPressed: widget.onProductInfoTap,
                      icon: Icon(
                        Icons.info_outline,
                        size: 18,
                        color: Theme.of(context).brightness == Brightness.dark ? kWhiteColor : kBlackColor,
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuantityControls(BuildContext context, Color? textColor) {
    final onDecrease = widget.onQuantityDecrease != null
        ? (_isQuantityOne ? _onMinusPressed : widget.onQuantityDecrease)
        : null;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (onDecrease != null)
          _buildQuantityButton(
            context: context,
            icon: Icons.remove,
            onPressed: onDecrease,
          ),
        const SizedBox(width: 4),
        if (widget.onQuantityIncrease != null)
          _buildQuantityButton(
            context: context,
            icon: Icons.add,
            onPressed: widget.onQuantityIncrease,
          ),
      ],
    );
  }

  Widget _buildQuantityButton({
    required BuildContext context,
    required IconData icon,
    required VoidCallback? onPressed,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isEnabled = onPressed != null;
    final isDark = theme.brightness == Brightness.dark;

    return Material(
      color: kTransparentColor,
      child: InkWell(
        onTap: isEnabled ? onPressed : null,
        borderRadius: appButtonRadius,
        child: Container(
          width: kMinTouchTarget,
          height: kMinTouchTarget,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: appButtonRadius,
            color: isEnabled
                ? colorScheme.surfaceContainerHighest
                : colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
            border: Border.all(
              color: colorScheme.outline.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          child: Icon(
            icon,
            size: 20,
            color: isEnabled
                ? (isDark ? kWhiteColor : kBlackColor)
                : colorScheme.outline.withValues(alpha: 0.5),
          ),
        ),
      ),
    );
  }
}
