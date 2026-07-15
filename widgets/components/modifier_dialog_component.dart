import 'dart:async';
import 'package:resturantpos/constants.dart';
import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/models/order_line.dart';
import '../../constants.dart';
import '../../global/global_functions.dart';
import '../../services/api_services.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/single_button_alert_cupertino_ok_dialog.dart';

class ModifierDialog extends StatefulWidget {
  const ModifierDialog({
    Key? key,
    required this.context,
    required this.itemModifiers,
    required this.item,
    required this.orderLine,
    required this.onOrderLineUpdated,
    this.getRealOrderLineIdWhenReady,
  }) : super(key: key);

  final BuildContext context;
  final List itemModifiers;
  final Map item;
  final OrderLine orderLine;
  final Function() onOrderLineUpdated;
  /// When set (optimistic add), Ok button awaits this to get server orderLineId before adding modifiers.
  final Future<String?> Function()? getRealOrderLineIdWhenReady;

  @override
  State<ModifierDialog> createState() => _ModifierDialogState();
}

class _ModifierDialogState extends State<ModifierDialog> {
  final GlobalKey wrapGlobalKey = GlobalKey();
  int selectedCardIndex = -1;
  int selectedModifierIndex = -1;
  late List subModifiers;
  late List modifierGroups;
  late List dialogSelectedModifiers;
  bool _isSaving = false;

  // Check if we should show prices
  late bool showPrices;

  @override
  void initState() {
    super.initState();
    subModifiers = widget.itemModifiers;
    modifierGroups = getUniqueModifiers(widget.itemModifiers);

    if (modifierGroups.isNotEmpty) {
      selectedModifierIndex = 0;
      subModifiers = widget.itemModifiers
          .where((element) =>
              element["modifier_group_id"] ==
              modifierGroups[0]["modifier_group_id"])
          .toList();
    }

    // Initialize dialogSelectedModifiers with existing modifiers from order line
    dialogSelectedModifiers = List.from(widget.orderLine.modifiers);

    // Check administration setting for showing prices
    showPrices =
        getLocalAdministrationByName(showModifiersWithPriceKey)?["value"] ==
            "true";
  }

  List getUniqueModifiers(itemModifiers) {
    final Map<String, Map> uniqueModifiersMap = <String, Map>{};
    for (var modifier in itemModifiers) {
      final key = modifier["modifier_group_id"]?.toString() ?? "__no_group__";
      uniqueModifiersMap[key] = modifier;
    }
    return uniqueModifiersMap.values.toList();
  }

  @override
  Widget build(BuildContext context) {
    // Safety check for empty modifier groups
    if (modifierGroups.isEmpty) {
      final theme = Theme.of(context);
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: roundedRadiusBy10),
        title: Text(
          widget.item["name"] ?? "",
          style: theme.textTheme.titleLarge?.copyWith(
            color: theme.colorScheme.onSurface,
            fontFamily: appFontFamily,
          ),
        ),
        content: Text(
          "No modifiers available for this item.",
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface,
            fontFamily: appFontFamily,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              "OK",
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontFamily: appFontFamily,
              ),
            ),
          ),
        ],
      );
    }

    final theme = Theme.of(context);
    return Dialog(
      elevation: 24,
      shadowColor: theme.colorScheme.shadow.withValues(alpha: 0.4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Container(
        width: getWidth(context) * 0.9,
        height: getHeight(context) * 0.8,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          color: theme.colorScheme.surface,
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding: EdgeInsets.symmetric(vertical: 14, horizontal: kPaddingMedium),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.item["name"] ?? "",
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                      letterSpacing: -0.5,
                      fontFamily: appFontFamily,
                    ) ?? textNormalBlackStyle.copyWith(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.5,
                    ),
                  ),
                  Builder(builder: (context) {
                    final maxModifiers = num.tryParse(widget.item["modifiers_number"]?.toString() ?? '0')?.toInt() ?? 0;
                    if (maxModifiers <= 0) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                        decoration: BoxDecoration(
                          color: dialogSelectedModifiers.length >= maxModifiers
                              ? Colors.orange.shade600
                              : theme.colorScheme.primary,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${dialogSelectedModifiers.length} / $maxModifiers selected',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (dialogSelectedModifiers.length >= maxModifiers) ...[  
                              const SizedBox(width: 6),
                              const Icon(Icons.check_circle_rounded, size: 15, color: Colors.white),
                            ],
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
            // Content with StatefulBuilder for reactive updates
            StatefulBuilder(
              builder: (context, setModalState) {
                bool isMobile = getWidth(context) < 600;
                final bool showGroupTabs = modifierGroups.any((group) {
                  final name = group["name"];
                  return name != null &&
                      name.toString().trim().isNotEmpty;
                });

                return Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Modifier grid area (scrollable)
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.all(kPaddingSmall),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Mobile layout: modifier groups on top
                              if (isMobile &&
                                  showGroupTabs &&
                                  modifierGroups.isNotEmpty &&
                                  modifierGroups.length > 1)
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 8, left: 4),
                                      child: Text(
                                        Locales.string(context, "modifier_groups").isNotEmpty ? Locales.string(context, "modifier_groups") : "Modifier Groups",
                                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: Theme.of(context).colorScheme.onSurface,
                                          fontFamily: appFontFamily,
                                        ) ?? textNormalBlackStyle.copyWith(fontSize: 16, fontWeight: FontWeight.w600),
                                      ),
                                    ),
                                    Container(
                                      height: 60,
                                      margin: EdgeInsets.only(bottom: 10),
                                      child: ListView.builder(
                                          scrollDirection: Axis.horizontal,
                                          padding: EdgeInsets.zero,
                                          itemCount: modifierGroups.length,
                                          itemBuilder: (context, index) {
                                            if (index >= modifierGroups.length)
                                              return SizedBox.shrink();
                                            return GestureDetector(
                                              onTap: () {
                                                setModalState(() {
                                                  subModifiers.clear();
                                                  selectedModifierIndex = index;
                                                  subModifiers = widget
                                                      .itemModifiers
                                                      .where((element) =>
                                                          element[
                                                              "modifier_group_id"] ==
                                                          modifierGroups[index]
                                                              ["modifier_group_id"])
                                                      .toList();
                                                });
                                              },
                                            child: AnimatedContainer(
                                              duration: const Duration(milliseconds: 200),
                                              curve: Curves.easeInOut,
                                              alignment: Alignment.center,
                                              margin: EdgeInsets.only(right: 10),
                                              padding: EdgeInsets.symmetric(horizontal: 18, vertical: kPaddingSmall),
                                              decoration: BoxDecoration(
                                                borderRadius: BorderRadius.circular(24),
                                                color: selectedModifierIndex == index
                                                    ? kPrimaryColor
                                                    : Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                                                border: Border.all(
                                                  color: selectedModifierIndex == index
                                                      ? kPrimaryColor
                                                      : Colors.transparent,
                                                  width: 1.5,
                                                ),
                                                boxShadow: selectedModifierIndex == index
                                                    ? [
                                                        BoxShadow(
                                                          color: kPrimaryColor.withValues(alpha: 0.35),
                                                          blurRadius: 10,
                                                          offset: const Offset(0, 4),
                                                        ),
                                                      ]
                                                    : [],
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Text(
                                                    modifierGroups[index]["name"] ?? "",
                                                    textAlign: TextAlign.center,
                                                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                                          fontSize: 14,
                                                          fontWeight: FontWeight.w600,
                                                          color: selectedModifierIndex == index
                                                              ? kWhiteColor
                                                              : Theme.of(context).colorScheme.onSurface,
                                                          fontFamily: appFontFamily,
                                                        ) ?? textNormalBlackStyle.copyWith(
                                                        fontSize: 14,
                                                        fontWeight: FontWeight.w600,
                                                        color: selectedModifierIndex == index ? kWhiteColor : kTextColor,
                                                      ),
                                                  ),
                                                  Builder(builder: (context) {
                                                    final gId = modifierGroups[index]["modifier_group_id"]?.toString();
                                                    final gCount = gId == null ? 0 : dialogSelectedModifiers.where((m) => (m["modifier_group_id"] ?? m["group_id"])?.toString() == gId).length;
                                                    if (gCount <= 0) return const SizedBox.shrink();
                                                    return Container(
                                                      margin: const EdgeInsets.only(left: 6),
                                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                      decoration: BoxDecoration(
                                                        color: selectedModifierIndex == index ? Colors.white.withValues(alpha: 0.3) : kPrimaryColor,
                                                        borderRadius: BorderRadius.circular(10),
                                                      ),
                                                      child: Text(
                                                        '$gCount',
                                                        style: const TextStyle(
                                                          color: Colors.white,
                                                          fontSize: 11,
                                                          fontWeight: FontWeight.bold,
                                                        ),
                                                      ),
                                                    );
                                                  }),
                                                ],
                                              ),
                                            )
                                            );
                                          }),
                                    ),
                                  ],
                                ),

                              // Desktop layout: modifier groups on left side
                              if (!isMobile)
                                Expanded(
                                  child: Row(
                                    children: [
                                      showGroupTabs &&
                                              modifierGroups.isNotEmpty &&
                                              modifierGroups.length != 1
                                          ? Expanded(
                                              flex: 1,
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Padding(
                                                    padding: const EdgeInsets.only(bottom: 12, top: 4, left: 4),
                                                    child: Text(
                                                      Locales.string(context, "modifier_groups").isNotEmpty ? Locales.string(context, "modifier_groups") : "Modifier Groups",
                                                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                                        fontSize: 16,
                                                        fontWeight: FontWeight.w600,
                                                        color: Theme.of(context).colorScheme.onSurface,
                                                        fontFamily: appFontFamily,
                                                      ) ?? textNormalBlackStyle.copyWith(fontSize: 16, fontWeight: FontWeight.w600),
                                                    ),
                                                  ),
                                                  Expanded(
                                                    child: Container(
                                                      margin: EdgeInsets.only(right: 12),
                                                      padding: EdgeInsets.symmetric(vertical: kPaddingSmall),
                                                      decoration: BoxDecoration(
                                                        color: Theme.of(context).colorScheme.surfaceContainerLow,
                                                        borderRadius: BorderRadius.circular(12),
                                                        border: Border.all(
                                                          color: Theme.of(context).dividerColor.withValues(alpha: 0.5),
                                                          width: 1,
                                                        ),
                                                      ),
                                                      child: ListView.separated(
                                                        padding: EdgeInsets.symmetric(horizontal: kPaddingSmall),
                                                        itemCount: modifierGroups.length,
                                                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                                                        itemBuilder: (context, index) {
                                                          final isSelected = selectedModifierIndex == index;
                                                          return Material(
                                                            color: kTransparentColor,
                                                            child: InkWell(
                                                              onTap: () {
                                                                setModalState(() {
                                                                  subModifiers.clear();
                                                                  selectedModifierIndex = index;
                                                                  subModifiers = widget.itemModifiers
                                                                      .where((element) =>
                                                                          element["modifier_group_id"] ==
                                                                              modifierGroups[index]["modifier_group_id"])
                                                                      .toList();
                                                                });
                                                              },
                                                              borderRadius: BorderRadius.circular(10),
                                                              child: AnimatedContainer(
                                                                duration: const Duration(milliseconds: 200),
                                                                curve: Curves.easeInOut,
                                                                padding: EdgeInsets.symmetric(horizontal: kPaddingMedium, vertical: 14),
                                                                decoration: BoxDecoration(
                                                                  borderRadius: BorderRadius.circular(16),
                                                                  color: isSelected
                                                                      ? kPrimaryColor
                                                                      : Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                                                                  border: Border.all(
                                                                    color: isSelected
                                                                        ? kPrimaryColor
                                                                        : Colors.transparent,
                                                                    width: 1.5,
                                                                  ),
                                                                  boxShadow: isSelected
                                                                      ? [
                                                                          BoxShadow(
                                                                            color: kPrimaryColor.withValues(alpha: 0.35),
                                                                            blurRadius: 12,
                                                                            offset: const Offset(0, 4),
                                                                          ),
                                                                        ]
                                                                      : [],
                                                                ),
                                                                child: Row(
                                                                  children: [
                                                                    Expanded(
                                                                      child: Text(
                                                                        modifierGroups[index]["name"] ?? "",
                                                                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                                                              fontSize: 15,
                                                                              fontWeight: FontWeight.w600,
                                                                              color: isSelected
                                                                                  ? kWhiteColor
                                                                                  : Theme.of(context).colorScheme.onSurface,
                                                                              fontFamily: appFontFamily,
                                                                            ) ?? textNormalBlackStyle.copyWith(
                                                                            fontSize: 15,
                                                                            fontWeight: FontWeight.w600,
                                                                            color: isSelected ? kWhiteColor : kTextColor,
                                                                          ),
                                                                        maxLines: 3,
                                                                        overflow: TextOverflow.ellipsis,
                                                                      ),
                                                                    ),
                                                                    Builder(builder: (context) {
                                                                      final gId = modifierGroups[index]["modifier_group_id"]?.toString();
                                                                      final gCount = gId == null ? 0 : dialogSelectedModifiers.where((m) => (m["modifier_group_id"] ?? m["group_id"])?.toString() == gId).length;
                                                                      if (gCount <= 0) return const SizedBox.shrink();
                                                                      return Container(
                                                                        margin: const EdgeInsets.only(left: 6),
                                                                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                                                        decoration: BoxDecoration(
                                                                          color: isSelected ? Colors.white.withValues(alpha: 0.35) : kPrimaryColor,
                                                                          borderRadius: BorderRadius.circular(12),
                                                                        ),
                                                                        child: Text(
                                                                          '$gCount',
                                                                          style: const TextStyle(
                                                                            color: Colors.white,
                                                                            fontSize: 12,
                                                                            fontWeight: FontWeight.bold,
                                                                          ),
                                                                        ),
                                                                      );
                                                                    }),
                                                                  ],
                                                                ),
                                                              ),
                                                            ),
                                                          );
                                                        },
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            )
                                          : const SizedBox.shrink(),
                                      Expanded(
                                          flex: 2,
                                          child: Padding(
                                            padding: EdgeInsets.only(left: 4, right: 16),
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                if (modifierGroups.isNotEmpty)
                                                  Padding(
                                                    padding: const EdgeInsets.only(bottom: 12, top: 4),
                                                    child: Text(
                                                      modifierGroups[selectedModifierIndex]["name"]?.toString().trim().isNotEmpty == true 
                                                          ? modifierGroups[selectedModifierIndex]["name"] 
                                                          : "Modifiers",
                                                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                                        fontSize: 16,
                                                        fontWeight: FontWeight.w600,
                                                        color: Theme.of(context).colorScheme.onSurface,
                                                        fontFamily: appFontFamily,
                                                      ) ?? textNormalBlackStyle.copyWith(fontSize: 16, fontWeight: FontWeight.w600),
                                                    ),
                                                  ),
                                                Expanded(
                                                  child: GridView.builder(
                                                    itemCount: subModifiers.isNotEmpty
                                                        ? subModifiers.length
                                                        : modifierGroups.length,
                                                    gridDelegate:
                                                        SliverGridDelegateWithMaxCrossAxisExtent(
                                                          maxCrossAxisExtent: 150,
                                                            childAspectRatio: 1.0,
                                                            crossAxisSpacing: 10,
                                                            mainAxisSpacing: 10),
                                                    itemBuilder: (context, index) {
                                                      final uniqueOption = modifierGroups[selectedModifierIndex]
                                                          ["modifier_group_unique_option"] == true;
                                                      return uniqueOption
                                                          ? _modifierSingleSelectionCard(
                                                              subModifiers[index],
                                                              widget.item["item_id"],
                                                              selectedCardIndex ==
                                                                      index
                                                                  ? kBlackColor
                                                                  : null, () {
                                                              selectedCardIndex =
                                                                  index;
                                                              setModalState(() {});
                                                              widget
                                                                  .onOrderLineUpdated();
                                                            })
                                                          : _modifierCard(
                                                              subModifiers[index],
                                                              widget.item[
                                                                      "modifiers_number"] ??
                                                                  0,
                                                              widget.item["item_id"],
                                                              dialogSelectedModifiers,
                                                              setModalState, () {
                                                              wrapGlobalKey
                                                                  .currentState
                                                                  ?.setState(() {});
                                                              setModalState(() {});
                                                            });
                                                    }),
                                                ),
                                              ],
                                            ),
                                          ),
                                      ),
                                    ],
                                  ),
                                ),

                              // Mobile layout: sections (group title + modifiers) when we have groups, else single grid
                              if (isMobile && showGroupTabs && modifierGroups.isNotEmpty)
                                Expanded(
                                  child: ListView.builder(
                                    padding: EdgeInsets.only(bottom: 10),
                                    itemCount: modifierGroups.length,
                                    itemBuilder: (context, sectionIndex) {
                                      final group = modifierGroups[sectionIndex];
                                      final groupName = group["name"]?.toString().trim() ?? "";
                                      if (groupName.isEmpty) return const SizedBox.shrink();
                                      final isOptional = group["modifier_group_unique_option"] != true;
                                      final sectionModifiers = widget.itemModifiers
                                          .where((element) =>
                                              (element["modifier_group_id"]?.toString() ?? "__no_group__") ==
                                              (group["modifier_group_id"]?.toString() ?? "__no_group__"))
                                          .toList();
                                      if (sectionModifiers.isEmpty) return const SizedBox.shrink();

                                      final groupBg = Theme.of(context).colorScheme.surfaceContainerLow;
                                      return Padding(
                                        padding: EdgeInsets.only(bottom: 16),
                                        child: Container(
                                          padding: EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: groupBg,
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(
                                              color: Theme.of(context).dividerColor.withValues(alpha: 0.4),
                                              width: 1,
                                            ),
                                          ),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Padding(
                                                padding: EdgeInsets.only(bottom: 8),
                                                child: Row(
                                                  children: [
                                                    Expanded(
                                                      child: Text(
                                                        groupName,
                                                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                                          fontWeight: FontWeight.w600,
                                                          color: Theme.of(context).colorScheme.onSurface,
                                                          fontFamily: appFontFamily,
                                                        ) ?? textNormalBlackStyle.copyWith(fontSize: 14, fontWeight: FontWeight.w600),
                                                      ),
                                                    ),
                                                    if (isOptional)
                                                      Container(
                                                        padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 4),
                                                        decoration: BoxDecoration(
                                                          color: kOrangeColor,
                                                          borderRadius: BorderRadius.circular(12),
                                                        ),
                                                        child: Text(
                                                          (Locales.string(context, "optional").isNotEmpty
                                                              ? Locales.string(context, "optional")
                                                              : "Optional").toUpperCase(),
                                                          style: TextStyle(color: kWhiteColor, fontSize: textSmallStyle.fontSize, fontWeight: FontWeight.w600),
                                                        ),
                                                      ),
                                                  ],
                                                ),
                                              ),
                                              GridView.builder(
                                              shrinkWrap: true,
                                              physics: const NeverScrollableScrollPhysics(),
                                              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                                                maxCrossAxisExtent: 100,
                                                childAspectRatio: 0.9,
                                                crossAxisSpacing: 10,
                                                mainAxisSpacing: 10,
                                              ),
                                              itemCount: sectionModifiers.length,
                                              itemBuilder: (context, index) {
                                                final uniqueOption = group["modifier_group_unique_option"] == true;
                                                final modifier = sectionModifiers[index];
                                                return uniqueOption
                                                    ? _modifierSingleSelectionCard(
                                                        modifier,
                                                        widget.item["item_id"],
                                                        dialogSelectedModifiers.any((m) => (m["modifier_id"] ?? m["id"]) == (modifier["modifier_id"] ?? modifier["id"])) ? kBlackColor : null,
                                                        () {
                                                          setModalState(() {});
                                                          widget.onOrderLineUpdated();
                                                          wrapGlobalKey.currentState?.setState(() {});
                                                        })
                                                    : _modifierCard(
                                                        modifier,
                                                        widget.item["modifiers_number"] ?? 0,
                                                        widget.item["item_id"],
                                                        dialogSelectedModifiers,
                                                        setModalState,
                                                        () {
                                                          wrapGlobalKey.currentState?.setState(() {});
                                                          setModalState(() {});
                                                        });
                                              },
                                            ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                )
                              else if (isMobile)
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      if (modifierGroups.isNotEmpty)
                                        Padding(
                                          padding: const EdgeInsets.only(bottom: 12, top: 4),
                                          child: Text(
                                            modifierGroups[selectedModifierIndex]["name"]?.toString().trim().isNotEmpty == true 
                                                ? modifierGroups[selectedModifierIndex]["name"] 
                                                : "Modifiers",
                                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                              color: Theme.of(context).colorScheme.onSurface,
                                              fontFamily: appFontFamily,
                                            ) ?? textNormalBlackStyle.copyWith(fontSize: 16, fontWeight: FontWeight.w600),
                                          ),
                                        ),
                                      Expanded(
                                        child: GridView.builder(
                                            itemCount: subModifiers.isNotEmpty
                                                ? subModifiers.length
                                                : (modifierGroups.isNotEmpty
                                                    ? modifierGroups.length
                                                    : 0),
                                            gridDelegate:
                                            SliverGridDelegateWithMaxCrossAxisExtent(
                                                maxCrossAxisExtent: 100,
                                                    childAspectRatio: 0.9,
                                                    crossAxisSpacing: 10,
                                                    mainAxisSpacing: 10),
                                            itemBuilder: (context, index) {
                                              if (modifierGroups.isEmpty ||
                                                  selectedModifierIndex >=
                                                      modifierGroups.length ||
                                                  index >= subModifiers.length) {
                                                return SizedBox.shrink();
                                              }
                                              
                                              final uniqueOption = modifierGroups[
                                                      selectedModifierIndex]
                                                  ["modifier_group_unique_option"] == true;
                                              return uniqueOption
                                                  ? _modifierSingleSelectionCard(
                                                      subModifiers[index],
                                                      widget.item["item_id"],
                                                      selectedCardIndex == index
                                                          ? kBlackColor
                                                          : null, () {
                                                      selectedCardIndex = index;
                                                      setModalState(() {});
                                                      widget.onOrderLineUpdated();
                                                      wrapGlobalKey.currentState
                                                          ?.setState(
                                                              () {}); // Update selected modifiers display
                                                    })
                                                  : _modifierCard(
                                                      subModifiers[index],
                                                      widget.item[
                                                              "modifiers_number"] ??
                                                          0,
                                                      widget.item["item_id"],
                                                      dialogSelectedModifiers,
                                                      setModalState, () {
                                                      wrapGlobalKey.currentState
                                                          ?.setState(() {});
                                                      setModalState(
                                                          () {}); // Update dialog state
                                                    });
                                            }),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      // Selected Modifiers Section - Always visible, outside scrollable area
                      if (dialogSelectedModifiers.isNotEmpty)
                        Container(
                          padding:
                              EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: kPaddingSmall),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                            border: Border(
                              top: BorderSide(
                                color: Theme.of(context).dividerColor,
                                width: 1,
                              ),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                            Text(
                              "Selected Modifiers (${dialogSelectedModifiers.length}):",
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Theme.of(context).colorScheme.onSurface,
                                fontFamily: appFontFamily,
                              ) ?? textNormalBlackStyle.copyWith(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (dialogSelectedModifiers.isNotEmpty) ...[
                              SizedBox(height: 8),
                              Container(
                                width: double.infinity,
                                constraints: BoxConstraints(
                                  maxHeight:
                                      100, // Limit height to prevent overflow
                                ),
                                child: SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: StatefulBuilder(
                                    key: wrapGlobalKey,
                                    builder: (context, setWrapState) {
                                      return Row(
                                        children:
                                            dialogSelectedModifiers.map((e) {
                                          return Padding(
                                            padding:
                                                EdgeInsets.only(right: 5),
                                            child: ChipTheme(
                                              data: ChipThemeData(
                                                  backgroundColor: kPrimaryColor
                                                      .withValues(alpha: 0.2)),
                                              child: Chip(
                                                deleteIconColor: kPrimaryColor,
                                                onDeleted: () {
                                                  dialogSelectedModifiers
                                                      .remove(e);
                                                  widget.orderLine.modifiers
                                                      .remove(e);
                                                  setWrapState(() {});
                                                  setModalState(() {});
                                                  widget.onOrderLineUpdated();
                                                },
                                                label: Text(
                                                  e["name"],
                                                  style: textNormalBlackStyle
                                                      .copyWith(
                                                          color: kPrimaryColor,
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.w500),
                                                ),
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ],
                            ],
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
            // Footer
            Container(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                ),
                border: Border(
                  top: BorderSide(
                    color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: TextButton(
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        minimumSize: const Size.fromHeight(60),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: () {
                        widget.orderLine.modifiers.clear();
                        dialogSelectedModifiers.clear();
                        widget.onOrderLineUpdated();
                        Navigator.pop(context);
                      },
                      child: LocaleText(
                        'Cancel',
                        style: textNormalBlackStyle.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kPrimaryColor,
                        foregroundColor: kWhiteColor,
                        padding: EdgeInsets.symmetric(vertical: 20),
                        minimumSize: const Size.fromHeight(60),
                        elevation: 4,
                        shadowColor: kPrimaryColor.withValues(alpha: 0.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: () async {
                        if (_isSaving) return;
                        setState(() => _isSaving = true);
                        try {
                        // Resolve order line id (wait for background save when optimistic add)
                        String? orderLineId = widget.orderLine.orderLineId;
                        if (widget.getRealOrderLineIdWhenReady != null) {
                          orderLineId = await widget.getRealOrderLineIdWhenReady!();
                          if (orderLineId == null || orderLineId.isEmpty) {
                            if (mounted) {
                              showCupertinoDialog(
                                context: widget.context,
                                builder: (_) => SingleButtonAlertCupertinoOkDialog(
                                  alertText: 'Error',
                                  contentText: 'Order line could not be saved. Please try again.',
                                  onPressed: () => Navigator.pop(widget.context),
                                ),
                              );
                            }
                            return;
                          }
                        }

                        // Add modifiers to database and (optionally) calculate prices
                        double modifierTotal = 0.0;
                        for (var modifier in widget.orderLine.modifiers) {
                          await addItemModifier(modifier["modifier_id"], orderLineId);

                          if (showPrices) {
                            double modifierPrice = getDisplayPriceForItem(
                                Map<String, dynamic>.from(modifier));
                            modifierTotal += modifierPrice;
                          }
                        }

                        if (showPrices && widget.orderLine.price != null) {
                          if (!widget.item.containsKey("original_price")) {
                            widget.item["original_price"] =
                                getDisplayPriceForItem(Map<String, dynamic>.from(widget.item));
                          }
                          double basePrice =
                              (widget.item["original_price"] ?? 0.0) * 1.0;
                          widget.orderLine.price = basePrice + modifierTotal;
                          widget.onOrderLineUpdated();
                        }

                        if (mounted) Navigator.pop(context);
                        } finally {
                          if (mounted) {
                            setState(() => _isSaving = false);
                          }
                        }
                      },
                      child: _isSaving
                          ? const Center(
                              child: SizedBox(
                                width: 24,
                                height: 24,
                                child: CupertinoActivityIndicator(),
                              ),
                            )
                          : LocaleText(
                              'Ok',
                              style: textNormalWhiteStyle.copyWith(
                                color: kWhiteColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Custom modifier card for dialog with proper state management
  Widget _modifierCard(modifier, modifierNumber, itemId,
      List dialogSelectedModifiers, Function setModalState, Function onTap) {
    return StatefulBuilder(builder: (context, setModifierState) {
      // Check if modifier is already selected
      bool isSelected = widget.orderLine.modifiers.contains(modifier);

      // Check if max limit is reached
      final int maxModifiersParsed = num.tryParse(modifierNumber?.toString() ?? '0')?.toInt() ?? 0;
      bool isMaxReached = maxModifiersParsed > 0 && dialogSelectedModifiers.length >= maxModifiersParsed;
      bool isDisabled = isMaxReached && !isSelected;

      // Get modifier price (with/without tax per administration)
      double modifierPrice = getDisplayPriceForItem(Map<String, dynamic>.from(modifier));

      // Get modifier image
      String? imageBase64 = modifier["image"];
      bool hasImage = imageBase64 != null && imageBase64.toString().isNotEmpty;

      return Opacity(
        opacity: isDisabled ? 0.5 : 1.0,
        child: InkWell(
          onTap: isDisabled ? () {
            // Already maxed out
            showCupertinoDialog(
                context: widget.context,
                builder: (_) => SingleButtonAlertCupertinoOkDialog(
                      alertText: "Caution!",
                      contentText: "Maximum Number of modifiers are selected",
                      onPressed: () {
                        Navigator.pop(widget.context);
                      },
                    ));
          } : () {
            if (!isSelected) {
            // Add modifier
            if (dialogSelectedModifiers.isNotEmpty &&
                modifierNumber == dialogSelectedModifiers.length) {
              showCupertinoDialog(
                  context: widget.context,
                  builder: (_) => SingleButtonAlertCupertinoOkDialog(
                        alertText: "Caution!",
                        contentText: "Maximum Number of modifiers are selected",
                        onPressed: () {
                          Navigator.pop(widget.context);
                        },
                      ));
            } else {
              if (!(dialogSelectedModifiers.contains(modifier))) {
                dialogSelectedModifiers.add(modifier);
                widget.orderLine.modifiers.add(modifier);
                setModifierState(() {});
                widget.onOrderLineUpdated(); // Notify parent of changes
                onTap();
              }
            }
          } else {
            // Remove modifier
            widget.orderLine.modifiers.remove(modifier);
            dialogSelectedModifiers.remove(modifier);
            setModifierState(() {});
            widget.onOrderLineUpdated(); // Notify parent of changes
            onTap();
          }
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            color: isSelected ? kPrimaryColor.withValues(alpha: 0.08) : (Theme.of(widget.context).brightness == Brightness.dark ? const Color(0xFF1D1F23) : kWhiteColor),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? kPrimaryColor : Theme.of(widget.context).colorScheme.outlineVariant.withValues(alpha: 0.4),
              width: isSelected ? 2 : 1,
            ),
            boxShadow: isSelected 
                ? [
                    BoxShadow(
                      color: kPrimaryColor.withValues(alpha: 0.15),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    )
                  ]
                : [
                    BoxShadow(
                      color: Theme.of(widget.context).shadowColor.withValues(alpha: 0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    )
                  ],
          ),
          child: Stack(
            children: [
              if (isSelected)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: kPrimaryColor,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.check, color: Colors.white, size: 14),
                  ),
                ),
              Padding(
                padding: EdgeInsets.all(kPaddingSmall),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Image with fixed size (only show if image exists)
                      if (hasImage) ...[
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(5),
                            color: isSelected
                                ? kPrimaryColor.withValues(alpha: 0.15)
                                : (Theme.of(widget.context).brightness == Brightness.dark ? Theme.of(widget.context).colorScheme.surfaceContainerHighest : kGreyColor.withValues(alpha: 0.1)),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(5),
                            child: Image.memory(
                              base64Decode(imageBase64),
                              width: 50,
                              height: 50,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => Icon(
                                Icons.image_not_supported,
                                size: 24,
                                color: isSelected ? kPrimaryColor.withValues(alpha: 0.70) : Theme.of(widget.context).colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                      ],
                      // Name with fixed size
                      Text(
                        modifier["name"] ?? "",
                        style: textNormalBlackStyle.copyWith(
                          fontSize: 14,
                          color: isSelected
                              ? Theme.of(widget.context).colorScheme.onSurface
                              : Theme.of(widget.context).colorScheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      // Price with fixed size
                      if (showPrices && modifierPrice > 0) ...[
                        const SizedBox(height: 4),
                        Text(
                          "${doFormat(modifierPrice)}",
                          style: textNormalBlackStyle.copyWith(
                            fontSize: 13,
                            color: isSelected
                                ? kPrimaryColor.withValues(alpha: 0.9)
                                : Theme.of(widget.context).colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _modifierSingleSelectionCard(
      modifier, itemId, Color? color, Function onTap) {
    // Get modifier price (with/without tax per administration)
    double modifierPrice = getDisplayPriceForItem(Map<String, dynamic>.from(modifier));

    // Get modifier image
    String? imageBase64 = modifier["image"];
    bool hasImage = imageBase64 != null && imageBase64.toString().isNotEmpty;
    bool isSelected = color != null;

    return GestureDetector(
      onTap: () {
        if (!(widget.orderLine.modifiers.contains(modifier))) {
          widget.orderLine.modifiers.add(modifier);
          dialogSelectedModifiers.add(modifier);
          widget.onOrderLineUpdated(); // Notify parent of changes
          onTap();
        } else {
          showErrorSnackBar(widget.context, "Modifier is Already in the list");
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: isSelected ? kPrimaryColor.withValues(alpha: 0.08) : (Theme.of(widget.context).brightness == Brightness.dark ? const Color(0xFF1D1F23) : kWhiteColor),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? kPrimaryColor : Theme.of(widget.context).colorScheme.outlineVariant.withValues(alpha: 0.4),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected 
              ? [
                  BoxShadow(
                    color: kPrimaryColor.withValues(alpha: 0.15),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  )
                ]
              : [
                  BoxShadow(
                    color: Theme.of(widget.context).shadowColor.withValues(alpha: 0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  )
                ],
        ),
        child: Stack(
          children: [
            if (isSelected)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: kPrimaryColor,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check, color: Colors.white, size: 14),
                ),
              ),
            Padding(
              padding: EdgeInsets.all(kPaddingSmall),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Image with fixed size (only show if image exists)
                    if (hasImage) ...[
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(6),
                          color: isSelected
                              ? kPrimaryColor.withValues(alpha: 0.15)
                              : (Theme.of(widget.context).brightness == Brightness.dark ? Theme.of(widget.context).colorScheme.surfaceContainerHighest : kGreyColor.withValues(alpha: 0.1)),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: Image.memory(
                            base64Decode(imageBase64),
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => Icon(
                              Icons.image_not_supported,
                              size: 24,
                              color: isSelected ? kPrimaryColor.withValues(alpha: 0.70) : Theme.of(widget.context).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                    ],
                    // Name with fixed size
                    Text(
                      modifier["name"] ?? "",
                      style: textNormalBlackStyle.copyWith(
                        fontSize: 14,
                        color: isSelected
                            ? Theme.of(widget.context).colorScheme.onSurface
                            : Theme.of(widget.context).colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    // Price with fixed size
                    if (showPrices && modifierPrice > 0) ...[
                      const SizedBox(height: 4),
                      Text(
                        "${doFormat(modifierPrice)}",
                        style: textNormalBlackStyle.copyWith(
                          fontSize: 13,
                          color: isSelected
                              ? kPrimaryColor.withValues(alpha: 0.9)
                              : Theme.of(widget.context).colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Single-flight FIFO queue so rapid product taps cannot stack multiple
/// modifier dialogs. Each call returns a [Future] that completes when
/// that request's dialog has been dismissed (including if skipped due to
/// invalid context).
class _ModifierDialogQueueEntry {
  _ModifierDialogQueueEntry({
    required this.context,
    required this.itemModifiers,
    required this.item,
    required this.orderLine,
    required this.onOrderLineUpdated,
    required this.getRealOrderLineIdWhenReady,
    required this.completer,
  });

  final BuildContext context;
  final List itemModifiers;
  final Map item;
  final OrderLine orderLine;
  final void Function() onOrderLineUpdated;
  final Future<String?> Function()? getRealOrderLineIdWhenReady;
  final Completer<void> completer;
}

final List<_ModifierDialogQueueEntry> _modifierDialogQueue = [];
bool _modifierDialogRunnerActive = false;

Future<void> _runModifierDialogQueue() async {
  if (_modifierDialogRunnerActive) return;
  _modifierDialogRunnerActive = true;
  try {
    while (_modifierDialogQueue.isNotEmpty) {
      final entry = _modifierDialogQueue.removeAt(0);
      if (!entry.context.mounted) {
        if (!entry.completer.isCompleted) entry.completer.complete();
        continue;
      }
      try {
        await showDialog<void>(
          context: entry.context,
          routeSettings: const RouteSettings(name: 'modifier_dialog'),
          builder: (BuildContext dialogContext) {
            return ModifierDialog(
              context: entry.context,
              itemModifiers: entry.itemModifiers,
              item: entry.item,
              orderLine: entry.orderLine,
              onOrderLineUpdated: entry.onOrderLineUpdated,
              getRealOrderLineIdWhenReady: entry.getRealOrderLineIdWhenReady,
            );
          },
        );
      } catch (e, st) {
        debugPrint('showModifierDialog queue error: $e\n$st');
      } finally {
        if (!entry.completer.isCompleted) entry.completer.complete();
      }
    }
  } finally {
    _modifierDialogRunnerActive = false;
  }
}

/// Shows the modifier dialog for [orderLine]. If one is already visible,
/// this request is queued and shown after the current dialog closes.
Future<void> showModifierDialog({
  required BuildContext context,
  required List itemModifiers,
  required Map item,
  required OrderLine orderLine,
  required void Function() onOrderLineUpdated,
  Future<String?> Function()? getRealOrderLineIdWhenReady,
}) {
  final completer = Completer<void>();
  _modifierDialogQueue.add(
    _ModifierDialogQueueEntry(
      context: context,
      itemModifiers: itemModifiers,
      item: item,
      orderLine: orderLine,
      onOrderLineUpdated: onOrderLineUpdated,
      getRealOrderLineIdWhenReady: getRealOrderLineIdWhenReady,
      completer: completer,
    ),
  );
  unawaited(_runModifierDialogQueue());
  return completer.future;
}
