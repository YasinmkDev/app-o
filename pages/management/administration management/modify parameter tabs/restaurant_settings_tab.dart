import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../constants.dart';
import '../../../../global/global_functions.dart';
import '../../../../global/global_vars.dart';
import '../modify components/custom_switch_elevated_card.dart';
import '../modify_parameters.dart';

class RestaurantSettings extends ConsumerStatefulWidget {
  const RestaurantSettings({super.key});

  @override
  ConsumerState<RestaurantSettings> createState() => _RestaurantSettingsState();
}

class _RestaurantSettingsState extends ConsumerState<RestaurantSettings> {
  @override
  Widget build(BuildContext context) {
    final searchQuery = ref.watch(searchQueryProvider).toLowerCase();
    return ListView(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: kPaddingSmall),
        children:[
          sizedBoxHeight(10),
          ...restaurantAdministrations.where((element) {
            if (element == null) return false;
            final name = element["administrationName"] ?? "";
            // Filter based on search query
            if (searchQuery.isEmpty) return true;
            return name.toLowerCase().contains(searchQuery);
          }).map((element){
            if (element == null) return SizedBox.shrink();
            
            final value = element["administrationValue"];
            final name = element["administrationName"] ?? "";
            
            // If value is null, treat as boolean (default to false)
            if (value == null) {
              return Container(
                margin: EdgeInsets.only(bottom: 10),
                child: CustomSwitchElevatedCard(
                  administration: element,
                  text: name,
                )
              );
            } else if (value == "true" || value == "false" || value == "True" || value == "False") {
              return Container(
                  margin: EdgeInsets.only(bottom: 10),
                  child: CustomSwitchElevatedCard(
                    administration: element,
                    text: name,
                  )
              );
            } else {
              return (double.tryParse(value.toString()) != null) ? Container(
                  margin: EdgeInsets.only(bottom: 10),
                  child: CustomNumberSettingCard(
                    administration: element,
                    text: name,
                  )
              ) : Container(
                margin: EdgeInsets.only(bottom: 10),
                child: CustomSwitchElevatedCard(
                  administration: element,
                  text: name,
                )
              );
            }
          }),
          sizedBoxHeight(10),
        ]

    );
  }
}
