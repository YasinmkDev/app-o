import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/order_line.dart';
import '../../services/api_services.dart';

/// Immutable state class for order management
/// This replaces the mutable PosOrderState with an immutable Riverpod approach
class PosOrderStateData {
  final Map<String, List<OrderLine>> splitLists;
  final List<OrderLine> posOrderLines;
  final List selPaymentTypes;
  final int numGuests;
  final bool isLoadingUpdateOrderLine;

  // Additional state fields (not in original PosOrderState but needed)
  final double totalOrder;
  final double subTotal;
  final double totalTax;
  final bool paymentVisible;
  final bool isLoadingFastCashPayment;
  final bool isLoadingFastCreditCardPayment;
  final bool isLoadingFastOnAccountPayment;
  final List selectedSurcharges;
  final double discount;
  final double tip;

  /// Order type for this order/tab: 0 = dine-in, 2 = pick-up, 3 = delivery.
  final int orderTypeId;

  const PosOrderStateData({
    this.splitLists = const {},
    this.posOrderLines = const [],
    this.selPaymentTypes = const [],
    this.numGuests = 0,
    this.isLoadingUpdateOrderLine = false,
    this.totalOrder = 0.0,
    this.subTotal = 0.0,
    this.totalTax = 0.0,
    this.paymentVisible = false,
    this.isLoadingFastCashPayment = false,
    this.isLoadingFastCreditCardPayment = false,
    this.isLoadingFastOnAccountPayment = false,
    this.selectedSurcharges = const [],
    this.discount = 0.0,
    this.tip = 0.0,
    this.orderTypeId = 0,
  });

  /// Creates a copy with updated fields
  PosOrderStateData copyWith({
    Map<String, List<OrderLine>>? splitLists,
    List<OrderLine>? posOrderLines,
    List? selPaymentTypes,
    int? numGuests,
    bool? isLoadingUpdateOrderLine,
    double? totalOrder,
    double? subTotal,
    double? totalTax,
    bool? paymentVisible,
    bool? isLoadingFastCashPayment,
    bool? isLoadingFastCreditCardPayment,
    bool? isLoadingFastOnAccountPayment,
    List? selectedSurcharges,
    double? discount,
    double? tip,
    int? orderTypeId,
    // Special flag to clear lists
    bool clearSplitLists = false,
    bool clearPosOrderLines = false,
    bool clearSelPaymentTypes = false,
  }) {
    return PosOrderStateData(
      splitLists: clearSplitLists ? {} : (splitLists ?? this.splitLists),
      posOrderLines:
          clearPosOrderLines ? [] : (posOrderLines ?? this.posOrderLines),
      selPaymentTypes:
          clearSelPaymentTypes ? [] : (selPaymentTypes ?? this.selPaymentTypes),
      numGuests: numGuests ?? this.numGuests,
      isLoadingUpdateOrderLine:
          isLoadingUpdateOrderLine ?? this.isLoadingUpdateOrderLine,
      totalOrder: totalOrder ?? this.totalOrder,
      subTotal: subTotal ?? this.subTotal,
      totalTax: totalTax ?? this.totalTax,
      paymentVisible: paymentVisible ?? this.paymentVisible,
      isLoadingFastCashPayment:
          isLoadingFastCashPayment ?? this.isLoadingFastCashPayment,
      isLoadingFastCreditCardPayment:
          isLoadingFastCreditCardPayment ?? this.isLoadingFastCreditCardPayment,
      isLoadingFastOnAccountPayment:
          isLoadingFastOnAccountPayment ?? this.isLoadingFastOnAccountPayment,
      selectedSurcharges: selectedSurcharges ?? this.selectedSurcharges,
      discount: discount ?? this.discount,
      tip: tip ?? this.tip,
      orderTypeId: orderTypeId ?? this.orderTypeId,
    );
  }
}

/// Riverpod StateNotifier that replaces PosOrderState (ChangeNotifier)
/// All methods from original PosOrderState are preserved here
class PosOrderStateNotifier extends StateNotifier<PosOrderStateData> {
  PosOrderStateNotifier() : super(const PosOrderStateData());

  // ============================================
  // Methods from original PosOrderState
  // ============================================

  void addSplit() {
    final newNumGuests = state.numGuests + 1;
    // Guests can be removed out of order, so "Guest ${numGuests + 1}" can clash
    // with a label that still exists and silently overwrite its lines. Probe
    // upward for the first free "Guest N" label.
    int n = newNumGuests;
    String key = "Guest $n";
    while (state.splitLists.containsKey(key)) {
      n++;
      key = "Guest $n";
    }
    state = state.copyWith(
      numGuests: newNumGuests,
      splitLists: {
        ...state.splitLists,
        key: <OrderLine>[],
      },
    );
  }

  /// Creates a new, empty split keyed by an explicit [name] (e.g. a real
  /// customer's name) instead of the auto-generated "Guest N" label.
  ///
  /// No-ops when the name is blank or a split with the same name already
  /// exists, so callers can use it idempotently when seeding splits from the
  /// customer directory.
  void addNamedSplit(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty || state.splitLists.containsKey(trimmed)) return;
    state = state.copyWith(
      numGuests: state.numGuests + 1,
      splitLists: {
        ...state.splitLists,
        trimmed: <OrderLine>[],
      },
    );
  }

  void resetSplit() {
    state = state.copyWith(
      numGuests: 0,
      clearSplitLists: true,
    );
  }

  /// Directly replaces the split lists and guest count.
  /// Used when the user reduces the number of guests via the picker dialog.
  void setSplitLists(Map<String, List<OrderLine>> newSplitLists, int numGuests) {
    state = state.copyWith(
      splitLists: newSplitLists,
      numGuests: numGuests,
    );
  }

  void addSplitOrderLines(OrderLine line, String guest) {
    if (state.splitLists.containsKey(guest)) {
      // Add to existing guest
      final updatedList = [...state.splitLists[guest]!, line];
      state = state.copyWith(
        splitLists: {
          ...state.splitLists,
          guest: updatedList,
        },
      );
    } else {
      // Create new guest
      final newNumGuests = state.numGuests + 1;
      state = state.copyWith(
        numGuests: newNumGuests,
        splitLists: {
          ...state.splitLists,
          guest: [line],
        },
      );
    }
  }

  void addSplitOrderLineModifier(
      OrderLine line, String guestName, dynamic modifier) {
    final guestList = state.splitLists[guestName];
    if (guestList == null) return;

    final index = guestList.indexOf(line);
    if (index == -1) return;

    // Create new list with updated modifier
    final updatedList = List<OrderLine>.from(guestList);
    final updatedLine = updatedList[index];
    updatedLine.modifiers.add(modifier);

    state = state.copyWith(
      splitLists: {
        ...state.splitLists,
        guestName: updatedList,
      },
    );
  }

  void addSplitOrderLineMatrix(
      OrderLine line, String guestName, dynamic matrix) {
    final guestList = state.splitLists[guestName];
    if (guestList == null) return;

    final index = guestList.indexOf(line);
    if (index == -1) return;

    // Create new list with updated matrix
    final updatedList = List<OrderLine>.from(guestList);
    final updatedLine = updatedList[index];
    updatedLine.matrix = matrix;

    state = state.copyWith(
      splitLists: {
        ...state.splitLists,
        guestName: updatedList,
      },
    );
  }

  void addPosOrderLine(OrderLine line) {
    state = state.copyWith(
      posOrderLines: [...state.posOrderLines, line],
    );
  }

  void addSelPaymentType(dynamic selPaymentType) {
    state = state.copyWith(
      selPaymentTypes: [...state.selPaymentTypes, selPaymentType],
    );
  }

  void removeSelPaymentType(dynamic selPaymentType) {
    final updated = List.from(state.selPaymentTypes)..remove(selPaymentType);
    state = state.copyWith(selPaymentTypes: updated);
  }

  void editSelPaymentType(dynamic selPaymentType) {
    // Original implementation just removes, so we do the same
    final updated = List.from(state.selPaymentTypes)..remove(selPaymentType);
    state = state.copyWith(selPaymentTypes: updated);
  }

  void clearPosOrderLines() {
    state = state.copyWith(clearPosOrderLines: true);
  }

  void clearSelPaymentTypes() {
    state = state.copyWith(clearSelPaymentTypes: true);
  }

  void clearSplitOrderLines() {
    state = state.copyWith(
      splitLists: {},
      numGuests: 1,
    );
  }

  void moveSelectedOrdersToGuest(
      String targetGuestKey, Set<OrderLine> selectedOrderLines) {
    if (selectedOrderLines.isEmpty) return;

    // Create a mutable copy of splitLists
    final updatedSplitLists =
        Map<String, List<OrderLine>>.from(state.splitLists);

    // Remove each selected order from its current list
    for (var order in selectedOrderLines) {
      // Find the guest where this order currently exists
      final guestEntry = updatedSplitLists.entries.firstWhere(
        (entry) => entry.value.contains(order),
        orElse: () => MapEntry('', []),
      );

      if (guestEntry.key.isNotEmpty) {
        updatedSplitLists[guestEntry.key] =
            List<OrderLine>.from(updatedSplitLists[guestEntry.key]!)
              ..remove(order);
      }

      // Add to target guest
      if (!updatedSplitLists.containsKey(targetGuestKey)) {
        updatedSplitLists[targetGuestKey] = [];
      }
      updatedSplitLists[targetGuestKey] = [
        ...updatedSplitLists[targetGuestKey]!,
        order
      ];
      order.customerSplit = targetGuestKey;
    }

    // Clear selection
    selectedOrderLines.clear();

    state = state.copyWith(splitLists: updatedSplitLists);
  }

  Future<void> renameGuestKey(String oldKey, String newKey) async {
    // Validation checks
    if (newKey.trim().isEmpty ||
        oldKey == newKey ||
        state.splitLists.containsKey(newKey) ||
        state.isLoadingUpdateOrderLine) return;

    state = state.copyWith(isLoadingUpdateOrderLine: true);

    // Move list to new key while preserving map insertion order
    final updatedSplitLists = <String, List<OrderLine>>{};
    for (final entry in state.splitLists.entries) {
      if (entry.key == oldKey) {
        updatedSplitLists[newKey] = entry.value;
      } else {
        updatedSplitLists[entry.key] = entry.value;
      }
    }

    // Update each orderLine's customerSplit
    for (var orderLine in updatedSplitLists[newKey]!) {
      orderLine.customerSplit = newKey;
      try {
        await updateOrderLine(orderLine);
      } catch (error) {
        state = state.copyWith(isLoadingUpdateOrderLine: false);
        return;
      }
    }

    state = state.copyWith(
      splitLists: updatedSplitLists,
      isLoadingUpdateOrderLine: false,
    );
  }

  void handleDrop({
    required OrderLine orderLine,
    required String fromGuestKey,
    required String toGuestKey,
  }) {
    if (!state.splitLists.containsKey(fromGuestKey) ||
        !state.splitLists.containsKey(toGuestKey)) {
      return;
    }

    // Remove from old guest
    if (fromGuestKey != toGuestKey) {
      final updatedSplitLists =
          Map<String, List<OrderLine>>.from(state.splitLists);

      // Remove from old guest
      updatedSplitLists[fromGuestKey] =
          List<OrderLine>.from(updatedSplitLists[fromGuestKey]!)
            ..remove(orderLine);

      // Add to new guest
      updatedSplitLists[toGuestKey] = [
        ...updatedSplitLists[toGuestKey]!,
        orderLine
      ];

      // Update orderLine's assigned guest
      orderLine.customerSplit = toGuestKey;

      state = state.copyWith(splitLists: updatedSplitLists);
    }
  }

  void handleRemove(OrderLine orderLine, String guestName) {
    if (!state.splitLists.containsKey(guestName) || state.splitLists.isEmpty)
      return;

    final updatedSplitLists =
        Map<String, List<OrderLine>>.from(state.splitLists);

    // Remove from guest
    updatedSplitLists[guestName] =
        List<OrderLine>.from(updatedSplitLists[guestName]!)..remove(orderLine);

    // Add to first guest (main list) - only if splitLists is not empty
    if (updatedSplitLists.isNotEmpty) {
      final firstKey = updatedSplitLists.keys.first;
      updatedSplitLists[firstKey] = [
        ...updatedSplitLists[firstKey]!,
        orderLine
      ];
    }

    state = state.copyWith(splitLists: updatedSplitLists);
  }

  void handleRemoveGuest(String guestName) {
    if (!state.splitLists.containsKey(guestName) ||
        state.splitLists.isEmpty ||
        state.splitLists.length == 1) return; // Can't remove if only one guest

    final updatedSplitLists =
        Map<String, List<OrderLine>>.from(state.splitLists);
    final firstKey = updatedSplitLists.keys.first;

    // Move all orders from removed guest to first guest
    updatedSplitLists[firstKey] = [
      ...updatedSplitLists[firstKey]!,
      ...updatedSplitLists[guestName]!,
    ];

    updatedSplitLists.remove(guestName);

    state = state.copyWith(
      splitLists: updatedSplitLists,
      numGuests: state.numGuests - 1,
    );
  }

  void handleReorder(int oldIndex, int newIndex, int guestIndex) {
    if (guestIndex >= state.splitLists.length) return;

    // Get the actual key from the map by index
    final guestKey = state.splitLists.keys.elementAt(guestIndex);
    final guestList = state.splitLists[guestKey];

    if (guestList == null || oldIndex < 0 || oldIndex >= guestList.length)
      return;

    // Adjust index if moving forward
    int adjustedNewIndex = newIndex;
    if (oldIndex < newIndex) {
      adjustedNewIndex -= 1;
    }

    // Create new list with reordered item
    final updatedList = List<OrderLine>.from(guestList);
    final order = updatedList.removeAt(oldIndex);
    updatedList.insert(adjustedNewIndex, order);

    state = state.copyWith(
      splitLists: {
        ...state.splitLists,
        guestKey: updatedList,
      },
    );
  }

  // ============================================
  // New methods for additional state management
  // ============================================

  void updateTotals(double subTotal, double totalTax, double totalOrder) {
    state = state.copyWith(
      subTotal: subTotal,
      totalTax: totalTax,
      totalOrder: totalOrder,
    );
  }

  void setPaymentVisible(bool visible) {
    state = state.copyWith(paymentVisible: visible);
  }

  void setLoadingFastCashPayment(bool loading) {
    state = state.copyWith(isLoadingFastCashPayment: loading);
  }

  void setLoadingFastCreditCardPayment(bool loading) {
    state = state.copyWith(isLoadingFastCreditCardPayment: loading);
  }

  void setLoadingFastOnAccountPayment(bool loading) {
    state = state.copyWith(isLoadingFastOnAccountPayment: loading);
  }

  void addSurcharge(dynamic surcharge) {
    state = state.copyWith(
      selectedSurcharges: [...state.selectedSurcharges, surcharge],
    );
  }

  void removeSurcharge(dynamic surcharge) {
    // Match by surchargeId rather than object identity: callers often pass a
    // copy of the map (e.g. from mergeSelectedSurchargeLists), so identity-based
    // List.remove would silently fail. Fall back to identity when no id exists.
    final targetId =
        surcharge is Map ? '${surcharge['surchargeId'] ?? ''}' : '';
    final updated = List.from(state.selectedSurcharges)
      ..removeWhere((s) {
        if (targetId.isNotEmpty && s is Map) {
          return '${s['surchargeId'] ?? ''}' == targetId;
        }
        return identical(s, surcharge) || s == surcharge;
      });
    state = state.copyWith(selectedSurcharges: updated);
  }

  void clearSelectedSurcharges() {
    state = state.copyWith(selectedSurcharges: const []);
  }

  void setDiscount(double discount) {
    state = state.copyWith(discount: discount);
  }

  void setTip(double tip) {
    state = state.copyWith(tip: tip);
  }

  /// Set the order type (0 = dine-in, 2 = pick-up, 3 = delivery).
  /// Kept on the state so it is auto-saved/restored per tab.
  void setOrderTypeId(int orderTypeId) {
    state = state.copyWith(orderTypeId: orderTypeId);
  }

  // ============================================
  // Bulk update methods for controller use
  // ============================================

  /// Update entire state (for complex operations from controller)
  void updateState(PosOrderStateData newState) {
    state = newState;
  }

  /// Remove order line from all lists
  void removeOrderLineFromAll(OrderLine orderLine) {
    // Remove from posOrderLines
    final updatedPosOrderLines =
        state.posOrderLines.where((line) => line != orderLine).toList();

    // Remove from all splitLists
    final updatedSplitLists = <String, List<OrderLine>>{};
    for (var entry in state.splitLists.entries) {
      updatedSplitLists[entry.key] =
          entry.value.where((line) => line != orderLine).toList();
    }

    state = state.copyWith(
      posOrderLines: updatedPosOrderLines,
      splitLists: updatedSplitLists,
    );
  }

  /// Update order line in all lists (for quantity/price updates)
  void updateOrderLineInAll(OrderLine updatedOrderLine) {
    // Update in posOrderLines
    final updatedPosOrderLines = state.posOrderLines.map((line) {
      return line.orderLineId == updatedOrderLine.orderLineId
          ? updatedOrderLine
          : line;
    }).toList();

    // Update in splitLists
    final updatedSplitLists = <String, List<OrderLine>>{};
    for (var entry in state.splitLists.entries) {
      updatedSplitLists[entry.key] = entry.value.map((line) {
        return line.orderLineId == updatedOrderLine.orderLineId
            ? updatedOrderLine
            : line;
      }).toList();
    }

    state = state.copyWith(
      posOrderLines: updatedPosOrderLines,
      splitLists: updatedSplitLists,
    );
  }

  /// Mark all order lines as printed to kitchen
  void markAllOrderLinesPrintedToKitchen() {
    final updatedPosOrderLines = state.posOrderLines.map((line) {
      line.isPrintToKitchen = true;
      return line;
    }).toList();

    final updatedSplitLists = <String, List<OrderLine>>{};
    for (var entry in state.splitLists.entries) {
      updatedSplitLists[entry.key] = entry.value.map((line) {
        line.isPrintToKitchen = true;
        return line;
      }).toList();
    }

    state = state.copyWith(
      posOrderLines: updatedPosOrderLines,
      splitLists: updatedSplitLists,
    );
  }
}

/// Riverpod provider for order state
/// This is the new way to access order state (replaces Provider.of<PosOrderState>)
final posOrderStateNotifierProvider =
    StateNotifierProvider<PosOrderStateNotifier, PosOrderStateData>((ref) {
  return PosOrderStateNotifier();
});

/// Convenience providers for accessing specific parts of state
final posOrderLinesProvider = Provider<List<OrderLine>>((ref) {
  return ref.watch(posOrderStateNotifierProvider).posOrderLines;
});

final splitListsProvider = Provider<Map<String, List<OrderLine>>>((ref) {
  return ref.watch(posOrderStateNotifierProvider).splitLists;
});

final orderSelPaymentTypesProvider = Provider<List>((ref) {
  return ref.watch(posOrderStateNotifierProvider).selPaymentTypes;
});

final orderTotalsProvider =
    Provider<({double subTotal, double totalTax, double totalOrder})>((ref) {
  final state = ref.watch(posOrderStateNotifierProvider);
  return (
    subTotal: state.subTotal,
    totalTax: state.totalTax,
    totalOrder: state.totalOrder,
  );
});
