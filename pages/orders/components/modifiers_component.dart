import 'package:resturantpos/constants.dart';
// // modifier dialog
// List getUniqueModifiers(itemModifiers) {
//   Map<String, Map> uniqueModifiersMap = <String, Map>{};
//   for (var modifier in itemModifiers) {
//     uniqueModifiersMap[modifier["modifier_group_id"]] = modifier;
//   }
//   return uniqueModifiersMap.values.toList();
// }
//
// Widget showModifiersDialog(BuildContext context, List itemModifiers, item) {
//   final GlobalKey wrapGlobalKey = GlobalKey();
//   int selectedCardIndex = -1;
//   int selectedModifierIndex = -1;
//   List subModifiers = [];
//   subModifiers = itemModifiers;
//   List modifierGroups = getUniqueModifiers(itemModifiers);
//   selectedModifierIndex = 0;
//   subModifiers = itemModifiers
//       .where((element) =>
//   element["modifier_group_id"] ==
//       modifierGroups[0]["modifier_group_id"])
//       .toList();
//   return AlertDialog(
//     shape: RoundedRectangleBorder(borderRadius: roundedRadiusBy30),
//     title: Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Text(""),
//         Text(item["name"] ?? ""),
//         SizedBox(
//           width: 50,
//           child: CustomButton(
//               padding: 7,
//               color: kRedColor,
//               borderRadius: 10,
//               onTap: () {
//                 OrderLine orderLine = posOrderLines.lastWhere(
//                         (element) => element.itemId == item["item_id"],
//                     orElse: () => OrderLine(itemId: "", modifiers: []));
//                 orderLine.modifiers.clear();
//                 setState(() {});
//                 Navigator.pop(context);
//               },
//               widget: Center(
//                 child: LocaleText(
//                   "Cancel",
//                   style: TextStyle(color: kWhiteColor, fontSize: 12),
//                 ),
//               )),
//         )
//       ],
//     ),
//     content: StatefulBuilder(
//       builder: (context, setModalState) {
//         return Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 modifierGroups.isNotEmpty || modifierGroups.length != 1
//                     ? Expanded(
//                   flex: 1,
//                   child: SizedBox(
//                     width: 200,
//                     height: 300,
//                     child: ListView.builder(
//                         padding: EdgeInsets.zero,
//                         itemCount: modifierGroups.length,
//                         itemBuilder: (context, index) {
//                           return GestureDetector(
//                             onTap: () {
//                               setModalState(() {
//                                 subModifiers.clear();
//                                 selectedModifierIndex = index;
//                                 subModifiers = itemModifiers
//                                     .where((element) =>
//                                 element["modifier_group_id"] ==
//                                     modifierGroups[index]
//                                     ["modifier_group_id"])
//                                     .toList();
//                               });
//                             },
//                             child: Container(
//                               decoration: BoxDecoration(
//                                   borderRadius: roundedRadiusBy15,
//                                   color: selectedModifierIndex == index
//                                       ? kPrimaryColor
//                                       : null),
//                               child: Padding(
//                                 padding: EdgeInsets.symmetric(
//                                     horizontal: 20.0, vertical: kPaddingSmall),
//                                 child: Text(
//                                     modifierGroups[index]
//                                     ["modifier_group_name"],
//                                     style:
//                                     textNormalBlackStyle.copyWith(
//                                         fontSize: 14,
//                                         color:
//                                         selectedModifierIndex ==
//                                             index
//                                             ? kWhiteColor
//                                             : kTextColor)),
//                               ),
//                             ),
//                           );
//                         }),
//                   ),
//                 )
//                     : const SizedBox.shrink(),
//                 Expanded(
//                     flex: 2,
//                     child: SizedBox(
//                       width: 500,
//                       height: 300,
//                       child: GridView.builder(
//                           itemCount: subModifiers.isNotEmpty
//                               ? subModifiers.length
//                               : modifierGroups.length,
//                           gridDelegate:
//                           const SliverGridDelegateWithFixedCrossAxisCount(
//                               crossAxisCount: 5),
//                           itemBuilder: (context, index) {
//                             return modifierGroups[selectedModifierIndex]
//                             ["modifier_group_unique_option"]
//                                 ? modifierSingleSelectionCard(
//                                 subModifiers[index],
//                                 item["item_id"],
//                                 selectedCardIndex == index
//                                     ? kBlackColor
//                                     : null, () {
//                               selectedCardIndex = index;
//                               setModalState(() {});
//                               setState(() {});
//                             })
//                                 : modifierCard(
//                                 subModifiers[index],
//                                 item["modifiers_number"] ?? 0,
//                                 item["item_id"], () {
//                               wrapGlobalKey.currentState!
//                                   .setState(() {});
//                             });
//                           }),
//                     )),
//               ],
//             ),
//             Container(
//               width: getWidth(context) / 2,
//               child: StatefulBuilder(
//                   key: wrapGlobalKey,
//                   builder: (context, setWrapState) {
//                     return Wrap(
//                         children: selectedModifiers.map((e) {
//                           return Padding(
//                             padding: EdgeInsets.only(
//                                 right: 5, bottom: 10),
//                             child: ChipTheme(
//                               data: ChipThemeData(
//                                   backgroundColor:
//                                   kPrimaryColor.withValues(alpha: 0.2)),
//                               child: Chip(
//                                 deleteIconColor: kPrimaryColor,
//                                 onDeleted: () {
//                                   selectedModifiers.remove(e);
//                                   OrderLine orderLine = posOrderLines
//                                       .lastWhere(
//                                           (element) =>
//                                       element.itemId == item["item_id"],
//                                       orElse: () =>
//                                           OrderLine(
//                                               itemId: "", modifiers: []));
//                                   orderLine.modifiers.remove(e);
//                                   setWrapState(() {});
//                                   setState(() {});
//                                 },
//                                 label: Text(
//                                   e["name"],
//                                   style: textNormalBlackStyle.copyWith(
//                                       color: kPrimaryColor, fontSize: 12),
//                                 ),
//                               ),
//                             ),
//                           );
//                         }).toList());
//                   }),
//             )
//           ],
//         );
//       },
//     ),
//     actions: <Widget>[
//       Padding(
//         padding: EdgeInsets.only(left: 20.0, right: 20, bottom: 10),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Expanded(
//               child: CustomButton(
//                 padding: 10,
//                 widget: LocaleText(
//                   'Ok',
//                   style: textNormalWhiteStyle.copyWith(
//                       color: kTextColor == kBlackColor
//                           ? kWhiteColor
//                           : kTextColor),
//                 ),
//                 onTap: () async {
//                   Navigator.pop(context);
//                   OrderLine orderLine = posOrderLines.lastWhere(
//                           (element) => element.itemId == item["item_id"],
//                       orElse: () => OrderLine(itemId: "", modifiers: []));
//                   for (var modifier in orderLine.modifiers) {
//                     await addItemModifier(
//                         modifier["modifier_id"], orderLine.orderLineId);
//                   }
//                 },
//               ),
//             ),
//           ],
//         ),
//       ),
//     ],
//   );
// }
//
//
// Widget modifierCard(modifier, modifierNumber, itemId, Function onTap) {
//   OrderLine orderLine = posOrderLines.lastWhere(
//           (element) => element.itemId == itemId,
//       orElse: () => OrderLine(itemId: "", modifiers: []));
//   bool isSelected = false;
//   return StatefulBuilder(builder: (context, setModifierState) {
//     return InkWell(
//       onTap: () {
//         isSelected = !isSelected;
//         if (isSelected) {
//           if (!(selectedModifiers.contains(modifier))) {
//             orderLine.modifiers.add(modifier);
//             orderLineGlobalKey.currentState?.setState(() {});
//           }
//           goToEndOfOrderLinesList();
//           if (selectedModifiers.isNotEmpty &&
//               modifierNumber == selectedModifiers.length) {
//             showCupertinoDialog(
//                 context: context,
//                 builder: (_) =>
//                     SingleButtonAlertCupertinoOkDialog(
//                       alertText: "Caution!",
//                       contentText: "Maximum Number of modifiers are selected",
//                       onPressed: () {
//                         Navigator.pop(context);
//                       },
//                     ));
//           } else {
//             if (!(selectedModifiers.contains(modifier))) {
//               selectedModifiers.add(modifier);
//               setModifierState(() {});
//               onTap();
//             }
//           }
//         } else {
//           orderLine.modifiers.remove(modifier);
//           selectedModifiers.remove(modifier);
//           setModifierState(() {});
//           onTap();
//         }
//         orderLineGlobalKey.currentState?.setState(() {});
//       },
//       child: SizedBox(
//         height: posButtonsHeight,
//         width: posButtonsWidth,
//         child: Card(
//           color: isSelected ? kBlackColor : kWhiteColor,
//           elevation: 10,
//           child: Padding(
//             padding: EdgeInsets.symmetric(horizontal: 5, vertical: 5),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Expanded(
//                     child: Text(
//                       modifier["name"],
//                       style: textNormalBlackStyle.copyWith(
//                         fontSize: 14,
//                         color: isSelected ? kWhiteColor : kBlackColor,
//                       ),
//                       textAlign: TextAlign.center,
//                     )),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   });
// }
//
// Widget modifierSingleSelectionCard(modifier, itemId, Color? color,
//     Function onTap) {
//   OrderLine orderLine = posOrderLines.lastWhere(
//           (element) => element.itemId == itemId,
//       orElse: () => OrderLine(itemId: "", modifiers: []));
//   return GestureDetector(
//     onTap: () {
//       if (!(orderLine.modifiers.contains(modifier))) {
//         orderLine.modifiers.add(modifier);
//         goToEndOfOrderLinesList();
//
//         selectedModifiers.add(modifier);
//         onTap();
//       } else {
//         showErrorSnackBar(context, "Modifier is Already in the list");
//       }
//     },
//     child: SizedBox(
//       height: posButtonsHeight,
//       width: posButtonsWidth,
//       child: Card(
//         color: color,
//         elevation: 10,
//         child: Padding(
//           padding: EdgeInsets.symmetric(horizontal: 5, vertical: 5),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Expanded(
//                   child: Text(
//                     modifier["name"],
//                     style: textNormalBlackStyle.copyWith(
//                       fontSize: 14,
//                       color: color != null ? kWhiteColor : kBlackColor,
//                     ),
//                     textAlign: TextAlign.center,
//                   )),
//             ],
//           ),
//         ),
//       ),
//     ),
//   );
// }
