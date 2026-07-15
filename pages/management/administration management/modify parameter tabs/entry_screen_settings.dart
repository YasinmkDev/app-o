import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../constants.dart';
import '../../../../data/administration_metadata.dart';
import '../../../../global/global_vars.dart';
import '../modify components/custom_switch_elevated_card.dart';
import '../modify_parameters.dart';

class EntryScreenSettings extends ConsumerStatefulWidget {
  const EntryScreenSettings({super.key});

  @override
  ConsumerState<EntryScreenSettings> createState() =>
      _EntryScreenSettingsState();
}

class _EntryScreenSettingsState extends ConsumerState<EntryScreenSettings> {
  @override
  Widget build(BuildContext context) {
    final searchQuery = ref.watch(searchQueryProvider).toLowerCase();
    final Map<String, _GroupedSettings> grouped = {};

    void addToGroup(String groupKey, int order, Widget card) {
      final entry =
          grouped.putIfAbsent(groupKey, () => _GroupedSettings(order));
      entry.cards.add(card);
    }

    for (final element in entryScreenAdministrations) {
      if (element == null) continue;
      
      final name = element["administrationName"] ?? "";
      final searchName = element["name"] ?? name;

      if (searchQuery.isNotEmpty &&
          !searchName.toLowerCase().contains(searchQuery)) {
        continue;
      }

      final widget = CustomSwitchElevatedCard(
        administration: element,
        text: name,
      );

      final groupKey = AdministrationMetadata.groupKey(name);
      final order = AdministrationMetadata.groupOrderFor(name);
      addToGroup(groupKey, order, widget);
    }

    final sortedGroups = grouped.entries.toList()
      ..sort((a, b) => a.value.order.compareTo(b.value.order));

    return ListView(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: kPaddingSmall),
      children: [
        for (final entry in sortedGroups) ...[
          Padding(
            padding: EdgeInsets.only(top: 10, bottom: 8),
            child: Text(
              AdministrationMetadata.groupLabel(context, entry.key),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          ...entry.value.cards,
        ],
      ],
    );
  }
}

class _GroupedSettings {
  _GroupedSettings(this.order);
  final int order;
  final List<Widget> cards = [];
}
