// ignore_for_file: use_build_context_synchronously
import 'dart:developer';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../constants.dart';
import '../../../controllers/order/orderline_ui_providers.dart';
import '../../../controllers/order/order_line_controller.dart';
import '../../../controllers/order/order_tabs_controller.dart';
import '../../../controllers/order/pos_order_state_notifier.dart';
import '../../../controllers/order/multi_order_state_notifier.dart';
import '../../../global/global_functions.dart';
import '../../../global/global_vars.dart';
import '../../../models/order_line.dart';
import '../../../models/order_tab.dart';
import '../../../utils.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/simple_cupertino_dialog.dart';
import '../../../widgets/order_line_column_layout.dart';
import '../../../widgets/order_item_Card.dart';
import '../product_info_dialog.dart';
import '../../../widgets/keyboards/number_keyboard_with_buttons.dart';
import '../../../pages/select_product.dart';
import '../../../pages/orders/payments/pos_payment_panel.dart';
import 'order_tabs_bar.dart';
import '../../../barcode_engine/barcode_engine.dart';
import 'drag_payloads.dart';
import 'drag_drop_widgets.dart';

// Holds the label of the print action currently running (null = idle), so only
// the button that was actually tapped shows a spinner — not every print button.
final _printBusyProvider = StateProvider.autoDispose<String?>((ref) => null);

// Tracks the active inline panel tab that opens in the order area below the
// control buttons: 0=Numpad, 1=Surcharge, 2=Generic Product, null=hidden.
final inlineNumpadTabProvider = StateProvider.autoDispose<int?>((ref) => null);

/// Guest row chips: light surface + dark text in dark mode, dark surface + white
/// text in light mode — much more readable than [surfaceContainerHighest].
Color _guestChipBackground(BuildContext context, {required bool selected}) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  if (dark) {
    return selected ? const Color(0xFFF5F5F5) : const Color(0xFFCCCCCC);
  }
  return selected ? const Color(0xFF1A1A1A) : const Color(0xFF616161);
}

Color _guestChipForeground(BuildContext context) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  return dark ? Colors.black87 : kWhiteColor;
}

Widget _buildGuestChip(
  BuildContext context, {
  required String label,
  required bool isSelected,
  bool showCheckmark = false,
  VoidCallback? onTap,
}) {
  final fg = _guestChipForeground(context);
  final bg = _guestChipBackground(context, selected: isSelected);
  final borderColor = Theme.of(context).brightness == Brightness.dark
      ? kBlackColor.withValues(alpha: 0.15)
      : kWhiteColor.withValues(alpha: 0.25);

  final child = Container(
    height: 30,
    padding: const EdgeInsets.symmetric(horizontal: 12),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(4),
      border: Border.all(color: borderColor, width: 1),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (showCheckmark && isSelected) ...[
          Icon(Icons.check, size: 14, color: fg),
          const SizedBox(width: 4),
        ],
        Text(
          label,
          style: TextStyle(
            color: fg,
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
      ],
    ),
  );

  if (onTap != null) {
    return GestureDetector(
      onTap: onTap,
      child: child,
    );
  }
  return child;
}

/// Merges Riverpod surcharge list with legacy widget props (dedupe by [surchargeId]).
List<dynamic> mergeSelectedSurchargeLists(List? fromState, List? fromProps) {
  final byId = <String, dynamic>{};
  void put(Map e) {
    final id = '${e['surchargeId'] ?? ''}';
    if (id.isEmpty) return;
    byId[id] = e;
  }

  if (fromState != null) {
    for (final e in fromState) {
      if (e is Map) put(Map<String, dynamic>.from(e));
    }
  }
  if (fromProps != null) {
    for (final e in fromProps) {
      if (e is Map) {
        final id = '${e['surchargeId'] ?? ''}';
        if (id.isEmpty) continue;
        byId.putIfAbsent(id, () => Map<String, dynamic>.from(e));
      }
    }
  }
  return byId.values.toList();
}

/// Reusable OrderLine Component that works for both desktop and mobile
/// Uses Riverpod for UI state management
///
/// Can use OrderLineController (new way) or callbacks (old way) for backward compatibility
/// When controller is provided, callbacks become optional
class ReusableOrderLineComponent extends ConsumerWidget {
  const ReusableOrderLineComponent({
    Key? key,
    // Controller (new way - optional for backward compatibility)
    this.controller,
    // State (required if no controller, optional if controller provided)
    this.splitLists,
    this.posOrderLines,
    this.totalOrder,
    this.subTotal,
    this.totalTax,
    this.paymentVisible,
    // Required dependencies
    required this.isOnlyOrderlineMode,
    // Optional multi‑tabs order bar (used mainly in only‑orderline mode)
    // Callbacks (required if no controller, optional if controller provided)
    this.onRemoveOrderLine,
    required this.onShowItemBottomSheet,
    this.onCalculateTotals,
    this.onRecallOrder,
    this.onSplitOrder,
    this.onVoidOrderLine,
    this.onAddNote,
    this.onHoldOrder,
    required this.onShowKeyboard,
    required this.onNumPadToggle,
    this.onAddModifier,
    required this.orderLinesScrollController,
    required this.orderLineGlobalKey,
    this.isMobile = false,
    this.getHeight,
    this.onRemoveModifier,
    this.showModifiersWithPrice = false,
    this.txtKeyboardInput,
    this.txtBarcode,
    this.selectedSurcharges,
    this.onAddSurcharge,
    this.onRemoveSurcharge,
    this.onGenericProduct,
    this.genericProductInlineBuilder,
    this.onBarcodeScan,
    this.selectedAppType,
    this.isDarkMode = false,
    this.currentCurrencyKey,
    this.isLoadingFastCashPayment = false,
    this.isLoadingFastCreditCardPayment = false,
    this.isLoadingFastOnAccountPayment = false,
    this.onFastCashPayment,
    this.onFastCreditCardPayment,
    this.onFastOnAccountPayment,
    this.onUpdateQuantity,
    this.onUpdatePrice,
    this.focusBarCode,
    this.toggleValues,
    this.onBarcodeInfo,
    this.onShowProductSearch,
    this.onPay,
    this.onPrintPreReceipt,
    this.onPrintToKitchen,
    this.onQuote,
    this.selQuantity,
    this.onSelectProduct,
    // Info mode toggle (i button)
    this.infoModeEnabled = false,
    this.onToggleInfoMode,
    // Optional callbacks for tab operations (for UI-specific actions)
    this.onShowCloseTabDialog,
    this.onCreateOrderForNewTab,
    this.onRequestCloseTab,
    this.onTabSwitchError,
    this.onCancelOrder,
    this.orderStatusLabel,
    this.orderNo,

    /// Shown below the selected order line (after its modifiers) once a modifier drag starts.
    this.showModifiersDoneButton = false,
    this.onModifiersDone,
    this.getAllSurchargesForSheet,
    this.onApplySurcharge,
  }) : super(key: key);

  // Optional order details shown beside subtotal (e.g. "New Order", "1041")
  final String? orderStatusLabel;
  final String? orderNo;

  // Controller (new way)
  final OrderLineController? controller;

  // State (optional if controller provided)
  final Map<String, List<OrderLine>>? splitLists;
  final List<OrderLine>? posOrderLines;
  final double? totalOrder;
  final double? subTotal;
  final double? totalTax;
  final bool? paymentVisible;

  final bool isOnlyOrderlineMode;

  // Optional multi‑tabs order bar (used mainly in only‑orderline mode)

  // Callbacks (optional if controller provided)
  final Future<void> Function(OrderLine orderLine, String reason)?
      onRemoveOrderLine;
  final void Function(OrderLine orderLine) onShowItemBottomSheet;
  final void Function()? onCalculateTotals;
  final void Function()? onRecallOrder;
  final void Function()? onSplitOrder;
  final void Function(OrderLine? orderLine)? onVoidOrderLine;
  final void Function(OrderLine orderLine)? onAddNote;
  final Future<void> Function()? onHoldOrder;
  final void Function(bool show) onShowKeyboard;
  final void Function(int index) onNumPadToggle;
  final Future<void> Function(
      OrderLine orderLine, Map<String, dynamic> modifier)? onAddModifier;
  final Future<void> Function(String modifierId, String orderLineId)?
      onRemoveModifier;
  // Removed onStateUpdate - not needed with Riverpod (providers trigger rebuilds automatically)
  final ScrollController orderLinesScrollController;
  final GlobalKey orderLineGlobalKey;
  final bool isMobile;
  final double Function(BuildContext)? getHeight;
  final bool showModifiersWithPrice;
  final TextEditingController? txtKeyboardInput;
  final TextEditingController? txtBarcode;
  final List? selectedSurcharges;
  final Future<void> Function()? onAddSurcharge;

  /// Removes the given surcharge from the current order. When null, the
  /// surcharge rows render without a delete affordance.
  final Future<void> Function(dynamic surcharge)? onRemoveSurcharge;
  final Future<void> Function()? onGenericProduct;

  /// Builds the Generic Product form rendered inline in the same panel slot as
  /// the Numpad/Surcharge tabs (inline tab index 2). The provided callback
  /// closes the panel. When null, the Generic Product button keeps whatever
  /// behavior [onGenericProduct] defines (e.g. a popup) and no inline tab shows.
  final Widget Function(VoidCallback onClose)? genericProductInlineBuilder;
  final Future<void> Function(String)? onBarcodeScan;
  final dynamic selectedAppType; // AppType enum
  final bool isDarkMode;
  final String? currentCurrencyKey;

  // Fast payment buttons state & callbacks (desktop-style)
  final bool isLoadingFastCashPayment;
  final bool isLoadingFastCreditCardPayment;
  final bool isLoadingFastOnAccountPayment;
  final Future<void> Function()? onFastCashPayment;
  final Future<void> Function()? onFastCreditCardPayment;
  final Future<void> Function()? onFastOnAccountPayment;

  // Backend commit callbacks for numpad changes
  final Future<void> Function(OrderLine orderLine, double newQty)?
      onUpdateQuantity;
  final Future<void> Function(OrderLine orderLine, double newPrice)?
      onUpdatePrice;

  // Barcode field dependencies
  final FocusNode? focusBarCode;
  final List<bool>?
      toggleValues; // For barcode onChanged handler (QTY/Price toggle)
  final Future<void> Function(String? barcode)?
      onBarcodeInfo; // Search in posItems and show product info (null means use selected order line)
  /// When set, tapping the barcode/name field opens the product search popup (e.g. ProductSearchPopup.show).
  final void Function(String? initialQuery)? onShowProductSearch;

  // Pay/Print buttons callbacks
  final Future<void> Function()? onPay;
  final Future<void> Function()? onPrintPreReceipt;
  final Future<void> Function()? onPrintToKitchen;
  final Future<void> Function()? onQuote;

  // Select Product dependencies
  final double? selQuantity;
  final void Function(Map item, {bool fromDrag})? onSelectProduct;

  // Global \"info\" mode (toggled by i button)
  final bool infoModeEnabled;
  final VoidCallback? onToggleInfoMode;

  // Optional callbacks for tab operations (UI-specific actions)
  /// Callback to show confirmation dialog when closing a tab with an order.
  /// Should return Future<bool> - true if user confirms, false if cancelled.
  final Future<bool> Function(String tabId, String? orderNo)?
      onShowCloseTabDialog;

  /// Callback to create a backend order for a new tab.
  /// Should return Future<String?> - the created orderId, or null if failed.
  final Future<String?> Function()? onCreateOrderForNewTab;

  /// When provided, closing a tab that has an order is delegated to the parent
  /// (dialog + cancel order API + close tab). If null, component uses
  /// onShowCloseTabDialog and closeTab only.
  final Future<void> Function(OrderTab tab)? onRequestCloseTab;

  /// Callback to handle tab switching errors.
  final void Function(String error)? onTabSwitchError;

  /// Callback to cancel the current order (handled by parent page).
  final Future<void> Function()? onCancelOrder;

  final bool showModifiersDoneButton;
  final VoidCallback? onModifiersDone;

  /// Fetches the available surcharges for the sheet. When null the surcharge
  /// tab is hidden and the button falls back to [onAddSurcharge].
  final Future<List?> Function()? getAllSurchargesForSheet;

  /// Called when the user taps a surcharge in the bottom-sheet surcharge tab.
  final Future<void> Function(Map<String, dynamic> surcharge)? onApplySurcharge;

  bool get enableMultiTabsOrder =>
      getLocalAdministrationByName(
          enableMultiTabsOrderKey)?["administrationValue"] ==
      "true";

  bool get dragDropEnabled =>
      getLocalAdministrationByName(
          dragAndDropProductKey)?["administrationValue"] ==
      "true";

  bool get animationsEnabled =>
      getLocalAdministrationByName(
          enableAnimationsKey)?["administrationValue"] ==
      "true";
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Get controller (use provided or from provider)

    final controller =
        this.controller ?? ref.watch(orderLineControllerProvider);

    // Always use Riverpod state as single source of truth when controller exists
    // Fallback to props only for backward compatibility when no controller
    final orderState =
        controller != null ? ref.watch(posOrderStateNotifierProvider) : null;

    // Resolve state values: Use Riverpod state when available, otherwise use props
    // This ensures backward compatibility for components not using Riverpod yet
    final effectiveSplitLists = orderState?.splitLists ?? (splitLists ?? {});
    final effectivePosOrderLines =
        orderState?.posOrderLines ?? (posOrderLines ?? []);
    final effectiveTotalOrder = orderState?.totalOrder ?? (totalOrder ?? 0.0);
    final effectiveSubTotal = orderState?.subTotal ?? (subTotal ?? 0.0);
    final effectiveTotalTax = orderState?.totalTax ?? (totalTax ?? 0.0);
    final effectivePaymentVisible =
        orderState?.paymentVisible ?? (paymentVisible ?? false);
    final effectiveIsLoadingFastCashPayment =
        orderState?.isLoadingFastCashPayment ?? isLoadingFastCashPayment;
    final effectiveIsLoadingFastCreditCardPayment =
        orderState?.isLoadingFastCreditCardPayment ??
            isLoadingFastCreditCardPayment;
    final effectiveIsLoadingFastOnAccountPayment =
        orderState?.isLoadingFastOnAccountPayment ??
            isLoadingFastOnAccountPayment;
    final effectiveSelectedSurcharges = mergeSelectedSurchargeLists(
      orderState?.selectedSurcharges,
      selectedSurcharges,
    );

    final selectedOrderLine = ref.watch(selectedOrderLineProvider);
    final selectedGuestIndex = ref.watch(selectedGuestIndexProvider);

    // Scroll to end when order lines list grows (add item, add modifier, etc.)
    ref.listen<PosOrderStateData>(posOrderStateNotifierProvider, (prev, next) {
      final prevLen = prev?.posOrderLines.length ?? 0;
      final nextLen = next.posOrderLines.length;
      if (nextLen > prevLen) _scrollOrderLinesToEnd();
    });

    // When payment is visible, switch to a cleaner, note-like view of order lines.
    if (effectivePaymentVisible) {
      return _buildPaymentModeView(
        context,
        ref,
        effectiveSplitLists,
        effectivePosOrderLines,
        effectiveTotalOrder,
        effectiveSubTotal,
        effectiveTotalTax,
      );
    }

    return Container(
      padding: (enableMultiTabsOrder && isOnlyOrderlineMode)
          ? const EdgeInsets.fromLTRB(10, 5, 10, 5)
          : const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: isOnlyOrderlineMode
          ? BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
            )
          : null,
      child: Column(
        mainAxisSize: isOnlyOrderlineMode ? MainAxisSize.min : MainAxisSize.max,
        children: [
          if (enableMultiTabsOrder && isOnlyOrderlineMode) ...[
            OrderTabsBar(
              isDarkMode: isDarkMode,
              onTabSelected: (tab) {
                try {
                  final tabsController = ref.read(orderTabsControllerProvider);
                  // Use controller's switchToTab() method - handles everything automatically:
                  // 1. Saves current tab state (auto-save)
                  // 2. Switches active tab
                  // 3. Restores target tab state (or creates empty state)
                  // 4. Updates Riverpod state
                  final result = tabsController.switchToTab(tab.id);
                  // State is automatically updated by controller
                  // Component will rebuild via Riverpod watch
                  debugPrint(
                      'Switched to tab: ${result.targetTab.label}, restored: ${result.wasRestored}');
                } catch (e) {
                  debugPrint('Error switching tab: $e');
                  onTabSwitchError?.call(e.toString());
                }
              },
              onRequestCloseTab: (tab) async {
                try {
                  final tabsController = ref.read(orderTabsControllerProvider);

                  // If tab has no backend order, use simple closeTab
                  if (tab.orderId == null) {
                    tabsController.closeTab(tab.id);
                    // If this was the active tab, switch to another tab
                    final newActive = tabsController.activeTab;
                    if (newActive != null && newActive.id != tab.id) {
                      tabsController.switchToTab(newActive.id);
                    }
                    return;
                  }

                  // Tab has backend order: delegate to parent if provided (dialog + cancel API + close)
                  if (onRequestCloseTab != null) {
                    await onRequestCloseTab!(tab);
                    return;
                  }

                  // Fallback: show dialog if provided, then close tab (no cancel API)
                  bool shouldClose = true;
                  if (onShowCloseTabDialog != null) {
                    shouldClose =
                        await onShowCloseTabDialog!(tab.id, tab.orderNo);
                  }
                  if (shouldClose) {
                    tabsController.closeTab(tab.id);
                    final newActive = tabsController.activeTab;
                    if (newActive != null && newActive.id != tab.id) {
                      tabsController.switchToTab(newActive.id);
                    }
                  }
                } catch (e) {
                  debugPrint('Error closing tab: $e');
                  onTabSwitchError?.call(e.toString());
                }
              },
              onRequestNewTab: () async {
                try {
                  final tabsController = ref.read(orderTabsControllerProvider);

                  if (onCreateOrderForNewTab != null) {
                    // Parent creates backend order and adds the tab via createNewTab()
                    // (registerBackendNewOrderTab). Do NOT call addNewUiTab() or we get two tabs.
                    final newOrderId = await onCreateOrderForNewTab!();
                    if (newOrderId != null) {
                      // Tab already added and active; parent updated state. Nothing else to do.
                      return;
                    }
                    // Creation failed; don't add a tab
                    return;
                  }

                  // No callback: add a UI-only tab and switch to it
                  tabsController.saveActiveTabOrderState();
                  tabsController.addNewUiTab();
                  final newTabs = tabsController.tabs;
                  if (newTabs.isNotEmpty) {
                    final newTab = newTabs.last;
                    tabsController.switchToTab(newTab.id);
                  }
                } catch (e) {
                  debugPrint('Error creating new tab: $e');
                  onTabSwitchError?.call(e.toString());
                }
              },
            ),
            const SizedBox(height: 4),
          ],
          _buildOrderLinesHeader(
              context,
              ref,
              selectedOrderLine,
              selectedGuestIndex,
              effectivePosOrderLines,
              effectivePaymentVisible,
              effectiveTotalOrder),
          if (!isOnlyOrderlineMode)
            Row(
              children: [
                Expanded(
                  child: Divider(
                      color: Theme.of(context)
                          .colorScheme
                          .outline
                          .withValues(alpha: 0.5),
                      thickness: 1),
                ),
              ],
            ),
          _buildColumnHeaders(context, effectivePosOrderLines),
          _buildOrderLinesList(
              context,
              ref,
              selectedGuestIndex,
              effectiveSplitLists,
              effectivePosOrderLines,
              controller,
              enableMultiTabsOrder),
          if (effectiveSelectedSurcharges.isNotEmpty)
            _buildSurchargesList(context, effectiveSelectedSurcharges),
          // The "Current Order" header above already shows order no/status, so
          // hide them here to avoid duplicating that info in the panel.
          _buildSummarySection(context, ref, effectiveTotalOrder,
              effectiveSubTotal, effectiveTotalTax,
              showOrderInfo: false),
          _buildKeyboardControls(context, ref, controller),
          if (ref.watch(inlineNumpadTabProvider) != null)
            _buildInlineNumpadSurcharge(
                context, ref, controller, ref.watch(inlineNumpadTabProvider)!),
          Padding(
            padding: EdgeInsets.only(top: 4.0),
            child: _buildBarcodeRow(context, ref, controller),
          ),
          _buildPayPrintButtonsRow(
              context,
              ref,
              controller,
              effectiveIsLoadingFastCashPayment,
              effectiveIsLoadingFastCreditCardPayment,
              effectiveIsLoadingFastOnAccountPayment),
        ],
      ),
    );
  }

  /// Read-only view used when payment is visible. Reuses the same header,
  /// column headers, adaptive order-line card, and summary section as the
  /// order-building view so create and pay stay visually consistent.
  Widget _buildPaymentModeView(
    BuildContext context,
    WidgetRef ref,
    Map<String, List<OrderLine>> effectiveSplitLists,
    List<OrderLine> effectivePosOrderLines,
    double effectiveTotalOrder,
    double effectiveSubTotal,
    double effectiveTotalTax,
  ) {
    return Container(
      // Keep the header tight to the top but give the sides and the docked
      // Pay/Exact-amount bar breathing room from the window edges.
      padding: const EdgeInsets.fromLTRB(
          kPaddingSmall, 4, kPaddingSmall, kPaddingSmall),
      decoration: const BoxDecoration(),
      child: Column(
        mainAxisSize: MainAxisSize.max,
        children: [
          // Shared "Current Order" header — identical to the order-building
          // view for visual consistency. In payment mode it hides the
          // Hold/Recall/Split actions and swaps "+ New Order" for "Cancel".
          _buildOrderLinesHeader(
            context,
            ref,
            ref.watch(selectedOrderLineProvider),
            ref.watch(selectedGuestIndexProvider),
            effectivePosOrderLines,
            true,
            effectiveTotalOrder,
          ),
          _buildColumnHeaders(context, effectivePosOrderLines),
          // Order lines rendered with the SAME adaptive card used while
          // building the order, but read-only (no qty/void/info controls).
          Expanded(
            child: _buildPaymentModeOrderLinesList(
              context,
              ref,
              effectiveSplitLists,
              effectivePosOrderLines,
            ),
          ),
          const SizedBox(height: 2),
          // Summary row (subtotal, tax, total) – reuse existing helper
          _buildSummarySection(
            context,
            ref,
            effectiveTotalOrder,
            effectiveSubTotal,
            effectiveTotalTax,
          ),
          if (!isMobile && selectedAppType != AppType.Waiter) ...[
            const SizedBox(height: 6),
            _buildDockedPaymentActions(context, ref),
          ],
        ],
      ),
    );
  }

  Widget _buildDockedPaymentActions(BuildContext context, WidgetRef ref) {
    final processing = ref.watch(paymentPanelProcessingProvider);
    Future<void> _dispatchPanelAction(PaymentPanelAction action) async {
      ref.read(paymentPanelActionRequestProvider.notifier).state =
          PaymentPanelActionRequest(
        action: action,
        id: DateTime.now().microsecondsSinceEpoch,
      );
    }

    return Container(
      padding: EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Theme.of(context)
            .colorScheme
            .surfaceContainerHighest
            .withValues(alpha: 0.9),
        borderRadius: appSurfaceRadius,
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 48,
              child: CustomButton(
                color: Theme.of(context).brightness == Brightness.dark
                    ? kBlackColor
                    : kWhiteColor,
                borderColor: kGreyColor.withValues(alpha: 0.6),
                padding: 0,
                onTap: () => _dispatchPanelAction(PaymentPanelAction.clear),
                widget: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.backspace_outlined,
                      size: 18,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                    sizedBoxWidth(6),
                    Flexible(
                      child: LocaleText(
                        "clear",
                        style:
                            textNormalStyle.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          sizedBoxWidth(10),
          Expanded(
            child: SizedBox(
              height: 48,
              child: CustomButton(
                color: Theme.of(context).brightness == Brightness.dark
                    ? kBlackColor
                    : kWhiteColor,
                borderColor: kGreyColor.withValues(alpha: 0.6),
                padding: 0,
                onTap: () =>
                    _dispatchPanelAction(PaymentPanelAction.exactAmount),
                widget: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.price_check_rounded,
                      size: 18,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                    sizedBoxWidth(6),
                    Flexible(
                      child: LocaleText(
                        "exact_amount",
                        style:
                            textNormalStyle.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          sizedBoxWidth(10),
          Expanded(
            child: SizedBox(
              height: 48,
              child: CustomButton(
                color: kPayGreenColor,
                borderColor: kPayGreenColor,
                padding: 0,
                onTap: processing
                    ? () {}
                    : () => _dispatchPanelAction(PaymentPanelAction.pay),
                widget: processing
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(kWhiteColor),
                        ),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.check_circle_outline,
                              size: 18, color: kWhiteColor),
                          sizedBoxWidth(6),
                          LocaleText(
                            "pay",
                            style: textNormalStyle.copyWith(
                              color: kWhiteColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the order lines list for payment mode using note-like cards.
  Widget _buildPaymentModeOrderLinesList(
    BuildContext context,
    WidgetRef ref,
    Map<String, List<OrderLine>> effectiveSplitLists,
    List<OrderLine> effectivePosOrderLines,
  ) {
    final splitItemCount = effectiveSplitLists.values
        .fold<int>(0, (sum, list) => sum + list.length);

    if (splitItemCount == 0 && effectivePosOrderLines.isEmpty) {
      return Center(
        child: Text(
          Locales.string(context, "no_items_in_order"),
          style: TextStyle(
            fontSize: 14,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }

    if (splitItemCount == 0) {
      return Scrollbar(
        controller: orderLinesScrollController,
        thumbVisibility: true,
        child: ListView.builder(
          controller: orderLinesScrollController,
          padding: EdgeInsets.symmetric(vertical: 2),
          itemCount: effectivePosOrderLines.length,
          itemBuilder: (context, index) {
            final orderLine = effectivePosOrderLines[index];
            final guestKey = orderLine.customerSplit ?? "Guest-1";
            return _buildOrderLineCard(
              context,
              ref,
              orderLine,
              guestKey,
              index,
              readOnly: true,
            );
          },
        ),
      );
    }

    final hasMultipleGuests = effectiveSplitLists.length > 1;

    return Scrollbar(
      controller: orderLinesScrollController,
      thumbVisibility: true,
      child: ListView.builder(
        controller: orderLinesScrollController,
        padding: EdgeInsets.symmetric(vertical: 2),
        itemCount: effectiveSplitLists.length,
        itemBuilder: (context, index) {
          final guestKey = effectiveSplitLists.keys.elementAt(index);
          final guestOrderLines = effectiveSplitLists[guestKey] ?? [];

          if (guestOrderLines.isEmpty) {
            return const SizedBox.shrink();
          }

          return Padding(
            padding: EdgeInsets.only(bottom: 3.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (hasMultipleGuests)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4.0),
                    child: _buildGuestChip(
                      context,
                      label: guestKey,
                      isSelected: true,
                    ),
                  ),
                if (hasMultipleGuests) sizedBoxHeight(2),
                ...guestOrderLines.asMap().entries.map(
                      (entry) => _buildOrderLineCard(
                        context,
                        ref,
                        entry.value,
                        guestKey,
                        entry.key,
                        readOnly: true,
                      ),
                    ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildOrderLinesHeader(
    BuildContext context,
    WidgetRef ref,
    OrderLine? selectedOrderLine,
    int selectedGuestIndex,
    List<OrderLine> effectivePosOrderLines,
    bool effectivePaymentVisible,
    double effectiveTotalOrder,
  ) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final itemCount = effectivePosOrderLines.length;

    // Build subtitle: "Order #574 · 1 item · Dine in"
    final parts = <String>[];
    if (orderNo != null && orderNo!.isNotEmpty) parts.add('Order #$orderNo');
    if (itemCount > 0) {
      parts.add('$itemCount ${itemCount == 1 ? 'item' : 'items'}');
    }
    if (orderStatusLabel != null && orderStatusLabel!.isNotEmpty) {
      parts.add(orderStatusLabel!);
    }
    final subtitle = parts.join(' · ');

    return Container(
      decoration: const BoxDecoration(
          // Removed cardColor to avoid the "outer container" look
          ),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── "Current Order" header row ────────────────────────────────
          Row(
            children: [
              // Cart icon badge
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: cs.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.shopping_cart_outlined,
                  color: theme.brightness == Brightness.dark
                      ? kWhiteColor
                      : kBlackColor,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              // Title + subtitle
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      Locales.string(context, 'current_order'),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                        fontSize: 14,
                      ),
                    ),
                    if (subtitle.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              // Trailing action: "Cancel order" during payment review,
              // "+ New Order" while building the order. One shared header,
              // two contexts — keeps create/pay visually consistent.
              if (effectivePaymentVisible && !isMobile && onCancelOrder != null)
                SizedBox(
                  height: 36,
                  child: CustomButton(
                    width: 120,
                    color: kRedColor.withValues(alpha: 0.10),
                    borderColor: kRedColor.withValues(alpha: 0.5),
                    padding: 6,
                    onTap: () => onCancelOrder!.call(),
                    widget: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.close_rounded,
                            size: 16, color: kRedColor),
                        const SizedBox(width: 4),
                        LocaleText(
                          "cancel",
                          style: textNormalStyle.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: kRedColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else if (!effectivePaymentVisible &&
                  onCreateOrderForNewTab != null)
                Material(
                  color: kPrimaryColor,
                  borderRadius: BorderRadius.circular(8),
                  clipBehavior: Clip.antiAlias,
                  elevation: 1.5,
                  shadowColor: kPrimaryColor.withValues(alpha: 0.5),
                  child: InkWell(
                    onTap: () async {
                      await onCreateOrderForNewTab!();
                    },
                    child: const Padding(
                      padding: EdgeInsets.symmetric(
                          horizontal: 16, vertical: 11),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.add_circle_outline,
                            size: 20,
                            color: kWhiteColor,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'New Order',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: kWhiteColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
          // ── Action buttons (Hold / Recall / Split) ───────────────────
          if (!effectivePaymentVisible) ...[
            const SizedBox(height: 10),
            _buildActionButtonsInline(
                context, ref, effectivePosOrderLines, effectiveTotalOrder),
          ],
        ],
      ),
    );
  }

  Widget _buildActionButtonsInline(BuildContext context, WidgetRef ref,
      List<OrderLine> effectivePosOrderLines, double effectiveTotalOrder) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 400;

    final activeTab = ref.watch(multiOrderStateNotifierProvider).activeTab;
    final isOnHold = activeTab != null &&
        (activeTab.orderStatusId == 17 ||
            activeTab.status == OrderTabStatus.held);
    final String holdLabel = isOnHold ? "unhold_order" : "hold_order";
    final String holdFallback = isOnHold ? "Unhold Order" : "Hold Order";

    // Collect all buttons
    final List<Widget> buttons = [];

    if (getLocalAdministrationByName(
            showHoldOrderButtonKey)?["administrationValue"] ==
        "true") {
      buttons.add(
        _buildOrderLineHeaderButtons(
          context: context,
          label: holdLabel,
          fallback: holdFallback,
          onTap: onHoldOrder == null ? null : () => onHoldOrder!.call(),
          color: kGreyColor,
          isSmallScreen: isSmallScreen,
          tooltip: tr(context, holdLabel, fallback: holdFallback),
        ),
      );
    }
    buttons.add(
      _buildOrderLineHeaderButtons(
        context: context,
        label: "recall_order",
        onTap: onRecallOrder,
        color: kGreyColor,
        isSmallScreen: isSmallScreen,
        tooltip: Locales.string(context, "recall_order"),
      ),
    );
    if (getLocalAdministrationByName(
            buttonSplitGuestOrderKey)?["administrationValue"] ==
        "true") {
      buttons.add(
        _buildOrderLineHeaderButtons(
          context: context,
          label: "split_order",
          onTap: onSplitOrder,
          color: kGreyColor,
          isSmallScreen: isSmallScreen,
          tooltip: Locales.string(context, "split_order"),
        ),
      );
    }
    if (effectivePosOrderLines.isNotEmpty) {
      buttons.add(
        _buildOrderLineHeaderButtons(
          context: context,
          label: "void_orderline",
          // Destructive: confirm before voiding the selected line.
          onTap: () {
            final selected = ref.read(selectedOrderLineProvider);
            if (selected == null) return;
            showCupertinoDialog(
              barrierDismissible: true,
              context: context,
              builder: (_) => SimpleCupertinoDialog(
                alertText: "Remove item?",
                contentText:
                    "Are you sure you want to remove this item from the order?",
                yesPressed: () {
                  Navigator.pop(context);
                  onVoidOrderLine?.call(selected);
                },
                noPressed: () => Navigator.pop(context),
              ),
            );
          },
          color: kGreyColor,
          isSmallScreen: isSmallScreen,
          tooltip: Locales.string(context, "void_orderline"),
        ),
      );
    }
    if (effectivePosOrderLines.isNotEmpty && isOnlyOrderlineMode) {
      buttons.add(
        Container(
          margin: EdgeInsets.only(left: isSmallScreen ? 4 : 8),
          padding: EdgeInsets.symmetric(
            horizontal: isSmallScreen ? 6 : 8,
            vertical: isSmallScreen ? 4 : 6,
          ),
          decoration: BoxDecoration(
            color: kBlackColor.withValues(alpha: 0.1),
            borderRadius: appButtonRadius,
          ),
          child: Text(
            Utils.formatPrice(effectiveTotalOrder),
            style: TextStyle(
              fontSize: isSmallScreen ? 12 : 13,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final List<Widget> rowChildren = [];
        for (int i = 0; i < buttons.length; i++) {
          rowChildren.add(
            Expanded(
              child: SizedBox(
                height: 40.0,
                child: buttons[i],
              ),
            ),
          );
          if (i < buttons.length - 1) rowChildren.add(const SizedBox(width: 8));
        }
        return Row(
          mainAxisSize: MainAxisSize.max,
          children: rowChildren,
        );
      },
    );
  }

  Widget _buildOrderLineHeaderButtons({
    required BuildContext context,
    required String label,
    required VoidCallback? onTap,
    required Color color,
    bool isSmallScreen = false,
    String? tooltip,
    String? fallback,
  }) {
    // Disable (dim, no splash) when no handler is wired instead of a silent no-op.
    final bool enabled = onTap != null;
    final foregroundColor = Theme.of(context).brightness == Brightness.dark
        ? kWhiteColor
        : kBlackColor.withValues(alpha: 0.87);

    final button = Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Opacity(
          opacity: enabled ? 1 : 0.4,
          child: Ink(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: Theme.of(context)
                    .colorScheme
                    .outline
                    .withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: Container(
              alignment: Alignment.center,
              padding: EdgeInsets.symmetric(horizontal: isSmallScreen ? 4 : 6),
              child: Text(
                tr(context, label, fallback: fallback),
                style: TextStyle(
                  color: foregroundColor,
                  fontWeight: FontWeight.w600,
                  fontSize: isSmallScreen ? 11 : 12,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
      ),
    );
    if (tooltip != null && tooltip.isNotEmpty) {
      return Tooltip(message: tooltip, child: button);
    }
    return button;
  }

  Widget _buildOrderLinesList(
    BuildContext context,
    WidgetRef ref,
    int selectedGuestIndex,
    Map<String, List<OrderLine>> effectiveSplitLists,
    List<OrderLine> effectivePosOrderLines,
    OrderLineController? controller,
    bool enableMultiTabsOrder,
  ) {
    // Use the effectivePosOrderLines passed from main build method (already calculated with correct logic)

    // Get active tab ID to make keys unique across tabs
    String? activeTabId;
    if (enableMultiTabsOrder) {
      try {
        activeTabId = ref.read(orderTabsControllerProvider).activeTabId;
      } catch (_) {
        // Ignore if tabs not available
      }
    }

    // Wrap entire order lines area with DragTarget for products
    // Expanded must be OUTSIDE DragTarget, not inside its builder
    final selectedOrderLine = ref.watch(selectedOrderLineProvider);

    final splitItemCount = effectiveSplitLists.values
        .fold<int>(0, (sum, list) => sum + list.length);
    final useDirectList = effectiveSplitLists.isEmpty || splitItemCount == 0;

    return Expanded(
      flex: isOnlyOrderlineMode ? 1 : 2,
      child: DragTarget<DragPayload>(
        onWillAcceptWithDetails: (data) {
          if (!dragDropEnabled) return false;
          if (data.data is DragPayloadProduct) return true;
          if (data.data is DragPayloadModifier) {
            if (selectedOrderLine != null) return true;
            // Auto-select last order line (allow modifier of one item on another)
            if (effectivePosOrderLines.isNotEmpty) {
              final latest = effectivePosOrderLines.last;
              final idx = effectivePosOrderLines.length - 1;
              ref.read(selectedOrderLineProvider.notifier).state = latest;
              ref.read(selectedOrderLineIndexProvider.notifier).state = idx;
              return true;
            }
            return false;
          }
          return false;
        },
        onAcceptWithDetails: (data) async {
          if (!dragDropEnabled) return;
          if (data.data is DragPayloadProduct) {
            // Product was dropped - handle via onSelectProduct callback
            if (onSelectProduct != null) {
              try {
                onSelectProduct!((data.data as DragPayloadProduct).product,
                    fromDrag: true);
                if (animationsEnabled) {
                  HapticFeedback.mediumImpact();
                }
                _scrollOrderLinesToEnd();
              } catch (e) {
                log('Error in onSelectProduct: $e');
              }
            }
          } else if (data.data is DragPayloadModifier) {
            final payload = data.data as DragPayloadModifier;
            OrderLine? targetLine = ref.read(selectedOrderLineProvider);
            if (targetLine == null && effectivePosOrderLines.isNotEmpty) {
              targetLine = effectivePosOrderLines.last;
            }
            if (targetLine != null && onAddModifier != null) {
              try {
                await onAddModifier!(targetLine, payload.modifier);
                if (animationsEnabled) {
                  HapticFeedback.mediumImpact();
                }
                _scrollOrderLinesToEnd();
                // Auto-select order line that received modifier (like last added item)
                final idx = effectivePosOrderLines.indexOf(targetLine);
                ref.read(selectedOrderLineProvider.notifier).state = targetLine;
                ref.read(selectedOrderLineIndexProvider.notifier).state =
                    idx >= 0 ? idx : 0;
              } catch (e) {
                log('Error applying modifier: $e');
              }
            }
          }
        },
        builder: (BuildContext context, List<DragPayload?> candidateData,
            List<dynamic> rejectedData) {
          // Check if dragging a product (not an order line) over this drop zone OR if drag has started
          final isDraggingOverDropZone = candidateData.isNotEmpty &&
              candidateData
                  .any((data) => data != null && data is DragPayloadProduct);
          // Also check global drag state (shows overlay when drag starts, not just when over drop zone)
          final isDraggingProduct =
              ref.watch(isDraggingProductProvider) || isDraggingOverDropZone;
          // Modifier drag: distinct orange hover highlight
          final isDraggingModifier = candidateData.isNotEmpty &&
              candidateData
                  .any((data) => data != null && data is DragPayloadModifier);
          final kModifierDragHighlight =
              kOrangeColor; // theme token (Amber 500)

          if (effectivePosOrderLines.isEmpty) {
            return Stack(
              children: [
                // Fill the entire space so DragTarget can detect drops
                Positioned.fill(
                  child: Container(
                    margin: EdgeInsets.symmetric(vertical: 40),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ExcludeSemantics(
                          child: Icon(
                            Icons.shopping_cart_outlined,
                            size: 64,
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          Locales.string(context, "no_items_in_order"),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 6),
                        // Tell the cashier what to do next instead of a dead-end.
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 24),
                          child: Text(
                            Locales.string(
                                context, "scan_a_barcode_or_choose_a_product"),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Animated background shade when dragging
                if (isDraggingProduct || isDraggingModifier)
                  Positioned.fill(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                      decoration: BoxDecoration(
                        color: (isDraggingModifier
                                ? kModifierDragHighlight
                                : kBlackColor)
                            .withValues(alpha: 0.15),
                      ),
                    ),
                  ),
                // Overlay cart indicator - centered on top of all content with responsive sizing
                if (isDraggingProduct)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Center(
                        child: _buildDropHintOverlay(
                          context,
                          isDraggingProduct,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          }

          final showDragHighlight =
              (isDraggingProduct || isDraggingModifier) && dragDropEnabled;
          final highlightColor = isDraggingModifier
              ? kModifierDragHighlight
              : Theme.of(context).colorScheme.inverseSurface;

          return AnimatedContainer(
            duration: animationsEnabled
                ? const Duration(milliseconds: 200)
                : Duration.zero,
            curve: Curves.easeInOut,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6),
              border: showDragHighlight
                  ? Border.all(color: highlightColor, width: 1.2)
                  : null,
              boxShadow: showDragHighlight
                  ? [
                      BoxShadow(
                        color: highlightColor.withValues(alpha: 0.18),
                        blurRadius: 14,
                        spreadRadius: 2,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            child: Stack(
              children: [
                // Animated background shade when dragging
                if (isDraggingProduct || isDraggingModifier)
                  Positioned.fill(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                      decoration: BoxDecoration(
                        color: (isDraggingModifier
                                ? kModifierDragHighlight
                                : kBlackColor)
                            .withValues(alpha: 0.15),
                      ),
                    ),
                  ),
                // Main scrollable content
                Scrollbar(
                  controller: orderLinesScrollController,
                  thumbVisibility: true,
                  child: useDirectList
                      ? ListView.builder(
                          key: PageStorageKey(
                              'order_lines_direct_${activeTabId ?? 'no-tab'}'),
                          controller: orderLinesScrollController,
                          physics: const ClampingScrollPhysics(),
                          itemCount: effectivePosOrderLines.length,
                          itemBuilder: (context, index) {
                            final orderLine = effectivePosOrderLines[index];
                            final guestKey =
                                orderLine.customerSplit ?? "Guest-1";
                            return _buildOrderLineCard(
                              context,
                              ref,
                              orderLine,
                              guestKey,
                              index,
                            );
                          },
                        )
                      : ListView.builder(
                          key: PageStorageKey(
                              'order_lines_${activeTabId ?? 'no-tab'}'),
                          controller: orderLinesScrollController,
                          physics: const ClampingScrollPhysics(),
                          itemCount: effectiveSplitLists.length,
                          itemBuilder: (context, index) {
                            String guestKey =
                                effectiveSplitLists.keys.elementAt(index);
                            List<OrderLine> guestOrderLines =
                                effectiveSplitLists[guestKey] ?? [];

                            return _buildGuestGroup(
                              context,
                              ref,
                              guestKey,
                              guestOrderLines,
                              index,
                              selectedGuestIndex,
                              effectiveSplitLists,
                              effectivePosOrderLines,
                              activeTabId,
                            );
                          },
                        ),
                ),
                // Overlay cart indicator - centered on top of all content with beautiful animation
                if (isDraggingProduct)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Center(
                        child: _buildDropHintOverlay(
                          context,
                          isDraggingProduct,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildGuestGroup(
    BuildContext context,
    WidgetRef ref,
    String guestKey,
    List<OrderLine> guestOrderLines,
    int index,
    int selectedGuestIndex,
    Map<String, List<OrderLine>> effectiveSplitLists,
    List<OrderLine> effectivePosOrderLines,
    String? activeTabId,
  ) {
    return _AnimatedGuestGroup(
      guestKey: guestKey,
      guestOrderLines: guestOrderLines,
      index: index,
      selectedGuestIndex: selectedGuestIndex,
      hasMultipleGuests:
          effectiveSplitLists.length > 1 && effectivePosOrderLines.isNotEmpty,
      activeTabId: activeTabId,
      animationsEnabled: animationsEnabled,
      dragDropEnabled: dragDropEnabled,
      onDropPayload: (payload) {
        if (payload is DragPayloadOrderLine) {
          ref.read(posOrderStateNotifierProvider.notifier).handleDrop(
                orderLine: payload.orderLine,
                fromGuestKey: payload.fromGuestId,
                toGuestKey: guestKey,
              );
          onCalculateTotals?.call();
          if (animationsEnabled) {
            HapticFeedback.mediumImpact();
          }
          return;
        }
        if (payload is DragPayloadProduct && dragDropEnabled) {
          if (onSelectProduct != null) {
            try {
              ref.read(selectedGuestIndexProvider.notifier).state = index;
              onSelectProduct!(payload.product, fromDrag: true);
              if (animationsEnabled) {
                HapticFeedback.mediumImpact();
              }
            } catch (e) {
              log('Error in onSelectProduct: $e');
            }
          }
        }
      },
      onGuestSelected: () {
        ref.read(selectedGuestIndexProvider.notifier).state = index;
      },
      buildOrderLineCard: (orderLine, lineIndex) =>
          _buildOrderLineCard(context, ref, orderLine, guestKey, index),
    );
  }

  Widget _buildOrderLineCard(
    BuildContext context,
    WidgetRef ref,
    OrderLine orderLine,
    String guestKey,
    int index, {
    /// When true (payment review), the card is rendered without editing
    /// affordances: no ± quantity, no info button, no void/remove, no
    /// selection tap or long-press bottom sheet.
    bool readOnly = false,
  }) {
    final selectedOrderLine = ref.watch(selectedOrderLineProvider);
    final isSelected = _isOrderLineSelected(selectedOrderLine, orderLine);
    final updatingOrderLineIds = ref.watch(updatingOrderLineIdsProvider);
    final orderLineId = orderLine.orderLineId ?? '';
    final isUpdating = updatingOrderLineIds.contains(orderLineId);

    // Get controller (use provided or from provider)
    final effectiveController =
        this.controller ?? ref.watch(orderLineControllerProvider);

    // Only show quantity controls if order has an orderId (existing order being
    // updated) and we are not in read-only (payment) mode.
    final showQuantityControls = !readOnly &&
        orderLine.orderId != null &&
        effectiveController != null;

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final orderLineContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        OrderLineCard(
          orderLine: orderLine,
          embedded: true,
          columnTableTrailingWidth:
              OrderLineColumnLayout.trailingQtyAndInfoWidth,
          onProductInfoTap: (!readOnly && orderLine.hasProductCatalogReference)
              ? () {
                  // Prefer parent lookup logic via `onBarcodeInfo(null)` because
                  // it uses the same filtered lists the POS uses for the item
                  // card dialog (so both dialogs show identical fields).
                  if (onBarcodeInfo != null) {
                    ref.read(selectedOrderLineProvider.notifier).state =
                        orderLine;
                    // Keep index in sync for callbacks that depend on it.
                    ref.read(selectedOrderLineIndexProvider.notifier).state =
                        index;
                    onBarcodeInfo!(null);
                    return;
                  }

                  // Fallback: use global `items` if parent callback isn't provided.
                  final targetId = orderLine.itemId?.toString().trim();
                  Map<String, dynamic>? found;
                  if (targetId != null && targetId != nullId) {
                    for (final e in items) {
                      if (e is Map) {
                        final itemIdVal =
                            (e["item_id"] ?? e["id"])?.toString().trim() ?? '';
                        if (itemIdVal == targetId) {
                          found = Map<String, dynamic>.from(e);
                          break;
                        }
                      }
                    }
                  }

                  final infoItem = found ?? orderLine.toProductInfoItemMap();
                  showProductInfoDialog(
                    context,
                    infoItem,
                    appType: selectedAppType,
                  );
                }
              : null,
          color: isSelected ? kPrimaryColor : null,
          accentColor: kPrimaryColor,
          onQuantityIncrease: showQuantityControls
              ? () => _handleQuantityChange(
                    context,
                    ref,
                    effectiveController,
                    orderLine,
                    isIncrease: true,
                  )
              : null,
          onQuantityDecrease: showQuantityControls
              ? () => _handleQuantityChange(
                    context,
                    ref,
                    effectiveController,
                    orderLine,
                    isIncrease: false,
                  )
              : null,
          onRemoveOrderLine: (!readOnly && onVoidOrderLine != null)
              ? () => onVoidOrderLine!(orderLine)
              : null,
          isUpdating: isUpdating,
        ),
        if (!readOnly &&
            isSelected &&
            showModifiersDoneButton &&
            onModifiersDone != null)
          Padding(
            padding: EdgeInsets.fromLTRB(
              isOnlyOrderlineMode ? 8 : 12,
              6,
              isOnlyOrderlineMode ? 8 : 12,
              4,
            ),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onModifiersDone,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 2,
                ),
                child: LocaleText(
                  'done',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
                ),
              ),
            ),
          ),
        if (orderLine.matrix != null) _buildMatrixInfo(context, orderLine),
        if (orderLine.modifiers.isNotEmpty) ...[
          Divider(
            height: 1,
            thickness: 1,
            color: colorScheme.outline.withValues(alpha: 0.2),
          ),
          Container(
            color: isSelected
                ? colorScheme.primaryContainer.withValues(alpha: 0.35)
                : colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isSelected && !readOnly)
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      isOnlyOrderlineMode ? 8 : 12,
                      6,
                      isOnlyOrderlineMode ? 8 : 12,
                      0,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.tune_rounded,
                          size: 14,
                          color: kPrimaryColor,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          Locales.string(context, 'modifiers'),
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: kPrimaryColor,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ..._buildModifiers(context, ref, orderLine, readOnly: readOnly),
              ],
            ),
          ),
        ],
      ],
    );

    final decoratedCard = AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOut,
      margin: EdgeInsets.only(
        bottom: isOnlyOrderlineMode ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: isSelected
            ? Color.alphaBlend(
                kPrimaryColor.withValues(alpha: 0.06), colorScheme.surface)
            : colorScheme.surface,
        borderRadius: appSurfaceRadius,
        border: Border.all(
          color: isSelected
              ? kPrimaryColor
              : colorScheme.outline.withValues(alpha: 0.2),
          width: isSelected ? 1.5 : 1,
        ),
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: kPrimaryColor.withValues(alpha: 0.18),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: appSurfaceRadius,
        child: orderLineContent,
      ),
    );

    // Read-only (payment review): same card, but without selection,
    // long-press bottom sheet, or any editing affordances.
    if (readOnly) return decoratedCard;

    return GestureDetector(
      onTap: () {
        if (infoModeEnabled && onBarcodeInfo != null) {
          // In info mode, reuse onBarcodeInfo(null) to show info
          // for the currently tapped order line's item.
          ref.read(selectedOrderLineProvider.notifier).state = orderLine;
          ref.read(selectedOrderLineIndexProvider.notifier).state = index;
          onBarcodeInfo!(null);
          return;
        }

        ref.read(selectedOrderLineProvider.notifier).state = orderLine;
        ref.read(selectedOrderLineIndexProvider.notifier).state = index;
        if (txtKeyboardInput != null) {
          try {
            final vals = List<bool>.from(ref.read(numPadToggleValuesProvider));
            if (vals.isNotEmpty && vals[0]) {
              txtKeyboardInput!.text = orderLine.quantity == null
                  ? '0'
                  : (orderLine.quantity! == orderLine.quantity!.truncate()
                      ? orderLine.quantity!.toInt().toString()
                      : orderLine.quantity.toString());
            } else if (vals.length > 1 && vals[1]) {
              txtKeyboardInput!.text = orderLine.price == null
                  ? '0'
                  : (orderLine.price! == orderLine.price!.truncate()
                      ? orderLine.price!.toInt().toString()
                      : orderLine.price.toString());
            } else {
              txtKeyboardInput!.text = "";
            }
          } catch (_) {
            txtKeyboardInput!.text = "";
          }
        }
      },
      onLongPress: () {
        onShowItemBottomSheet(orderLine);
      },
      child: decoratedCard,
    );
  }

  Widget _buildDropHintOverlay(
    BuildContext context,
    bool isDragging,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth.clamp(220, 520);
        return TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: isDragging ? 1.0 : 0.0),
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) {
            final clampedValue = value.clamp(0.0, 1.0);
            return Transform.scale(
              scale: 0.92 + (clampedValue * 0.08),
              child: Opacity(
                opacity: clampedValue,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth.toDouble()),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                        horizontal: 20, vertical: kPaddingMedium),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          kBlackColor.withValues(alpha: 0.95),
                          kBlackColor.withValues(alpha: 0.9),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(6),
                      boxShadow: [
                        BoxShadow(
                          color: kBlackColor.withValues(alpha: 0.5),
                          blurRadius: 24,
                          spreadRadius: 4,
                          offset: const Offset(0, 8),
                        ),
                      ],
                      border: Border.all(
                        color: kWhiteColor.withValues(alpha: 0.25),
                        width: 2,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.shopping_cart_outlined,
                          color: kWhiteColor,
                          size: 28,
                        ),
                        const SizedBox(width: 12),
                        Flexible(
                          child: Text(
                            Locales.string(context, "drop_item_here_to_add"),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: kWhiteColor,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              height: 1.2,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _scrollOrderLinesToEnd() {
    if (!orderLinesScrollController.hasClients) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!orderLinesScrollController.hasClients) return;
      final target = orderLinesScrollController.position.maxScrollExtent;
      if (animationsEnabled) {
        orderLinesScrollController.animateTo(
          target,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
        );
      } else {
        orderLinesScrollController.jumpTo(target);
      }
    });
  }

  void _handleQuantityChange(BuildContext context, WidgetRef ref,
      OrderLineController controller, OrderLine orderLine,
      {required bool isIncrease}) {
    // Validate orderLineId
    if (orderLine.orderLineId == null || orderLine.orderLineId!.isEmpty) {
      return;
    }
    // Skip API when line is still pending (optimistic add not yet saved)
    if (orderLine.orderLineId!.startsWith('pending-')) {
      return;
    }

    final currentQuantity = orderLine.quantity ?? 0.0;
    final newQuantity = isIncrease
        ? currentQuantity + 1.0
        : (currentQuantity > 1.0 ? currentQuantity - 1.0 : 1.0);

    // Mark as updating
    final updatingIds =
        Set<String>.from(ref.read(updatingOrderLineIdsProvider));
    updatingIds.add(orderLine.orderLineId!);
    ref.read(updatingOrderLineIdsProvider.notifier).state = updatingIds;

    // Update quantity with optimistic UI
    controller
        .updateOrderLineQuantity(
      context: context,
      orderLine: orderLine,
      newQuantity: newQuantity,
      optimisticUpdate: true,
    )
        .then((_) {
      // Remove from updating set after a short delay to show loading indicator
      Future.delayed(const Duration(milliseconds: 100), () {
        if (context.mounted) {
          final currentUpdatingIds =
              Set<String>.from(ref.read(updatingOrderLineIdsProvider));
          currentUpdatingIds.remove(orderLine.orderLineId!);
          ref.read(updatingOrderLineIdsProvider.notifier).state =
              currentUpdatingIds;
        }
      });
    }).catchError((error) {
      // Remove from updating set on error
      if (context.mounted) {
        final currentUpdatingIds =
            Set<String>.from(ref.read(updatingOrderLineIdsProvider));
        currentUpdatingIds.remove(orderLine.orderLineId!);
        ref.read(updatingOrderLineIdsProvider.notifier).state =
            currentUpdatingIds;
      }
    });
  }

  Widget _buildMatrixInfo(BuildContext context, OrderLine orderLine) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      margin: EdgeInsets.only(left: 8, right: 8, top: 2, bottom: 2),
      padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 4),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
        borderRadius: appButtonRadius,
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline,
            size: 14,
            color: colorScheme.onSurface,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              orderLine.matrix?["matrix_atributes_name"] ?? "",
              style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 12,
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.w500,
                  ) ??
                  TextStyle(
                    fontSize: 12,
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildModifiers(
    BuildContext context,
    WidgetRef ref,
    OrderLine orderLine, {
    bool readOnly = false,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final modifierWidgets = <Widget>[];
    final list = orderLine.modifiers;
    for (int i = 0; i < list.length; i++) {
      final e = list[i];
      if (e == null) continue;

      modifierWidgets.add(
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isOnlyOrderlineMode ? 8 : 12,
            vertical: 8,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  e["name"] ?? e["product_name"] ?? "",
                  style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 13,
                        color: colorScheme.onSurface,
                      ) ??
                      TextStyle(
                        fontSize: 13,
                        color: colorScheme.onSurface,
                      ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if ((readOnly || showModifiersWithPrice) &&
                  getDisplayPriceForItem(Map<String, dynamic>.from(e)) != 0)
                Padding(
                  padding: EdgeInsets.only(right: 8.0),
                  child: Text(
                    "+${doFormat(getDisplayPriceForItem(Map<String, dynamic>.from(e)))}",
                    style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 13,
                          color: colorScheme.onSurfaceVariant,
                        ) ??
                        TextStyle(
                          fontSize: 13,
                          color: colorScheme.onSurfaceVariant,
                        ),
                  ),
                ),
              if (!readOnly && onRemoveModifier != null)
                Material(
                  color: kTransparentColor,
                  child: InkWell(
                    onTap: () async {
                      orderLine.modifiers.remove(e);
                      await onRemoveModifier!(
                        e["modifier_id"] ?? "",
                        orderLine.orderLineId ?? "",
                      );
                      onCalculateTotals?.call();
                    },
                    borderRadius: appButtonRadius,
                    child: Padding(
                      padding: EdgeInsets.all(4),
                      child: Icon(
                        Icons.close,
                        size: 18,
                        color: colorScheme.error,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
      if (i < list.length - 1) {
        modifierWidgets.add(
          Divider(
            height: 1,
            thickness: 1,
            indent: isOnlyOrderlineMode ? 8 : 12,
            endIndent: isOnlyOrderlineMode ? 8 : 12,
            color: colorScheme.outline.withValues(alpha: 0.15),
          ),
        );
      }
    }
    return modifierWidgets;
  }

  bool _isOrderLineSelected(OrderLine? selected, OrderLine line) {
    if (selected == null) return false;
    if (identical(selected, line)) return true;

    final selectedId = selected.orderLineId?.toString() ?? '';
    final currentId = line.orderLineId?.toString() ?? '';
    if (selectedId.isNotEmpty &&
        currentId.isNotEmpty &&
        selectedId == currentId) {
      return true;
    }

    // Pending lines can briefly share item/guest while ids are still saving.
    final selectedItemId = selected.itemId?.toString() ?? '';
    final currentItemId = line.itemId?.toString() ?? '';
    if (selectedItemId.isNotEmpty &&
        currentItemId.isNotEmpty &&
        selectedItemId == currentItemId &&
        selected.customerSplit == line.customerSplit &&
        selected.quantity == line.quantity) {
      return selectedId.isEmpty ||
          currentId.isEmpty ||
          selectedId == currentId;
    }

    return false;
  }

  Widget _buildColumnHeaders(
      BuildContext context, List<OrderLine> effectivePosOrderLines) {
    if (effectivePosOrderLines.isEmpty) return const SizedBox.shrink();

    return isOnlyOrderlineMode
        ? Container(
            margin: EdgeInsets.only(bottom: 2),
            padding: EdgeInsets.symmetric(horizontal: 5, vertical: 5),
            decoration: BoxDecoration(
              color: kBlackColor.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(5),
              border: Border.all(
                color: kWhiteColor.withValues(alpha: 0.75),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: OrderLineColumnLayout.flexProduct,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: LocaleText(
                      "product",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: kWhiteColor,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                ),
                Expanded(
                  flex: OrderLineColumnLayout.flexQty,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: LocaleText(
                      "qty",
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: kWhiteColor,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                ),
                Expanded(
                  flex: OrderLineColumnLayout.flexPrice,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: LocaleText(
                      "Price",
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: kWhiteColor,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                ),
                Expanded(
                  flex: OrderLineColumnLayout.flexTotal,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: LocaleText(
                      "Total",
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: kWhiteColor,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                ),
                OrderLineColumnLayout.tableHeaderTrailingBar(
                  showInfoColumn: true,
                ),
              ],
            ),
          )
        : Container(
            // Horizontal 7 (= row card's 1px border + 6px padding) so the
            // header columns line up pixel-perfect over the values below.
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 12),
            decoration: BoxDecoration(
              color: Theme.of(context)
                  .colorScheme
                  .surfaceContainerHighest
                  .withValues(alpha: 0.5),
              border: Border(
                bottom: BorderSide(
                  color: Theme.of(context)
                      .colorScheme
                      .outline
                      .withValues(alpha: 0.2),
                  width: 1,
                ),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: OrderLineColumnLayout.flexProduct,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: LocaleText(
                      "product",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        letterSpacing: 0.5,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                ),
                Expanded(
                  flex: OrderLineColumnLayout.flexQty,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: LocaleText(
                        "qty",
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          letterSpacing: 0.5,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: OrderLineColumnLayout.flexPrice,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: LocaleText(
                        "Price",
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          letterSpacing: 0.5,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: OrderLineColumnLayout.flexTotal,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: LocaleText(
                        "Total",
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          letterSpacing: 0.5,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ),
                ),
                OrderLineColumnLayout.tableHeaderTrailingBar(
                  showInfoColumn: true,
                ),
              ],
            ),
          );
  }

  Widget _buildSurchargesList(
      BuildContext context, List effectiveSelectedSurcharges) {
    if (effectiveSelectedSurcharges.isEmpty) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    double amountOf(dynamic raw) {
      if (raw is num) return raw.toDouble();
      return double.tryParse(raw?.toString() ?? '') ?? 0.0;
    }

    String nameOf(dynamic row) {
      if (row is! Map) return '';
      return row['name']?.toString().split(',').first.trim() ?? '';
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(0, 4, 0, 6),
      child: Container(
        decoration: BoxDecoration(
          // Match the neutral styling of the adjacent summary card so the
          // surcharges block blends with the rest of the order panel.
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark
                ? kWhiteColor.withValues(alpha: 0.05)
                : kGreyColor.withValues(alpha: 0.2),
            width: 1,
          ),
          color: isDark ? const Color(0xFF15151C) : kWhiteColor,
        ),
        padding: EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(Icons.stacked_line_chart_rounded,
                    size: 18,
                    color: isDark ? kWhiteColor : cs.onSurfaceVariant),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    Locales.string(context, 'surcharges'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: isDark ? kWhiteColor : cs.onSurface,
                          letterSpacing: 0.3,
                        ) ??
                        textNormalBlackStyle.copyWith(
                          fontWeight: FontWeight.w700,
                          color: isDark ? kWhiteColor : kBlackColor,
                          fontSize: 14,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: effectiveSelectedSurcharges.length,
              separatorBuilder: (_, __) => const SizedBox(height: 6),
              itemBuilder: (context, index) {
                final row = effectiveSelectedSurcharges[index];
                final name = nameOf(row);
                final amt = amountOf(row is Map ? row['amount'] : null);
                return Material(
                  color: Colors.transparent,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                        0, 6, onRemoveSurcharge != null ? 2 : 0, 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Text(
                            name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w500,
                                  color: isDark ? kWhiteColor : cs.onSurface,
                                ) ??
                                textNormalBlackStyle.copyWith(
                                  fontWeight: FontWeight.w500,
                                  color: isDark ? kWhiteColor : kBlackColor,
                                  fontSize: 14,
                                ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          Utils.formatPrice(amt),
                          style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: isDark ? kWhiteColor : cs.onSurface,
                              ) ??
                              textNormalBlackStyle.copyWith(
                                fontWeight: FontWeight.w700,
                                color: isDark ? kWhiteColor : kBlackColor,
                                fontSize: 14,
                              ),
                        ),
                        if (onRemoveSurcharge != null) ...[
                          const SizedBox(width: 6),
                          GestureDetector(
                            onTap: () =>
                                _confirmRemoveSurcharge(context, row, name),
                            child: Icon(
                              Icons.close_rounded,
                              size: 16,
                              color:
                                  isDark ? const Color(0xFFFF6B6B) : cs.error,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Asks the user to confirm removal of [surcharge] before invoking
  /// [onRemoveSurcharge]. No-op when no remove handler is wired up.
  Future<void> _confirmRemoveSurcharge(
      BuildContext context, dynamic surcharge, String name) async {
    final handler = onRemoveSurcharge;
    if (handler == null) return;

    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: Text(Locales.string(dialogContext, 'surcharge')),
        content: Padding(
          padding: EdgeInsets.only(top: 8),
          child: Text('${Locales.string(dialogContext, 'delete')} "$name"?'),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(Locales.string(dialogContext, 'no')),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(Locales.string(dialogContext, 'yes')),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await handler(surcharge);
    }
  }

  Widget _buildSummarySection(
      BuildContext context,
      WidgetRef ref,
      double effectiveTotalOrder,
      double effectiveSubTotal,
      double effectiveTotalTax,
      {bool showOrderInfo = true}) {
    final scheme = Theme.of(context).colorScheme;
    return isOnlyOrderlineMode
        ? Container(
            margin: EdgeInsets.only(top: 2),
            padding:
                EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 7),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(5),
              border: Border.all(
                color: scheme.outline.withValues(alpha: 0.35),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Order details (status + order no) beside subtotal when
                // provided. Hidden when the "Current Order" header already shows
                // this info (avoids duplicating order no/status in the panel).
                if (showOrderInfo && (orderStatusLabel != null || orderNo != null))
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (orderStatusLabel != null)
                          Text(
                            '${Locales.string(context, "status")}: $orderStatusLabel',
                            style: TextStyle(
                              fontSize: 13,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        if (orderNo != null) ...[
                          if (orderStatusLabel != null)
                            const SizedBox(height: 2),
                          Text(
                            '${Locales.string(context, "order no")}: $orderNo',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                // Subtotal
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        Locales.string(context, "subtotal"),
                        style: TextStyle(
                          fontSize: 13,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 3),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          Utils.formatPrice(effectiveSubTotal),
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Tax (if enabled)
                if (getLocalAdministrationByName(
                        showTaxKey)?["administrationValue"] ==
                    "true")
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          Locales.string(context, "tax"),
                          style: TextStyle(
                            fontSize: 13,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 3),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            Utils.formatPrice(effectiveTotalTax),
                            maxLines: 1,
                            softWrap: false,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: scheme.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                // Total
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        Locales.string(context, "total"),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 3),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          Utils.formatPrice(effectiveTotalOrder),
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: scheme.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          )
        : Container(
            decoration: BoxDecoration(
              color: isDarkMode ? const Color(0xFF15151C) : kWhiteColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDarkMode
                    ? kWhiteColor.withValues(alpha: 0.05)
                    : kGreyColor.withValues(alpha: 0.2),
              ),
            ),
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (showOrderInfo &&
                    (orderStatusLabel != null || orderNo != null))
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (orderStatusLabel != null)
                          Text(
                            '${Locales.string(context, "status")}: $orderStatusLabel',
                            style: textNormalBlackStyle.copyWith(
                                color: Theme.of(context).colorScheme.onSurface,
                                fontSize: 12),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        if (orderNo != null) ...[
                          if (orderStatusLabel != null)
                            const SizedBox(height: 1),
                          Text(
                            '${Locales.string(context, "order no")}: $orderNo',
                            style: textNormalBlackStyle.copyWith(
                                color: Theme.of(context).colorScheme.onSurface,
                                fontSize: 12,
                                fontWeight: FontWeight.w600),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                Expanded(
                  child: Column(
                    children: [
                      LocaleText(
                        "Subtotal",
                        style: textNormalBlackStyle.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                            fontSize: 12),
                      ),
                      Text("\$${doFormat(effectiveSubTotal)}",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).colorScheme.onSurface,
                          )),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      LocaleText(
                        "total",
                        style: textNormalBlackStyle.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        "\$${doFormat(effectiveTotalOrder)}",
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
                if (getLocalAdministrationByName(
                        showTaxKey)?["administrationValue"] ==
                    "true")
                  Expanded(
                    child: Column(
                      children: [
                        LocaleText(
                          "Tax",
                          style: textNormalBlackStyle.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          "\$${doFormat(effectiveTotalTax)}",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          );
  }

  Widget _buildKeyboardControls(
    BuildContext context,
    WidgetRef ref,
    OrderLineController? controller,
  ) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;
    final isMediumScreen = screenWidth >= 600 && screenWidth < 900;

    final effectivePaymentVisible = controller != null
        ? ref.watch(posOrderStateNotifierProvider).paymentVisible
        : (paymentVisible ?? false);

    // Collect all buttons that should be shown
    final List<Widget> buttons = [];
    if (effectivePaymentVisible) {
      return SizedBox.shrink();
    }

    // Fast-payment buttons settle the order, so they require at least one line.
    final orderLines = controller != null
        ? ref.watch(posOrderStateNotifierProvider).posOrderLines
        : (posOrderLines ?? []);
    final bool orderIsEmpty = orderLines.isEmpty;

    // Show Numpad Button
    if (selectedAppType == AppType.Retail ||
        selectedAppType == AppType.GroceryStore ||
        selectedAppType == AppType.Pharmacy ||
        (getLocalAdministrationByName(
                showNumpadEveryWhereKey)?["administrationValue"] ==
            "true")) {
      buttons.add(
        Flexible(
          child: _buildMaterialActionButton(
            context,
            icon: isOnlyOrderlineMode ? Icons.keyboard : null,
            label: Locales.string(
                context, isOnlyOrderlineMode ? "show_numpad" : "numpad"),
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            onTap: () {
              final current = ref.read(inlineNumpadTabProvider);
              ref.read(inlineNumpadTabProvider.notifier).state =
                  current == 0 ? null : 0;
            },
            isSmallScreen: isSmallScreen,
            isMediumScreen: isMediumScreen,
          ),
        ),
      );
    }

    // Add Surcharge Button
    if (getLocalAdministrationByName(
            showAddSurchargeButtonKey)?["administrationValue"] ==
        "true") {
      buttons.add(
        Flexible(
          child: _buildMaterialActionButton(
            context,
            icon: isOnlyOrderlineMode ? Icons.add_circle_outline : null,
            label: Locales.string(
                context, isOnlyOrderlineMode ? "add_surcharge" : "surcharge"),
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            onTap: () {
              if (getAllSurchargesForSheet != null) {
                final current = ref.read(inlineNumpadTabProvider);
                ref.read(inlineNumpadTabProvider.notifier).state =
                    current == 1 ? null : 1;
              } else {
                onAddSurcharge?.call();
              }
            },
            isSmallScreen: isSmallScreen,
            isMediumScreen: isMediumScreen,
            tooltip: Locales.string(context, 'surcharges'),
          ),
        ),
      );
    }

    // Generic Product Button (hidden when app type is Waiter)
    if (selectedAppType != AppType.Waiter) {
      buttons.add(
        Flexible(
          child: _buildMaterialActionButton(
            context,
            icon: isOnlyOrderlineMode ? Icons.inventory_2_outlined : null,
            label: Locales.string(context, "generic_product"),
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            onTap: onGenericProduct ?? () {},
            isSmallScreen: isSmallScreen,
            isMediumScreen: isMediumScreen,
            tooltip: Locales.string(context, 'generic_product'),
          ),
        ),
      );
    }

    // Fast payment buttons (show on all screens when not in payment mode)
    if (selectedAppType != AppType.Waiter) {
      // Fast Cash
      if (getLocalAdministrationByName(
              buttonFastPaymentCashKey)?["administrationValue"] ==
          "true") {
        buttons.add(
          Flexible(
            child: _buildFastPaymentButton(
              context,
              onTap: orderIsEmpty
                  ? () async => _showAddProductsFeedback(context)
                  : onFastCashPayment,
              isLoading: isLoadingFastCashPayment,
              dimmed: orderIsEmpty,
              icon: FaIcon(
                FontAwesomeIcons.moneyBills,
                size: isSmallScreen ? 16 : 20,
                color: Theme.of(context).colorScheme.onSurface,
              ),
              isSmallScreen: isSmallScreen,
              tooltip: Locales.string(context, 'tooltip_fast_payment_cash'),
            ),
          ),
        );
      }

      // Fast Credit Card
      if (getLocalAdministrationByName(
              buttonFastPaymentCreditCardKey)?["administrationValue"] ==
          "true") {
        buttons.add(
          Flexible(
            child: _buildFastPaymentButton(
              context,
              onTap: orderIsEmpty
                  ? () async => _showAddProductsFeedback(context)
                  : onFastCreditCardPayment,
              isLoading: isLoadingFastCreditCardPayment,
              dimmed: orderIsEmpty,
              icon: FaIcon(
                FontAwesomeIcons.creditCard,
                size: isSmallScreen ? 16 : 20,
                color: Theme.of(context).colorScheme.onSurface,
              ),
              isSmallScreen: isSmallScreen,
              tooltip:
                  Locales.string(context, 'tooltip_fast_payment_credit_card'),
            ),
          ),
        );
      }

      // Fast On Account
      if (getLocalAdministrationByName(
              buttonFastPaymentOnAccountKey)?["administrationValue"] ==
          "true") {
        buttons.add(
          Flexible(
            child: _buildFastPaymentButton(
              context,
              onTap: orderIsEmpty
                  ? () async => _showAddProductsFeedback(context)
                  : onFastOnAccountPayment,
              isLoading: isLoadingFastOnAccountPayment,
              dimmed: orderIsEmpty,
              icon: Icon(
                Icons.account_balance_wallet_rounded,
                size: isSmallScreen ? 16 : 20,
                color: Theme.of(context).colorScheme.onSurface,
              ),
              isSmallScreen: isSmallScreen,
              tooltip:
                  Locales.string(context, 'tooltip_fast_payment_on_account'),
            ),
          ),
        );
      }
    }

    if (buttons.isEmpty) {
      return const SizedBox.shrink();
    }

    const buttonHeight = 40.0;
    const gap = 8.0;

    return Padding(
      padding: EdgeInsets.only(top: 6, bottom: 5),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final List<Widget> rowChildren = [];
          for (int i = 0; i < buttons.length; i++) {
            Widget child = buttons[i] is Flexible
                ? (buttons[i] as Flexible).child
                : buttons[i];
            final bool isFastPay = _isFastPaymentToolbarChild(child);
            final Widget wrapped = SizedBox(
              height: buttonHeight,
              child: child,
            );
            rowChildren.add(
              Expanded(
                flex: isFastPay ? 1 : 2,
                child: wrapped,
              ),
            );
            if (i < buttons.length - 1)
              rowChildren.add(const SizedBox(width: gap));
          }
          return Row(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: rowChildren,
          );
        },
      ),
    );
  }

  /// True for fast-payment slots: [SizedBox] > [CustomButton] (optionally under [Tooltip]).
  bool _isFastPaymentToolbarChild(Widget widget) {
    Widget w = widget;
    if (w is Opacity && w.child != null) {
      w = w.child!;
    }
    if (w is Tooltip && w.child != null) {
      w = w.child!;
    }
    return w is SizedBox && w.child is CustomButton;
  }

  /// Helper widget for fast payment buttons (neutral style; tooltip for accessibility)
  Widget _buildFastPaymentButton(
    BuildContext context, {
    required Future<void> Function()? onTap,
    required bool isLoading,
    required Widget icon,
    required bool isSmallScreen,
    bool dimmed = false,
    String? tooltip,
  }) {
    const height = 40.0;
    return Opacity(
      opacity: dimmed ? 0.45 : 1,
      child: SizedBox(
        height: height,
        child: CustomButton(
          padding: 0,
          width: double.infinity,
          style: CustomButtonStyle.neutral,
          onTap: onTap ?? () {},
          tooltip: tooltip,
          widget: Center(
            child: isLoading
                ? CupertinoActivityIndicator(
                    color: Theme.of(context).colorScheme.onSurface)
                : icon,
          ),
        ),
      ),
    );
  }

  Widget _buildMaterialActionButton(
    BuildContext context, {
    required IconData? icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
    bool isSmallScreen = false,
    bool isMediumScreen = false,
    String? tooltip,
  }) {
    final foregroundColor = Theme.of(context).brightness == Brightness.dark
        ? kWhiteColor
        : kBlackColor.withValues(alpha: 0.87);
    final button = Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Ink(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color:
                  Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          child: Container(
            alignment: Alignment.center,
            padding: EdgeInsets.symmetric(
              horizontal: isSmallScreen ? 10 : 12,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null)
                  Icon(
                    icon,
                    size: isSmallScreen ? 16 : (isMediumScreen ? 18 : 20),
                    color: foregroundColor,
                  ),
                if (icon != null) SizedBox(width: isSmallScreen ? 4 : 6),
                Flexible(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: isSmallScreen ? 12 : 13,
                      fontWeight: FontWeight.w600,
                      color: foregroundColor,
                    ),
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (tooltip != null && tooltip.isNotEmpty) {
      return Tooltip(message: tooltip, child: button);
    }
    return button;
  }

  void _showNumpadSurchargeBottomSheet(
    BuildContext context,
    WidgetRef ref,
    OrderLineController? controller,
    int initialTab,
  ) {
    if (txtKeyboardInput == null || txtBarcode == null) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      enableDrag: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: double.infinity),
      builder: (_) {
        final screenWidth = MediaQuery.of(context).size.width;
        final isSmallScreen = screenWidth < 600;
        final bool showOrderLinesInTheRight = getLocalAdministrationByName(
                posOrderLinePositionKey)?["administrationValue"] ==
            "RIGHT";
        double panelWidth = isSmallScreen ? double.infinity : screenWidth / 3;
        if (!isSmallScreen && orderLineGlobalKey.currentContext != null) {
          final RenderBox box = orderLineGlobalKey.currentContext!
              .findRenderObject() as RenderBox;
          panelWidth = box.size.width;
        }
        return Align(
          alignment: isSmallScreen
              ? Alignment.bottomCenter
              : (showOrderLinesInTheRight
                  ? Alignment.bottomRight
                  : Alignment.bottomLeft),
          child: SizedBox(
            width: panelWidth,
            child: _NumpadSurchargeSheet(
              initialTab: initialTab,
              txtInput: txtKeyboardInput!,
              txtBarcode: txtBarcode!,
              controller: controller,
              onBarcodeScan: onBarcodeScan,
              onCalculateTotals: onCalculateTotals,
              onUpdateQuantity: onUpdateQuantity,
              onUpdatePrice: onUpdatePrice,
              selectedSurcharges: selectedSurcharges,
              getAllSurcharges: getAllSurchargesForSheet,
              onApplySurcharge: onApplySurcharge,
              showSurchargeTab: getAllSurchargesForSheet != null,
            ),
          ),
        );
      },
    );
  }

  Widget _buildInlineNumpadSurcharge(
    BuildContext context,
    WidgetRef ref,
    OrderLineController? controller,
    int tabIndex,
  ) {
    // Tab 2 = Generic Product. Rendered in the same inline slot as
    // Numpad/Surcharge so all three controls live in the same place.
    if (tabIndex == 2) {
      if (genericProductInlineBuilder == null) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.only(top: 4.0),
        child: genericProductInlineBuilder!(
          () => ref.read(inlineNumpadTabProvider.notifier).state = null,
        ),
      );
    }
    if (txtKeyboardInput == null || txtBarcode == null)
      return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 4.0),
      child: _NumpadSurchargeSheet(
        // Keyed by tab so toggling Numpad <-> Surcharge from the top toolbar
        // rebuilds the sheet on the correct tab (the in-panel tab switcher was
        // removed as a duplicate of the toolbar buttons).
        key: ValueKey('inline_numpad_surcharge_$tabIndex'),
        initialTab: tabIndex,
        txtInput: txtKeyboardInput!,
        txtBarcode: txtBarcode!,
        controller: controller,
        onBarcodeScan: onBarcodeScan,
        onCalculateTotals: onCalculateTotals,
        onUpdateQuantity: onUpdateQuantity,
        onUpdatePrice: onUpdatePrice,
        selectedSurcharges: selectedSurcharges,
        getAllSurcharges: getAllSurchargesForSheet,
        onApplySurcharge: onApplySurcharge,
        showSurchargeTab: getAllSurchargesForSheet != null,
        isInline: true,
        onClose: () {
          ref.read(inlineNumpadTabProvider.notifier).state = null;
        },
      ),
    );
  }

  /// Barcode text field + optional Select Product + Info button row.
  /// Shown whenever payment is not visible and barcode scanning is enabled.
  /// Visibility is independent of showNumpadEveryWhere (numpad is separate).
  Widget _buildBarcodeRow(
      BuildContext context, WidgetRef ref, OrderLineController? controller) {
    final effectivePaymentVisible = controller != null
        ? ref.watch(posOrderStateNotifierProvider).paymentVisible
        : (paymentVisible ?? false);

    if (effectivePaymentVisible) return const SizedBox.shrink();
    if (txtBarcode == null) return const SizedBox.shrink();

    final enableBarcode = getLocalAdministrationByName(
            enableBarcodeScanningTextBoxKey)?["administrationValue"] ==
        "true";

    if (!enableBarcode) return const SizedBox.shrink();

    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 40,
                  child: TextFormField(
                    controller: txtBarcode,
                    enabled: true,
                    readOnly: false,
                    autofocus: true,
                    autocorrect: false,
                    enableSuggestions: false,
                    textInputAction: TextInputAction.done,
                    // Scanner / wedge input still works; avoids showing the soft keyboard.
                    keyboardType: TextInputType.none,
                    focusNode: focusBarCode,
                    onTap: () {
                      // Clear selected order line and numpad toggles when barcode field is tapped
                      ref.read(selectedOrderLineProvider.notifier).state = null;
                      if (toggleValues != null) {
                        final currentNumPadValues = List<bool>.from(
                            ref.read(numPadToggleValuesProvider));
                        currentNumPadValues[2] = false;
                        currentNumPadValues[1] = false;
                        currentNumPadValues[0] = false;
                        ref.read(numPadToggleValuesProvider.notifier).state =
                            currentNumPadValues;
                      }
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        SystemChannels.textInput
                            .invokeMethod<void>('TextInput.hide');
                      });
                    },
                    onFieldSubmitted: (val) async {
                      final raw = val.trim();
                      if (raw.isEmpty) return;

                      // Classify barcode using the barcode engine
                      final BarcodeClassifier classifier = BarcodeClassifier();
                      final BarcodeScanResult result = classifier.classify(raw);

                      if (result.type == BarcodeType.none) {
                        // Fallback: treat as a normal product barcode (some scanners/code formats won't match classifier)
                        if (onBarcodeScan != null) {
                          await onBarcodeScan!(raw);
                          _scrollOrderLinesToEnd();
                        }
                        txtBarcode!.text = raw;
                        txtBarcode!.selection = TextSelection(
                          baseOffset: 0,
                          extentOffset: txtBarcode!.text.length,
                        );
                        focusBarCode?.requestFocus();
                        return;
                      }

                      if (result.type == BarcodeType.scale) {
                        // Handle scale barcode: format as "SCALE:PLU:VALUE:VALUETYPE" for parent to parse
                        final ScaleBarcodeResult scaleResult =
                            result as ScaleBarcodeResult;
                        final String scaleString =
                            'SCALE:${scaleResult.plu}:${scaleResult.value}:${scaleResult.valueType == ScaleValueType.weight ? 'weight' : 'price'}';

                        if (onBarcodeScan != null) {
                          await onBarcodeScan!(scaleString);
                          _scrollOrderLinesToEnd();
                        }

                        // Keep the scanned value so user can press the info button
                        txtBarcode!.text = scaleString;
                        txtBarcode!.selection = TextSelection(
                          baseOffset: 0,
                          extentOffset: txtBarcode!.text.length,
                        );
                      } else {
                        // Handle normal product barcode: pass through as-is
                        final ProductBarcodeResult productResult =
                            result as ProductBarcodeResult;
                        if (onBarcodeScan != null) {
                          await onBarcodeScan!(productResult.code);
                          _scrollOrderLinesToEnd();
                        }

                        // Keep the scanned value so user can press the info button
                        txtBarcode!.text = productResult.code;
                        txtBarcode!.selection = TextSelection(
                          baseOffset: 0,
                          extentOffset: txtBarcode!.text.length,
                        );
                      }
                      focusBarCode?.requestFocus();
                    },
                    textAlignVertical: TextAlignVertical.center,
                    maxLines: 1,
                    style: const TextStyle(fontSize: 12),
                    decoration: InputDecoration(
                      alignLabelWithHint: true,
                      labelStyle: TextStyle(color: kTextColor, fontSize: 12),
                      labelText: "Barcode",
                      contentPadding: EdgeInsets.symmetric(
                          horizontal: kPaddingSmall, vertical: 5),
                      suffix: Builder(
                        builder: (context) {
                          final cs = Theme.of(context).colorScheme;
                          return InkWell(
                            onTap: () => txtBarcode!.clear(),
                            child: Icon(
                              CupertinoIcons.clear_circled_solid,
                              size: 20,
                              color: cs.onSurfaceVariant,
                            ),
                          );
                        },
                      ),
                      border: outlineInputBorder,
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                            color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.4)),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.6)),
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Select Product Button (only in onlyOrderlineMode)
              if (getLocalAdministrationByName(
                      onlyOrderlineAtOrderScreenKey)?["administrationValue"] ==
                  "true")
                Material(
                  color: kBlackColor,
                  borderRadius: BorderRadius.circular(5),
                  child: InkWell(
                    onTap: () async {
                      if (onSelectProduct != null && selQuantity != null) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => SelectProduct(
                              selQuantity: selQuantity!,
                              onSelect: (item, {fromDrag = false}) {
                                onSelectProduct!(item, fromDrag: fromDrag);
                              },
                            ),
                          ),
                        );
                      }
                    },
                    borderRadius: BorderRadius.circular(5),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 12, vertical: kPaddingSmall),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(
                            Icons.shopping_bag_outlined,
                            color: kWhiteColor,
                            size: 18,
                          ),
                          SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              "Products",
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: kWhiteColor,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              if (getLocalAdministrationByName(
                      onlyOrderlineAtOrderScreenKey)?["administrationValue"] ==
                  "true")
                const SizedBox(width: 8),
              // Info Button (toggle for \"info mode\")
              Builder(
                builder: (context) {
                  final cs = Theme.of(context).colorScheme;
                  return Material(
                    color: cs.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(5),
                    child: InkWell(
                      onTap: () async {
                        final barcodeText = txtBarcode?.text.trim() ?? '';
                        if (barcodeText.isEmpty) {
                          // Smart "i" behavior:
                          // - If user didn't enter/scan a barcode, but the selected
                          //   order line has an `itemId`, show item info by
                          //   searching `posItems` (handled by parent via onBarcodeInfo(null)).
                          // - Still toggle info mode ON/OFF.
                          if (onBarcodeInfo != null) {
                            final selectedLine =
                                ref.read(selectedOrderLineProvider);
                            final selectedItemId = selectedLine?.itemId;
                            final hasItemId = selectedItemId != null &&
                                selectedItemId.toString().trim().isNotEmpty;
                            if (hasItemId) {
                              await onBarcodeInfo!(null);
                            }
                          }
                          onToggleInfoMode?.call();
                          return;
                        }

                        // Barcode is filled: pressing i should show info for that barcode.
                        if (onBarcodeInfo != null) {
                          await onBarcodeInfo!(barcodeText);
                        }

                        // Finally toggle global info mode (if parent provided a handler).
                        onToggleInfoMode?.call();
                      },
                      borderRadius: BorderRadius.circular(5),
                      child: Container(
                        width: 40,
                        height: 40,
                        padding: EdgeInsets.all(kPaddingSmall),
                        child: Icon(
                          Icons.info_outline,
                          size: 20,
                          color: cs.onSurface,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Pay/Print buttons row (Quote, Pay, Print to Kitchen, Print Pre Receipt)
  /// Feedback shown when the user taps an action that needs at least one order
  /// line (Pay, Print, fast payment…) while the cart is empty.
  void _showAddProductsFeedback(BuildContext context) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        content: Text(
          tr(
            context,
            'please_select_order_items',
            fallback: 'Please add at least one product to the order',
          ),
        ),
      ),
    );
  }

  Widget _buildPayPrintButtonsRow(
    BuildContext context,
    WidgetRef ref,
    OrderLineController? controller,
    bool effectiveIsLoadingFastCashPayment,
    bool effectiveIsLoadingFastCreditCardPayment,
    bool effectiveIsLoadingFastOnAccountPayment,
  ) {
    final busyLabel = ref.watch(_printBusyProvider);
    final printBusy = busyLabel != null;
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 400;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final effectivePaymentVisible = controller != null
        ? ref.watch(posOrderStateNotifierProvider).paymentVisible
        : (paymentVisible ?? false);

    if (!isMobile && effectivePaymentVisible) {
      return Padding(
        padding: EdgeInsets.only(top: 6.0),
        child: _buildActionChip(
          label: "cancel",
          onTap: onPay ?? () {},
          isPrimary: true,
          colorScheme: colorScheme,
          isSmallScreen: isSmallScreen,
          busy: false,
          anyPrintBusy: printBusy,
          tooltip: Locales.string(context, 'cancel'),
        ),
      );
    }

    final List<Widget> buttons = [];

    // These actions all operate on the existing order lines, so they make no
    // sense with an empty cart. Dim them and show a hint on tap instead.
    final orderLines = controller != null
        ? ref.watch(posOrderStateNotifierProvider).posOrderLines
        : (posOrderLines ?? []);
    final bool orderIsEmpty = orderLines.isEmpty;

    // Mark only [label] as busy so just the tapped button shows a spinner.
    Future<void> runPrintGuarded(
        String label, Future<void> Function() fn) async {
      if (ref.read(_printBusyProvider) != null) return;
      ref.read(_printBusyProvider.notifier).state = label;
      try {
        await fn();
      } finally {
        ref.read(_printBusyProvider.notifier).state = null;
      }
    }

    if (!isMobile &&
        (getLocalAdministrationByName(
                showQuoteOrderButtonKey)?["administrationValue"] ==
            "true") &&
        (selectedAppType == AppType.Jobber ||
            selectedAppType == AppType.Pharmacy ||
            selectedAppType == AppType.WholeSale)) {
      buttons.add(
        _buildActionChip(
          label: "quote",
          onTap: () {
            if (orderIsEmpty) {
              _showAddProductsFeedback(context);
              return;
            }
            if (onQuote == null) return;
            runPrintGuarded("quote", onQuote!);
          },
          isPrimary: false,
          colorScheme: colorScheme,
          isSmallScreen: isSmallScreen,
          busy: busyLabel == "quote",
          anyPrintBusy: printBusy,
          dimmed: orderIsEmpty,
          tooltip: Locales.string(context, 'quote'),
        ),
      );
    }
    if (!isMobile &&
        (getLocalAdministrationByName(
                buttonPrintToKitchenKey)?["administrationValue"] ==
            "true") &&
        (selectedAppType == AppType.Waiter ||
            selectedAppType == AppType.Restaurant ||
            selectedAppType == AppType.FastFood)) {
      buttons.add(
        _buildActionChip(
          label: "print_to_kitchen",
          onTap: () {
            if (orderIsEmpty) {
              _showAddProductsFeedback(context);
              return;
            }
            if (onPrintToKitchen == null) return;
            runPrintGuarded("print_to_kitchen", onPrintToKitchen!);
          },
          isPrimary: false,
          colorScheme: colorScheme,
          isSmallScreen: isSmallScreen,
          busy: busyLabel == "print_to_kitchen",
          anyPrintBusy: printBusy,
          dimmed: orderIsEmpty,
          tooltip: Locales.string(context, 'print_to_kitchen'),
        ),
      );
    }
    if (!isMobile &&
        (getLocalAdministrationByName(
                buttonPrintPreReceiptKey)?["administrationValue"] ==
            "true") &&
        (selectedAppType == AppType.Restaurant ||
            selectedAppType == AppType.Waiter ||
            selectedAppType == AppType.FastFood)) {
      buttons.add(
        _buildActionChip(
          label: "print_pre_receipt",
          onTap: () {
            if (orderIsEmpty) {
              _showAddProductsFeedback(context);
              return;
            }
            if (onPrintPreReceipt == null) return;
            runPrintGuarded("print_pre_receipt", onPrintPreReceipt!);
          },
          isPrimary: false,
          colorScheme: colorScheme,
          isSmallScreen: isSmallScreen,
          busy: busyLabel == "print_pre_receipt",
          anyPrintBusy: printBusy,
          dimmed: orderIsEmpty,
          tooltip: Locales.string(context, 'print_pre_receipt'),
        ),
      );
    }
    if (!isMobile && selectedAppType != AppType.Waiter) {
      buttons.add(
        _buildActionChip(
          label: "pay",
          onTap: orderIsEmpty
              ? () => _showAddProductsFeedback(context)
              : (onPay ?? () {}),
          isPrimary: true,
          colorScheme: colorScheme,
          isSmallScreen: isSmallScreen,
          busy: false,
          anyPrintBusy: printBusy,
          dimmed: orderIsEmpty,
          forceGreen: true,
          tooltip: Locales.string(context, 'pay'),
        ),
      );
    }
    if (buttons.isEmpty) return const SizedBox.shrink();

    // Grow the row with the accessibility text scale so the two-line
    // "Print / Kitchen" labels never overflow a fixed 50px box.
    final height = MediaQuery.textScalerOf(context).scale(50.0);
    const gap = 8.0;
    final useScroll = isSmallScreen || screenWidth < 600 || isOnlyOrderlineMode;
    final rowChildren = <Widget>[];
    for (int i = 0; i < buttons.length; i++) {
      rowChildren.add(useScroll
          ? SizedBox(
              height: height,
              width: isSmallScreen ? 90 : 110,
              child: buttons[i],
            )
          : Expanded(
              child: SizedBox(height: height, child: buttons[i]),
            ));
      if (i < buttons.length - 1) rowChildren.add(const SizedBox(width: gap));
    }
    final row = Row(
      mainAxisSize: useScroll ? MainAxisSize.min : MainAxisSize.max,
      mainAxisAlignment: MainAxisAlignment.center,
      children: rowChildren,
    );

    return Padding(
      padding: EdgeInsets.only(top: 6.0),
      child: useScroll
          ? SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: row,
            )
          : row,
    );
  }

  /// Single chip-style button for Pay/Print row. Pay is always green when [forceGreen] or [isPrimary].
  Widget _buildActionChip({
    required String label,
    required VoidCallback onTap,
    required bool isPrimary,
    required ColorScheme colorScheme,
    required bool isSmallScreen,
    // [busy] = this exact button's action is running (show spinner).
    // [anyPrintBusy] = some print action is running (disable the other print
    // buttons so two print jobs can't overlap).
    required bool busy,
    bool anyPrintBusy = false,
    // [dimmed] = action isn't available yet (e.g. empty cart). Stays tappable so
    // a tap can surface a "please add products" hint, but is visually muted.
    bool dimmed = false,
    bool forceGreen = false,
    String? tooltip,
  }) {
    final isPay = label.toLowerCase() == "pay" || forceGreen;
    final isCancel = label.toLowerCase() == "cancel";
    final isPrintAction = label == "print_to_kitchen" ||
        label == "print_pre_receipt" ||
        label == "quote";

    // Block (dim, no tap) the *other* print buttons while one is printing.
    final bool blocked = !busy && isPrintAction && anyPrintBusy;

    // Theme matching dark UI
    final isDark = colorScheme.brightness == Brightness.dark;

    final bgColor = isPay
        ? kPayGreenColor
        : isCancel
            ? colorScheme.error
            : (isDark
                ? const Color(0xFF1E1E28)
                : colorScheme.surfaceContainerHighest);

    final borderColor = isPay
        ? kPayGreenColor
        : isCancel
            ? colorScheme.onError.withValues(alpha: 0.35)
            : (isDark
                ? kWhiteColor.withValues(alpha: 0.15)
                : colorScheme.outline.withValues(alpha: 0.3));

    final primaryTextColor = isDark ? kWhiteColor : colorScheme.onSurface;

    Widget childContent;

    if (isPrintAction) {
      String line1 = "Print";
      String line2 = "";
      if (label == "print_to_kitchen") {
        line2 = "Kitchen";
      } else if (label == "print_pre_receipt") {
        line2 = "Pre-Receipt";
      } else if (label == "quote") {
        line1 = "Quote";
        line2 = "Order";
      }

      // Both lines share the same size and colour so the action label
      // (e.g. "Kitchen", "Pre-Receipt") is as readable as "Print".
      final chipFontSize = isSmallScreen ? 12.0 : 13.0;
      childContent = Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            line1,
            style: TextStyle(
              fontSize: chipFontSize,
              fontWeight: FontWeight.w700,
              color: primaryTextColor,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            line2,
            style: TextStyle(
              fontSize: chipFontSize,
              fontWeight: FontWeight.w700,
              color: primaryTextColor,
            ),
          ),
        ],
      );
    } else {
      childContent = LocaleText(
        label,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: isSmallScreen ? 13 : 14,
          fontWeight: FontWeight.w600,
          color: isPay
              ? kWhiteColor
              : (isCancel ? colorScheme.onError : primaryTextColor),
        ),
      );
    }

    if (busy) {
      childContent = Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(kWhiteColor),
            ),
          ),
          const SizedBox(width: 8),
          childContent,
        ],
      );
    }

    final chip = Material(
      color: Colors.transparent,
      child: Opacity(
        opacity: (blocked || dimmed) ? 0.45 : 1,
        child: InkWell(
          onTap: (busy || blocked) ? null : onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            constraints: BoxConstraints(
              minHeight: isPrintAction ? 0 : kMinTouchTarget,
              minWidth: isPrintAction ? 85 : 0,
            ),
            padding: EdgeInsets.symmetric(
              horizontal: isPrintAction
                  ? (isSmallScreen ? 14 : 18)
                  : (isSmallScreen ? 10 : 14),
              vertical: isPrintAction ? 2 : 0,
            ),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isPay ? null : bgColor,
              gradient: isPay
                  ? const LinearGradient(
                      colors: [kPayGreenColor, Color(0xFF00C853)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : null,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderColor, width: 1),
              boxShadow: isPay
                  ? [
                      BoxShadow(
                        color: kPayGreenColor.withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            child: (isPrintAction || busy)
                ? FittedBox(
                    fit: BoxFit.scaleDown,
                    child: childContent,
                  )
                : childContent,
          ),
        ),
      ),
    );

    if (tooltip != null && tooltip.isNotEmpty) {
      return Tooltip(message: tooltip, child: chip);
    }
    return chip;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Numpad + Surcharge bottom sheet
// ─────────────────────────────────────────────────────────────────────────────

class _NumpadSurchargeSheet extends ConsumerStatefulWidget {
  const _NumpadSurchargeSheet({
    super.key,
    required this.initialTab,
    required this.txtInput,
    required this.txtBarcode,
    this.controller,
    this.onBarcodeScan,
    this.onCalculateTotals,
    this.onUpdateQuantity,
    this.onUpdatePrice,
    this.selectedSurcharges,
    this.getAllSurcharges,
    this.onApplySurcharge,
    this.showSurchargeTab = false,
    this.isInline = false,
    this.onClose,
  });

  final int initialTab;
  final TextEditingController txtInput;
  final TextEditingController txtBarcode;
  final OrderLineController? controller;
  final Future<void> Function(String)? onBarcodeScan;
  final VoidCallback? onCalculateTotals;
  final Future<void> Function(OrderLine, double)? onUpdateQuantity;
  final Future<void> Function(OrderLine, double)? onUpdatePrice;
  final List? selectedSurcharges;
  final Future<List?> Function()? getAllSurcharges;
  final Future<void> Function(Map<String, dynamic>)? onApplySurcharge;
  final bool showSurchargeTab;
  final bool isInline;
  final VoidCallback? onClose;

  @override
  ConsumerState<_NumpadSurchargeSheet> createState() =>
      _NumpadSurchargeSheetState();
}

class _NumpadSurchargeSheetState extends ConsumerState<_NumpadSurchargeSheet> {
  late int _tab;
  List? _surcharges;
  bool _loadingSurcharges = false;

  /// Index of the surcharge currently being applied (its API call is in flight),
  /// or null when idle. Used to show a spinner on the tapped row and to block
  /// further taps until the request completes.
  int? _applyingIndex;

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab;
    if (_tab == 1) _fetchSurcharges();
    // Default to QTY mode — deferred so we don't write to a provider during build
    if (_tab == 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final vals = List<bool>.from(ref.read(numPadToggleValuesProvider));
        if (!vals[0] && !vals[1] && !vals[2]) {
          vals[0] = true;
          ref.read(numPadToggleValuesProvider.notifier).state = vals;
        }

        final orderLine = ref.read(selectedOrderLineProvider);
        if (orderLine != null) {
          if (vals[0]) {
            widget.txtInput.text = orderLine.quantity == null
                ? '0'
                : (orderLine.quantity! == orderLine.quantity!.truncate()
                    ? orderLine.quantity!.toInt().toString()
                    : orderLine.quantity.toString());
          } else if (vals[1]) {
            widget.txtInput.text = orderLine.price == null
                ? '0'
                : (orderLine.price! == orderLine.price!.truncate()
                    ? orderLine.price!.toInt().toString()
                    : orderLine.price.toString());
          } else {
            widget.txtInput.text = '0';
          }
        } else {
          widget.txtInput.text = '0';
        }
      });
    }
  }

  Future<void> _fetchSurcharges() async {
    if (widget.getAllSurcharges == null) return;
    setState(() => _loadingSurcharges = true);
    try {
      final result = await widget.getAllSurcharges!();
      if (mounted) setState(() => _surcharges = result);
    } catch (_) {
    } finally {
      if (mounted) setState(() => _loadingSurcharges = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final screenH = MediaQuery.of(context).size.height;

    return Container(
      constraints: widget.isInline
          ? const BoxConstraints.expand(height: 360)
          : BoxConstraints(maxHeight: screenH * 0.62),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: widget.isInline
            ? BorderRadius.circular(12)
            : const BorderRadius.vertical(top: Radius.circular(20)),
        border: widget.isInline
            ? Border.all(color: cs.outline.withValues(alpha: 0.2))
            : Border(
                top: BorderSide(
                  color: cs.primary.withValues(alpha: 0.25),
                  width: 1,
                ),
              ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          if (!widget.isInline)
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(top: 10, bottom: 4),
                decoration: BoxDecoration(
                  color: cs.onSurfaceVariant.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          Expanded(
            child: _tab == 0
                ? _buildNumpadTab(context, cs)
                : _buildSurchargeTab(context, cs),
          ),
        ],
      ),
    );
  }

  // ── Numpad tab ──────────────────────────────────────────────────────────────

  Widget _buildNumpadTab(BuildContext context, ColorScheme cs) {
    final numPadToggleValues = ref.watch(numPadToggleValuesProvider);
    final selectedOrderLine = ref.watch(selectedOrderLineProvider);

    final enablePriceChange = getLocalAdministrationByName(
            enablePriceChangeKey)?["administrationValue"] ==
        "true";
    final enableManualDiscount = getLocalAdministrationByName(
            defaultManualDiscountMethodKey)?["administrationValue"] ==
        "true";

    final bool barcodeMode = !numPadToggleValues[0] &&
        !numPadToggleValues[1] &&
        !numPadToggleValues[2];

    String displayLabel = barcodeMode ? 'BARCODE' : 'QUANTITY';
    if (numPadToggleValues[1] && enablePriceChange) displayLabel = 'PRICE';
    if (numPadToggleValues[2]) {
      displayLabel = 'DISCOUNT';
    }

    final controller = barcodeMode ? widget.txtBarcode : widget.txtInput;

    // When quantity or price mode is active, a selected line is required.
    // Barcode and order discount can operate without selecting a line first.
    final bool noLineSelected = selectedOrderLine == null &&
        !barcodeMode &&
        !numPadToggleValues[2];

    return Column(
      children: [
        // Display row
        Container(
          margin: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: cs.surfaceContainerHighest,
            borderRadius: appButtonRadius,
            border: Border.all(
              color: cs.outline.withValues(alpha: 0.3),
            ),
          ),
          child: noLineSelected
              ? Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 18,
                      color: cs.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        tr(
                          context,
                          'please_select_a_product',
                          fallback: 'Please select a product first',
                        ),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: cs.primary,
                        ),
                      ),
                    ),
                  ],
                )
              : Row(
                  children: [
                    Text(
                      displayLabel,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: cs.onSurfaceVariant,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const Spacer(),
                    ValueListenableBuilder<TextEditingValue>(
                      valueListenable: controller,
                      builder: (_, val, __) => Text(
                        val.text.isEmpty ? '0' : val.text,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: cs.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Clear-all: wipe the whole quantity/price input in one tap.
                    // (The keypad's backspace only deletes a single digit.)
                    Tooltip(
                      message: tr(context, 'clear', fallback: 'Clear'),
                      child: Material(
                        color: cs.surface,
                        borderRadius: appButtonRadius,
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => controller.text = '',
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: appButtonRadius,
                              border: Border.all(
                                color: cs.outline.withValues(alpha: 0.4),
                              ),
                            ),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.backspace_outlined,
                                  size: 15,
                                  color: cs.onSurfaceVariant,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  tr(context, 'clear', fallback: 'Clear'),
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
        ),
        // Keyboard + right column
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 4,
                  child: NumberKeyboardWithButton(
                    textEditingController: controller,
                    onChanged: () {},
                    fontSize: 14,
                  ),
                ),
                const SizedBox(width: 4),
                SizedBox(
                  width: 76,
                  child: _buildRightColumn(
                    context,
                    cs,
                    numPadToggleValues,
                    selectedOrderLine,
                    enablePriceChange,
                    enableManualDiscount,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRightColumn(
    BuildContext context,
    ColorScheme cs,
    List<bool> toggleValues,
    OrderLine? selectedOrderLine,
    bool enablePriceChange,
    bool enableManualDiscount,
  ) {
    final bool barcodeMode = toggleValues.every((v) => !v);
    final toggleLabels = [
      'QTY',
      if (enablePriceChange) 'Price',
      'Discount',
      'Barcode',
    ];
    final actualIndices = [
      0,
      if (enablePriceChange) 1,
      2,
      -1,
    ];
    final selectedValues = [
      toggleValues[0],
      if (enablePriceChange) toggleValues[1],
      toggleValues[2],
      barcodeMode,
    ];

    const double toggleHeight = 10.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(
          flex: toggleLabels.length,
          child: ToggleButtons(
            direction: Axis.vertical,
            constraints: BoxConstraints.expand(
              width: 76,
              height: toggleHeight * toggleLabels.length,
            ),
            borderRadius: roundedRadiusBy5,
            selectedBorderColor: cs.primary,
            borderColor: cs.outline.withValues(alpha: 0.4),
            borderWidth: 1,
            fillColor: cs.primary,
            selectedColor: cs.onPrimary,
            color: cs.onSurfaceVariant,
            isSelected: selectedValues,
            onPressed: (visIdx) {
              final current = [false, false, false];
              final actualIndex = actualIndices[visIdx];

              if (actualIndex == -1) {
                ref.read(numPadToggleValuesProvider.notifier).state = current;
                return;
              }

              current[actualIndex] = true;
              ref.read(numPadToggleValuesProvider.notifier).state = current;

              if (selectedOrderLine != null) {
                if (actualIndex == 0) {
                  widget.txtInput.text = selectedOrderLine.quantity == null
                      ? '0'
                      : (selectedOrderLine.quantity ==
                              selectedOrderLine.quantity!.truncate()
                          ? selectedOrderLine.quantity!.toInt().toString()
                          : selectedOrderLine.quantity.toString());
                } else if (actualIndex == 1) {
                  widget.txtInput.text = selectedOrderLine.price == null
                      ? '0'
                      : (selectedOrderLine.price ==
                              selectedOrderLine.price!.truncate()
                          ? selectedOrderLine.price!.toInt().toString()
                          : selectedOrderLine.price.toString());
                } else if (actualIndex == 2) {
                  widget.txtInput.text = '0';
                }
              } else {
                widget.txtInput.text = '0';
              }
            },
            children: toggleLabels
                .map(
                  (label) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 96,
          child: _EnterButton(
            onTap: () async {
              final barcodeMode = toggleValues.every((v) => !v);
              if (!barcodeMode && selectedOrderLine == null) {
                _showSelectProductHint();
                return;
              }
              await _applyEnter(toggleValues, selectedOrderLine,
                  enablePriceChange, enableManualDiscount);
              if (mounted) {
                if (widget.isInline && widget.onClose != null) {
                  widget.onClose!();
                } else if (!widget.isInline) {
                  Navigator.of(context).pop();
                }
              }
            },
          ),
        ),
      ],
    );
  }

  /// Transient feedback shown when the user tries to enter a quantity/price/
  /// discount with no order line selected.
  void _showSelectProductHint() {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        content: Text(
          tr(
            context,
            'please_select_a_product',
            fallback: 'Please select a product first',
          ),
        ),
      ),
    );
  }

  Future<void> _applyEnter(
    List<bool> toggleValues,
    OrderLine? selectedOrderLine,
    bool enablePriceChange,
    bool enableManualDiscount,
  ) async {
    final bool barcodeMode = !toggleValues[0] &&
        !toggleValues[1] &&
        !toggleValues[2];
    final inputController = barcodeMode ? widget.txtBarcode : widget.txtInput;
    final raw = inputController.text;
    final orderLineController = widget.controller;

    if (barcodeMode) {
      final barcode = raw.trim();
      if (barcode.isNotEmpty && widget.onBarcodeScan != null) {
        await widget.onBarcodeScan!(barcode);
      }
      return;
    }

    if (selectedOrderLine == null) {
      _showSelectProductHint();
      return;
    }

    if (toggleValues[0]) {
      final qty = double.tryParse(raw);
      if (qty != null && qty > 0) {
        selectedOrderLine.quantity = qty;
        if (orderLineController != null) {
          await orderLineController.updateOrderLineQuantity(
            context: context,
            orderLine: selectedOrderLine,
            newQuantity: qty,
          );
        } else {
          await widget.onUpdateQuantity?.call(selectedOrderLine, qty);
          widget.onCalculateTotals?.call();
        }
      }
    } else if (toggleValues[1] && enablePriceChange) {
      final price = double.tryParse(raw);
      if (price != null && price >= 0) {
        selectedOrderLine.price = price;
        if (orderLineController != null) {
          await orderLineController.updateOrderLinePrice(
            context: context,
            orderLine: selectedOrderLine,
            newPrice: price,
          );
        } else {
          await widget.onUpdatePrice?.call(selectedOrderLine, price);
          widget.onCalculateTotals?.call();
        }
      }
    } else if (toggleValues[2]) {
      final discount = double.tryParse(raw);
      if (discount != null && discount >= 0) {
        ref.read(posOrderStateNotifierProvider.notifier).setDiscount(discount);
        widget.onCalculateTotals?.call();
      }
    }
  }

  // ── Surcharge tab ───────────────────────────────────────────────────────────

  Widget _buildSurchargeTab(BuildContext context, ColorScheme cs) {
    if (_loadingSurcharges) {
      return const Center(child: CircularProgressIndicator());
    }

    final surcharges = _surcharges ?? [];
    final selected = widget.selectedSurcharges ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (surcharges.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(
              'TAP A SURCHARGE TO APPLY',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: cs.onSurfaceVariant,
                letterSpacing: 1.1,
              ),
            ),
          ),
        Expanded(
          child: surcharges.isEmpty
              ? Center(
                  child: Text(
                    'No surcharges available',
                    style: TextStyle(color: cs.onSurfaceVariant),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 20),
                  itemCount: surcharges.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, i) {
                    final item = surcharges[i];
                    if (item is! Map) return const SizedBox.shrink();
                    final map = Map<String, dynamic>.from(item);
                    final name = map['name']?.toString() ??
                        map['surchargeName']?.toString() ??
                        '—';
                    final amount = map['amount']?.toString() ??
                        map['surchargeAmount']?.toString() ??
                        '0';
                    final alreadyApplied = selected.any((s) =>
                        s is Map && s['surchargeId'] == map['surchargeId']);
                    final isApplying = _applyingIndex == i;
                    // While any surcharge is being applied, dim the others so it
                    // is clear the list is busy and not accepting taps.
                    final isBusyElsewhere =
                        _applyingIndex != null && !isApplying;

                    return Opacity(
                      opacity: isBusyElsewhere ? 0.5 : 1.0,
                      child: Material(
                      color: isApplying
                          ? cs.primary.withValues(alpha: 0.12)
                          : alreadyApplied
                              ? cs.primary.withValues(alpha: 0.08)
                              : cs.surfaceContainerHighest.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(12),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: alreadyApplied || _applyingIndex != null
                            ? null
                            : () async {
                                setState(() => _applyingIndex = i);
                                try {
                                  await widget.onApplySurcharge?.call(map);
                                } finally {
                                  if (mounted) {
                                    setState(() => _applyingIndex = null);
                                  }
                                }
                                if (!mounted) return;
                                // Inline: just hide the panel (like the Hide
                                // tab). Only the modal bottom-sheet variant
                                // should pop a route — popping here in inline
                                // mode was sending the user back to the root.
                                if (widget.isInline) {
                                  widget.onClose?.call();
                                } else {
                                  Navigator.of(context).pop();
                                }
                              },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'NAME',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: cs.onSurfaceVariant,
                                        letterSpacing: 0.8,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      name,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: alreadyApplied
                                            ? cs.primary
                                            : cs.onSurface,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    'AMOUNT',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: cs.onSurfaceVariant,
                                      letterSpacing: 0.8,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  isApplying
                                      ? Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            SizedBox(
                                              width: 14,
                                              height: 14,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                valueColor:
                                                    AlwaysStoppedAnimation<Color>(
                                                        cs.primary),
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              tr(context, "applying",
                                                  fallback: "Applying…"),
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                                color: cs.primary,
                                              ),
                                            ),
                                          ],
                                        )
                                      : Text(
                                          amount,
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            color: cs.primary,
                                          ),
                                        ),
                                ],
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
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Sheet helper widgets
// ─────────────────────────────────────────────────────────────────────────────

class _EnterButton extends StatelessWidget {
  const _EnterButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: kPrimaryColor,
          borderRadius: roundedRadiusBy5,
        ),
        child: Center(
          child: Text(
            'Enter',
            style: TextStyle(
              color: kWhiteColor,
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
        ),
      ),
    );
  }
}

class _AnimatedGuestGroup extends ConsumerStatefulWidget {
  const _AnimatedGuestGroup({
    required this.guestKey,
    required this.guestOrderLines,
    required this.index,
    required this.selectedGuestIndex,
    required this.hasMultipleGuests,
    required this.activeTabId,
    required this.animationsEnabled,
    required this.dragDropEnabled,
    required this.onDropPayload,
    required this.onGuestSelected,
    required this.buildOrderLineCard,
  });

  final String guestKey;
  final List<OrderLine> guestOrderLines;
  final int index;
  final int selectedGuestIndex;
  final bool hasMultipleGuests;
  final String? activeTabId;
  final bool animationsEnabled;
  final bool dragDropEnabled;
  final void Function(DragPayload payload) onDropPayload;
  final VoidCallback onGuestSelected;
  final Widget Function(OrderLine orderLine, int index) buildOrderLineCard;

  @override
  ConsumerState<_AnimatedGuestGroup> createState() =>
      _AnimatedGuestGroupState();
}

class _AnimatedGuestGroupState extends ConsumerState<_AnimatedGuestGroup>
    with TickerProviderStateMixin {
  GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();
  late List<OrderLine> _items;
  final Map<String, ValueNotifier<int>> _bumpSignals = {};

  Duration get _animDuration => widget.animationsEnabled
      ? const Duration(milliseconds: 200)
      : Duration.zero;

  @override
  void initState() {
    super.initState();
    _items = List<OrderLine>.from(widget.guestOrderLines);
    _ensureBumpSignals(_items);
  }

  @override
  void didUpdateWidget(covariant _AnimatedGuestGroup oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldSignature = _buildSignature(oldWidget.guestOrderLines);
    final newSignature = _buildSignature(widget.guestOrderLines);
    if (!listEquals(oldSignature, newSignature)) {
      _syncWithNewItems(widget.guestOrderLines);
    }
  }

  String _lineKey(OrderLine line, int index) {
    final id = line.orderLineId?.toString();
    if (id != null && id.isNotEmpty) return id;
    final itemId = line.itemId?.toString() ?? 'line';
    return '${itemId}_$index';
  }

  void _ensureBumpSignals(List<OrderLine> items) {
    for (var i = 0; i < items.length; i++) {
      final id = _lineKey(items[i], i);
      _bumpSignals.putIfAbsent(id, () => ValueNotifier<int>(0));
    }
  }

  List<String> _buildSignature(List<OrderLine> items) {
    return items.asMap().entries.map((entry) {
      final id = _lineKey(entry.value, entry.key);
      final qty = entry.value.quantity ?? 0;
      return '$id|$qty';
    }).toList();
  }

  void _syncWithNewItems(List<OrderLine> newItems) {
    if (!widget.animationsEnabled) {
      _hardResetList(newItems);
      return;
    }

    final oldItems = List<OrderLine>.from(_items);
    final oldIds =
        oldItems.asMap().entries.map((e) => _lineKey(e.value, e.key)).toList();
    final newIds =
        newItems.asMap().entries.map((e) => _lineKey(e.value, e.key)).toList();

    // If order/length changed significantly, reset AnimatedList to avoid
    // internal sliver assertions and index errors.
    if (oldIds.length != newIds.length || !_isSameOrder(oldIds, newIds)) {
      _hardResetList(newItems);
      return;
    }

    for (int i = oldIds.length - 1; i >= 0; i--) {
      final id = oldIds[i];
      if (!newIds.contains(id)) {
        final removedItem = _items.removeAt(i);
        _bumpSignals.remove(id);
        _listKey.currentState?.removeItem(
          i,
          (context, animation) =>
              _buildAnimatedItem(removedItem, animation, i, isRemoving: true),
          duration: _animDuration,
        );
      }
    }

    for (int i = 0; i < newItems.length; i++) {
      final id = newIds[i];
      int existingIndex = -1;
      for (final entry in _items.asMap().entries) {
        if (_lineKey(entry.value, entry.key) == id) {
          existingIndex = entry.key;
          break;
        }
      }
      if (existingIndex == -1) {
        _items.insert(i, newItems[i]);
        _bumpSignals.putIfAbsent(id, () => ValueNotifier<int>(0));
        _listKey.currentState?.insertItem(i, duration: _animDuration);
      } else {
        final oldIndex = oldIds.indexOf(id);
        // Guard against index mismatches when list length changes quickly.
        if (i >= _items.length) {
          _items.add(newItems[i]);
        } else {
          _items[i] = newItems[i];
        }
        if (oldIndex != -1) {
          final oldItem = oldItems[oldIndex];
          final oldQty = oldItem.quantity ?? 0;
          final newQty = newItems[i].quantity ?? 0;
          if (newQty > oldQty) {
            _bumpSignals[id]?.value++;
          }
        }
      }
    }
  }

  bool _isSameOrder(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  void _hardResetList(List<OrderLine> newItems) {
    setState(() {
      _items = List<OrderLine>.from(newItems);
      _listKey = GlobalKey<AnimatedListState>();
    });
    _ensureBumpSignals(_items);
  }

  @override
  Widget build(BuildContext context) {
    final dragTargetKey = ValueKey(
        'dragtarget_${widget.activeTabId ?? 'no-tab'}_${widget.guestKey}');
    final columnKey =
        ValueKey('column_${widget.activeTabId ?? 'no-tab'}_${widget.guestKey}');

    return DropZone(
      key: dragTargetKey,
      enabled: true,
      animationsEnabled: widget.animationsEnabled,
      borderRadius: const BorderRadius.all(Radius.circular(4)),
      canAccept: (payload) {
        if (payload is DragPayloadOrderLine) return true;
        if (payload is DragPayloadProduct) return widget.dragDropEnabled;
        return false;
      },
      onAccept: widget.onDropPayload,
      child: Column(
        key: columnKey,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.hasMultipleGuests)
            Builder(
              builder: (context) {
                final selected = widget.selectedGuestIndex == widget.index;
                final fg = _guestChipForeground(context);
                return SizedBox(
                  child: _buildGuestChip(
                    context,
                    label: widget.guestKey,
                    isSelected: selected,
                    showCheckmark: true,
                    onTap: () {
                      if (!selected) widget.onGuestSelected();
                    },
                  ),
                );
              },
            ),
          sizedBoxHeight(5),
          AnimatedList(
            key: _listKey,
            initialItemCount: _items.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemBuilder: (context, index, animation) =>
                _buildAnimatedItem(_items[index], animation, index),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedItem(
    OrderLine orderLine,
    Animation<double> animation,
    int index, {
    bool isRemoving = false,
  }) {
    final curved = widget.animationsEnabled
        ? CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)
        : const AlwaysStoppedAnimation<double>(1);
    final fade = widget.animationsEnabled
        ? CurvedAnimation(parent: animation, curve: Curves.easeInOut)
        : const AlwaysStoppedAnimation<double>(1);

    return SizeTransition(
      sizeFactor: curved,
      axisAlignment: -1,
      child: FadeTransition(
        opacity: fade,
        child:
            _buildDraggableOrderLine(orderLine, index, isRemoving: isRemoving),
      ),
    );
  }

  Widget _buildDraggableOrderLine(
    OrderLine orderLine,
    int index, {
    bool isRemoving = false,
  }) {
    final lineId = _lineKey(orderLine, index);
    final bumpSignal = _bumpSignals[lineId]?.value ?? 0;
    final draggableKey = ValueKey(
        'draggable_${widget.activeTabId ?? 'no-tab'}_${widget.guestKey}_${lineId}_idx$index');

    final card = OrderLineBumpWrapper(
      bumpSignal: bumpSignal,
      animationsEnabled: widget.animationsEnabled,
      child: widget.buildOrderLineCard(orderLine, index),
    );

    // Drag between guests must always work when multiple guests are enabled.
    // Product drag/drop is still controlled by the feature flag (handled at DropZone).
    if (!widget.hasMultipleGuests || isRemoving) {
      return card;
    }

    return Draggable<DragPayload>(
      key: draggableKey,
      data: DragPayloadOrderLine(
        fromGuestId: widget.guestKey,
        lineId: lineId,
        orderLine: orderLine,
      ),
      feedback: DragFeedbackContainer(
        borderRadius: const BorderRadius.all(Radius.circular(5)),
        child: Material(
          color: kWhiteColor,
          child: SizedBox(
            width: 220,
            child: Padding(
              padding: EdgeInsets.all(kPaddingSmall),
              child: Text(
                orderLine.name ?? '',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12),
              ),
            ),
          ),
        ),
      ),
      onDragStarted: () {
        widget.onGuestSelected();
        ref.read(isDraggingOrderLineProvider.notifier).state = true;
        if (widget.animationsEnabled) {
          HapticFeedback.lightImpact();
        }
      },
      onDragEnd: (details) {
        ref.read(isDraggingOrderLineProvider.notifier).state = false;
      },
      onDragCompleted: () {
        ref.read(isDraggingOrderLineProvider.notifier).state = false;
      },
      childWhenDragging: DragGhost(
        borderRadius: const BorderRadius.all(Radius.circular(5)),
        child: card,
      ),
      child: card,
    );
  }
}

class OrderLineBumpWrapper extends StatefulWidget {
  const OrderLineBumpWrapper({
    super.key,
    required this.child,
    required this.bumpSignal,
    required this.animationsEnabled,
  });

  final Widget child;
  final int bumpSignal;
  final bool animationsEnabled;

  @override
  State<OrderLineBumpWrapper> createState() => _OrderLineBumpWrapperState();
}

class _OrderLineBumpWrapperState extends State<OrderLineBumpWrapper>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  int _lastSignal = 0;

  @override
  void initState() {
    super.initState();
    _lastSignal = widget.bumpSignal;
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
    );
    _scale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 1.06)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 60,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.06, end: 1.0)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 40,
      ),
    ]).animate(_controller);
  }

  @override
  void didUpdateWidget(covariant OrderLineBumpWrapper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.bumpSignal != _lastSignal && widget.animationsEnabled) {
      _lastSignal = widget.bumpSignal;
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.animationsEnabled) {
      return widget.child;
    }

    return ScaleTransition(
      scale: _scale,
      child: widget.child,
    );
  }
}
