import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';

import '../../../constants.dart';
import '../../../global/global_functions.dart';
import '../../../models/order_line.dart';
import '../../../utils.dart';

/// Note-like order line card used for payment mode views and split order style displays.
///
/// Visual style follows app theme containers:
/// - Neutral surface-container background
/// - Subtle theme-based section for modifiers
/// - Optional note row
class NoteLikeOrderLineCard extends StatelessWidget {
  const NoteLikeOrderLineCard({
    super.key,
    required this.orderLine,
    this.isMobile = false,
    this.isSelected = false,
    this.onSelectedToggle,
  });

  final OrderLine orderLine;
  final bool isMobile;

  /// Optional selection state (for use cases like split order page).
  final bool isSelected;

  /// Optional callback when selection changes.
  final VoidCallback? onSelectedToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final _filteredModifiers = orderLine.modifiers.where((modifier) {
      if (modifier == null) return false;
      final modifierPrice = getDisplayPriceForItem(Map<String, dynamic>.from(modifier));
      return modifierPrice >= 0;
    }).toList();

    // Theme-based modifiers section (no hard-coded purple/yellow palette).
    final Color modifierColor = isDark
        ? scheme.secondaryContainer.withValues(alpha: 0.45)
        : scheme.secondaryContainer.withValues(alpha: 0.55);
    final Color modifierTextColor = scheme.onSecondaryContainer;

    // Responsive dimensions
    final cardPadding = isMobile ? 6.0 : 8.0;
    final cardMargin = 1.0;
    final titleFontSize = isMobile ? 12.0 : 13.0;
    final priceFontSize = isMobile ? 10.0 : 11.0;
    final labelFontSize = isMobile ? 9.0 : 10.0;
    final modifierFontSize = isMobile ? 10.0 : 11.0;
    final modifierLabelFontSize = isMobile ? 9.0 : 10.0;
    final quantityFontSize = isMobile ? 10.0 : 11.0;
    final spacing = isMobile ? 3.0 : 4.0;
    final modifierSpacing = isMobile ? 4.0 : 6.0;

    // Subtle theme-container variation per line (keeps visual separation).
    final List<Color> noteColors = [
      scheme.surfaceContainerHigh,
      scheme.surfaceContainerHighest,
      scheme.surfaceContainer,
      scheme.surfaceContainerLow,
    ];
    final colorIndex =
        (orderLine.name?.hashCode ?? 0).abs() % noteColors.length;
    final noteColor = noteColors[colorIndex];

    final bool sentToKitchen = orderLine.isPrintToKitchen;
    final Color cardBackground = isSelected
        ? kPrimaryColor.withValues(alpha: 0.15)
        : sentToKitchen
            ? scheme.error.withValues(alpha: 0.08)
            : noteColor;
    final Color cardBorder = isSelected
        ? kPrimaryColor.withValues(alpha: 0.4)
        : sentToKitchen
            ? scheme.error.withValues(alpha: 0.5)
            : scheme.outline.withValues(alpha: isDark ? 0.45 : 0.2);

    return Container(
      margin: EdgeInsets.only(bottom: cardMargin),
      decoration: BoxDecoration(
        color: cardBackground,
        borderRadius: appSurfaceRadius,
        boxShadow: [
          BoxShadow(
            color: scheme.shadow.withValues(alpha: isDark ? 0.35 : 0.06),
            blurRadius: isMobile ? 3 : 4,
            offset: Offset(0, isMobile ? 1 : 1),
            spreadRadius: 0,
          ),
        ],
        border: Border.all(
          color: cardBorder,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: Material(
        color: kTransparentColor,
        child: InkWell(
          onTap: onSelectedToggle,
          borderRadius: appSurfaceRadius,
          child: Padding(
            padding: EdgeInsets.all(cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header row with optional checkbox, name, and quantity
                Row(
                  children: [
                    if (onSelectedToggle != null)
                      Checkbox(
                        value: isSelected,
                        onChanged: (_) => onSelectedToggle?.call(),
                        activeColor: kPrimaryColor,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        visualDensity: VisualDensity.compact,
                      ),
                    Expanded(
                      child: Text(
                        orderLine.name ?? "",
                        style: TextStyle(
                          fontSize: titleFontSize,
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? kPrimaryColor
                              : scheme.onSurface,
                          letterSpacing: isMobile ? 0.2 : 0.3,
                        ),
                        maxLines: isMobile ? 1 : 2,
                        overflow: TextOverflow.clip,
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: isMobile ? 5 : 6,
                        vertical: isMobile ? 2 : 3,
                      ),
                      decoration: BoxDecoration(
                        color: kPrimaryColor.withValues(alpha: 0.15),
                        borderRadius: appSurfaceRadius,
                        border: Border.all(
                          color: kPrimaryColor.withValues(alpha: 0.3),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        '${orderLine.quantity?.toInt() ?? 0}',
                        style: TextStyle(
                          fontSize: quantityFontSize,
                          fontWeight: FontWeight.bold,
                          color: kPrimaryColor,
                        ),
                      ),
                    ),
                  ],
                ),

                // Price row (if price is available)
                if (orderLine.price != null && orderLine.price! >= 0) ...[
                  SizedBox(height: spacing),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        Locales.string(context, "price"),
                        style: TextStyle(
                          fontSize: labelFontSize,
                          color: scheme.onSurfaceVariant,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      Flexible(
                        child: Text(
                          Utils.formatPriceNoZeroCents(orderLine.price!),
                          style: TextStyle(
                            fontSize: priceFontSize,
                            fontWeight: FontWeight.w600,
                            color: scheme.onSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.clip,
                        ),
                      ),
                    ],
                  ),
                ],

                // Matrix info (if exists)
                if (orderLine.matrix != null) ...[
                  SizedBox(height: spacing),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: isMobile ? 8 : 10,
                      vertical: isMobile ? 4 : 6,
                    ),
                    decoration: BoxDecoration(
                      color: kPrimaryColor.withValues(alpha: 0.06),
                      borderRadius: appSurfaceRadius,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          size: isMobile ? 12 : 14,
                          color: kPrimaryColor,
                        ),
                        SizedBox(width: isMobile ? 4 : 6),
                        Expanded(
                          child: Text(
                            orderLine.matrix?["matrix_atributes_name"] ?? "",
                            style: TextStyle(
                              fontSize: isMobile ? 11 : 12,
                              color: kPrimaryColor,
                              fontWeight:
                                  isMobile ? FontWeight.w500 : FontWeight.w400,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                // Modifiers section with soft color (only non-negative priced modifiers)
                if (_filteredModifiers.isNotEmpty) ...[
                  SizedBox(height: modifierSpacing),
                  Container(
                    padding: EdgeInsets.all(isMobile ? 5 : 6),
                    decoration: BoxDecoration(
                      color: modifierColor,
                      borderRadius: appSurfaceRadius,
                      border: Border.all(
                        color: modifierTextColor.withValues(alpha: 0.2),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.add_circle_outline,
                              size: isMobile ? 11 : 12,
                              color: modifierTextColor,
                            ),
                            SizedBox(width: isMobile ? 3 : 4),
                            Text(
                              Locales.string(context, "modifiers"),
                              style: TextStyle(
                                fontSize: modifierLabelFontSize,
                                fontWeight: FontWeight.w600,
                                color: modifierTextColor,
                                letterSpacing: isMobile ? 0.3 : 0.5,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: spacing),
                        ..._filteredModifiers.map((modifier) {
                          final modifierName =
                              modifier["name"] ?? modifier["product_name"] ?? "";
                          final modifierPrice = getDisplayPriceForItem(Map<String, dynamic>.from(modifier));
                          return Padding(
                            padding: EdgeInsets.only(
                              bottom: isMobile ? 2 : 3,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.arrow_right,
                                  size: isMobile ? 10 : 12,
                                  color: modifierTextColor.withValues(alpha: 0.6),
                                ),
                                SizedBox(width: isMobile ? 3 : 4),
                                Expanded(
                                  child: Text(
                                    modifierName.toString(),
                                    style: TextStyle(
                                      fontSize: modifierFontSize,
                                      color: modifierTextColor,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (modifierPrice >= 0)
                                  Flexible(
                                    child: Text(
                                      '+${Utils.formatPrice(modifierPrice)}',
                                      style: TextStyle(
                                        fontSize: isMobile ? 9 : 10,
                                        color: modifierTextColor
                                            .withValues(alpha: 0.8),
                                        fontWeight: FontWeight.w600,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                              ],
                            ),
                          );
                        }).toList(),
                      ],
                    ),
                  ),
                ],

                // Note field (if exists) – show only display note, not __ING__ payload
                if (orderLine.displayNote.isNotEmpty) ...[
                  SizedBox(height: modifierSpacing),
                  Container(
                    padding: EdgeInsets.all(isMobile ? 3 : 4),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerLow,
                      borderRadius: appSurfaceRadius,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.note_outlined,
                          size: isMobile ? 9 : 10,
                          color: scheme.onSurfaceVariant,
                        ),
                        SizedBox(width: isMobile ? 3 : 4),
                        Expanded(
                          child: Text(
                            orderLine.displayNote,
                            style: TextStyle(
                              fontSize: isMobile ? 9 : 10,
                              color: scheme.onSurfaceVariant,
                              fontStyle: FontStyle.italic,
                            ),
                            maxLines: isMobile ? 1 : 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

