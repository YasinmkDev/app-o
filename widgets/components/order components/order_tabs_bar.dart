import 'package:flutter/cupertino.dart';
import 'package:resturantpos/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../constants.dart';
import '../../../controllers/order/multi_order_state_notifier.dart';
import '../../../controllers/order/pos_order_state_notifier.dart';
import '../../../models/order_tab.dart';
import '../../../utils.dart';

/// Compact tabs bar that can be reused on both desktop and mobile order screens.
/// It is shown only when the multi‑tab feature flag is enabled in the parent.
///
/// This widget is intentionally UI‑only. All business logic (creating/cancelling
/// orders, switching tabs, etc.) is delegated to the callbacks provided by the
/// parent screen / controller.
class OrderTabsBar extends ConsumerWidget {
  const OrderTabsBar({
    super.key,
    required this.onTabSelected,
    required this.onRequestCloseTab,
    required this.onRequestNewTab,
    this.isDarkMode = false,
    this.trailingWidget,
  });

  /// Called when the user taps on a tab chip.
  final ValueChanged<OrderTab> onTabSelected;

  /// Called when the user taps the close (X) icon on a tab.
  final ValueChanged<OrderTab> onRequestCloseTab;

  /// Called when the user taps the "+ New order" chip.
  final VoidCallback onRequestNewTab;

  /// Whether to render using dark background colors.
  final bool isDarkMode;

  /// Optional widget to display at the trailing end of the tabs bar.
  final Widget? trailingWidget;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final multiState = ref.watch(multiOrderStateNotifierProvider);
    final posOrderState = ref.watch(posOrderStateNotifierProvider);
    final tabs = multiState.tabs;

    if (tabs.isEmpty) {
      // Should not normally happen, but keep UI safe.
      return const SizedBox.shrink();
    }

    final activeId = multiState.activeTabId ?? tabs.first.id;

    /// Live total for active tab; last saved snapshot for others (from tab switch).
    double tabTotal(OrderTab tab, bool isActive) {
      if (isActive) return posOrderState.totalOrder;
      final saved = multiState.tabOrderStates[tab.id];
      if (saved != null) return saved.totalOrder;
      return tab.total;
    }

    // Two-line tabs (label + total): compact height; chips size to content (+ padding).
    // Grow with the accessibility text scale so the two-line "#646 / total"
    // chip never overflows a fixed 42px row.
    final double tabRowHeight = MediaQuery.textScalerOf(context).scale(42.0);
    const double tabTextMaxWidth = 112.0;
    final colorScheme = Theme.of(context).colorScheme;
    final isDarkTheme = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      // Both insets match the toolbar / search / categories (16px) so the order
      // tabs share the same left edge — and the trailing customer chip shares
      // the same right edge — as the rest of the left column.
      padding: const EdgeInsets.fromLTRB(16, 3, 16, 3),
      decoration: BoxDecoration(
        // Transparent in dark mode so the bar inherits the exact background of
        // the panel it sits in (was a flat grey that clashed with the navy panel).
        color: isDarkMode ? kTransparentColor : kGreyColor.withValues(alpha: 0.1),
        border: Border(
          bottom: BorderSide(
            color: kGreyColor.withValues(alpha: 0.25),
            width: 1,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Tabs list (horizontally scrollable if needed)
          Expanded(
            child: SizedBox(
              height: tabRowHeight,
              child: ListView.separated(
                padding: EdgeInsets.zero,
                scrollDirection: Axis.horizontal,
                shrinkWrap: true,
                physics: const ClampingScrollPhysics(),
                itemCount: tabs.length,
                separatorBuilder: (_, __) => const SizedBox(width: 4),
                itemBuilder: (context, index) {
                  final tab = tabs[index];
                  final bool isActive = tab.id == activeId;
                  final totalValue = tabTotal(tab, isActive);
                  final totalLabel = Utils.formatPrice(totalValue);

                  final statusColor = tab.statusColor(context);
                  final statusIcon = tab.statusIcon;

                  // Theme-neutral tabs: use surfaceContainerHighest for bg, onSurface for text/icon
                  // Semantic (green/red/yellow/orange) keep their color; otherwise neutral
                  final isSemantic = statusColor == kGreenColor ||
                      statusColor == kRedColor ||
                      statusColor == kOrangeColor ||
                      statusColor == (kYellowColor ?? kOrangeColor) ||
                      statusColor == colorScheme.primary;
                  final color = isSemantic
                      ? statusColor
                      : colorScheme.onSurface;
                  // Selected tab: crisp white background (light) or solid dark (dark).
                  final bgColor = isSemantic
                      ? (isActive
                          ? statusColor.withValues(alpha: 0.25)
                          : statusColor.withValues(alpha: 0.1))
                      : (isActive
                          ? (isDarkTheme ? const Color(0xFF2C2C35) : kWhiteColor)
                          : (isDarkTheme ? kBlackColor.withValues(alpha: 0.2) : kGreyColor.withValues(alpha: 0.08)));

                  final borderColor = isSemantic
                      ? color.withValues(alpha: isActive ? 0.8 : 0.4)
                      : (isActive
                          ? (isDarkTheme ? const Color(0xFF8B5CF6).withValues(alpha: 0.6) : colorScheme.primary.withValues(alpha: 0.3))
                          : (isDarkTheme ? kWhiteColor.withValues(alpha: 0.05) : kGreyColor.withValues(alpha: 0.15)));

                  final borderWidth = isActive ? 1.5 : 1.0;

                  final textColor = isActive
                      ? (isDarkTheme ? kWhiteColor : kBlackColor)
                      : (isDarkTheme ? kWhiteColor.withValues(alpha: 0.7) : kBlackColor.withValues(alpha: 0.6));

                  final iconColor = isSemantic
                      ? color
                      : (isActive
                          ? (isDarkTheme ? const Color(0xFF8B5CF6) : colorScheme.primary)
                          : (isDarkTheme ? kWhiteColor.withValues(alpha: 0.5) : kBlackColor.withValues(alpha: 0.4)));

                  return SizedBox(
                    height: tabRowHeight,
                    child: InkWell(
                      borderRadius: roundedRadiusBy5,
                      onTap: () => onTabSelected(tab),
                      child: IntrinsicWidth(
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: bgColor,
                            borderRadius: roundedRadiusBy5,
                            border: Border.all(
                              color: borderColor,
                              width: borderWidth,
                            ),
                            boxShadow: isActive && !isSemantic
                                ? [
                                    BoxShadow(
                                      color: isDarkTheme 
                                          ? const Color(0xFF8B5CF6).withValues(alpha: 0.08) 
                                          : kBlackColor.withValues(alpha: 0.06),
                                      blurRadius: 10,
                                      spreadRadius: 1,
                                      offset: const Offset(0, 2),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Icon(
                                statusIcon,
                                size: 18,
                                color: iconColor,
                              ),
                              const SizedBox(width: 6),
                              ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth: tabTextMaxWidth,
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      tab.label,
                                      style: TextStyle(
                                        fontSize: textSmallStyle.fontSize,
                                        height: 1.1,
                                        fontWeight: isActive
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        color: textColor,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                    ),
                                    const SizedBox(height: 1),
                                    Text(
                                      totalLabel,
                                      style: TextStyle(
                                        fontSize: 9,
                                        height: 1.1,
                                        fontWeight: isActive
                                            ? FontWeight.w700
                                            : FontWeight.w600,
                                        color: textColor
                                            .withValues(alpha: isActive ? 1.0 : 0.7),
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                    ),
                                  ],
                                ),
                              ),
                              if (tabs.length > 1) ...[
                                const SizedBox(width: 4),
                                Material(
                                  color: kTransparentColor,
                                  child: InkWell(
                                    onTap: () => onRequestCloseTab(tab),
                                    customBorder: const CircleBorder(),
                                    child: Padding(
                                      padding: EdgeInsets.all(2),
                                      child: Icon(
                                        Icons.close_rounded,
                                        size: 14,
                                        color: iconColor.withValues(alpha: 0.8),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          if (trailingWidget != null) ...[
            const SizedBox(width: 8),
            trailingWidget!,
          ],
        ],
      ),
    );
  }
}
