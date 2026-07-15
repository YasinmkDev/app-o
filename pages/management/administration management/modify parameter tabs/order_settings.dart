// order_settings.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../constants.dart';
import '../../../../data/administration_metadata.dart';
import '../../../../global/global_functions.dart';
import '../../../../global/global_vars.dart';
import '../../../../widgets/components/order components/category_location_selector.dart';
import '../modify components/custom_switch_elevated_card.dart';
import '../modify_parameters.dart';

/// Redesigned OrderSettings:
/// - Responsive grid (1–4 columns depending on width)
/// - No wasted empty space
/// - Beautiful cards with consistent padding and shadows
/// - Keeps your existing data (orderAdministrations + the 2 selectors)
class OrderSettings extends ConsumerStatefulWidget {
  const OrderSettings({super.key});

  @override
  ConsumerState<OrderSettings> createState() => _OrderSettingsState();
}

class _OrderSettingsState extends ConsumerState<OrderSettings> {
  bool _isBoolLike(dynamic v) {
    // Treat null as boolean (will default to false)
    if (v == null) return true;
    final s = v.toString().toLowerCase();
    return s == 'true' || s == 'false' || s == "True" || s == "False";
  }

  bool _isNumberLike(dynamic v) {
    if (v == null) return false;
    return double.tryParse(v.toString()) != null;
  }

  @override
  Widget build(BuildContext context) {
    final searchQuery = ref.watch(searchQueryProvider).toLowerCase();
    final Map<String, _GroupedSettings> grouped = {};

    void addToGroup(String groupKey, int order, Widget card) {
      final entry =
          grouped.putIfAbsent(groupKey, () => _GroupedSettings(order));
      entry.cards.add(card);
    }

    for (final element in orderAdministrations) {
      if (element == null) continue;

      final value = element["administrationValue"];
      final name = element["administrationName"] ?? "";

      // Skip Category List Location and POS Order Lines Position - they have their own widgets
      if (name == categoryListLocationKey || name == posOrderLinePositionKey) {
        continue;
      }

      // Filter based on search query
      if (searchQuery.isNotEmpty && !name.toLowerCase().contains(searchQuery)) {
        continue;
      }

      Widget card;
      // Customer selection method is a fixed 0/1/2 choice -> radio selector
      if (name == showCustomerSelectionMethodeKey) {
        card = CustomChoiceSettingCard(
          administration: element,
          text: name,
          options: customerSelectionMethodOptions,
        );
      }
      // If value is null, treat as boolean (default to false)
      else if (value == null || _isBoolLike(value)) {
        card = CustomSwitchElevatedCard(
          administration: element,
          text: name,
        );
      } else if (_isNumberLike(value)) {
        card = CustomNumberSettingCard(
          administration: element,
          text: name,
        );
      } else {
        // For other types (strings, etc.), try to show as boolean
        card = CustomSwitchElevatedCard(
          administration: element,
          text: name,
        );
      }

      final groupKey = AdministrationMetadata.groupKey(name);
      final order = AdministrationMetadata.groupOrderFor(name);
      addToGroup(groupKey, order, card);
    }

    addToGroup(
      AdministrationGroups.catalogPresentation,
      AdministrationGroupOrder.catalogPresentation,
      _SettingCard(
        child: WidgetLocationSelector(
          administration: getLocalAdministrationByName(categoryListLocationKey),
          options: const ['LEFT', 'RIGHT', 'TOP', 'BOTTOM', 'NON'],
          text: 'category_list_location',
        ),
      ),
    );

    addToGroup(
      AdministrationGroups.checkoutWorkflow,
      AdministrationGroupOrder.checkoutWorkflow,
      _SettingCard(
        child: WidgetLocationSelector(
          administration: getLocalAdministrationByName(posOrderLinePositionKey),
          options: const ['LEFT', 'RIGHT'],
          text: "pos_order_lines_position",
        ),
      ),
    );

    final sortedGroups = grouped.entries.toList()
      ..sort((a, b) => a.value.order.compareTo(b.value.order));

    return LayoutBuilder(
      builder: (context, constraints) {
        const double minGroupWidth = 360;
        const double horizontalPadding = 16 * 2;
        const double groupSpacing = 16;
        final double availableWidth = (constraints.maxWidth - horizontalPadding)
            .clamp(200, constraints.maxWidth);

        int groupColumns =
            ((availableWidth + groupSpacing) / (minGroupWidth + groupSpacing))
                .floor();
        groupColumns = groupColumns.clamp(1, 3);

        final double sectionWidth = groupColumns == 1
            ? availableWidth
            : (availableWidth - groupSpacing * (groupColumns - 1)) /
                groupColumns;

        Widget buildGroupSection(MapEntry<String, _GroupedSettings> entry) {
          final cards = entry.value.cards;
          final double internalAvailable = sectionWidth;
          const double minTileWidth = 320;
          const double spacing = 12;
          int internalColumns =
              (internalAvailable / minTileWidth).floor().clamp(1, 3);
          final double tileWidth = internalColumns > 1
              ? (internalAvailable - spacing * (internalColumns - 1)) /
                  internalColumns
              : internalAvailable;

          return SizedBox(
            width: sectionWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(vertical: kPaddingSmall),
                  child: Text(
                    AdministrationMetadata.groupLabel(context, entry.key),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: kTextColor,
                    ),
                  ),
                ),
                Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    for (final card in cards)
                      SizedBox(
                        width: tileWidth,
                        child: card,
                      ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
            ),
          );
        }

        return SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: kPaddingMedium, vertical: 12),
          child: Wrap(
            spacing: groupSpacing,
            runSpacing: 16,
            children: [
              for (final entry in sortedGroups) buildGroupSection(entry),
            ],
          ),
        );
      },
    );
  }
}

/// A light, reusable container so non-card widgets fit visually with cards.
class _SettingCard extends StatelessWidget {
  const _SettingCard({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      elevation: 8,
      shadowColor: kBlackColor.withValues(alpha: 0.12),
      shape: RoundedRectangleBorder(borderRadius: roundedRadiusBy15),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: child,
      ),
    );
  }
}

class _GroupedSettings {
  _GroupedSettings(this.order);
  final int order;
  final List<Widget> cards = [];
}
