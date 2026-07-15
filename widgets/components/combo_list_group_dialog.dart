import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/constants.dart';
import 'package:resturantpos/controllers/combos/combo_list_groups_provider.dart';
import 'package:resturantpos/global/global_functions.dart';
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/widgets/custom_button.dart';


 showComboListGroupDialog(context, String mixMatchId,  final Function  onOkPressed) async {
  await showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        backgroundColor: Color(0xFF2E2A32),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Container(
          width: getWidth(context) / 1.5,
          height: getHeight(context) / 1.4,
          child: Consumer(
            builder: (context, ref, _) {
              final listGroups = ref.watch(comboListGroupProvider);
              final selectedId = ref.watch(selectedListGroupIdProvider);
              final listIndex = ref.watch(listIndexProvider);
              List selectedItems = ref.watch(selectedListGroupItems);
              final selectedItemsNotifier = ref.read(selectedListGroupItems.notifier);
              // ref.read(listIndexProvider.notifier).state = 0;
              final listGroupsNotifier = ref.read(comboListGroupProvider.notifier);

              return Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                              backgroundColor: kPrimaryColor),
                          onPressed: () {
                            if(listIndex >0) {
                              selectedItemsNotifier.state.remove(selectedItems.last);
                              ref.read(listIndexProvider.notifier).state -= 1;
                            }
                            },
                          child: Text("Back"),
                        ),
                        LocaleText("Combo List Groups",
                          style: TextStyle(
                              fontSize: 20,
                              color: kWhiteColor,
                              fontWeight: FontWeight.bold),
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                              backgroundColor: kRedColor),
                          onPressed: () {
                            ref.read(listIndexProvider.notifier).state = 0;
                            ref.read(selectedListGroupIdProvider.notifier).state = null;
                            selectedItemsNotifier.state.clear();
                            Navigator.pop(context);},
                          child: Text("Cancel"),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: listGroups.when(
                        data: (list) {
                          List comboListGroups = list
                              .where((e) => e["mixMatchId"] == mixMatchId)
                              .toList();
                              List newItems = getComboGroupListItems(comboListGroups,listIndex);
                          // Nothing to choose from: show a clear message instead
                          // of a blank dialog body.
                          if (newItems.isEmpty && selectedItems.isEmpty) {
                            return Center(
                              child: Padding(
                                padding: EdgeInsets.all(kPaddingMedium),
                                child: Text(
                                  "This combo has no items configured.",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      color: kWhiteColor.withValues(alpha: 0.70), fontSize: 16),
                                ),
                              ),
                            );
                          }
                          return Row(
                            children: [
                              Expanded(
                                flex:2,
                                child: GridView.builder(
                                  itemCount: newItems.length,
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 4,
                                    mainAxisSpacing: 12,
                                    crossAxisSpacing: 12,
                                    childAspectRatio: 1.5,
                                  ),
                                  itemBuilder: (context, index) {
                                    final item = newItems[index];
                                    item["mixMatchId"]= mixMatchId;
                                    final isSelected = selectedId == item['item_id'];
                                    return GestureDetector(
                                      onTap: () {
                                          ref.read(selectedListGroupIdProvider.notifier).state = item['item_id'];
                                        if(listIndex + 1 < comboListGroups.length) {
                                          ref.read(listIndexProvider.notifier).state++;
                                        }
                                        bool itemExists = selectedItems.any((e)=>e["item_id"]==item["item_id"]);
                                        if(!itemExists){
                                          selectedItemsNotifier.state.add(item);
                                        }
                                      },
                                      child: Container(
                                        padding: EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color:
                                              isSelected ? kBlueColor : kWhiteColor,
                                          borderRadius: BorderRadius.circular(12),
                                          boxShadow: [
                                            BoxShadow(
                                                color: kBlackColor.withValues(alpha: 0.26),
                                                blurRadius: 4,
                                                offset: Offset(2, 2))
                                          ],
                                        ),
                                        child: Center(
                                          child: Text(
                                            "${item['name'] ?? ''}",
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: isSelected
                                                  ? kWhiteColor
                                                  : kBlackColor,
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              sizedBoxWidth(10),
                              Expanded(child:  ListView.builder(
                                  padding: EdgeInsets.zero,
                                  itemCount: selectedItems.length,
                                  itemBuilder: (context, index) {
                                    return GestureDetector(
                                      onTap: () {
                                      },
                                      child: Container(
                                        margin: paddingBy5,
                                        decoration: BoxDecoration(
                                            borderRadius: roundedRadiusBy15,
                                            color: kPrimaryColor),
                                        child: Padding(
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 20.0, vertical: kPaddingSmall),
                                          child: Text(
                                              selectedItems[index]
                                              ["name"]??"",
                                              style:
                                              textNormalBlackStyle.copyWith(
                                                  fontSize: 14,
                                               color: kWhiteColor
                                                      )),
                                        ),
                                      ),
                                    );
                                  }),)
                            ],
                          );
                        },
                        loading: () =>
                            Center(child: CircularProgressIndicator()),
                        error: (e, _) => Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Expanded(
                              child: SingleChildScrollView(
                                child: Padding(
                                  padding: EdgeInsets.only(right: 8),
                                  child: Text(
                                    "${Locales.string(context, "error")}: $e",
                                    style: const TextStyle(
                                        color: kRedColor,
                                        fontSize: 14),
                                    softWrap: true,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Align(
                              alignment: Alignment.centerRight,
                              child: SizedBox(
                                height: 36,
                                width: 80,
                                child: CustomButton(
                                  padding: 0,
                                  onTap: () {
                                    ref.read(comboListGroupProvider.notifier).refresh();
                                  },
                                  widget: Center(
                                    child: LocaleText("retry"),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: CustomButton(
                              padding: 5,
                              onTap: () {
                                if (selectedId != null) {
                                  Navigator.pop(context, selectedItems);
                                  onOkPressed(selectedItems);
                                }
                              },
                              widget: Center(
                                  child: LocaleText(
                                "ok",
                                style: textNormalStyle,
                              ))),
                        )
                      ],
                    )
                  ],
                ),
              );
            },
          ),
        ),
      );
    },
  );
}

  List getComboGroupListItems(List comboGroupList, int listIndex) {
  // Guard against an empty/out-of-range list so we never throw while building
  // the dialog (which would surface as a red error box).
  if (comboGroupList.isEmpty ||
      listIndex < 0 ||
      listIndex >= comboGroupList.length) {
    return [];
  }
  Map comboGroup = comboGroupList[listIndex];
  final rawItemIds = comboGroup["itemIds"];
  if (rawItemIds == null || rawItemIds.toString().isEmpty) {
    return [];
  }
  List itemIds= [];
  List newItems = [];
  if(rawItemIds.toString().contains(",")){
    itemIds = rawItemIds.toString().split(",");
  }else{
  itemIds.add(rawItemIds);
  }
  for(var item in items){
    if(itemIds.contains(item["item_id"])) {
      newItems.add(item);
    }
  }
  return newItems;
}
