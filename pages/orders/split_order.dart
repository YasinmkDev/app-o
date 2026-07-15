import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/constants.dart';
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/widgets/reusable_input.dart';
import 'package:uuid/uuid.dart';

import '../../global/global_functions.dart';
import '../../models/order_line.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/components/customer_name_at_new_order_dialog.dart';
import '../../controllers/order/pos_order_state_notifier.dart';
import '../../utils.dart';

class SplitOrdersPage extends ConsumerStatefulWidget {
  const SplitOrdersPage({Key? key, this.order});

  final Map? order;

  @override
  ConsumerState<SplitOrdersPage> createState() => _SplitOrdersPageState();
}

class _SplitOrdersPageState extends ConsumerState<SplitOrdersPage> {
  Map? lastOrder;

  var scrollController = ScrollController();
  final _scrollViewKey = GlobalKey();

  Set<OrderLine> selectedOrderLines = {};
  /// Tracks which guest key is currently being renamed, to show a small
  /// loading indicator inside the guest name field.
  final Set<String> _renamingGuestKeys = <String>{};

  bool _isDragging = false;

  /// True when the drag-and-drop administration setting is enabled.
  bool get _isDragDropEnabled =>
      getLocalAdministrationByName(
          dragAndDropProductKey)?["administrationValue"] ==
      "true";
  static const double _autoScrollEdgeFraction = 0.2;
  static const double _autoScrollStep = 18.0;
  DateTime? _lastAutoScrollTime;
  static const int _autoScrollThrottleMs = 40;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      getLastOrder();
    });
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    scrollController.dispose();
  }

  void _maybeAutoScroll(Offset globalPosition) {
    if (!mounted || !scrollController.hasClients) return;
    final box = _scrollViewKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final local = box.globalToLocal(globalPosition);
    final h = box.size.height;
    final now = DateTime.now();
    if (_lastAutoScrollTime != null &&
        now.difference(_lastAutoScrollTime!).inMilliseconds < _autoScrollThrottleMs) {
      return;
    }
    final position = scrollController.position;
    final maxExtent = position.maxScrollExtent;
    final offset = position.pixels;
    if (local.dy < h * _autoScrollEdgeFraction && offset > 0) {
      _lastAutoScrollTime = now;
      scrollController.jumpTo((offset - _autoScrollStep).clamp(0.0, maxExtent));
    } else if (local.dy > h * (1 - _autoScrollEdgeFraction) &&
        offset < maxExtent) {
      _lastAutoScrollTime = now;
      scrollController.jumpTo((offset + _autoScrollStep).clamp(0.0, maxExtent));
    }
  }

  void getLastOrder() async {
    List modifiers = [];
    lastOrder = widget.order;
    if (lastOrder != null) {
      orderId = lastOrder!["order_id"];
      if (lastOrder!["lines"] != null) {
        for (var orderLine in lastOrder!['lines'] as List) {
          if (!(orderLine["is_modifier"])) {
            Map? matrix = matrixes.firstWhere(
                (element) =>
                    element["r_item_matrix_id"] ==
                    orderLine["r_item_matrix_id"],
                orElse: () => null);
            OrderLine newOrderLine = OrderLine.fromMap(orderLine);
            newOrderLine.matrix = matrix;
            ref.read(posOrderStateNotifierProvider.notifier).addSplitOrderLines(
                OrderLine.fromMap(orderLine), orderLine["customer_split"]);
            ref
                .read(posOrderStateNotifierProvider.notifier)
                .addPosOrderLine(newOrderLine);
          } else {
            modifiers.add(orderLine);
          }
        }
        final currentSplitLists =
            ref.read(posOrderStateNotifierProvider).splitLists;
        for (var linesList in currentSplitLists.values) {
          for (var orderLine in linesList) {
            for (var modifier in modifiers) {
              // print(orderLine.orderLineId);
              if (modifier["parent_order_line_id"] != nullId &&
                  orderLine.orderLineId == modifier["parent_order_line_id"]) {
                if (!(orderLine.modifiers.contains(modifier))) {
                  ref
                      .read(posOrderStateNotifierProvider.notifier)
                      .addSplitOrderLineModifier(
                          orderLine, orderLine.customerSplit!, modifier);
                }
              }
            }
          }
          // if (orderLine.matrix!=null) {
          //   await addItemMatrix(orderLine.matrix!["r_item_matrix_id"], orderLine.orderLineId, context)
          //       .catchError((error) {
          //     print(error);
          //     showError(error.toString(), context);
          //   });
          // }
        }
        setState(() {});
      }
    }
  }

  /// Opens the shared customer picker and returns the chosen display name
  /// (an existing customer's name or a freshly typed one), or `null` if the
  /// dialog was dismissed.
  Future<String?> _pickCustomerName({
    String? initialName,
    Set<String> excludeNames = const <String>{},
  }) async {
    final result = await showDialog<Map<String, dynamic>?>(
      context: context,
      barrierDismissible: false,
      builder: (_) => CustomerNameAtNewOrderDialog(
        initialName: initialName,
        excludeNames: excludeNames,
      ),
    );
    if (result == null) return null;
    final name = (result['name'] ?? '').toString().trim();
    return name.isEmpty ? null : name;
  }

  void _showSplitSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }

  /// Renames an existing split to a real customer picked from the directory,
  /// replacing the default "Guest N" label.
  Future<void> _assignCustomerToGuest(String guestKey) async {
    // Hide customers already used by *other* splits (keep the current one so
    // the picker can show its own selection state).
    final otherKeys = ref
        .read(posOrderStateNotifierProvider)
        .splitLists
        .keys
        .where((k) => k != guestKey)
        .toSet();
    final name =
        await _pickCustomerName(initialName: guestKey, excludeNames: otherKeys);
    if (name == null || !mounted || name == guestKey) return;

    final splitLists = ref.read(posOrderStateNotifierProvider).splitLists;
    if (splitLists.containsKey(name)) {
      _showSplitSnack('A split for "$name" already exists.');
      return;
    }

    setState(() => _renamingGuestKeys.add(guestKey));
    try {
      await ref
          .read(posOrderStateNotifierProvider.notifier)
          .renameGuestKey(guestKey, name);
    } finally {
      if (mounted) setState(() => _renamingGuestKeys.remove(guestKey));
    }
  }

  /// Adds an empty guest split instantly with an auto "Guest N" label.
  ///
  /// This is the fast default path: a family sharing one bill just needs the
  /// order divided for the kitchen, so adding a guest must not block on the
  /// customer picker. Assigning a real customer (the one who pays) stays
  /// optional via the toolbar action, the per-guest search icon, or by editing
  /// the guest name field directly.
  void _addGuestFast() {
    ref.read(posOrderStateNotifierProvider.notifier).addSplit();
    setState(() {});
  }

  /// Creates a brand-new split named after a real customer picked from the
  /// directory (the "Split by customer" toolbar action).
  Future<void> _addCustomerSplit() async {
    // Hide customers already assigned to an existing split.
    final existingKeys =
        ref.read(posOrderStateNotifierProvider).splitLists.keys.toSet();
    final name = await _pickCustomerName(excludeNames: existingKeys);
    if (name == null || !mounted) return;

    final splitLists = ref.read(posOrderStateNotifierProvider).splitLists;
    if (splitLists.containsKey(name)) {
      _showSplitSnack('A split for "$name" already exists.');
      return;
    }

    ref.read(posOrderStateNotifierProvider.notifier).addNamedSplit(name);
    setState(() {});
  }

  // ──────────────────────────────────────────────────────────────
  // Move-Items sheet
  // ──────────────────────────────────────────────────────────────

  /// Shows a professional bottom sheet listing all guests the selected items
  /// can be moved to.  The sheet is invoked only when drag-and-drop is off
  /// and at least one order line is selected.
  Future<void> _showMoveItemsSheet() async {
    if (selectedOrderLines.isEmpty) return;
    final splitLists = ref.read(posOrderStateNotifierProvider).splitLists;
    final stateNotifier = ref.read(posOrderStateNotifierProvider.notifier);

    final guestKeys = splitLists.keys.toList();
    if (guestKeys.isEmpty) return;

    final selectedCount = selectedOrderLines.length;

    await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return _MoveItemsSheet(
          guestKeys: guestKeys,
          selectedCount: selectedCount,
          onGuestSelected: (targetGuestKey) {
            stateNotifier.moveSelectedOrdersToGuest(
                targetGuestKey, selectedOrderLines);
            setState(() => selectedOrderLines.clear());
            Navigator.of(ctx).pop();
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final splitOrderState = ref.watch(posOrderStateNotifierProvider);
    final stateNotifier = ref.read(posOrderStateNotifierProvider.notifier);

    // Responsive design calculations
    final size = MediaQuery.of(context).size;
    final isMobile = size.width < 600;
    final isTablet = size.width >= 600 && size.width < 1024;
    final isPortrait = size.height >= size.width;

    // Responsive dimensions
    final horizontalPadding = isMobile ? 8.0 : (isTablet ? 12.0 : 16.0);
    final verticalPadding = isMobile ? 4.0 : (isTablet ? 8.0 : 12.0);
    final buttonPadding = isMobile ? 8.0 : (isTablet ? 9.0 : 10.0);
    final buttonFontSize = isMobile ? 11.0 : (isTablet ? 12.0 : 14.0);
    final guestListHeight = isMobile ? 54.0 : 66.0;
    final spacing = isMobile ? 4.0 : (isTablet ? 6.0 : 8.0);

    // Mobile grid: 2 per row, fixed card height 280 + margin 8
    const double mobileCardHeight = 280.0;
    const double mobileCardMargin = 8.0;
    final gridSpacing = 8.0;
    final gridCellWidth = isMobile
        ? (size.width - (horizontalPadding * 2) - gridSpacing) / 2
        : null;

    void onDragMove(Offset globalPosition) {
      if (!_isDragging || !isMobile) return;
      _maybeAutoScroll(globalPosition);
    }

    final scrollChild = isMobile
        ? GridView.builder(
            padding: EdgeInsets.only(
              left: horizontalPadding,
              right: horizontalPadding,
              bottom: 8,
            ),
            controller: scrollController,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: gridSpacing,
              crossAxisSpacing: gridSpacing,
              mainAxisExtent: mobileCardHeight + mobileCardMargin,
            ),
            itemCount: splitOrderState.splitLists.length + 1,
            itemBuilder: (context, index) {
              if (index == splitOrderState.splitLists.length) {
                return _buildAddGuestPlaceholder(
                  context,
                  isMobile,
                  stateNotifier,
                  gridCellWidth,
                  horizontalPadding,
                  verticalPadding,
                  guestListHeight,
                );
              }
              return guestSelection(
                index,
                splitOrderState,
                isMobile,
                horizontalPadding: horizontalPadding,
                verticalPadding: verticalPadding,
                guestListHeight: guestListHeight,
                gridCellWidth: gridCellWidth,
                onDragStarted: () => setState(() => _isDragging = true),
                onDragEnd: () => setState(() => _isDragging = false),
                onDragMove: onDragMove,
              );
            },
          )
        : (isTablet && isPortrait)
            ? GridView.builder(
                padding: EdgeInsets.only(
                  left: horizontalPadding,
                  right: horizontalPadding,
                  bottom: 16,
                ),
                controller: scrollController,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.92,
                ),
                itemCount: splitOrderState.splitLists.length + 1,
                itemBuilder: (context, index) {
                  if (index == splitOrderState.splitLists.length) {
                    return _buildAddGuestPlaceholder(
                      context,
                      false,
                      stateNotifier,
                      (size.width - (horizontalPadding * 2) - 12) / 2,
                      horizontalPadding,
                      verticalPadding,
                      guestListHeight,
                    );
                  }
                  return guestSelection(
                    index,
                    splitOrderState,
                    false,
                    horizontalPadding: horizontalPadding,
                    verticalPadding: verticalPadding,
                    guestListHeight: guestListHeight,
                    gridCellWidth:
                        (size.width - (horizontalPadding * 2) - 12) / 2,
                  );
                },
              )
            : ListView.builder(
                padding: EdgeInsets.only(bottom: isMobile ? 8 : 20),
                controller: scrollController,
                itemCount: splitOrderState.splitLists.length + 1,
                itemBuilder: (context, index) {
                  if (index == splitOrderState.splitLists.length) {
                    return _buildAddGuestPlaceholder(
                      context,
                      isMobile,
                      stateNotifier,
                      null,
                      horizontalPadding,
                      verticalPadding,
                      guestListHeight,
                    );
                  }
                  return guestSelection(
                    index,
                    splitOrderState,
                    isMobile,
                    horizontalPadding: horizontalPadding,
                    verticalPadding: verticalPadding,
                    guestListHeight: guestListHeight,
                  );
                },
                // Desktop / wide tablet shows multiple guests side-by-side.
                scrollDirection: Axis.horizontal,
              );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          Locales.string(context, "split_order"),
          style: TextStyle(
            fontSize: isMobile ? 18.0 : 20.0,
          ),
        ),
        leading: IconButton(
            onPressed: () {
              if (widget.order == null) {
                Navigator.pop(context);
              } else {
                Navigator.pop(context);
                stateNotifier.resetSplit();
              }
            },
            icon: Icon(
              Icons.arrow_back_ios,
              size: isMobile ? 18 : 24,
            )),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: isMobile ? 4 : 8),
            child: TextButton.icon(
              onPressed: _addCustomerSplit,
              icon: Icon(
                Icons.person_add_alt_1,
                size: isMobile ? 18 : 22,
                color: kWhiteColor,
              ),
              label: LocaleText(
                'Split by Customer',
                style: TextStyle(
                  fontSize: isMobile ? 12.0 : 14.0,
                  fontWeight: FontWeight.w600,
                  color: kWhiteColor,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          guestKeyList(splitOrderState.splitLists, isMobile, guestListHeight),
          SizedBox(height: spacing),
          Expanded(
            child: Container(
              key: _scrollViewKey,
              child: Scrollbar(
                thumbVisibility: true,
                thickness: isMobile ? 8 : 15,
                controller: scrollController,
                child: scrollChild,
              ),
            ),
          ),
          SizedBox(height: spacing),
          if (isMobile) ...[
            Padding(
              padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Default Table Guest ${numberOfGuests > 0 ? numberOfGuests : 4}",
                  style: TextStyle(
                    fontSize: 12.0,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            SizedBox(height: spacing),
          ],
          SizedBox(height: spacing),
          Padding(
            padding: EdgeInsets.only(
              bottom: isMobile ? 16.0 : 24.0,
              left: horizontalPadding,
              right: horizontalPadding,
            ),
            child: Row(
              children: [
                if (!isMobile) ...[
                  Expanded(
                    child: CustomButton(
                      padding: buttonPadding,
                      color: Theme.of(context).colorScheme.surfaceContainerLow,
                      onTap: () {},
                      widget: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Default Table Guest: ',
                            style: textNormalWhiteStyle.copyWith(
                              fontSize: buttonFontSize,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                          Text(
                            numberOfGuests > 0 ? numberOfGuests.toString() : "4",
                            style: textNormalWhiteStyle.copyWith(
                              fontSize: buttonFontSize,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(width: spacing),
                ],
                Expanded(
                  child: CustomButton(
                    padding: buttonPadding,
                    color: Theme.of(context).colorScheme.surfaceContainerLow,
                    onTap: () {},
                    widget: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        LocaleText(
                          'Guest No',
                          style: textNormalWhiteStyle.copyWith(
                            fontSize: buttonFontSize,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        Text(
                          ': ',
                          style: textNormalWhiteStyle.copyWith(
                            fontSize: buttonFontSize,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        Text(
                          splitOrderState.splitLists.length.toString(),
                          style: textNormalWhiteStyle.copyWith(
                            fontSize: buttonFontSize,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // ── Move Items button (shown when D&D is off and items are selected) ──
                if (!_isDragDropEnabled && selectedOrderLines.isNotEmpty) ...[
                  SizedBox(width: spacing),
                  Expanded(
                    flex: 2,
                    child: _MoveItemsButton(
                      selectedCount: selectedOrderLines.length,
                      buttonPadding: buttonPadding,
                      buttonFontSize: buttonFontSize,
                      onTap: _showMoveItemsSheet,
                    ),
                  ),
                ],
                SizedBox(width: spacing),
                Expanded(
                  flex: 2,
                  child: CustomButton(
                    padding: buttonPadding,
                    color: kPrimaryColor,
                    onTap: () {
                      if (widget.order == null) {
                        Navigator.pop(context);
                      } else {
                        Navigator.pop(context);
                        stateNotifier.resetSplit();
                      }
                    },
                    widget: LocaleText(
                      "Done",
                      style: textNormalWhiteStyle.copyWith(
                        fontSize: buttonFontSize,
                        color: kWhiteColor,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddGuestPlaceholder(
    BuildContext context,
    bool isMobile,
    PosOrderStateNotifier stateNotifier,
    double? gridCellWidth,
    double horizontalPadding,
    double verticalPadding,
    double guestListHeight,
  ) {
    final containerWidth = gridCellWidth != null
        ? gridCellWidth
        : (isMobile
            ? getWidth(context) - (horizontalPadding * 2)
            : (getWidth(context) / (isMobileView ? 1 : 4)));
    final containerMargin = isMobile ? 4.0 : 8.0;
    final mobileCardHeight = isMobile ? 280.0 : null;

    return Container(
      width: containerWidth,
      height: isMobile
          ? mobileCardHeight
          : (gridCellWidth != null
              ? null
              : (getHeight(context) -
                  kToolbarHeight -
                  (verticalPadding * 2) -
                  guestListHeight -
                  60)),
      margin: EdgeInsets.symmetric(
          horizontal: containerMargin, vertical: isMobile ? 4 : 0),
      child: DragTarget<Map<String, dynamic>>(
        onWillAcceptWithDetails: (order) => true,
        onAcceptWithDetails: (data) async {
          final orderLine = data.data['orderLine'] as OrderLine;
          final fromGuestKey = data.data['fromGuestKey'] as String;

          // Create a new guest split
          stateNotifier.addSplit();

          // Get the newly created guest key
          final newGuestKey =
              ref.read(posOrderStateNotifierProvider).splitLists.keys.last;

          // Move the item to the new guest
          stateNotifier.handleDrop(
            orderLine: orderLine,
            fromGuestKey: fromGuestKey,
            toGuestKey: newGuestKey,
          );
        },
        builder: (context, candidateData, rejectedData) {
          final isHovering = candidateData.isNotEmpty;
          return InkWell(
            borderRadius: appSurfaceRadius,
            // Fast path: add an empty "Guest N" split with a single tap. Assigning
            // a paying customer is optional (toolbar action / per-guest search).
            onTap: _addGuestFast,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: isHovering
                    ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.15)
                    : Theme.of(context).colorScheme.primary.withValues(alpha: 0.04),
                border: Border.all(
                  color: isHovering
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.primary.withValues(alpha: 0.4),
                  width: isMobile ? 1.0 : 1.5,
                ),
                borderRadius: appSurfaceRadius,
              ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.group_add,
                  size: isMobile ? 32 : 40,
                  color: Theme.of(context).colorScheme.primary,
                ),
                SizedBox(height: isMobile ? 6 : 8),
                LocaleText(
                  'Add Guest',
                  style: textNormalWhiteStyle.copyWith(
                    fontSize: isMobile ? 13 : 15,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                SizedBox(height: isMobile ? 2 : 4),
                Text(
                  Locales.string(context, 'tap_to_add_quickly'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: isMobile ? 10 : 11,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurfaceVariant
                        .withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
        ),
          );
        },
      ),
    );
  }

  guestSelection(
    int guestIndex,
    PosOrderStateData splitOrderState,
    bool isMobile, {
    required double horizontalPadding,
    required double verticalPadding,
    required double guestListHeight,
    double? gridCellWidth,
    VoidCallback? onDragStarted,
    VoidCallback? onDragEnd,
    void Function(Offset globalPosition)? onDragMove,
  }) {
    final stateNotifier = ref.read(posOrderStateNotifierProvider.notifier);
    Map<String, List<OrderLine>> splitLists =
        ref.watch(posOrderStateNotifierProvider).splitLists;
    String guestKey = splitLists.keys.elementAt(guestIndex);
    final isRenamingThisGuest = _renamingGuestKeys.contains(guestKey);

    // Responsive dimensions for guest selection (grid cell width when in 2-per-row grid)
    final containerWidth = gridCellWidth != null
        ? gridCellWidth
        : (isMobile
            ? getWidth(context) - (horizontalPadding * 2)
            : (getWidth(context) / (isMobileView ? 1 : 4)));
    final containerMargin = isMobile ? 4.0 : 8.0;
    final inputHeight = isMobile ? 36.0 : 40.0;
    final inputFontSize = isMobile ? 12.0 : 14.0;
    final headerPadding = isMobile
        ? EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 6)
        : EdgeInsets.symmetric(horizontal: 12, vertical: kPaddingSmall);
    final headerSpacing = isMobile ? 4.0 : 8.0;

    // On mobile, list item must have a bounded height when inside GridView.
    // For tablet portrait grid we allow height to be constrained by the grid.
    final mobileCardHeight = isMobile ? 280.0 : null;
    return Container(
      width: containerWidth,
      height: isMobile
          ? mobileCardHeight
          : (gridCellWidth != null
              ? null
              : (getHeight(context) -
                  kToolbarHeight -
                  (verticalPadding * 2) -
                  guestListHeight -
                  60)),
      margin: EdgeInsets.symmetric(
          horizontal: containerMargin, vertical: isMobile ? 4 : 0),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant,
          width: isMobile ? 1.0 : 1.5,
        ),
        borderRadius: appSurfaceRadius,
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.shadow.withValues(alpha: 0.08),
            blurRadius: isMobile ? 4 : 8,
            offset: Offset(0, isMobile ? 1 : 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: isMobile ? MainAxisSize.min : MainAxisSize.max,
        children: [
          Container(
            padding: headerPadding,
            decoration: BoxDecoration(
              color: Theme.of(context)
                  .colorScheme
                  .primary
                  .withValues(alpha: 0.10),
              borderRadius: BorderRadius.only(
                topLeft: appSurfaceRadius.topLeft,
                topRight: appSurfaceRadius.topRight,
              ),
              border: Border(
                bottom: BorderSide(
                  color: Theme.of(context).colorScheme.outlineVariant,
                  width: 1,
                ),
              ),
            ),
            child: SizedBox(
              height: inputHeight,
              child: Row(
                children: [
                  Expanded(
                    child: Stack(
                      children: [
                        _SplitGuestNameField(
                          key: ValueKey(guestKey),
                          guestKey: guestKey,
                          isRenaming: isRenamingThisGuest,
                          borderRadius: isMobile ? 6 : 8,
                          inputFontSize: inputFontSize,
                          padding: isMobile ? 6 : 8,
                          labelColor:
                              Theme.of(context).colorScheme.onSurfaceVariant,
                          textColor: Theme.of(context).colorScheme.onSurface,
                          nameAlreadyExists: (String t) =>
                              splitLists.containsKey(t) && t != guestKey,
                          onRename: (String oldKey, String newName) async {
                            setState(() => _renamingGuestKeys.add(oldKey));
                            try {
                              await stateNotifier.renameGuestKey(
                                  oldKey, newName);
                            } finally {
                              if (mounted) {
                                setState(
                                    () => _renamingGuestKeys.remove(oldKey));
                              }
                            }
                          },
                          onTap: isRenamingThisGuest
                              ? null
                              : () => _assignCustomerToGuest(guestKey),
                        ),
                        if (isRenamingThisGuest)
                          Positioned.fill(
                            child: IgnorePointer(
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: Padding(
                                  padding: EdgeInsets.only(
                                      right: isMobile ? 10 : 12),
                                  child: SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  SizedBox(width: isMobile ? 2 : 4),
                  IconButton(
                    onPressed: isRenamingThisGuest
                        ? null
                        : () => _assignCustomerToGuest(guestKey),
                    tooltip: 'Assign customer',
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: BoxConstraints(
                      minWidth: inputHeight,
                      minHeight: inputHeight,
                    ),
                    icon: Icon(
                      Icons.person_search,
                      size: isMobile ? 18 : 22,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: headerSpacing),
          Expanded(
            child: DragTarget<Map<String, dynamic>>(
              onWillAcceptWithDetails: (order) => true, // Accept any order
              onAcceptWithDetails: (data) async {
                final orderLine = data.data['orderLine'] as OrderLine;
                final fromGuestKey = data.data['fromGuestKey'] as String;
                ref.read(posOrderStateNotifierProvider.notifier).handleDrop(
                      orderLine: orderLine,
                      fromGuestKey: fromGuestKey,
                      toGuestKey: guestKey,
                    );
                // await updateOrderLine(orderLine,guestIndex+1 );
              },
              builder: (context, candidateData, rejectedData) {
                return InkWell(
                  onTap: () {
                    stateNotifier.moveSelectedOrdersToGuest(
                        guestKey, selectedOrderLines);
                    selectedOrderLines.clear();
                    setState(() {});
                  },
                  child: ListView.builder(
                    padding: EdgeInsets.all(isMobile ? 6 : 10),
                    shrinkWrap: isMobile ? false : true,
                    physics: isMobile
                        ? const ClampingScrollPhysics()
                        : null,
                    itemCount: ref
                        .read(posOrderStateNotifierProvider)
                        .splitLists[guestKey]!
                        .length,
                    itemBuilder: (context, index) {
                      final orderLine = ref
                          .read(posOrderStateNotifierProvider)
                          .splitLists[guestKey]![index];
                      final listLength = ref
                          .read(posOrderStateNotifierProvider)
                          .splitLists[guestKey]!
                          .length;
                      return listLength >= 1
                          ? Draggable<Map<String, dynamic>>(
                              key: ValueKey(
                                  orderLine.orderLineId ?? Uuid().v4()),
                              data: {
                                'orderLine': orderLine,
                                'fromGuestKey': guestKey,
                              },
                              onDragStarted: onDragStarted ?? () {},
                              onDragEnd: (_) => onDragEnd?.call(),
                              onDraggableCanceled: (_, __) => onDragEnd?.call(),
                              feedback: Listener(
                                onPointerMove: (e) =>
                                    onDragMove?.call(e.position),
                                child: Material(
                                    elevation: 8,
                                    borderRadius: appSurfaceRadius,
                                    child: Container(
                                      width: 200,
                                      padding: EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Theme.of(context).colorScheme.surfaceContainerHighest,
                                        borderRadius: appSurfaceRadius,
                                        boxShadow: [
                                          BoxShadow(
                                            color: kBlackColor.withValues(alpha: 0.2),
                                            blurRadius: 8,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: Text(
                                        orderLine.name ?? "",
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: Theme.of(context).colorScheme.onSurface,
                                        ),
                                      ),
                                    ),
                                  ),
                              ),
                              child: _buildNoteCard(orderLine, guestKey,
                                  selectedOrderLines, isMobile),
                            )
                          : _buildNoteCard(
                              orderLine, guestKey, selectedOrderLines, isMobile);
                    },
                  ),
                );
              },
            ),
          ),
          guestIndex > 0
              ? Padding(
                  padding: EdgeInsets.all(isMobile ? 6 : 10),
                  child: CustomButton(
                    color: kRedColor.withValues(alpha: 0.15),
                    borderRadius: isMobile ? 6 : 7,
                    padding: isMobile ? 6 : 8,
                    onTap: () {
                      stateNotifier.handleRemoveGuest(guestKey);
                      setState(() {});
                    },
                    widget: Center(
                      child: Icon(
                        CupertinoIcons.delete_solid,
                        color: Theme.of(context).brightness == Brightness.dark ? const Color(0xFFFCA5A5) : kRedColor,
                        size: isMobile ? 16 : 20,
                      ),
                    )),
                )
              : const SizedBox(),
        ],
      ),
    );
  }

  Widget guestKeyList(
      Map<String, List<OrderLine>> splitLists, bool isMobile, double height) {
    final stateNotifier = ref.read(posOrderStateNotifierProvider.notifier);
    // Bigger, easier-to-hit guest tabs (the horizontally scrollable row).
    final buttonWidth = isMobile ? 112.0 : 150.0;
    final buttonPadding = isMobile ? 8.0 : 12.0;
    final buttonFontSize = isMobile ? 14.0 : 17.0;

    return SizedBox(
      height: height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 6 : 8, vertical: isMobile ? 3 : 4),
        itemCount: splitLists.keys.length + 1,
        separatorBuilder: (context, index) => SizedBox(width: isMobile ? 6 : 8),
        itemBuilder: (context, index) {
          if (index == 0) {
            return InkWell(
              borderRadius: appSurfaceRadius,
              onTap: _addGuestFast,
              child: Card(
                elevation: isMobile ? 2 : 4,
                shape: RoundedRectangleBorder(
                  borderRadius: appSurfaceRadius,
                ),
                color: kPrimaryColor,
                child: Container(
                  width: buttonWidth,
                  padding: EdgeInsets.symmetric(
                      horizontal: buttonPadding, vertical: buttonPadding * 0.6),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add, color: kWhiteColor, size: buttonFontSize + 4),
                      SizedBox(width: 4),
                      Flexible(
                        child: LocaleText(
                          'Add Guest',
                          style: TextStyle(
                            color: kWhiteColor,
                            fontWeight: FontWeight.bold,
                            fontSize: buttonFontSize,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }
          
          final guestKey = splitLists.keys.elementAt(index - 1);
          return InkWell(
            borderRadius: appSurfaceRadius,
            onTap: () {
              stateNotifier.moveSelectedOrdersToGuest(
                  guestKey, selectedOrderLines);
              selectedOrderLines.clear();
              setState(() {});
            },
            child: Card(
              elevation: isMobile ? 2 : 4,
              shape: RoundedRectangleBorder(
                borderRadius: appSurfaceRadius,
              ),
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: Container(
                width: buttonWidth,
                padding: EdgeInsets.symmetric(
                    horizontal: buttonPadding, vertical: buttonPadding * 0.6),
                alignment: Alignment.center,
                child: Text(
                  guestKey,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.bold,
                    fontSize: buttonFontSize,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// Builds a beautiful note-like card for an order line with modifiers
  Widget _buildNoteCard(OrderLine orderLine, String guestKey,
      Set<OrderLine> selectedOrderLines, bool isMobile) {
    final isSelected = selectedOrderLines.contains(orderLine);
    // Soft colors for modifiers - using lavender/soft purple
    final modifierColor = kPrimaryColor.withValues(alpha: 0.1);
    final modifierTextColor = kPrimaryColor;

    // Responsive dimensions
    final cardPadding = isMobile ? 8.0 : 12.0;
    final cardMargin = 2.0;
    final titleFontSize = isMobile ? 13.0 : 15.0;
    final priceFontSize = isMobile ? 11.0 : 13.0;
    final labelFontSize = isMobile ? 10.0 : 12.0;
    final modifierFontSize = isMobile ? 11.0 : 12.0;
    final modifierLabelFontSize = isMobile ? 10.0 : 11.0;
    final quantityFontSize = isMobile ? 11.0 : 13.0;
    final spacing = isMobile ? 4.0 : 6.0;
    final modifierSpacing = isMobile ? 6.0 : 8.0;

    final noteColor = Theme.of(context).colorScheme.surfaceContainerHighest;

    return Container(
      margin: EdgeInsets.only(bottom: cardMargin),
      decoration: BoxDecoration(
        color: isSelected ? kPrimaryColor.withValues(alpha: 0.15) : noteColor,
        borderRadius: appSurfaceRadius,
        boxShadow: [
          BoxShadow(
            color: kBlackColor.withValues(alpha: 0.08),
            blurRadius: isMobile ? 4 : 6,
            offset: Offset(0, isMobile ? 1 : 2),
            spreadRadius: 0,
          ),
          BoxShadow(
            color: kBlackColor.withValues(alpha: 0.04),
            blurRadius: isMobile ? 1 : 2,
            offset: const Offset(0, 1),
            spreadRadius: 0,
          ),
        ],
        border: Border.all(
          color: isSelected
              ? kPrimaryColor.withValues(alpha: 0.4)
              : kGreyColor.withValues(alpha: 0.2),
          width: isSelected ? 2 : 1,
        ),
      ),
      child: Material(
        color: kTransparentColor,
        child: InkWell(
          onTap: () {
            setState(() {
              if (selectedOrderLines.contains(orderLine)) {
                selectedOrderLines.remove(orderLine);
              } else {
                selectedOrderLines.add(orderLine);
              }
            });
          },
          borderRadius: appSurfaceRadius,
          child: Padding(
            padding: EdgeInsets.all(cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header row with checkbox, name, and quantity
                Row(
                  children: [
                    Checkbox(
                      value: isSelected,
                      onChanged: (value) {
                        setState(() {
                          if (value == true) {
                            selectedOrderLines.add(orderLine);
                          } else {
                            selectedOrderLines.remove(orderLine);
                          }
                        });
                      },
                      activeColor: kPrimaryColor,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                    ),
                    Expanded(
                      child: Text(
                        orderLine.name ?? "",
                        style: TextStyle(
                          fontSize: titleFontSize,
                          fontWeight: FontWeight.w600,
                          color: isSelected ? kPrimaryColor : Theme.of(context).colorScheme.onSurface,
                          letterSpacing: isMobile ? 0.2 : 0.3,
                        ),
                        maxLines: isMobile ? 1 : 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: isMobile ? 6 : 8,
                          vertical: isMobile ? 3 : 4),
                      decoration: BoxDecoration(
                        color: isSelected ? kWhiteColor.withValues(alpha: 0.2) : (Theme.of(context).brightness == Brightness.dark ? const Color(0xFF334155) : kPrimaryColor.withValues(alpha: 0.1)),
                        borderRadius: appSurfaceRadius,
                        border: Border.all(
                          color: isSelected ? kWhiteColor.withValues(alpha: 0.4) : (Theme.of(context).brightness == Brightness.dark ? const Color(0xFF475569) : kPrimaryColor.withValues(alpha: 0.3)),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        '${orderLine.quantity?.toInt() ?? 0}',
                        style: TextStyle(
                          fontSize: quantityFontSize,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? kWhiteColor : (Theme.of(context).brightness == Brightness.dark ? kWhiteColor : kPrimaryColor),
                        ),
                      ),
                    ),
                  ],
                ),

                // Price row (if price is available)
                if (orderLine.price != null && orderLine.price! > 0) ...[
                  SizedBox(height: spacing),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        Locales.string(context, "price"),
                        style: TextStyle(
                          fontSize: labelFontSize,
                          color: Theme.of(context).brightness == Brightness.dark 
                              ? kGreyColor.withValues(alpha: 0.8) 
                              : kGreyColor.withValues(alpha: 0.6),
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      Flexible(
                        child: Text(
                          Utils.formatPrice(orderLine.price!),
                          style: TextStyle(
                            fontSize: priceFontSize,
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],

                // Modifiers section with soft color
                if (orderLine.modifiers.isNotEmpty) ...[
                  SizedBox(height: modifierSpacing),
                  Container(
                    padding: EdgeInsets.all(isMobile ? 6 : 8),
                    decoration: BoxDecoration(
                      color: modifierColor,
                      borderRadius: appSurfaceRadius,
                      border: Border.all(
                        color: modifierTextColor.withValues(alpha: 0.2),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.add_circle_outline,
                              size: isMobile ? 12 : 14,
                              color: modifierTextColor,
                            ),
                            SizedBox(width: isMobile ? 3 : 4),
                            Text(
                              Locales.string(context, "modifiers"),
                              style: TextStyle(
                                fontSize: modifierLabelFontSize,
                                fontWeight: FontWeight.w600,
                                color: modifierTextColor,
                                letterSpacing: isMobile ? 0.3 : 0.5,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: spacing),
                        ...orderLine.modifiers.map((modifier) {
                          if (modifier == null) return const SizedBox.shrink();
                          final modifierName = modifier["name"] ??
                              modifier["product_name"] ??
                              "";
                          final priceValue = modifier["price"];
                          final modifierPrice = priceValue is num
                              ? priceValue.toDouble()
                              : (priceValue != null
                                  ? double.tryParse(priceValue.toString()) ??
                                      0.0
                                  : 0.0);
                          return Padding(
                            padding: EdgeInsets.only(bottom: isMobile ? 3 : 4),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.arrow_right,
                                  size: isMobile ? 10 : 12,
                                  color: modifierTextColor.withValues(alpha: 0.6),
                                ),
                                SizedBox(width: isMobile ? 3 : 4),
                                Expanded(
                                  child: Text(
                                    modifierName.toString(),
                                    style: TextStyle(
                                      fontSize: modifierFontSize,
                                      color: modifierTextColor,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (modifierPrice > 0)
                                  Flexible(
                                    child: Text(
                                      '+${Utils.formatPrice(modifierPrice)}',
                                      style: TextStyle(
                                        fontSize: isMobile ? 10 : 11,
                                        color:
                                            modifierTextColor.withValues(alpha: 0.8),
                                        fontWeight: FontWeight.w600,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                              ],
                            ),
                          );
                        }).toList(),
                      ],
                    ),
                  ),
                ],

                // Note field (if exists) – show only display note, not __ING__ payload
                if (orderLine.displayNote.isNotEmpty) ...[
                  SizedBox(height: modifierSpacing),
                  Container(
                    padding: EdgeInsets.all(isMobile ? 4 : 6),
                    decoration: BoxDecoration(
                      color: kGreyColor.withValues(alpha: 0.1),
                      borderRadius: appSurfaceRadius,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.note_outlined,
                          size: isMobile ? 10 : 12,
                          color: kGreyColor.withValues(alpha: 0.6),
                        ),
                        SizedBox(width: isMobile ? 3 : 4),
                        Expanded(
                          child: Text(
                            orderLine.displayNote,
                            style: TextStyle(
                              fontSize: isMobile ? 10 : 11,
                              color: kGreyColor.withValues(alpha: 0.7),
                              fontStyle: FontStyle.italic,
                            ),
                            maxLines: isMobile ? 1 : 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Animated button with a badge counter for the "Move Items" action.
/// Pulses its accent colour when items are selected to draw attention.
class _MoveItemsButton extends StatelessWidget {
  const _MoveItemsButton({
    required this.selectedCount,
    required this.buttonPadding,
    required this.buttonFontSize,
    required this.onTap,
  });

  final int selectedCount;
  final double buttonPadding;
  final double buttonFontSize;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = const Color(0xFF6366F1); // indigo accent
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [accent, accent.withValues(alpha: 0.80)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: 0.35),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          padding: EdgeInsets.symmetric(
              vertical: buttonPadding, horizontal: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Stacked-layers icon
              const Icon(Icons.swap_horiz_rounded,
                  color: Colors.white, size: 18),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  'Move Items',
                  style: TextStyle(
                    fontSize: buttonFontSize,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 6),
              // Badge
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$selectedCount',
                  style: TextStyle(
                    fontSize: buttonFontSize - 1,
                    fontWeight: FontWeight.w800,
                    color: accent,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Move-Items bottom sheet
// ─────────────────────────────────────────────────────────────────────────────

/// Professional bottom sheet that lists every guest as a tappable tile.
/// Tapping a guest moves all selected order lines to that guest.
class _MoveItemsSheet extends StatefulWidget {
  const _MoveItemsSheet({
    required this.guestKeys,
    required this.selectedCount,
    required this.onGuestSelected,
  });

  final List<String> guestKeys;
  final int selectedCount;
  final void Function(String guestKey) onGuestSelected;

  @override
  State<_MoveItemsSheet> createState() => _MoveItemsSheetState();
}

class _MoveItemsSheetState extends State<_MoveItemsSheet>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entryController;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;
  String? _hoveredKey;

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    )..forward();
    _fadeAnim = CurvedAnimation(
        parent: _entryController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(CurvedAnimation(
        parent: _entryController, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _entryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final accent = const Color(0xFF6366F1);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return FadeTransition(
      opacity: _fadeAnim,
      child: SlideTransition(
        position: _slideAnim,
        child: Container(
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.18),
                blurRadius: 24,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Drag handle
                const SizedBox(height: 12),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: cs.onSurfaceVariant.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 16),

                // Header
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(Icons.swap_horiz_rounded,
                            color: accent, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Move Items',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Select a guest to move ${widget.selectedCount} '
                              'selected item${widget.selectedCount == 1 ? '' : 's'} to',
                              style: TextStyle(
                                fontSize: 13,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(Icons.close,
                            color: cs.onSurfaceVariant, size: 20),
                        visualDensity: VisualDensity.compact,
                        tooltip: 'Cancel',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Divider
                Divider(
                  height: 1,
                  color: cs.outlineVariant.withValues(alpha: 0.5),
                ),
                const SizedBox(height: 8),

                // Guest tiles
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.5,
                  ),
                  child: ListView.separated(
                    shrinkWrap: true,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 4),
                    itemCount: widget.guestKeys.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 6),
                    itemBuilder: (context, index) {
                      final key = widget.guestKeys[index];
                      final isHovered = _hoveredKey == key;
                      return MouseRegion(
                        onEnter: (_) =>
                            setState(() => _hoveredKey = key),
                        onExit: (_) =>
                            setState(() => _hoveredKey = null),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          decoration: BoxDecoration(
                            color: isHovered
                                ? accent.withValues(alpha: 0.10)
                                : (isDark
                                    ? cs.surfaceContainerHigh
                                    : cs.surfaceContainerLow),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isHovered
                                  ? accent.withValues(alpha: 0.45)
                                  : cs.outlineVariant
                                      .withValues(alpha: 0.5),
                              width: isHovered ? 1.5 : 1.0,
                            ),
                          ),
                          child: InkWell(
                            onTap: () => widget.onGuestSelected(key),
                            borderRadius: BorderRadius.circular(12),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 14),
                              child: Row(
                                children: [
                                  // Avatar
                                  Container(
                                    width: 38,
                                    height: 38,
                                    decoration: BoxDecoration(
                                      color: isHovered
                                          ? accent
                                          : accent
                                              .withValues(alpha: 0.15),
                                      borderRadius:
                                          BorderRadius.circular(10),
                                    ),
                                    child: Center(
                                      child: Text(
                                        key.isNotEmpty
                                            ? key[0].toUpperCase()
                                            : '?',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          color: isHovered
                                              ? Colors.white
                                              : accent,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  // Guest name
                                  Expanded(
                                    child: Text(
                                      key,
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: isHovered
                                            ? accent
                                            : cs.onSurface,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  // Arrow
                                  AnimatedContainer(
                                    duration:
                                        const Duration(milliseconds: 150),
                                    child: Icon(
                                      Icons.arrow_forward_ios_rounded,
                                      size: 15,
                                      color: isHovered
                                          ? accent
                                          : cs.onSurfaceVariant
                                              .withValues(alpha: 0.5),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Commits guest renames on focus loss (works on Android; [onFieldSubmitted] is unreliable).
/// Only calls [onRename] when the trimmed text differs from [guestKey]. Moving focus to
/// another guest field triggers commit on the field that lost focus first.
class _SplitGuestNameField extends StatefulWidget {
  const _SplitGuestNameField({
    super.key,
    required this.guestKey,
    required this.isRenaming,
    required this.borderRadius,
    required this.inputFontSize,
    required this.padding,
    required this.labelColor,
    required this.textColor,
    required this.nameAlreadyExists,
    required this.onRename,
    this.onTap,
  });

  final String guestKey;
  final bool isRenaming;
  final double borderRadius;
  final double inputFontSize;
  final double padding;
  final Color labelColor;
  final Color textColor;
  final bool Function(String trimmed) nameAlreadyExists;
  final Future<void> Function(String oldKey, String newName) onRename;
  final VoidCallback? onTap;

  @override
  State<_SplitGuestNameField> createState() => _SplitGuestNameFieldState();
}

class _SplitGuestNameFieldState extends State<_SplitGuestNameField> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.guestKey);
    _focusNode = FocusNode();
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void didUpdateWidget(covariant _SplitGuestNameField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.guestKey != oldWidget.guestKey && !_focusNode.hasFocus) {
      _controller.text = widget.guestKey;
    }
  }

  void _onFocusChange() {
    if (!_focusNode.hasFocus) {
      _commitIfChanged();
    }
  }

  Future<void> _commitIfChanged() async {
    if (!mounted || widget.isRenaming) return;
    final trimmed = _controller.text.trim();
    if (trimmed.isEmpty) {
      _controller.text = widget.guestKey;
      return;
    }
    if (trimmed == widget.guestKey) return;
    if (widget.nameAlreadyExists(trimmed)) {
      if (mounted) {
        showErrorSnackBar(
            context, 'A guest with this name already exists.');
        _controller.text = widget.guestKey;
      }
      return;
    }
    final oldKey = widget.guestKey;
    await widget.onRename(oldKey, trimmed);
    if (mounted && _controller.text.trim() != widget.guestKey) {
      _controller.text = widget.guestKey;
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ReusableInput(
      borderRadius: widget.borderRadius,
      labelText: "guest",
      controller: _controller,
      focusNode: _focusNode,
      labelColor: widget.labelColor,
      textColor: widget.textColor,
      fontSize: widget.inputFontSize,
      padding: widget.padding,
      enabled: !widget.isRenaming,
      suppressKeyboard: true,
      onTap: widget.onTap,
    );
  }
}
