import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../constants.dart';
import '../../../../data/administration_metadata.dart';
import '../../../../global/global_vars.dart';
import '../modify components/custom_measure_setting_card.dart';
import '../modify components/custom_switch_elevated_card.dart';
import '../modify_parameters.dart';

class InventoryCountingSettings extends ConsumerStatefulWidget {
  const InventoryCountingSettings({super.key});

  @override
  ConsumerState<InventoryCountingSettings> createState() =>
      _InventoryCountingSettingsState();
}

class _InventoryCountingSettingsState
    extends ConsumerState<InventoryCountingSettings> {
  bool isBoolLike(v) {
    if (v == null) return true;
    final s = v.toString().toLowerCase();
    return s == 'true' || s == 'false' || s == "True" || s == "False";
  }

  bool isNumberLike(v) {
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

    for (final element in inventoryCountingAdministrations) {
      if (element == null) continue;

      final value = element["administrationValue"];
      final name = element["administrationName"] ?? "";

      if (searchQuery.isNotEmpty && !name.toLowerCase().contains(searchQuery)) {
        continue;
      }

      Widget card;
      if (name.toLowerCase() == defaultMeasureKey.toLowerCase()) {
        card = CustomMeasureSettingCard(
          administration: element,
          text: name,
        );
      } else if (value == null || isBoolLike(value)) {
        card = CustomSwitchElevatedCard(
          administration: element,
          text: name,
        );
      } else if (isNumberLike(value)) {
        card = CustomNumberSettingCard(
          administration: element,
          text: name,
        );
      } else {
        card = CustomSwitchElevatedCard(
          administration: element,
          text: name,
        );
      }

      final groupKey = AdministrationMetadata.groupKey(name);
      final order = AdministrationMetadata.groupOrderFor(name);
      addToGroup(groupKey, order, card);
    }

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
                      color: kTextColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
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

class _GroupedSettings {
  _GroupedSettings(this.order);
  final int order;
  final List<Widget> cards = [];
}
