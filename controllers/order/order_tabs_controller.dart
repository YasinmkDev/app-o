import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/order_tab.dart';
import '../../repositories/orders/order_repository.dart';
import 'multi_order_state_notifier.dart';
import 'pos_order_state_notifier.dart';

/// Result of switching to a tab, containing the restored state and tab info.
class TabSwitchResult {
  final OrderTab targetTab;
  final PosOrderStateData restoredState;
  final bool
      wasRestored; // true if state existed, false if empty state was created

  const TabSwitchResult({
    required this.targetTab,
    required this.restoredState,
    required this.wasRestored,
  });
}

/// Parameters needed to create a new order for a tab.
class NewOrderParams {
  final String saleEmployeeId;
  final String branchId;
  final String stationId;
  final String userId;
  final String customerId;
  final dynamic orderType;
  final dynamic positionEntryId;
  final String? note;

  const NewOrderParams({
    required this.saleEmployeeId,
    required this.branchId,
    required this.stationId,
    required this.userId,
    required this.customerId,
    required this.orderType,
    required this.positionEntryId,
    this.note,
  });
}

/// Result of creating a new tab with backend order.
class NewTabResult {
  final OrderTab newTab;
  final String orderId;
  final String? orderNo;
  final PosOrderStateData emptyState;

  const NewTabResult({
    required this.newTab,
    required this.orderId,
    required this.orderNo,
    required this.emptyState,
  });
}

/// Result of closing a tab.
class TabCloseResult {
  final bool wasClosed;
  final OrderTab? newActiveTab; // The tab that became active after closing
  final bool wasActiveTab; // Whether the closed tab was the active one

  const TabCloseResult({
    required this.wasClosed,
    this.newActiveTab,
    required this.wasActiveTab,
  });
}

/// Result of creating/switching a table-bound tab.
class TableTabResult {
  final OrderTab tab;
  final String? orderId;
  final String? orderNo;
  final String? positionEntryId;
  final bool wasCreated;
  final Map<String, dynamic>? orderData;

  const TableTabResult({
    required this.tab,
    required this.orderId,
    required this.orderNo,
    required this.positionEntryId,
    required this.wasCreated,
    this.orderData,
  });
}

/// High-level controller for multi-order tabs.
///
/// This wraps [MultiOrderStateNotifier] and [PosOrderStateNotifier] and exposes
/// simple methods that can be reused from both desktop and mobile order
/// screens, instead of duplicating tab-related logic.
class OrderTabsController {
  OrderTabsController(this.ref) {
    _setupAutoSave();
  }

  final Ref ref;
  Timer? _autoSaveTimer;
  bool _isPerformingTabOperation = false;

  MultiOrderState get _multiOrderState =>
      ref.read(multiOrderStateNotifierProvider);

  MultiOrderStateNotifier get _multiNotifier =>
      ref.read(multiOrderStateNotifierProvider.notifier);

  PosOrderStateData get _orderState => ref.read(posOrderStateNotifierProvider);

  PosOrderStateData _buildEmptyOrderState({int guestCount = 1}) {
    final safeGuests = guestCount < 1 ? 1 : guestCount;
    final Map<String, List> splitLists = {
      for (int i = 0; i < safeGuests; i++) 'Guest-${i + 1}': const [],
    };
    return PosOrderStateData(
      splitLists: splitLists.map((key, value) => MapEntry(key, [])),
      posOrderLines: const [],
      selPaymentTypes: const [],
      numGuests: safeGuests,
      isLoadingUpdateOrderLine: false,
      totalOrder: 0.0,
      subTotal: 0.0,
      totalTax: 0.0,
      paymentVisible: false,
      isLoadingFastCashPayment: false,
      isLoadingFastCreditCardPayment: false,
      isLoadingFastOnAccountPayment: false,
      selectedSurcharges: const [],
      discount: 0.0,
      tip: 0.0,
    );
  }

  void _setupAutoSave() {
    ref.listen<PosOrderStateData>(
      posOrderStateNotifierProvider,
      (previous, next) {
        if (_isPerformingTabOperation) return;
        _autoSaveTimer?.cancel();
        _autoSaveTimer = Timer(const Duration(milliseconds: 300), () {
          _saveCurrentTabState();
        });
      },
    );
  }

  void _saveCurrentTabState() {
    if (_isPerformingTabOperation) return;
    final tab = activeTab;
    if (tab == null) return;
    final currentState = ref.read(posOrderStateNotifierProvider);
    _multiNotifier.saveTabOrderState(tab.id, currentState);
  }

  void dispose() {
    _autoSaveTimer?.cancel();
  }

  /// Ensure there is at least one tab when an order screen opens.
  void ensureInitialTab({String? orderId, String? label}) {
    _multiNotifier.ensureInitialTab(orderId: orderId, label: label);
  }

  /// Get the currently active tab (if any).
  OrderTab? get activeTab => _multiOrderState.activeTab;

  /// All current tabs.
  List<OrderTab> get tabs => _multiOrderState.tabs;

  /// The id of the active tab, if any.
  String? get activeTabId => _multiOrderState.activeTabId;

  /// Whether a backend order is currently being created for a tab.
  bool get isCreatingOrder => _multiOrderState.isCreatingOrder;

  /// Save the current order state (from [PosOrderStateNotifier]) into the
  /// active tab's saved states map.
  void saveActiveTabOrderState() {
    final tab = activeTab;
    if (tab == null) return;
    _multiNotifier.saveTabOrderState(tab.id, _orderState);
  }

  /// Save a specific order state into the active tab's saved states map.
  ///
  /// **Deprecated**: This method is no longer needed after Phase 5 (Auto-Save).
  /// The controller now automatically saves state from Riverpod. Use [saveActiveTabOrderState]
  /// instead, or rely on automatic saves.
  ///
  /// This method is kept for backward compatibility but should not be used in new code.
  @Deprecated('Use automatic saves or saveActiveTabOrderState() instead')
  void saveActiveTabOrderStateWithData(PosOrderStateData stateData) {
    final tab = activeTab;
    if (tab == null) return;
    _multiNotifier.saveTabOrderState(tab.id, stateData);
  }

  /// Get the saved order state for the given tab id, if any.
  PosOrderStateData? getTabOrderState(String tabId) {
    return _multiNotifier.getTabOrderState(tabId);
  }

  /// Remove all saved order state for the given tab id.
  void removeTabOrderState(String tabId) {
    _multiNotifier.removeTabOrderState(tabId);
  }

  /// Set the active tab id.
  void setActiveTab(String tabId) {
    _multiNotifier.setActiveTab(tabId);
  }

  /// Add a new, empty UI tab (without creating a backend order yet).
  void addNewUiTab() {
    _multiNotifier.addNewTab();
  }

  /// Mark that we're currently creating a backend order for a tab.
  void setIsCreatingOrder(bool value) {
    _multiNotifier.setIsCreatingOrder(value);
  }

  /// Register a tab that already has a backend order created.
  void registerBackendNewOrderTab({
    required String orderId,
    String? orderNo,
    String? label,
    String? positionId,
    String? positionEntryId,
  }) {
    _multiNotifier.registerBackendNewOrderTab(
      orderId: orderId,
      orderNo: orderNo,
      label: label,
      positionId: positionId,
      positionEntryId: positionEntryId,
    );
  }

  /// Update the active tab's meta from the current order values.
  void updateActiveTabFromOrder({
    String? orderId,
    String? orderNo,
    String? label,
    String? positionId,
    String? positionEntryId,
    double? total,
    int? itemCount,
    int? orderStatusId,
  }) {
    _multiNotifier.updateActiveTabFromOrder(
      orderId: orderId,
      orderNo: orderNo,
      label: label,
      positionId: positionId,
      positionEntryId: positionEntryId,
      total: total,
      itemCount: itemCount,
      orderStatusId: orderStatusId,
    );
  }

  /// Close a tab and maintain the invariant that there is always at least one
  /// UI tab present.
  void closeTab(String tabId) {
    _multiNotifier.closeTab(tabId);
  }

  /// Clear all per-tab saved order states and reset tabs to a single fresh tab.
  void clearAllTabsAndStates() {
    final current = _multiOrderState;
    for (final tab in current.tabs) {
      _multiNotifier.removeTabOrderState(tab.id);
    }
    for (final tab in List<OrderTab>.from(current.tabs)) {
      _multiNotifier.closeTab(tab.id);
    }
  }

  /// Switch to a different tab, automatically saving current state and restoring target state.
  ///
  /// This is the main method for tab switching. It:
  /// 1. Saves the current tab's state (automatically from Riverpod)
  /// 2. Switches the active tab
  /// 3. Restores the target tab's saved state (or creates empty state if none exists)
  /// 4. Updates Riverpod state with the restored state
  /// 5. Returns a result with the restored state and tab info
  ///
  /// The page should use the returned result to update local variables.
  TabSwitchResult switchToTab(String tabId) {
    _isPerformingTabOperation = true;
    _autoSaveTimer?.cancel();

    try {
      final tabs = _multiOrderState.tabs;
      if (tabs.isEmpty) {
        throw StateError('Cannot switch tab: no tabs available');
      }

      // Find target tab
      final targetTab =
          tabs.firstWhere((t) => t.id == tabId, orElse: () => tabs.first);

      // Save current tab's state before switching (read directly from Riverpod).
      //
      // Skip this when the current tab IS the target tab. That happens when we
      // restore a tab right after closing the active one: closeTab() already
      // moved the active pointer to the remaining tab, and the live order state
      // may have just been cleared. Saving it here would overwrite the target
      // tab's real cart with an empty one (which wiped the neighbouring tab).
      final currentTab = activeTab;
      if (currentTab != null && currentTab.id != tabId) {
        final currentState = ref.read(posOrderStateNotifierProvider);
        _multiNotifier.saveTabOrderState(currentTab.id, currentState);
      }

      // Switch active tab
      _multiNotifier.setActiveTab(tabId);

      // Get saved state for target tab
      final savedState = _multiNotifier.getTabOrderState(tabId);

      PosOrderStateData stateToRestore;
      bool wasRestored;

      if (savedState != null) {
        // Restore saved state
        stateToRestore = savedState;
        wasRestored = true;
      } else {
        // No saved state - create empty state for this tab
        stateToRestore = _buildEmptyOrderState();
        wasRestored = false;

        // Save the empty state to this tab so it persists
        _multiNotifier.saveTabOrderState(tabId, stateToRestore);
      }

      // Update Riverpod state with restored state
      ref
          .read(posOrderStateNotifierProvider.notifier)
          .updateState(stateToRestore);

      // Update tab meta from the restored state
      updateActiveTabFromOrder(
        orderId: targetTab.orderId,
        orderNo: targetTab.orderNo,
        label: targetTab.label,
        total: stateToRestore.totalOrder,
        itemCount: stateToRestore.posOrderLines.length,
      );

      return TabSwitchResult(
        targetTab: targetTab,
        restoredState: stateToRestore,
        wasRestored: wasRestored,
      );
    } finally {
      _isPerformingTabOperation = false;
    }
  }

  /// Create a new tab with a backend order, automatically saving current tab state.
  ///
  /// This method:
  /// 1. Saves the current tab's state (automatically from Riverpod)
  /// 2. Creates a new backend order via repository
  /// 3. Registers the new tab with the backend order
  /// 4. Creates and saves an empty state for the new tab
  /// 5. Updates Riverpod state with empty state
  /// 6. Returns result with new tab info and empty state
  ///
  /// The page should use the returned result to update local variables.
  ///
  /// [orderRepository] - Repository for creating backend orders
  /// [orderParams] - Parameters for order creation
  /// [onError] - Optional callback for error handling (shows error, closes loading)
  /// [onLoading] - Optional callback to show loading indicator
  /// [onLoadingComplete] - Optional callback to close loading indicator
  /// [getOrderNo] - Optional callback to get the orderNo after creation (since it's set globally)
  /// [getLabel] - Callback to generate label for the new tab (e.g., "#$orderNo" or "Nueva orden")
  Future<NewTabResult> createNewTab({
    required OrderRepository orderRepository,
    required NewOrderParams orderParams,
    required String Function(String? orderNo) getLabel,
    void Function(String error)? onError,
    void Function()? onLoading,
    void Function()? onLoadingComplete,
    String? Function()? getOrderNo,
  }) async {
    if (isCreatingOrder) {
      throw StateError('Order creation already in progress');
    }

    _isPerformingTabOperation = true;
    _autoSaveTimer?.cancel();
    setIsCreatingOrder(true);

    try {
      onLoading?.call();

      // Save current tab's state before creating new tab (read directly from Riverpod)
      final currentTab = activeTab;
      if (currentTab != null) {
        final currentState = ref.read(posOrderStateNotifierProvider);
        _multiNotifier.saveTabOrderState(currentTab.id, currentState);
      }

      // Create backend order
      final newOrderId = await orderRepository
          .createOrder(
        saleEmployeeId: orderParams.saleEmployeeId,
        branchId: orderParams.branchId,
        stationId: orderParams.stationId,
        userId: orderParams.userId,
        customerId: orderParams.customerId,
        note: orderParams.note,
        orderType: orderParams.orderType,
        positionEntryId: orderParams.positionEntryId,
      )
          .catchError((error) {
        onLoadingComplete?.call();
        onError?.call(error.toString());
        return null;
      });

      if (newOrderId == null) {
        setIsCreatingOrder(false);
        throw StateError('Failed to create order');
      }

      // Get orderNo (it's set globally in OrderRepository.createOrder)
      final newOrderNo = getOrderNo?.call();

      // Close loading
      onLoadingComplete?.call();

      // Create empty state for the new tab
      final emptyState = _buildEmptyOrderState();

      // Register new tab with backend order
      registerBackendNewOrderTab(
        orderId: newOrderId,
        orderNo: newOrderNo,
        label: getLabel(newOrderNo),
      );

      // Get the newly created tab
      final newTab = activeTab;
      if (newTab == null) {
        setIsCreatingOrder(false);
        throw StateError('Failed to get new tab after creation');
      }

      // Save empty state to the new tab
      _multiNotifier.saveTabOrderState(newTab.id, emptyState);

      // Update Riverpod state with empty state
      ref.read(posOrderStateNotifierProvider.notifier).updateState(emptyState);

      // Update tab meta
      updateActiveTabFromOrder(
        orderId: newOrderId,
        orderNo: newOrderNo,
        label: getLabel(newOrderNo),
        total: 0.0,
        itemCount: 0,
      );

      setIsCreatingOrder(false);

      return NewTabResult(
        newTab: newTab,
        orderId: newOrderId,
        orderNo: newOrderNo,
        emptyState: emptyState,
      );
    } catch (e) {
      setIsCreatingOrder(false);
      rethrow;
    } finally {
      _isPerformingTabOperation = false;
    }
  }

  /// Close a tab, handling backend order cancellation if needed.
  ///
  /// This method:
  /// 1. Saves current tab's state if it's the active tab (automatically from Riverpod)
  /// 2. Checks if tab has backend order
  /// 3. If no backend order, closes immediately
  /// 4. If has backend order, shows confirmation dialog (via showConfirmDialog callback)
  /// 5. Cancels backend order if confirmed
  /// 6. Closes the tab
  /// 7. Switches to another tab if available
  /// 8. Returns result with info about what happened
  ///
  /// The page should use the returned result to update UI (clear fields, switch tabs, etc.)
  ///
  /// [tabId] - ID of the tab to close
  /// [orderRepository] - Repository for cancelling backend orders
  /// [showConfirmDialog] - Callback to show confirmation dialog (returns Future<bool>)
  /// [onError] - Optional callback for error handling
  /// [onClearOrderFields] - Optional callback to clear order fields (if closing active tab)
  /// [onSwitchToTab] - Optional callback to switch to another tab (takes tabId)
  Future<TabCloseResult> closeTabWithOrder({
    required String tabId,
    required OrderRepository orderRepository,
    required Future<bool> Function() showConfirmDialog,
    void Function(String error)? onError,
    void Function()? onClearOrderFields,
    void Function(String tabId)? onSwitchToTab,
  }) async {
    _isPerformingTabOperation = true;
    _autoSaveTimer?.cancel();

    try {
      final tabs = _multiOrderState.tabs;
      final targetTab = tabs.firstWhere(
        (t) => t.id == tabId,
        orElse: () => throw StateError('Tab not found: $tabId'),
      );

      final activeTabId = _multiOrderState.activeTabId;
      final wasActiveTab = tabId == activeTabId;

      // Save current tab's state if it's the active tab being closed (read directly from Riverpod)
      if (wasActiveTab) {
        final currentState = ref.read(posOrderStateNotifierProvider);
        _multiNotifier.saveTabOrderState(tabId, currentState);
      }

      // If tab has no backend order, just close it
      if (targetTab.orderId == null) {
        _multiNotifier.closeTab(tabId);

        // Switch to another tab if available
        final newActive = _multiOrderState.activeTab;
        if (newActive != null && newActive.id != tabId) {
          onSwitchToTab?.call(newActive.id);
        }

        return TabCloseResult(
          wasClosed: true,
          newActiveTab: newActive,
          wasActiveTab: wasActiveTab,
        );
      }

      // Tab has backend order - show confirmation dialog
      final confirmed = await showConfirmDialog();
      if (!confirmed) {
        return TabCloseResult(
          wasClosed: false,
          wasActiveTab: wasActiveTab,
        );
      }

      // Cancel backend order
      try {
        await orderRepository.cancelOrder(targetTab.orderId);
      } catch (e) {
        onError?.call(e.toString());
        return TabCloseResult(
          wasClosed: false,
          wasActiveTab: wasActiveTab,
        );
      }

      // Close the tab
      _multiNotifier.closeTab(tabId);

      // If we cancelled the active tab's order, clear the UI
      if (wasActiveTab) {
        onClearOrderFields?.call();
      }

      // Switch to another tab if available
      final newActive = _multiOrderState.activeTab;
      if (newActive != null && newActive.id != tabId) {
        onSwitchToTab?.call(newActive.id);
      }

      return TabCloseResult(
        wasClosed: true,
        newActiveTab: newActive,
        wasActiveTab: wasActiveTab,
      );
    } finally {
      _isPerformingTabOperation = false;
    }
  }

  /// Switch to a tab associated with the given table position id.
  /// Returns null if no tab exists for the table.
  TabSwitchResult? switchToTableTab(String positionId) {
    final normalizedId = positionId.toString();
    final existing = _multiNotifier.findTabByPositionId(normalizedId);
    if (existing == null) return null;
    return switchToTab(existing.id);
  }

  /// Create a new tab for a table (check-in + create order) with sequential API calls.
  Future<TableTabResult> createTabForTable({
    required Map tablePosition,
    required OrderRepository orderRepository,
    required Future<Map?> Function() checkInTable,
    required NewOrderParams orderParams,
    required String Function(String? orderNo) getLabel,
    void Function(String error)? onError,
    void Function()? onLoading,
    void Function()? onLoadingComplete,
    String? Function()? getOrderNo,
    int? guestCount,
  }) async {
    if (isCreatingOrder) {
      throw StateError('Order creation already in progress');
    }

    final positionId =
        (tablePosition['positionId'] ?? tablePosition['position_id'])
                ?.toString() ??
            '';
    if (positionId.isNotEmpty) {
      final existing = _multiNotifier.findTabByPositionId(positionId);
      if (existing != null) {
        if (existing.id != activeTabId) {
          switchToTab(existing.id);
        }
        return TableTabResult(
          tab: existing,
          orderId: existing.orderId,
          orderNo: existing.orderNo,
          positionEntryId: existing.positionEntryId,
          wasCreated: false,
        );
      }
    }

    _isPerformingTabOperation = true;
    _autoSaveTimer?.cancel();
    setIsCreatingOrder(true);

    try {
      onLoading?.call();

      // Save current tab's state before creating new tab
      final currentTab = activeTab;
      if (currentTab != null) {
        final currentState = ref.read(posOrderStateNotifierProvider);
        _multiNotifier.saveTabOrderState(currentTab.id, currentState);
      }

      // Determine positionEntryId
      String? positionEntryId;
      final existingEntry = tablePosition['positionEntry'];
      if (existingEntry is Map &&
          existingEntry['position_entry_id'] != null) {
        positionEntryId = existingEntry['position_entry_id'].toString();
      } else {
        final checkInResult = await checkInTable().catchError((error) {
          onError?.call(error.toString());
          return null;
        });
        final data = checkInResult is Map ? (checkInResult['data'] ?? checkInResult) : null;
        positionEntryId = data?['position_entry_id']?.toString();
      }

      if (positionEntryId == null || positionEntryId.isEmpty) {
        setIsCreatingOrder(false);
        throw StateError('Failed to get position entry id');
      }

      // Create backend order
      final newOrderId = await orderRepository
          .createOrder(
        saleEmployeeId: orderParams.saleEmployeeId,
        branchId: orderParams.branchId,
        stationId: orderParams.stationId,
        userId: orderParams.userId,
        customerId: orderParams.customerId,
        orderType: orderParams.orderType,
        positionEntryId: positionEntryId,
      )
          .catchError((error) {
        onError?.call(error.toString());
        return null;
      });

      if (newOrderId == null) {
        setIsCreatingOrder(false);
        throw StateError('Failed to create order');
      }

      final newOrderNo = getOrderNo?.call();

      // Create empty state for the new tab (guest count aware)
      final emptyState = _buildEmptyOrderState(
        guestCount: guestCount ?? 1,
      );

      // Register new tab with backend order
      registerBackendNewOrderTab(
        orderId: newOrderId,
        orderNo: newOrderNo,
        label: getLabel(newOrderNo),
        positionId: positionId.isNotEmpty ? positionId : null,
        positionEntryId: positionEntryId,
      );

      final newTab = activeTab;
      if (newTab == null) {
        setIsCreatingOrder(false);
        throw StateError('Failed to get new tab after creation');
      }

      _multiNotifier.saveTabOrderState(newTab.id, emptyState);
      ref.read(posOrderStateNotifierProvider.notifier).updateState(emptyState);

      updateActiveTabFromOrder(
        orderId: newOrderId,
        orderNo: newOrderNo,
        label: getLabel(newOrderNo),
        total: 0.0,
        itemCount: 0,
      );

      setIsCreatingOrder(false);

      return TableTabResult(
        tab: newTab,
        orderId: newOrderId,
        orderNo: newOrderNo,
        positionEntryId: positionEntryId,
        wasCreated: true,
      );
    } finally {
      _isPerformingTabOperation = false;
      onLoadingComplete?.call();
    }
  }

  /// Load last order for a table and create/switch to a tab.
  Future<TableTabResult> loadOrderAndCreateTabForTable({
    required Map tablePosition,
    required Future<Map?> Function() getLastOrderOfPosition,
    required String Function(String? orderNo) getLabel,
    void Function(String error)? onError,
    void Function()? onLoading,
    void Function()? onLoadingComplete,
  }) async {
    final positionId =
        (tablePosition['positionId'] ?? tablePosition['position_id'])
                ?.toString() ??
            '';
    if (positionId.isNotEmpty) {
      final existing = _multiNotifier.findTabByPositionId(positionId);
      if (existing != null) {
        if (existing.id != activeTabId) {
          switchToTab(existing.id);
        }
        return TableTabResult(
          tab: existing,
          orderId: existing.orderId,
          orderNo: existing.orderNo,
          positionEntryId: existing.positionEntryId,
          wasCreated: false,
        );
      }
    }

    _isPerformingTabOperation = true;
    _autoSaveTimer?.cancel();

    try {
      onLoading?.call();
      final lastOrder = await getLastOrderOfPosition().catchError((error) {
        onError?.call(error.toString());
        return null;
      });
      onLoadingComplete?.call();

      if (lastOrder == null) {
        throw StateError('No order found for this table');
      }

      final orderId = lastOrder['order_id']?.toString();
      final orderNo = (lastOrder['order_no'] ?? '').toString();
      final positionEntryId =
          lastOrder['position_entry_id']?.toString() ??
              tablePosition['positionEntry']?['position_entry_id']?.toString();

      if (orderId == null || orderId.isEmpty) {
        throw StateError('Invalid order id for table');
      }

      // Create empty state for now; caller can load order lines.
      final emptyState = _buildEmptyOrderState();

      registerBackendNewOrderTab(
        orderId: orderId,
        orderNo: orderNo.isNotEmpty ? orderNo : null,
        label: getLabel(orderNo.isNotEmpty ? orderNo : null),
        positionId: positionId.isNotEmpty ? positionId : null,
        positionEntryId: positionEntryId,
      );

      final newTab = activeTab;
      if (newTab == null) {
        throw StateError('Failed to get new tab after creation');
      }

      _multiNotifier.saveTabOrderState(newTab.id, emptyState);
      ref.read(posOrderStateNotifierProvider.notifier).updateState(emptyState);

      updateActiveTabFromOrder(
        orderId: orderId,
        orderNo: orderNo.isNotEmpty ? orderNo : null,
        label: getLabel(orderNo.isNotEmpty ? orderNo : null),
        total: 0.0,
        itemCount: 0,
      );

      return TableTabResult(
        tab: newTab,
        orderId: orderId,
        orderNo: orderNo.isNotEmpty ? orderNo : null,
        positionEntryId: positionEntryId,
        wasCreated: true,
        orderData: Map<String, dynamic>.from(lastOrder),
      );
    } finally {
      _isPerformingTabOperation = false;
    }
  }
}

/// Global provider for the high-level [OrderTabsController].
final orderTabsControllerProvider =
    Provider<OrderTabsController>((ref) => OrderTabsController(ref));
