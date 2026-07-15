import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/constants.dart';
import 'package:resturantpos/widgets/components/cash_tray_selector.dart';
import 'package:resturantpos/widgets/custom_button.dart';

import '../../../../data/administration_metadata.dart';
import '../../../../global/global_functions.dart';
import '../../../../global/global_vars.dart';
import '../modify components/custom_switch_elevated_card.dart';
import '../modify_parameters.dart';

class CashTraySettings extends ConsumerStatefulWidget {
  const CashTraySettings({super.key});

  @override
  ConsumerState<CashTraySettings> createState() => _CashTraySettingsState();
}

class _CashTraySettingsState extends ConsumerState<CashTraySettings> {
  @override
  Widget build(BuildContext context) {
    final searchQuery = ref.watch(searchQueryProvider).toLowerCase();
    final Map<String, _GroupedSettings> grouped = {};

    void addToGroup(String groupKey, int order, Widget card) {
      final entry =
          grouped.putIfAbsent(groupKey, () => _GroupedSettings(order));
      entry.cards.add(card);
    }

    for (final element in cashTrayAdministrations) {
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

    final bool showSelector = cashTrayAdministrations.isNotEmpty &&
        (cashTrayAdministrations.first?["administrationValue"]
                ?.toString()
                .toLowerCase() ==
            'true');

    if (showSelector) {
      addToGroup(
        AdministrationGroups.openingControls,
        AdministrationGroupOrder.openingControls,
        CashTraySelector(
          administrations: [
            getLocalAdministrationByName(enableBluetoothCashTrayKey),
            getLocalAdministrationByName(enableSerialCashTrayKey),
            getLocalAdministrationByName(enableUsbCashTrayKey),
          ],
        ),
      );
    }

    final sortedGroups = grouped.entries.toList()
      ..sort((a, b) => a.value.order.compareTo(b.value.order));

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            SizedBox(
              width: 100,
              height: 50,
              child: CustomButton(
                  padding: 5,
                  onTap: () {
                    setState(() {});
                  },
                  widget: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      LocaleText(
                        "Refresh",
                        style: textNormalWhiteStyle,
                      ),
                      Icon(
                        Icons.refresh,
                        color: kWhiteColor,
                      ),
                    ],
                  )),
            ),
            sizedBoxWidth(10),
          ],
        ),
        Expanded(
          child: ListView(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: kPaddingSmall),
            children: [
              sizedBoxHeight(10),
              for (final entry in sortedGroups) ...[
                Padding(
                  padding: EdgeInsets.only(top: 6, bottom: 8),
                  child: Text(
                    AdministrationMetadata.groupLabel(context, entry.key),
                    style: TextStyle(
                      color: kTextColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                ...entry.value.cards,
              ],
              sizedBoxHeight(10),
            ],
          ),
        ),
      ],
    );
  }
}

class _GroupedSettings {
  _GroupedSettings(this.order);
  final int order;
  final List<Widget> cards = [];
}
