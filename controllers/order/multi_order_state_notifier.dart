import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../models/order_tab.dart';
import 'pos_order_state_notifier.dart';

/// Immutable state for all order tabs.
class MultiOrderState {
  final List<OrderTab> tabs;
  final String? activeTabId;
  final bool isCreatingOrder;
  // Store PosOrderStateData per tab (keyed by tab.id)
  final Map<String, PosOrderStateData> tabOrderStates;

  const MultiOrderState({
    this.tabs = const [],
    this.activeTabId,
    this.isCreatingOrder = false,
    this.tabOrderStates = const {},
  });

  MultiOrderState copyWith({
    List<OrderTab>? tabs,
    String? activeTabId,
    bool? isCreatingOrder,
    Map<String, PosOrderStateData>? tabOrderStates,
  }) {
    return MultiOrderState(
      tabs: tabs ?? this.tabs,
      activeTabId: activeTabId ?? this.activeTabId,
      isCreatingOrder: isCreatingOrder ?? this.isCreatingOrder,
      tabOrderStates: tabOrderStates ?? this.tabOrderStates,
    );
  }

  OrderTab? get activeTab {
    if (tabs.isEmpty) return null;
    if (activeTabId == null) return tabs.first;
    try {
      return tabs.firstWhere((t) => t.id == activeTabId);
    } catch (_) {
      return tabs.first;
    }
  }
}

/// StateNotifier that manages the list of order tabs (UI/meta state).
///
/// This does NOT contain the detailed order lines; those are still managed by
/// the existing order/PosOrderStateData logic. This layer is intentionally
/// light so we can integrate it gradually.
class MultiOrderStateNotifier extends StateNotifier<MultiOrderState> {
  MultiOrderStateNotifier() : super(const MultiOrderState());

  final _uuid = const Uuid();

  /// Ensure there is at least one tab (used when screen opens).
  void ensureInitialTab({String? orderId, String? label}) {
    if (state.tabs.isNotEmpty) return;
    final id = _uuid.v4();
    final tab = OrderTab(
      id: id,
      orderId: orderId,
      label: label ?? 'Nueva orden',
      status: OrderTabStatus.newOrder,
      lastModified: DateTime.now(),
    );
    state = MultiOrderState(tabs: [tab], activeTabId: id);
  }

  /// Save the current order state to a specific tab.
  void saveTabOrderState(String tabId, PosOrderStateData orderState) {
    final updatedStates = Map<String, PosOrderStateData>.from(
      state.tabOrderStates,
    );
    updatedStates[tabId] = orderState;
    state = state.copyWith(tabOrderStates: updatedStates);
  }

  /// Get the saved order state for a specific tab.
  PosOrderStateData? getTabOrderState(String tabId) {
    return state.tabOrderStates[tabId];
  }

  /// Find a tab by table position id.
  OrderTab? findTabByPositionId(String positionId) {
    if (positionId.isEmpty) return null;
    try {
      return state.tabs.firstWhere(
        (tab) => tab.positionId?.toString() == positionId,
      );
    } catch (_) {
      return null;
    }
  }

  /// Find a tab by position entry id.
  OrderTab? findTabByPositionEntryId(String positionEntryId) {
    if (positionEntryId.isEmpty) return null;
    try {
      return state.tabs.firstWhere(
        (tab) => tab.positionEntryId?.toString() == positionEntryId,
      );
    } catch (_) {
      return null;
    }
  }

  /// Remove saved order state for a tab (when closing it).
  void removeTabOrderState(String tabId) {
    final updatedStates = Map<String, PosOrderStateData>.from(
      state.tabOrderStates,
    );
    updatedStates.remove(tabId);
    state = state.copyWith(tabOrderStates: updatedStates);
  }

  void setActiveTab(String tabId) {
    if (state.activeTabId == tabId) return;
    if (!state.tabs.any((t) => t.id == tabId)) return;
    state = state.copyWith(activeTabId: tabId);
  }

  /// Create a new empty tab (backend order will be created later when needed).
  ///
  /// Guarded by [isCreatingOrder] so rapid taps on the UI don't spam
  /// new tabs / orders. Later when we make this async (calling the API),
  /// we can keep the same flag semantics.
  void addNewTab() {
    if (state.isCreatingOrder) return;
    // Mark as creating – this is reset at the end of this method.
    state = state.copyWith(isCreatingOrder: true);

    final id = _uuid.v4();
    final newTab = OrderTab(
      id: id,
      label: 'Nueva orden',
      status: OrderTabStatus.newOrder,
      lastModified: DateTime.now(),
    );
    final tabs = [...state.tabs, newTab];
    state = state.copyWith(
      tabs: tabs,
      activeTabId: id,
      isCreatingOrder: false,
    );
  }

  /// Explicitly set the creating flag from UI when doing async work.
  void setIsCreatingOrder(bool value) {
    state = state.copyWith(isCreatingOrder: value);
  }

  /// Register a tab that already has a backend order (used after creating
  /// a new order via repository).
  void registerBackendNewOrderTab({
    required String orderId,
    String? orderNo,
    String? label,
    String? positionId,
    String? positionEntryId,
  }) {
    final id = _uuid.v4();
    final tab = OrderTab(
      id: id,
      orderId: orderId,
      orderNo: orderNo,
      label: label ?? (orderNo != null ? '#$orderNo' : 'Nueva orden'),
      positionId: positionId,
      positionEntryId: positionEntryId,
      status: OrderTabStatus.newOrder,
      lastModified: DateTime.now(),
    );
    final tabs = [...state.tabs, tab];
    state = state.copyWith(
      tabs: tabs,
      activeTabId: id,
      isCreatingOrder: false,
    );
  }

  /// Update the currently active tab's meta from the live order data.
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
    final active = state.activeTab;
    if (active == null) return;
    updateTabMeta(
      tabId: active.id,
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

  /// Close a tab. If it is the last tab, we keep one empty tab instead
  /// (so the UI never has zero tabs).
  void closeTab(String tabId) {
    final remaining = state.tabs.where((t) => t.id != tabId).toList();

    // Remove saved state for this tab
    removeTabOrderState(tabId);

    if (remaining.isEmpty) {
      // Keep a single fresh tab
      final id = _uuid.v4();
      final tab = OrderTab(
        id: id,
        label: 'Nueva orden',
        status: OrderTabStatus.newOrder,
        lastModified: DateTime.now(),
      );
      state = MultiOrderState(tabs: [tab], activeTabId: id);
      return;
    }
    final newActiveId =
        state.activeTabId == tabId ? remaining.first.id : state.activeTabId;
    state = state.copyWith(tabs: remaining, activeTabId: newActiveId);
  }

  void updateTabMeta({
    required String tabId,
    String? orderId,
    String? orderNo,
    String? label,
    String? positionId,
    String? positionEntryId,
    OrderTabStatus? status,
    double? total,
    int? itemCount,
    bool? isDirty,
    bool? isLoading,
    int? orderStatusId,
  }) {
    final updated = state.tabs.map((tab) {
      if (tab.id != tabId) return tab;
      return tab.copyWith(
        orderId: orderId,
        orderNo: orderNo,
        label: label,
        positionId: positionId,
        positionEntryId: positionEntryId,
        status: status,
        total: total,
        itemCount: itemCount,
        isDirty: isDirty,
        isLoading: isLoading,
        orderStatusId: orderStatusId,
        lastModified: DateTime.now(),
      );
    }).toList();
    state = state.copyWith(tabs: updated);
  }
}

/// Global provider for multi-order tab state.
final multiOrderStateNotifierProvider =
    StateNotifierProvider<MultiOrderStateNotifier, MultiOrderState>((ref) {
  return MultiOrderStateNotifier();
});
