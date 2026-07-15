# OrderTabsController - Documentation

## Overview

`OrderTabsController` is a high-level service that manages multi-order tabs in the POS system. It provides a unified API for tab operations (switching, creating, closing) and automatically handles state persistence.

## Key Features

- ✅ **Automatic State Management**: Automatically saves and restores order state when switching tabs
- ✅ **Backend Order Integration**: Creates and cancels backend orders when needed
- ✅ **Debounced Auto-Save**: Automatically saves state changes with 300ms debounce
- ✅ **Platform Agnostic**: Works identically on desktop and mobile
- ✅ **Riverpod Integration**: Fully integrated with Riverpod state management

## Architecture

```
OrderTabsController
    ├── MultiOrderStateNotifier (manages tab list and saved states)
    ├── PosOrderStateNotifier (manages active order state)
    └── OrderRepository (backend order operations)
```

## Usage

### Basic Setup

```dart
// Get controller from provider
final tabsController = ref.read(orderTabsControllerProvider);

// Ensure initial tab exists
tabsController.ensureInitialTab(
  orderId: orderId,
  label: orderNo != null ? '#$orderNo' : 'New Order',
);
```

### Switching Tabs

```dart
// Switch to a different tab
final result = tabsController.switchToTab(tabId);

// Update local variables from result
orderId = result.targetTab.orderId;
orderNo = result.targetTab.orderNo;

// State is automatically restored in Riverpod
// UI will rebuild automatically via ref.watch()
```

### Creating New Tab

```dart
// Create a new tab with backend order
final result = await tabsController.createNewTab(
  orderRepository: orderRepository,
  orderParams: NewOrderParams(
    saleEmployeeId: employeeId,
    branchId: branchId,
    stationId: stationId,
    userId: userId,
    customerId: customerId,
    orderType: orderTypeId,
    positionEntryId: positionEntryId,
  ),
  getLabel: (orderNo) => orderNo != null ? '#$orderNo' : 'New Order',
  onError: (error) => showError(error, context),
  onLoading: () => showLoadingProgress(context),
  onLoadingComplete: () => Navigator.pop(context),
);

// Update local variables from result
orderId = result.orderId;
orderNo = result.orderNo;
```

### Closing Tab

```dart
// Close a tab (with order cancellation if needed)
final result = await tabsController.closeTabWithOrder(
  tabId: tabId,
  orderRepository: orderRepository,
  showConfirmDialog: () async {
    // Show confirmation dialog
    return await showDialog(...) ?? false;
  },
  onError: (error) => showError(error, context),
  onClearOrderFields: () => clearOrderFields(),
  onSwitchToTab: (newTabId) => _switchToTab(newTabId),
);

// Handle result
if (result.wasClosed && result.newActiveTab != null) {
  // Tab was closed, switch to new active tab
}
```

## State Management

### Automatic State Saving

The controller automatically saves state when:
- Order state changes (debounced by 300ms)
- Before switching tabs
- Before creating new tabs
- Before closing tabs

**No manual save calls needed!**

### State Restoration

When switching to a tab:
1. Current tab's state is automatically saved
2. Target tab's saved state is retrieved
3. If no saved state exists, empty state is created
4. Riverpod state is updated with restored state
5. UI rebuilds automatically

## Methods Reference

### Tab Operations

- `switchToTab(String tabId)` - Switch to a different tab
- `createNewTab(...)` - Create a new tab with backend order
- `closeTabWithOrder(...)` - Close a tab (with order cancellation)
- `closeTab(String tabId)` - Close a tab (UI only, no backend)

### State Management

- `saveActiveTabOrderState()` - Manually save current state (usually not needed)
- `getTabOrderState(String tabId)` - Get saved state for a tab
- `removeTabOrderState(String tabId)` - Remove saved state for a tab

### Tab Metadata

- `updateActiveTabFromOrder(...)` - Update tab metadata (orderId, orderNo, total, etc.)
- `ensureInitialTab(...)` - Ensure at least one tab exists

### Getters

- `activeTab` - Get currently active tab
- `tabs` - Get all tabs
- `activeTabId` - Get active tab ID
- `isCreatingOrder` - Check if order is being created

## Result Objects

### TabSwitchResult

```dart
class TabSwitchResult {
  final OrderTab targetTab;        // The tab that was switched to
  final PosOrderStateData restoredState;  // The restored state
  final bool wasRestored;          // Whether state was restored or created empty
}
```

### NewTabResult

```dart
class NewTabResult {
  final OrderTab newTab;           // The newly created tab
  final String orderId;            // Backend order ID
  final String? orderNo;           // Order number (if available)
  final PosOrderStateData emptyState;  // Empty state for the new tab
}
```

### TabCloseResult

```dart
class TabCloseResult {
  final bool wasClosed;            // Whether tab was actually closed
  final OrderTab? newActiveTab;    // Tab that became active after closing
  final bool wasActiveTab;         // Whether the closed tab was active
}
```

## Best Practices

1. **Don't manually save state** - The controller handles this automatically
2. **Use result objects** - Always use the returned result objects to update local variables
3. **Handle errors** - Provide error callbacks for user feedback
4. **Watch Riverpod state** - Use `ref.watch(posOrderStateNotifierProvider)` for UI updates
5. **Don't duplicate state** - Read directly from Riverpod, don't maintain local copies

## Migration from Old Code

### Before (Manual Saves)

```dart
// ❌ Old way - manual saves
controller.saveActiveTabOrderStateWithData(_buildCurrentOrderState());
final result = tabsController.switchToTab(tabId, _buildCurrentOrderState);
```

### After (Automatic)

```dart
// ✅ New way - automatic saves
final result = tabsController.switchToTab(tabId);
// State is automatically saved and restored!
```

## Troubleshooting

### State Not Persisting

- Check that `_setupAutoSave()` is called in constructor
- Verify `_isPerformingTabOperation` is not blocking saves
- Ensure Riverpod state is being updated correctly

### Duplicate Tabs

- Use `ensureInitialTab()` instead of `registerBackendNewOrderTab()` for initial order
- Check that `saveInitialOrder()` doesn't create duplicate tabs

### Order Lines Disappearing

- Verify state is being saved before tab switch
- Check that `switchToTab()` is restoring state correctly
- Ensure Riverpod state is updated with restored state

## See Also

- `MultiOrderStateNotifier` - Low-level tab list management
- `PosOrderStateNotifier` - Active order state management
- `OrderTabsBar` - UI component for displaying tabs
- `ReusableOrderLineComponent` - Order lines component with tab integration

