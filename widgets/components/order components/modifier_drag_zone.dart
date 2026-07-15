import 'dart:convert';
import 'package:resturantpos/constants.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_locales/flutter_locales.dart';
import '../../../constants.dart';
import '../../../global/global_functions.dart';
import '../../../global/global_vars.dart';
import '../../../utils.dart';
import 'drag_payloads.dart';
import 'drag_drop_widgets.dart';

class ModifierDragZone extends StatefulWidget {
  const ModifierDragZone({
    super.key,
    required this.item,
    required this.itemModifiers,
    required this.dragDropEnabled,
    required this.animationsEnabled,
    this.onModifierDragStarted,
    this.tapSelectEnabled = false,
    this.selectedModifierIds = const <String>{},
    this.onModifierTap,
    this.onDone,
  });

  final Map item;
  final List itemModifiers;
  final bool dragDropEnabled;
  final bool animationsEnabled;

  /// Fired when the user starts dragging any modifier tile (drag-and-drop mode).
  final VoidCallback? onModifierDragStarted;

  /// When true (and [dragDropEnabled] is false), modifier tiles are tappable to
  /// toggle selection inline instead of being dragged onto the order line.
  final bool tapSelectEnabled;

  /// Ids of modifiers currently applied to the active order line. Used to render
  /// the selected state on tiles in tap-select mode.
  final Set<String> selectedModifierIds;

  /// Fired when a modifier tile is tapped in tap-select mode. Awaited so a
  /// per-tile loading indicator can be shown while the change is persisted.
  final Future<void> Function(Map modifier)? onModifierTap;

  /// Fired when the user taps the "Done" button (tap-select mode). When set, a
  /// sticky Done button is shown at the bottom of the panel to finish.
  final VoidCallback? onDone;

  @override
  State<ModifierDragZone> createState() => _ModifierDragZoneState();
}

class _ModifierDragZoneState extends State<ModifierDragZone> {
  int _selectedGroupIndex = 0;
  late List _modifierGroups;
  late List _subModifiers;

  /// Ids of modifiers whose change is still being saved in the background
  /// (tap-select mode). Selection updates optimistically; these tiles show a
  /// small non-blocking spinner until the save resolves. Other tiles stay live.
  final Set<String> _syncingIds = <String>{};

  /// The staggered slide-in entrance must play at most once per active item.
  /// The host screen (new_order.dart) rebuilds this panel several times while an
  /// item is added (optimistic order-line add, selected-line reassignment, and
  /// the background save resolving). Because the entrance is built inline with
  /// `card.animate()`, every rebuild would otherwise restart it and the panel
  /// would visibly "blink" 2-3 times before settling. This flag gates it so the
  /// entrance runs only on first appearance and is reset when the item changes.
  bool _entrancePlayed = false;

  bool get _showPrices =>
      getLocalAdministrationByName(showModifiersWithPriceKey)?["value"] ==
      "true";

  @override
  void initState() {
    super.initState();
    _modifierGroups = _getUniqueModifiers(widget.itemModifiers);
    _subModifiers = widget.itemModifiers;
    if (_modifierGroups.isNotEmpty) {
      _subModifiers = widget.itemModifiers
          .where((element) =>
              element["modifier_group_id"] ==
              _modifierGroups[0]["modifier_group_id"])
          .toList();
    }
  }

  @override
  void didUpdateWidget(covariant ModifierDragZone oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.item != widget.item ||
        oldWidget.itemModifiers != widget.itemModifiers) {
      _modifierGroups = _getUniqueModifiers(widget.itemModifiers);
      _selectedGroupIndex = 0;
      // A different item is now active – let its entrance play once.
      _entrancePlayed = false;
      _subModifiers = widget.itemModifiers;
      if (_modifierGroups.isNotEmpty) {
        _subModifiers = widget.itemModifiers
            .where((element) =>
                element["modifier_group_id"] ==
                _modifierGroups[0]["modifier_group_id"])
            .toList();
      }
    }
  }

  List _getUniqueModifiers(List itemModifiers) {
    final Map<String, Map> uniqueModifiersMap = <String, Map>{};
    for (var modifier in itemModifiers) {
      final key = modifier["modifier_group_id"]?.toString() ?? "__no_group__";
      uniqueModifiersMap[key] = modifier;
    }
    return uniqueModifiersMap.values.toList();
  }

  static bool _modifierHasImage(dynamic modifier) {
    final b64 = (modifier["image"] ?? modifier["item_image"])?.toString();
    return b64 != null && b64.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.itemModifiers.isEmpty) {
      return const SizedBox.shrink();
    }

    // Run the staggered entrance only on the first build for this item. After
    // the first frame is painted we flip the flag (no setState needed – the
    // value is simply read by later rebuilds) so the panel never re-animates,
    // which is what caused the multi-blink while the order line was being added.
    final bool playEntrance = widget.animationsEnabled && !_entrancePlayed;
    if (playEntrance) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _entrancePlayed = true;
      });
    }

    final isMobile = getWidth(context) < 600;
    final showGroupTabs = _modifierGroups.any((group) {
      final name = group["name"];
      return name != null && name.toString().trim().isNotEmpty;
    });

    final String? itemB64 = widget.item["item_image"]?.toString();
    final bool hasItemImg = itemB64 != null && itemB64.isNotEmpty;
    Uint8List? itemImgBytes;
    if (hasItemImg) {
      try {
        final cleaned = itemB64.contains(',') ? itemB64.split(',').last : itemB64;
        itemImgBytes = base64Decode(cleaned);
      } catch (_) {}
    }
    final String itemName = widget.item["name"]?.toString() ?? "";

    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 6),
      decoration: const BoxDecoration(color: kTransparentColor),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.max,
        children: [
          // Top-left: item image + name (compact)
          Padding(
            padding: EdgeInsets.only(bottom: 6),
            child: Material(
              color: Theme.of(context).cardColor,
              borderRadius: appSurfaceRadius,
              elevation: 1,
              shadowColor: kBlackColor.withValues(alpha: 0.12),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: appSurfaceRadius,
                  border: Border.all(
                    color: Theme.of(context).dividerColor.withValues(alpha: 0.2),
                    width: 1,
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 6),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: appSurfaceRadius,
                        child: SizedBox(
                          width: isMobile ? 36 : 40,
                          height: isMobile ? 36 : 40,
                          child: itemImgBytes != null
                              ? Image.memory(
                                  itemImgBytes,
                                  fit: BoxFit.cover,
                                  filterQuality: FilterQuality.low,
                                  gaplessPlayback: true,
                                )
                              : Container(
                                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                                  child: Icon(
                                    Icons.restaurant,
                                    size: isMobile ? 18 : 20,
                                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              itemName,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    fontSize: isMobile ? 12 : 13,
                                    height: 1.2,
                                  ) ??
                                  textNormalBlackStyle.copyWith(
                                    fontWeight: FontWeight.w600,
                                    fontSize: isMobile ? 12 : 13,
                                    height: 1.2,
                                  ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (!widget.dragDropEnabled &&
                                !widget.tapSelectEnabled) ...[
                              const SizedBox(height: 2),
                              Text(
                                Locales.string(context, "drag_disabled"),
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                                      fontSize: textSmallStyle.fontSize,
                                    ) ??
                                    textNormalBlackStyle.copyWith(
                                      fontSize: textSmallStyle.fontSize,
                                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                                    ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // When we have named modifier groups: show sections (group title + modifiers) like friend's app
          if (showGroupTabs && _modifierGroups.isNotEmpty)
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.only(bottom: 12),
                itemCount: _modifierGroups.length,
                itemBuilder: (context, sectionIndex) {
                  final group = _modifierGroups[sectionIndex];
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
                                    ) ?? textNormalBlackStyle.copyWith(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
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
                                      Locales.string(context, "optional").isNotEmpty
                                          ? Locales.string(context, "optional").toUpperCase()
                                          : "OPTIONAL",
                                      style: TextStyle(
                                        color: kWhiteColor,
                                        fontSize: textSmallStyle.fontSize,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          LayoutBuilder(
                          builder: (context, constraints) {
                            final maxWidth = constraints.maxWidth;
                            // Text-only options (no images) render as compact
                            // short buttons; image options keep a taller card.
                            final bool sectionHasImages =
                                sectionModifiers.any(_modifierHasImage);
                            final cardWidth = sectionHasImages
                                ? (isMobile ? 100.0 : 120.0)
                                : (isMobile ? 130.0 : 160.0);
                            final crossAxisCount =
                                (maxWidth / cardWidth).floor().clamp(2, 6);
                            return GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              padding: EdgeInsets.zero,
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: crossAxisCount,
                                mainAxisSpacing: 8,
                                crossAxisSpacing: 8,
                                childAspectRatio:
                                    sectionHasImages ? 0.85 : 2.2,
                              ),
                              itemCount: sectionModifiers.length,
                              itemBuilder: (context, index) {
                                final card = _buildModifierCard(
                                    context, sectionModifiers[index], maxWidth / crossAxisCount - 10);
                                return playEntrance
                                    ? card
                                        .animate()
                                        .slideY(
                                            begin: 0.15,
                                            end: 0,
                                            duration: 250.ms,
                                            delay: (30 * index).ms,
                                            curve: Curves.easeOut)
                                    : card;
                              },
                            );
                          },
                        ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            )
          else
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final maxWidth = constraints.maxWidth;
                  // Text-only options (no images) render as compact short
                  // buttons; image options keep a taller card.
                  final bool sectionHasImages =
                      _subModifiers.any(_modifierHasImage);
                  final cardWidth = sectionHasImages
                      ? (isMobile ? 100.0 : 120.0)
                      : (isMobile ? 130.0 : 160.0);
                  final crossAxisCount =
                      (maxWidth / cardWidth).floor().clamp(2, 6);
                  final itemWidth = (maxWidth / crossAxisCount) - 10;

                  return GridView.builder(
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    gridDelegate:
                        SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      childAspectRatio: sectionHasImages ? 0.85 : 2.2,
                    ),
                    itemCount: _subModifiers.length,
                    itemBuilder: (context, index) {
                      final card = _buildModifierCard(
                          context, _subModifiers[index], itemWidth);
                      return playEntrance
                          ? card
                              .animate()
                              .slideY(
                                  begin: 0.15,
                                  end: 0,
                                  duration: 250.ms,
                                  delay: (30 * index).ms,
                                  curve: Curves.easeOut)
                          : card;
                    },
                  );
                },
              ),
            ),
          // Sticky "Done" button to finish selecting modifiers (tap-select mode).
          if (widget.tapSelectEnabled && widget.onDone != null)
            Padding(
              padding: EdgeInsets.only(
                  top: 8, left: kPaddingSmall, right: kPaddingSmall, bottom: 4),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: widget.onDone,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPrimaryColor,
                    foregroundColor: kWhiteColor,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: appSurfaceRadius,
                    ),
                  ),
                  icon: const Icon(Icons.check_rounded, size: 20),
                  label: LocaleText(
                    "Done",
                    style: textNormalWhiteStyle.copyWith(
                      color: kWhiteColor,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildModifierCard(BuildContext context, Map modifier, double width) {
    final modifierName =
        modifier["modifier_name"] ?? modifier["name"] ?? "";
    final modifierPrice = getDisplayPriceForItem(Map<String, dynamic>.from(modifier));
    final modifierId =
        modifier["modifier_id"] ?? modifier["id"] ?? modifier["modifierId"];

    final String? b64 =
        (modifier["image"] ?? modifier["item_image"])?.toString();
    final bool hasImg = b64 != null && b64.isNotEmpty;
    Uint8List? imgBytes;
    if (hasImg) {
      try {
        final cleaned = b64.contains(',') ? b64.split(',').last : b64;
        imgBytes = base64Decode(cleaned);
      } catch (_) {}
    }

    final priceVal = modifierPrice;
    final priceStr = _showPrices && priceVal > 0
        ? Utils.formatPrice(priceVal) + "\$"
        : null;

    final bool isSelected =
        widget.selectedModifierIds.contains(modifierId?.toString());

    // Selection is optimistic, so the tile is highlighted from the selected
    // state instantly; the spinner is just a small non-blocking sync hint.
    final bool isSyncing = _syncingIds.contains(modifierId?.toString());

    final bool highlight = isSelected;
    final cardColor = highlight
        ? kPrimaryColor.withValues(alpha: 0.12)
        : Theme.of(context).colorScheme.surfaceContainerHighest;
    final card = Card(
      elevation: highlight ? 4 : 2,
      margin: EdgeInsets.all(2),
      shape: RoundedRectangleBorder(
        borderRadius: appSurfaceRadius,
        side: BorderSide(
          color: highlight
              ? kPrimaryColor
              : Theme.of(context).dividerColor.withValues(alpha: 0.6),
          width: highlight ? 2 : 1,
        ),
      ),
      color: cardColor,
      child: _ModifierTile(
        name: modifierName.toString(),
        priceStr: priceStr,
        imgBytes: imgBytes,
        selected: isSelected,
        applying: isSyncing,
        singleSelect: modifier["modifier_group_unique_option"] == true,
      ),
    );

    if (!widget.dragDropEnabled) {
      // Tap-select mode: tap toggles selection optimistically. The save runs in
      // the background; tiles stay live so the user can keep tapping.
      if (widget.tapSelectEnabled && widget.onModifierTap != null) {
        final String? id = modifierId?.toString();
        return Material(
          color: kTransparentColor,
          borderRadius: appSurfaceRadius,
          child: InkWell(
            borderRadius: appSurfaceRadius,
            onTap: () async {
              if (id != null) setState(() => _syncingIds.add(id));
              try {
                await widget.onModifierTap!(modifier);
              } finally {
                if (mounted && id != null) {
                  setState(() => _syncingIds.remove(id));
                }
              }
            },
            child: card,
          ),
        );
      }
      return card;
    }

    return Draggable<DragPayload>(
      data: DragPayloadModifier(
        modifierId: modifierId?.toString() ?? "",
        modifier: Map<String, dynamic>.from(modifier),
        itemId: widget.item["item_id"]?.toString() ?? "",
      ),
      onDragStarted: widget.onModifierDragStarted,
      feedback: Material(
        color: kTransparentColor,
        child: DragFeedbackContainer(
          borderRadius: appSurfaceRadius,
          child: SizedBox(
            width: 100,
            height: 120,
            child: ClipRRect(
              borderRadius: appSurfaceRadius,
              child: _ModifierTile(
                name: modifierName.toString(),
                priceStr: priceStr,
                imgBytes: imgBytes,
              ),
            ),
          ),
        ),
      ),
      childWhenDragging: DragGhost(
        borderRadius: appSurfaceRadius,
        child: card,
      ),
      child: card,
    );
  }
}

/// Modifier card tile matching PosItemCard / product grid style
class _ModifierTile extends StatelessWidget {
  const _ModifierTile({
    required this.name,
    this.priceStr,
    this.imgBytes,
    this.selected = false,
    this.applying = false,
    this.singleSelect = false,
  });

  final String name;
  final String? priceStr;
  final Uint8List? imgBytes;
  final bool selected;
  final bool applying;

  /// True when the modifier belongs to a single-select (unique-option) group;
  /// the selected badge then uses a radio glyph instead of a checkmark.
  final bool singleSelect;

  @override
  Widget build(BuildContext context) {
    final hasImage = imgBytes != null;
    return Stack(
      children: [
        Positioned.fill(
          child: ClipRRect(
            borderRadius: appSurfaceRadius,
            child: hasImage
                ? Image.memory(imgBytes!,
                    fit: BoxFit.cover,
                    filterQuality: FilterQuality.low,
                    gaplessPlayback: true)
                : Container(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    alignment: Alignment.center,
                    padding: EdgeInsets.all(kPaddingSmall),
                    child: Text(
                      name,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: textNormalBlackStyle.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
          ),
        ),
        if (hasImage) ...[
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: appSurfaceRadius,
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.center,
                    colors: [
                      kBlackColor.withValues(alpha: 0.55),
                      kTransparentColor,
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 4,
            right: 4,
            bottom: 4,
            child: Text(
              name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: textSmallStyle.copyWith(
                color: kWhiteColor,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
        if (priceStr != null && priceStr!.isNotEmpty)
          Positioned(
            left: 0,
            top: 0,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 4),
              decoration: BoxDecoration(
                color: kPrimaryColor.withValues(alpha: 0.85),
                borderRadius: BorderRadius.only(
                  topLeft: appSurfaceRadius.topLeft,
                  bottomRight: appSurfaceRadius.bottomRight,
                ),
              ),
              child: Text(
                priceStr!,
                style: textSmallStyle.copyWith(
                  color: kWhiteColor,
                  fontWeight: FontWeight.w700,
                  fontSize: textSmallStyle.fontSize,
                ),
              ),
            ),
          ),
        // Corner indicator: a small spinner while the change saves in the
        // background, otherwise the selected badge. Non-blocking either way.
        if (applying)
          const Positioned(
            top: 4,
            right: 4,
            child: SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(kPrimaryColor),
              ),
            ),
          )
        else if (selected)
          Positioned(
            top: 4,
            right: 4,
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: const BoxDecoration(
                color: kPrimaryColor,
                shape: BoxShape.circle,
              ),
              child: Icon(
                singleSelect ? Icons.radio_button_checked : Icons.check,
                color: kWhiteColor,
                size: 14,
              ),
            ),
          ),
      ],
    );
  }
}
