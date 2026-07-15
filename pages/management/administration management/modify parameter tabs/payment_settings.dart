import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../constants.dart';
import '../../../../data/administration_metadata.dart';
import '../../../../global/global_functions.dart';
import '../../../../global/global_vars.dart';
import '../modify components/custom_switch_elevated_card.dart';
import '../modify_parameters.dart';

class PaymentSettings extends ConsumerStatefulWidget {
  const PaymentSettings({super.key});

  @override
  ConsumerState<PaymentSettings> createState() => _PaymentSettingsState();
}

class _PaymentSettingsState extends ConsumerState<PaymentSettings> {
  @override
  Widget build(BuildContext context) {
    final searchQuery = ref.watch(searchQueryProvider).toLowerCase();
    final Map<String, _GroupedSettings> grouped = {};

    void addToGroup(String groupKey, int order, Widget card) {
      final entry =
          grouped.putIfAbsent(groupKey, () => _GroupedSettings(order));
      entry.cards.add(card);
    }

    for (final element in paymentAdministrations) {
      if (element == null) continue;
      
      final name = element["administrationName"] ?? "";
      if (searchQuery.isNotEmpty && !name.toLowerCase().contains(searchQuery)) {
        continue;
      }

      final value = element["administrationValue"];
      Widget card;

      // If value is null, treat as boolean (default to false)
      if (value == null) {
        card = Container(
          margin: EdgeInsets.only(bottom: 10),
          child: CustomSwitchElevatedCard(
            administration: element,
            text: name,
          ),
        );
      } else {
        final stringValue = value.toString().toLowerCase();
        final isBool = stringValue == 'true' || stringValue == 'false';
        final isNumber = double.tryParse(value.toString()) != null;

        if (isBool) {
          card = Container(
            margin: EdgeInsets.only(bottom: 10),
            child: CustomSwitchElevatedCard(
              administration: element,
              text: name,
            ),
          );
        } else if (isNumber) {
          card = Container(
            margin: EdgeInsets.only(bottom: 10),
            child: CustomNumberSettingCard(
              administration: element,
              text: name,
            ),
          );
        } else {
          // For other types, try to show as boolean
          card = Container(
            margin: EdgeInsets.only(bottom: 10),
            child: CustomSwitchElevatedCard(
              administration: element,
              text: name,
            ),
          );
        }
      }

      final groupKey = AdministrationMetadata.groupKey(name);
      final order = AdministrationMetadata.groupOrderFor(name);
      addToGroup(groupKey, order, card);
    }

    final sortedGroups = grouped.entries.toList()
      ..sort((a, b) => a.value.order.compareTo(b.value.order));

    return ListView(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: kPaddingSmall),
      children: [
        sizedBoxHeight(10),
        for (final entry in sortedGroups) ...[
          Padding(
            padding: EdgeInsets.only(top: 6, bottom: 8),
            child: Text(
              AdministrationMetadata.groupLabel(context, entry.key),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: kTextColor,
              ),
            ),
          ),
          ...entry.value.cards,
        ],
        sizedBoxHeight(10),
      ],
    );
  }
}

class _GroupedSettings {
  _GroupedSettings(this.order);
  final int order;
  final List<Widget> cards = [];
}
