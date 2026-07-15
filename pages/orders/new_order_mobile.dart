// ignore_for_file: use_build_context_synchronously
import 'dart:async';
import 'package:resturantpos/constants.dart';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart' as myProvider;
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/models/category.dart';
import 'package:resturantpos/models/customer.dart';
import 'package:resturantpos/pages/orders/current_orders.dart';
import 'package:resturantpos/pages/restaurant/restaurant_tables.dart';
import 'package:resturantpos/pages/orders/payments/pos_payment_panel.dart';
import 'package:resturantpos/pages/orders/payments/production_payment_panel.dart';
import 'package:resturantpos/services/api_services.dart';
import 'package:resturantpos/repositories/orders/order_repository.dart';
import 'package:resturantpos/services/log_service.dart';
import 'package:resturantpos/services/order/order_calculator_service.dart';
import 'package:resturantpos/utils.dart';
import 'package:resturantpos/utils/print_to_kitchen_helpers.dart';
import 'package:resturantpos/widgets/components/order%20components/order_tabs_bar.dart';
import '../../barcode_engine/barcode_engine.dart';
import 'package:resturantpos/widgets/components/product_search_popup.dart';
import 'package:resturantpos/widgets/components/number_of_guests_dialog.dart';
import 'package:resturantpos/widgets/components/customer_name_at_new_order_dialog.dart';
import 'package:resturantpos/widgets/components/drag_drop_barrier.dart';
import 'package:resturantpos/widgets/custom_button.dart';
import 'package:sunmi_printer_plus/column_maker.dart';
import 'package:sunmi_printer_plus/enums.dart';
import 'package:sunmi_printer_plus/sunmi_printer_plus.dart';
import 'package:sunmi_printer_plus/sunmi_style.dart';
import 'package:syncfusion_flutter_core/theme.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';
import 'package:uuid/uuid.dart';
import '../../blocs/order_blocs/pos_order_line_counter_cubit.dart';
import '../../constants.dart';
import '../../data/matrix_data_source.dart';
import '../../controllers/order/orderline_ui_providers.dart';
import '../../controllers/order/order_line_controller.dart';
import '../../controllers/order/pos_order_state_notifier.dart';
import '../../controllers/order/order_tabs_controller.dart';
import '../../controllers/order/multi_order_state_notifier.dart';
import '../../models/order_tab.dart';
import '../../global/global_data.dart';
import '../../global/global_functions.dart';
import '../../global/salesman_selection.dart';
import '../../models/item.dart';
import '../../models/order_line.dart';
import '../../models/user.dart';
import '../../widgets/components/combo_list_group_dialog.dart';
import '../../controllers/combos/combo_list_groups_provider.dart';
import '../../widgets/components/global_components.dart';
import '../../widgets/components/product_info_dialog.dart';
import '../../widgets/components/generic_product_dialog.dart';
import '../../widgets/components/pos_item_card.dart';
import '../../widgets/components/pos_category_card.dart';
import 'split_order.dart';
import '../../widgets/custom_cupertino_dialog.dart';
import '../../widgets/order_item_Card.dart';
import '../../widgets/simple_cupertino_dialog.dart';
import '../../widgets/single_button_alert_cupertino_ok_dialog.dart';
import '../../widgets/reusable_input.dart';
import '../auth/customer_info.dart';
import '../management/customer management/select_customer.dart';
import '../printing page/pdf_api.dart';
import "package:pdf/widgets.dart" as pw;
import 'package:printing/printing.dart';
import '../restaurant/select_table.dart';
import '../users and employees/time_clock.dart';
import 'orders.dart';
import '../../widgets/components/order components/reusable_order_line_component.dart';
import '../../widgets/components/order components/drag_payloads.dart';
import '../../widgets/components/order components/drag_drop_widgets.dart';
import '../../widgets/components/order components/modifier_drag_zone.dart';
import '../../widgets/components/order components/order_line_delay_selector.dart';
import '../../widgets/components/order components/order_line_ingredients_selector.dart';
import '../../widgets/components/general/custom_back_button.dart';
import '../../widgets/components/promotions/promotion_popup_component.dart';
import '../../controllers/promotions/promotions_provider.dart';
import '../../controllers/items/item_providers.dart';
import '../../utils/order_helpers.dart';
import '../../utils/product_modifiers_helpers.dart';
import 'components/matrix_component.dart' as shared_matrix;

/// Queued add request when user taps products faster than addOrderLine completes.
class _PendingAddOrderLine {
  final Product item;
  final double? quantityOverride;
  final Map<String, dynamic>? forcedMatrix;
  final bool skipMatrixDialog;
  _PendingAddOrderLine(this.item,
      {this.quantityOverride,
      this.forcedMatrix,
      this.skipMatrixDialog = false});
}

class NewOrderMobileScreen extends ConsumerStatefulWidget {
  const NewOrderMobileScreen(
      {super.key,
      this.position,
      this.order,
      this.payFromDineIn,
      this.isPickUp,
      this.isDelivery,
      this.orderStatusId,
      this.customerNameStepCompleted = false});

  final Map? position;
  final Map? order;
  final bool? payFromDineIn;
  final bool? isDelivery;
  final bool? isPickUp;
  final int? orderStatusId;

  /// True when [CustomerInfoPage] was already shown (e.g. from home / current orders).
  final bool customerNameStepCompleted;

  @override
  _NewOrderMobileScreenState createState() => _NewOrderMobileScreenState();
}

class _NewOrderMobileScreenState extends ConsumerState<NewOrderMobileScreen>
    with TickerProviderStateMixin {
  int offset = 0;
  bool showCategories = false;
  bool modifiersVisible = false;
  bool productsVisible = false;
  List posItems = [];
  List helpingItems = [];
  int? selectedIndex;
  double selQuantity = 1;
  Timer? _searchDebounce;
  Timer? _searchRefocusTimer;
  bool _isLoadingOrder =
      false; // Flag to prevent auto-refocus during order loading
  String? _pendingCustomerNameAtNewOrder;
  final scrollController = ScrollController();
  final categoryScrollController = ScrollController();
  final orderLinesScrollController = ScrollController();
  final List<int> qtyAmounts = [0, 1, 2, 3, 4, 6, 7, 8, 9, 10, 11];
  TextEditingController txtTax = TextEditingController(text: "0");
  late String selDate;
  double discount = 0.0;
  var txtSearch = TextEditingController();
  var txtCustomer = TextEditingController();
  double totalTax = 0.0;
  var txtCustomQtyAmount = TextEditingController();
  double totalOrder = 0.0;
  double subTotal = 0.0;
  bool paymentVisible = false;
  double selectedCashCard = 0.0;
  final txtTotalOrder = TextEditingController();

  // final txtBalance = TextEditingController();
  final txtReceived = TextEditingController(text: "0");
  final txtDue = TextEditingController();
  final txtChange = TextEditingController(text: "0");

  Map? lastOrder;
  Map? selectedTable;
  Map<String, dynamic>? _activeModifierItem;
  List _activeItemModifiers = [];

  /// True after user starts dragging a modifier while the inline zone is open; shows Done under order lines.
  bool _modifierDragSessionActive = false;

  bool isUpdating = false;

  // Administration flag: whether to show & calculate modifier prices
  bool get _showModifiersWithPrice =>
      getLocalAdministrationByName(showModifiersWithPriceKey)?['value'] ==
      'true';

  bool get _showProductsAndCategoriesHorizontal =>
      getLocalAdministrationByName(
          showProductsAndCategoriesHorizontalKey)?["administrationValue"] ==
      "true";

  List<ItemCategory> allCategories = [];
  var oldOrderLines = [];
  var txtGuestNo = TextEditingController(text: numberOfGuests.toString());
  List<ItemCategory> parentCategories = [];
  // Order-type toggle: 0 Dine in, 1 Pick up, 2 Delivery, 3 Retail.
  List<bool> toggleValues = List.generate(4, (_) => false);
  List<OrderLine> posOrderLines = [];
  List posPaymentTypes = [];
  List posCurrencyTypes = [];
  Map? selectedPaymentType;
  int? selectedPaymentIndex;
  double currencyValue = 0.0;
  bool isPayed = false;
  bool isPartiallyPaid = false;
  var selPaymentTypes = [];
  var selPaymentIndexes = [];

  // Global toggle for "info" mode (i button) on mobile
  bool _infoModeEnabled = false;

  bool isDelivery = false;
  bool isPickup = false;
  var isTipPercentage = false;
  var isDiscountPercentage = false;
  double totalTip = 0;
  bool printBinded = false;
  int paperSize = 0;
  String serialNumber = "";
  String printerVersion = "";
  String tipPercentage = "";
  var txtTip = TextEditingController(text: "0");
  var txtDiscount = TextEditingController(text: "0");
  var txtTotalPayed = TextEditingController();
  bool isPrinted = false;
  bool isPrintedToKitchen = false;
  String printedToKitchenDate = '';
  ItemCategory? selectedCategory;
  final List<String> stack = [];
  Map<String, List<ItemCategory>> categoryTree = {};
  Map? signedBranch;
  ScrollController matrixDataGridController = ScrollController();
  User? signedUser;

  late GlobalData globalDataProvider;
  // orderStateProvider is no longer needed - using Riverpod state notifier instead
  // late PosOrderState orderStateProvider;
  bool isLoadingFastCashPayment = false;
  bool _isLoadingPrintToKitchen = false;
  final OrderRepository _orderRepository = OrderRepository();

  /// Pending order line saves (temp id -> completer). Used for optimistic add: show modifier dialog immediately while save runs in background.
  final Map<String, Completer<String?>> _pendingOrderLineSaves = {};

  /// Queue for addOrderLine when user taps products faster than saves complete; process one after another.
  final List<_PendingAddOrderLine> _addOrderLineQueue = [];

  /// When true, [addOrderLine]'s `finally` skips draining the queue until modifier
  /// UI finishes (dialog dismiss or inline [ModifierDragZone] hidden).
  bool _deferAddOrderLineQueueDrainForModifier = false;

  // Administration flag: whether multi-tab orders are enabled
  bool get _enableMultiTabsOrder =>
      getLocalAdministrationByName(
          enableMultiTabsOrderKey)?["administrationValue"] ==
      "true";

  bool get _isDragDropEnabled =>
      getLocalAdministrationByName(
          dragAndDropProductKey)?["administrationValue"] ==
      "true";

  bool get _animationsEnabled =>
      getLocalAdministrationByName(
          enableAnimationsKey)?["administrationValue"] ==
      "true";

  // Inline modifiers render in the product area for BOTH modes:
  // drag-and-drop (drag tiles onto the order line) and tap-select (tap tiles).
  bool get _showInlineModifiers =>
      _activeModifierItem != null && _activeItemModifiers.isNotEmpty;

  String? _resolveItemMatrixId(Product item) {
    String? findId(Map? m) {
      if (m == null) return null;
      final value = m["r_item_matrix_id"] ??
          m["rItemMatrixId"] ??
          m["item_matrix_id"] ??
          m["itemMatrixId"] ??
          m["itemMatrixID"];
      final s = value?.toString();
      return (s != null && s.trim().isNotEmpty) ? s : null;
    }

    final byPosItems = posItems.cast<dynamic>().firstWhere(
          (e) =>
              (e["item_id"] ?? e["id"])?.toString() == item.itemId?.toString(),
          orElse: () => null,
        );
    final posId = findId(byPosItems);
    if (posId != null) return posId;

    final byAllItems = items.cast<dynamic>().firstWhere(
          (e) =>
              (e["item_id"] ?? e["id"])?.toString() == item.itemId?.toString(),
          orElse: () => null,
        );
    return findId(byAllItems);
  }

  bool _isTapAddBlocked() {
    if (!_isDragDropEnabled) return false;
    showErrorSnackBar(context, Locales.string(context, 'drag_and_drop_enabled_message'));
    return true;
  }

  // Helper to get current order state from Riverpod (single source of truth)
  PosOrderStateData _getOrderState() {
    return ref.read(posOrderStateNotifierProvider);
  }

  // Safe parsing helpers - using shared utility
  double? _safeParseDouble(String? value, {double? defaultValue}) =>
      OrderParsingHelpers.safeParseDouble(value, defaultValue: defaultValue);

  int? _safeParseInt(String? value, {int? defaultValue}) =>
      OrderParsingHelpers.safeParseInt(value, defaultValue: defaultValue);

  Future<void> _openNumberOfGuestsPicker() async {
    final initial =
        _safeParseInt(txtGuestNo.text, defaultValue: numberOfGuests) ??
            numberOfGuests;
    final v = await showNumberOfGuestsDialog(
      context: context,
      initialCount: initial,
      minCount: 1,
    );
    if (!mounted) return;
    if (v != null && v != numberOfGuests) {
      final notifier = ref.read(posOrderStateNotifierProvider.notifier);
      final oldCount = numberOfGuests;

      setState(() {
        numberOfGuests = v;
        txtGuestNo.text = v.toString();
      });

      if (v > oldCount) {
        // Add new empty splits for the additional guests
        for (int i = 0; i < (v - oldCount); i++) {
          notifier.addSplit();
        }
      } else if (v < oldCount) {
        // Remove empty trailing guest splits (only empty ones to avoid data loss)
        final orderState = ref.read(posOrderStateNotifierProvider);
        final keys = orderState.splitLists.keys.toList();
        int toRemove = oldCount - v;
        for (int i = keys.length - 1; i >= 0 && toRemove > 0; i--) {
          final key = keys[i];
          final lines = orderState.splitLists[key] ?? [];
          if (lines.isEmpty) {
            final updated = Map<String, List<OrderLine>>.from(
                ref.read(posOrderStateNotifierProvider).splitLists);
            updated.remove(key);
            notifier.setSplitLists(updated, v);
            toRemove--;
          }
        }
      }
    }
  }

  bool isLoadingFastCreditCardPayment = false;
  bool isLoadingFastOnAccountPayment = false;
  var selectedSurcharges = [];
  var txtBarcode = TextEditingController();
  var focusBarCode = FocusNode();
  // True when the user tapped the barcode field to type manually. While set,
  // the soft keyboard is allowed to show; programmatic/scanner focus keeps it
  // hidden so the on-screen keyboard doesn't cover the product grid.
  bool _barcodeManualEntry = false;

  void _ensureSelectedCustomer() {
    final requireCustomerName = getLocalAdministrationByName(
            customerNameAtNewOrderKey)?["administrationValue"] ==
        "true";

    // Check ShowCustomerSelectionMethode value
    final showCustomerSelectionMethode =
        getLocalAdministrationByName(showCustomerSelectionMethodeKey);
    final selectionMethod = showCustomerSelectionMethode != null
        ? showCustomerSelectionMethode["administrationValue"]
        : "0";

    bool hasCustomer() =>
        selectedCustomer != null &&
        (selectedCustomer!.customerId).toString().trim().isNotEmpty;

    if (!hasCustomer() && selectedCustomerForNewOrder != null) {
      try {
        selectedCustomer = Customer.fromJson(
            Map<String, dynamic>.from(selectedCustomerForNewOrder!));
      } catch (e) {
        debugPrint('Failed to parse selected customer (mobile): $e');
      }
    }

    // If value is 0 (No Selection), automatically use walking customer
    if (!hasCustomer() && selectionMethod == "0") {
      final walking = customers.cast<Map<String, dynamic>>().firstWhere(
          (c) =>
              (c['customerId'] ?? c['customer_id'] ?? '').toString() ==
              walkingCustomerId,
          orElse: () => <String, dynamic>{});
      if (walking.isNotEmpty) {
        try {
          selectedCustomer = Customer.fromJson(walking);
          selectedCustomerForNewOrder ??= walking;
        } catch (e) {
          debugPrint('Failed to assign walking customer (mobile): $e');
        }
      } else {
        final fallback = {
          'customerId': walkingCustomerId,
          'firstName': walkingCustomerName,
          'surname': '',
          'email': '',
          'contactMobilePhone': '',
          'contactHomePhone': '',
          'isCompany': false,
          'isActive': true,
        };
        selectedCustomer = Customer.fromJson(fallback);
        selectedCustomerForNewOrder ??= fallback;
      }
    } else if (!hasCustomer() && selectionMethod != "0") {
      // For other values, only set walking customer if not required
      final walking = customers.cast<Map<String, dynamic>>().firstWhere(
          (c) =>
              (c['customerId'] ?? c['customer_id'] ?? '').toString() ==
              walkingCustomerId,
          orElse: () => <String, dynamic>{});
      if (walking.isNotEmpty && !requireCustomerName) {
        try {
          selectedCustomer = Customer.fromJson(walking);
          selectedCustomerForNewOrder ??= walking;
        } catch (e) {
          debugPrint('Failed to assign walking customer (mobile): $e');
        }
      } else if (!requireCustomerName) {
        final fallback = {
          'customerId': walkingCustomerId,
          'firstName': walkingCustomerName,
          'surname': '',
          'email': '',
          'contactMobilePhone': '',
          'contactHomePhone': '',
          'isCompany': false,
          'isActive': true,
        };
        selectedCustomer = Customer.fromJson(fallback);
        selectedCustomerForNewOrder ??= fallback;
      }
    }

    if (hasCustomer()) {
      txtCustomer.text =
          '${selectedCustomer!.firstname} ${selectedCustomer!.surname}'.trim();
      if (mounted) {
        setState(() {});
      }
    }
  }

  void _onInlineModifiersDone() {
    setState(() {
      modifiersVisible = false;
      _modifierDragSessionActive = false;
    });
    _drainAddOrderLineQueueIfAny();
  }

  Future<void> _setActiveModifierZone(Product item) async {
    var modifiers = modifiersForProductSyncOrEmpty(item);
    if (modifiers.isEmpty) {
      modifiers = getModifiersForItem(item.itemId);
    }
    if (modifiers.isEmpty && productRequestsModifiersFromApi(item)) {
      modifiers = await loadModifiersForItem(item.itemId);
    }
    if (modifiers.isEmpty || !mounted) return;

    setState(() {
      _activeModifierItem = Map<String, dynamic>.from(item.toJson());
      _activeItemModifiers = List.from(modifiers);
      modifiersVisible = true;
      _modifierDragSessionActive = false;
    });

    final orderState = _getOrderState();
    try {
      final latestOrderLine = orderState.posOrderLines.lastWhere(
          (line) => line.itemId == item.itemId,
          orElse: () => OrderLine(itemId: ""));
      if (latestOrderLine.itemId != null &&
          latestOrderLine.itemId!.isNotEmpty) {
        ref.read(selectedOrderLineProvider.notifier).state = latestOrderLine;
      }
    } catch (_) {}
  }

  void _updateModifierZoneFromSelectedOrderLine(OrderLine? orderLine) {
    if (orderLine == null ||
        orderLine.itemId == null ||
        orderLine.itemId!.isEmpty) return;
    final itemId = orderLine.itemId.toString();
    dynamic found;
    for (var e in helpingItems) {
      final id = (e["item_id"] ?? e["id"])?.toString();
      if (id == itemId) {
        found = e;
        break;
      }
    }
    Map<String, dynamic> itemMap;
    if (found != null) {
      itemMap = found is Map
          ? Map<String, dynamic>.from(found)
          : Map<String, dynamic>.from((found as Product).toJson());
    } else {
      itemMap = {
        "item_id": itemId,
        "name": orderLine.name ?? "",
        "id": itemId,
      };
    }

    void applyModifiers(List<dynamic> modifiers) {
      if (modifiers.isEmpty || !mounted) return;
      if (ref.read(selectedOrderLineProvider)?.itemId?.toString() != itemId) {
        return;
      }
      setState(() {
        _activeModifierItem = itemMap;
        _activeItemModifiers = List.from(modifiers);
        modifiersVisible = true;
        _modifierDragSessionActive = false;
      });
    }

    if (found is Product) {
      final embedded = modifiersForProductSyncOrEmpty(found);
      if (embedded.isNotEmpty) {
        applyModifiers(embedded);
        return;
      }
      final cached = getModifiersForItem(itemId);
      if (cached.isNotEmpty) {
        applyModifiers(cached);
        return;
      }
      if (productRequestsModifiersFromApi(found)) {
        loadModifiersForItem(itemId).then((list) {
          if (!mounted) return;
          if (ref.read(selectedOrderLineProvider)?.itemId?.toString() !=
              itemId) {
            return;
          }
          applyModifiers(list);
        });
      }
      return;
    }

    final cached = getModifiersForItem(itemId);
    if (cached.isNotEmpty) {
      applyModifiers(cached);
      return;
    }
    if (itemMapRequestsModifiersFromApi(itemMap)) {
      loadModifiersForItem(itemId).then((list) {
        if (!mounted) return;
        if (ref.read(selectedOrderLineProvider)?.itemId?.toString() != itemId) {
          return;
        }
        applyModifiers(list);
      });
    }
  }

  Future<void> _applyModifierToSelectedLine(
      OrderLine orderLine, Map<String, dynamic> modifier) async {
    final modifierId =
        modifier["modifier_id"] ?? modifier["id"] ?? modifier["modifierId"];
    if (modifierId == null ||
        orderLine.orderLineId == null ||
        orderLine.orderLineId!.isEmpty) {
      return;
    }

    // Resolve real order line id when line was added optimistically (pending-xxx)
    String? orderLineId = orderLine.orderLineId;
    if (orderLineId!.startsWith('pending-')) {
      final completer = _pendingOrderLineSaves[orderLineId];
      if (completer != null) {
        orderLineId = await completer.future;
        if (orderLineId == null || orderLineId.isEmpty) {
          if (mounted) {
            showErrorSnackBar(context,
                'Order line is still saving. Please try again in a moment.');
          }
          return;
        }
      }
    }

    final alreadySelected = orderLine.modifiers.any((m) =>
        (m["modifier_id"] ?? m["id"] ?? m["modifierId"])?.toString() ==
        modifierId.toString());
    if (alreadySelected) return;

    await addItemModifier(modifierId, orderLineId);

    orderLine.modifiers.add(modifier);

    if (_showModifiersWithPrice && orderLine.price != null) {
      final price =
          double.tryParse(modifier["price"]?.toString() ?? "0") ?? 0.0;
      orderLine.price = (orderLine.price ?? 0.0) + price;
    }

    ref
        .read(posOrderStateNotifierProvider.notifier)
        .updateOrderLineInAll(orderLine);
    calculateTotalAndSubTotal();
  }

  /// Removes [modifier] from [orderLine] (inline tap-select untap) and persists.
  /// Optimistically adds [modifier] to [orderLine]: the UI updates instantly,
  /// then the change is persisted in the background and rolled back on failure.
  /// Returns when the background save resolves (so callers can show a sync hint).
  Future<void> _persistAddOptimistic(
      OrderLine orderLine, Map<String, dynamic> modifier) async {
    final modifierId =
        modifier["modifier_id"] ?? modifier["id"] ?? modifier["modifierId"];
    if (modifierId == null) return;
    final already = orderLine.modifiers.any((m) =>
        (m["modifier_id"] ?? m["id"] ?? m["modifierId"])?.toString() ==
        modifierId.toString());
    if (already) return;

    final double addedPrice =
        double.tryParse(modifier["price"]?.toString() ?? "0") ?? 0.0;

    // Optimistic local update (synchronous → instant feedback).
    orderLine.modifiers.add(modifier);
    if (_showModifiersWithPrice && orderLine.price != null) {
      orderLine.price = (orderLine.price ?? 0.0) + addedPrice;
    }
    ref
        .read(posOrderStateNotifierProvider.notifier)
        .updateOrderLineInAll(orderLine);
    calculateTotalAndSubTotal();
    if (mounted) {
      setState(() {});
      orderLineGlobalKey.currentState?.setState(() {});
    }

    // Persist in the background.
    try {
      String? orderLineId = orderLine.orderLineId;
      if (orderLineId != null && orderLineId.startsWith('pending-')) {
        final completer = _pendingOrderLineSaves[orderLineId];
        if (completer != null) orderLineId = await completer.future;
      }
      if (orderLineId == null || orderLineId.isEmpty) {
        throw Exception('Order line not saved');
      }
      await addItemModifier(modifierId, orderLineId);
    } catch (_) {
      // Roll back the optimistic add.
      orderLine.modifiers.removeWhere((m) =>
          (m["modifier_id"] ?? m["id"] ?? m["modifierId"])?.toString() ==
          modifierId.toString());
      if (_showModifiersWithPrice && orderLine.price != null) {
        orderLine.price = (orderLine.price ?? 0.0) - addedPrice;
      }
      ref
          .read(posOrderStateNotifierProvider.notifier)
          .updateOrderLineInAll(orderLine);
      calculateTotalAndSubTotal();
      if (mounted) {
        setState(() {});
        orderLineGlobalKey.currentState?.setState(() {});
        showErrorSnackBar(context, 'Failed to add modifier. Please try again.');
      }
    }
  }

  /// Optimistically removes [modifier] from [orderLine] (instant), persisting
  /// the removal in the background and restoring it on failure.
  Future<void> _persistRemoveOptimistic(
      OrderLine orderLine, Map modifier) async {
    final modifierId =
        modifier["modifier_id"] ?? modifier["id"] ?? modifier["modifierId"];
    if (modifierId == null) return;

    final removed = orderLine.modifiers
        .where((m) =>
            (m["modifier_id"] ?? m["id"] ?? m["modifierId"])?.toString() ==
            modifierId.toString())
        .toList();
    if (removed.isEmpty) return;
    double removedPrice = 0.0;
    for (final m in removed) {
      removedPrice += double.tryParse(m["price"]?.toString() ?? "0") ?? 0.0;
    }

    // Optimistic local removal.
    orderLine.modifiers.removeWhere((m) =>
        (m["modifier_id"] ?? m["id"] ?? m["modifierId"])?.toString() ==
        modifierId.toString());
    if (_showModifiersWithPrice && orderLine.price != null) {
      orderLine.price = (orderLine.price ?? 0.0) - removedPrice;
    }
    ref
        .read(posOrderStateNotifierProvider.notifier)
        .updateOrderLineInAll(orderLine);
    calculateTotalAndSubTotal();
    if (mounted) {
      setState(() {});
      orderLineGlobalKey.currentState?.setState(() {});
    }

    // Persist in the background.
    try {
      String? orderLineId = orderLine.orderLineId;
      if (orderLineId != null && orderLineId.startsWith('pending-')) {
        final completer = _pendingOrderLineSaves[orderLineId];
        if (completer != null) orderLineId = await completer.future;
      }
      if (orderLineId == null || orderLineId.isEmpty) {
        throw Exception('Order line not saved');
      }
      await _orderRepository.removeModifier(modifierId, orderLineId);
    } catch (_) {
      // Restore the optimistically removed modifier(s).
      orderLine.modifiers.addAll(removed);
      if (_showModifiersWithPrice && orderLine.price != null) {
        orderLine.price = (orderLine.price ?? 0.0) + removedPrice;
      }
      ref
          .read(posOrderStateNotifierProvider.notifier)
          .updateOrderLineInAll(orderLine);
      calculateTotalAndSubTotal();
      if (mounted) {
        setState(() {});
        orderLineGlobalKey.currentState?.setState(() {});
        showErrorSnackBar(
            context, 'Failed to remove modifier. Please try again.');
      }
    }
  }

  /// Tap handler for inline (non drag-drop) modifier tiles: optimistically
  /// toggles the tapped modifier on the currently selected order line.
  Future<void> _onInlineModifierTap(Map modifier) async {
    final orderLine = ref.read(selectedOrderLineProvider);
    if (orderLine == null) return;
    final modifierId =
        (modifier["modifier_id"] ?? modifier["id"] ?? modifier["modifierId"])
            ?.toString();
    if (modifierId == null || modifierId.isEmpty) return;

    final isSelected = orderLine.modifiers.any((m) =>
        (m["modifier_id"] ?? m["id"] ?? m["modifierId"])?.toString() ==
        modifierId);

    if (isSelected) {
      await _persistRemoveOptimistic(orderLine, modifier);
    } else {
      // Single-select group: clear the other option(s) in the background.
      if (modifier["modifier_group_unique_option"] == true) {
        final groupId = modifier["modifier_group_id"]?.toString();
        if (groupId != null && groupId.isNotEmpty) {
          final siblings = orderLine.modifiers
              .where((m) =>
                  m["modifier_group_id"]?.toString() == groupId &&
                  (m["modifier_id"] ?? m["id"] ?? m["modifierId"])
                          ?.toString() !=
                      modifierId)
              .toList();
          for (final m in siblings) {
            unawaited(_persistRemoveOptimistic(orderLine, m));
          }
        }
      }
      await _persistAddOptimistic(
          orderLine, Map<String, dynamic>.from(modifier));
    }
  }

  /// Builds the inline modifier panel shown in the product area. Supports both
  /// drag-and-drop and tap-select depending on the administration flag.
  Widget _buildInlineModifierZone() {
    final activeLine = ref.watch(selectedOrderLineProvider);
    final Set<String> selectedIds = <String>{};
    if (!_isDragDropEnabled && activeLine != null) {
      for (final m in activeLine.modifiers) {
        final id =
            (m["modifier_id"] ?? m["id"] ?? m["modifierId"])?.toString();
        if (id != null && id.isNotEmpty) selectedIds.add(id);
      }
    }
    return ModifierDragZone(
      item: _activeModifierItem!,
      itemModifiers: _activeItemModifiers,
      dragDropEnabled: _isDragDropEnabled,
      animationsEnabled: _animationsEnabled,
      tapSelectEnabled: !_isDragDropEnabled,
      selectedModifierIds: selectedIds,
      onModifierTap: !_isDragDropEnabled ? _onInlineModifierTap : null,
      onDone: !_isDragDropEnabled ? _onInlineModifiersDone : null,
      onModifierDragStarted: () {
        if (mounted) {
          setState(() => _modifierDragSessionActive = true);
        }
      },
    );
  }

  /// The split-list key used for the first guest bucket of a brand-new order.
  ///
  /// When the order already has a real (non-walking) customer selected, the
  /// bucket is named after that customer so the Split screen shows the customer
  /// instead of the generic "Guest-1" placeholder.
  String _initialGuestKey() {
    final c = selectedCustomer;
    final id = c?.customerId.toString().trim() ?? '';
    // Only an explicitly picked customer should name the bucket. The auto
    // assigned defaults (walking / dine-in / pick-up / delivery placeholder)
    // are the "same name on every order", so they fall back to "Guest-1".
    final isDefaultCustomer = id.isEmpty ||
        id == walkingCustomerId ||
        id == dineInCustomer ||
        id == pickUpCustomer ||
        id == deliveryCustomer;
    if (c != null && !isDefaultCustomer) {
      String name;
      if (c.isCompany && c.company.trim().isNotEmpty) {
        name = c.company.trim();
      } else {
        name = '${c.firstname} ${c.surname}'.trim();
      }
      if (name.isNotEmpty) return name;
    }
    return "Guest-1";
  }

  /// Ensures orderId is synced from active tab and splitLists has at least "Guest-1"
  /// Returns true if initialization succeeded, false otherwise
  Future<bool> _ensureOrderInitialized() async {
    // Always sync orderId from active tab (not just if null) to ensure consistency
    if (_enableMultiTabsOrder) {
      final tabsController = ref.read(orderTabsControllerProvider);
      final activeTab = tabsController.activeTab;
      if (activeTab?.orderId != null) {
        orderId = activeTab!.orderId;
        if (activeTab.orderNo != null) {
          orderNo = activeTab.orderNo;
        }
      } else if (orderId == null) {
        // No order exists for this tab - create one
        await saveInitialOrder();
        if (orderId == null) {
          if (mounted) {
            showErrorSnackBar(
                context, "Failed to create order. Please try again.");
          }
          return false;
        }
      }
    } else {
      // Multi-tabs disabled - create order if needed
      if (orderId == null) {
        await saveInitialOrder();
        if (orderId == null) {
          if (mounted) {
            showErrorSnackBar(
                context, "Failed to create order. Please try again.");
          }
          return false;
        }
      }
    }

    // Ensure splitLists has at least "Guest-1" before accessing it
    final orderState = _getOrderState();
    final currentSplitLists = orderState.splitLists;

    if (currentSplitLists.isEmpty) {
      // Initialize splitLists with the first guest bucket. Named after the
      // selected customer when one is set, otherwise the default "Guest-1".
      ref
          .read(posOrderStateNotifierProvider.notifier)
          .updateState(orderState.copyWith(
            splitLists: {_initialGuestKey(): const <OrderLine>[]},
            numGuests: 1,
          ));
    }

    // Validate selectedGuestIndex is within bounds
    final updatedState = _getOrderState();
    final updatedSplitLists = updatedState.splitLists;
    if (selectedGuestIndex < 0 ||
        selectedGuestIndex >= updatedSplitLists.length) {
      // Reset to 0 if out of bounds
      selectedGuestIndex = 0;
    }

    return true;
  }

  /// Cancel the active tab order using the controller.
  /// Uses the controller's closeTabWithOrder method for consistency.
  /// Returns true if tab was cancelled, false if we should use normal clearOrder flow.
  Future<bool> _cancelActiveTabOrder() async {
    if (!_enableMultiTabsOrder || !mounted) return false;

    final tabsController = ref.read(orderTabsControllerProvider);
    final tabs = tabsController.tabs;

    // Only handle tab cancellation if there's more than 1 tab
    if (tabs.length <= 1) return false;

    final activeTab = tabsController.activeTab;
    if (activeTab == null) return false;

    // Use controller's closeTabWithOrder method
    // For cancel order flow, we skip confirmation (user already confirmed via cancel button)
    final result = await tabsController.closeTabWithOrder(
      tabId: activeTab.id,
      orderRepository: _orderRepository,
      showConfirmDialog: () async {
        // Skip confirmation for cancel order flow - user already confirmed
        return true;
      },
      onError: (error) {
        if (mounted) {
          showError(error.toString(), context);
        }
      },
    );

    return result.wasClosed;
  }

  Future<void> _showCancelOrderDialog() async {
    showCupertinoDialog(
      barrierDismissible: true,
      context: context,
      builder: (_) => SimpleCupertinoDialog(
        alertText: "Do you want to cancel the order",
        contentText: "The order items and modifiers will be lost",
        yesPressed: () async {
          Navigator.pop(context); // Close dialog first

          // If multi-tabs enabled and more than 1 tab, cancel only active tab
          final tabCancelled = await _cancelActiveTabOrder();

          if (!tabCancelled) {
            // Normal flow: single tab or multi-tabs disabled.
            // Explicitly await the cancel API so errors are surfaced.
            await _cancelOrderOnServer();
            _clearOrderLocalState();
            if (_enableMultiTabsOrder) {
              try {
                ref.read(orderTabsControllerProvider).clearAllTabsAndStates();
              } catch (e) {
                debugPrint('Error clearing tab state: $e');
              }
            }
            await Future.delayed(const Duration(milliseconds: 100));
            if (mounted && Navigator.canPop(context)) {
              Navigator.pop(context, widget.order != null ? false : true);
            }
          }
          // If tabCancelled is true, we already handled tab switching
        },
        noPressed: () => Navigator.pop(context),
      ),
    );
  }

  /// Cancel the backend order for the current [orderId], if one exists and
  /// this is a new (not pre-existing) order.  Errors are caught and logged
  /// so the local clear always proceeds regardless of server state.
  Future<void> _cancelOrderOnServer() async {
    // Use widget.order's id when editing an existing order, otherwise use the
    // locally-created orderId.  Both paths must hit the server — the user
    // explicitly pressed "Cancel Order".
    final idToCancel = orderId ?? widget.order?["order_id"];
    if (idToCancel == null) return;
    try {
      showLoadingProgress(context);
      await _orderRepository.cancelOrder(idToCancel);
    } catch (e) {
      debugPrint('cancelOrder error (will still clear locally): $e');
      await LogService().log('ERROR', 'cancelOrder failed: ${e.toString()}');
    } finally {
      if (mounted) Navigator.pop(context); // dismiss loading
      orderId = null;
    }
  }

  /// Switch to a different tab using the controller.
  /// The controller handles all state saving/restoration automatically.
  /// This method just updates local variables based on the result.
  Future<void> _switchToTab(String tabId) async {
    if (!_enableMultiTabsOrder) return;
    try {
      final tabsController = ref.read(orderTabsControllerProvider);
      final result = tabsController.switchToTab(tabId);

      // Update global orderId/orderNo from the target tab
      orderId = result.targetTab.orderId;
      if (result.targetTab.orderNo != null) {
        orderNo = result.targetTab.orderNo;
      }

      // State is already updated in Riverpod by controller
      // Sync local state from controller
      final restoredState = result.restoredState;
      setState(() {
        // Update text controllers
        txtTotalOrder.text = restoredState.totalOrder.toString();
        txtDue.text = restoredState.totalOrder.toString();
        txtDiscount.text = restoredState.discount.toString();
        selectedSurcharges = List.from(restoredState.selectedSurcharges);
      });
    } catch (e) {
      debugPrint('Error switching tab: $e');
    }
  }

  /// After a completed action (Pay / Print to Kitchen) route the user back to
  /// the screen that matches the order's type:
  ///   * Delivery  -> Delivery list  (CurrentOrders filtered to Delivery)
  ///   * Pick-up   -> Pick-up list   (CurrentOrders filtered to PickUp)
  ///   * Dine-in   -> Dining floor   (RestaurantTablesPage)
  ///
  /// Other order types keep their existing flow, so returns true only when it
  /// actually performed a type-specific redirect.
  bool _redirectToOrderTypeScreen() {
    if (!mounted) return false;

    Widget destination;
    switch (orderTypeId) {
      case 3: // Delivery
        destination = CurrentOrders(orderType: OrderType.Delivery);
        break;
      case 2: // Pick-up
        destination = CurrentOrders(orderType: OrderType.PickUp);
        break;
      case 0: // Dine-in
      case 9: // Restaurant
        destination = const RestaurantTablesPage();
        break;
      default:
        // Bar, TakeOut, Retail, etc. — return to the general current-orders list
        destination = CurrentOrders();
        break;
    }

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => destination),
      (route) => route.isFirst,
    );
    return true;
  }

  Future<void> _closeActiveTabAfterPayment() async {
    if (!_enableMultiTabsOrder || !mounted) return;

    try {
      final tabsController = ref.read(orderTabsControllerProvider);
      final activeTab = tabsController.activeTab;
      if (activeTab == null) return;

      tabsController.closeTab(activeTab.id);

      final newActive = tabsController.activeTab;
      if (newActive != null && newActive.id != activeTab.id) {
        await _switchToTab(newActive.id);
      }
    } catch (e) {
      debugPrint('Error closing active tab after payment: $e');
    }
  }

  /// Handle a request to close a specific tab using the controller.
  /// The controller handles all state saving, order cancellation, and tab closing automatically.
  /// This method just provides UI callbacks and updates local variables based on the result.
  Future<void> _handleCloseTab(OrderTab tab) async {
    if (!_enableMultiTabsOrder || !mounted) return;

    final tabsController = ref.read(orderTabsControllerProvider);

    // Use controller's closeTabWithOrder method - it handles everything automatically
    await tabsController.closeTabWithOrder(
      tabId: tab.id,
      orderRepository: _orderRepository,
      showConfirmDialog: () async {
        // Show confirmation dialog and return true if confirmed, false if cancelled
        bool? confirmed = false;
        await showCupertinoDialog(
          barrierDismissible: true,
          context: context,
          builder: (_) => SimpleCupertinoDialog(
            alertText: "Do you want to cancel the order",
            contentText: "The order items and modifiers will be lost",
            yesPressed: () {
              confirmed = true;
              Navigator.pop(context);
            },
            noPressed: () {
              confirmed = false;
              Navigator.pop(context);
            },
          ),
        );
        return confirmed ?? false;
      },
      onError: (error) {
        if (mounted) {
          showError(error.toString(), context);
        }
      },
    );
  }

  /// Handle hold/unhold order action
  /// Returns true if successful, false otherwise
  Future<bool> _handleHoldUnholdOrder() async {
    if (!mounted || orderId == null) return false;
    final orderIdStr = orderId.toString();
    if (orderIdStr.isEmpty) return false;

    try {
      // Get current order status from active tab
      int? currentStatusId;
      if (_enableMultiTabsOrder) {
        final tabsController = ref.read(orderTabsControllerProvider);
        final activeTab = tabsController.activeTab;
        currentStatusId = activeTab?.orderStatusId;
      }

      // Determine new status: if on hold (17), open it (0), otherwise hold it (17)
      final newStatusId = (currentStatusId == 17) ? 0 : 17;

      // Call API
      final result =
          await _orderRepository.updateOrderStatus(orderId, newStatusId);

      if (result['isSuccessful'] == true) {
        // Update tab status
        if (_enableMultiTabsOrder) {
          final tabsController = ref.read(orderTabsControllerProvider);
          final orderData = result['data'] as Map<String, dynamic>?;
          final updatedStatusId = orderData?['order_status_id'] as int?;
          tabsController.updateActiveTabFromOrder(
            orderStatusId: updatedStatusId ?? newStatusId,
          );
        }

        // Show success dialog
        if (mounted) {
          final message = result['message'] ??
              (newStatusId == 17
                  ? 'Order held successfully'
                  : 'Order opened successfully');
          showAlert(context, message);
        }
        return true;
      } else {
        // Show error
        if (mounted) {
          final errorMsg =
              result['message'] ?? 'Something went wrong, please try again';
          showErrorSnackBar(context, errorMsg);
        }
        return false;
      }
    } catch (e) {
      if (mounted) {
        showErrorSnackBar(context, 'Error: ${e.toString()}');
      }
      return false;
    }
  }

  /// Get hold order button text based on current order status
  String _getHoldOrderButtonText() {
    if (!_enableMultiTabsOrder || orderId == null) {
      return 'Hold order';
    }

    final tabsController = ref.read(orderTabsControllerProvider);
    final activeTab = tabsController.activeTab;
    final currentStatusId = activeTab?.orderStatusId;

    // If on hold (17), show "Unhold order" or "Open order"
    if (currentStatusId == 17) {
      return 'Open order';
    }
    return 'Hold order';
  }

  /// Create a new tab with a backend order.
  /// The controller handles all state saving, order creation, and tab registration automatically.
  /// Returns the new orderId for the component to update tab meta, or null on failure.
  Future<String?> _createNewOrderForNewTab() async {
    if (!_enableMultiTabsOrder || !mounted) return null;

    final tabsController = ref.read(orderTabsControllerProvider);

    // Prevent spamming multiple creations
    if (tabsController.isCreatingOrder) return null;

    try {
      if (!await _guardCustomerNameBeforeInitialCreate(
          respectNavigatorCustomerStep: false)) return null;
      if (!mounted) return null;
      final resolvedSaleEmp = await resolveSaleEmployeeIdForNewOrder(context);
      if (!mounted) return null;
      if (salesmanPickerWasCancelled(resolvedSaleEmp)) return null;
      final saleEmployeeId =
          resolvedSaleEmp ?? signedUser?.employeeId ?? nullId;

      // Use controller's createNewTab method - it handles everything automatically
      final result = await tabsController.createNewTab(
        orderRepository: _orderRepository,
        orderParams: NewOrderParams(
          saleEmployeeId: saleEmployeeId,
          branchId: signedBranch!["branchId"],
          stationId: signedStation != null
              ? signedStation!["stationConfigId"]
              : nullId,
          userId: signedUser!.userId!,
          customerId:
              selectedCustomer != null ? selectedCustomer!.customerId : nullId,
          orderType: widget.position != null ? 0 : orderTypeId,
          positionEntryId: widget.position != null
              ? (widget.position!["positionEntry"]?["position_entry_id"] ??
                  nullId)
              : nullId,
        ),
        getLabel: (orderNo) => orderNo != null
            ? '#$orderNo'
            : Locales.string(context, "new order"),
        onError: (error) {
          debugPrint('Error creating order (new tab): $error');
          LogService().log(
              'ERROR', 'Error creating order (new tab): ${error.toString()}');
          if (mounted) {
            showError(error.toString(), context);
          }
        },
        onLoading: () {
          if (mounted) {
            showLoadingProgress(context);
          }
        },
        onLoadingComplete: () {
          if (mounted) {
            Navigator.pop(context);
          }
        },
        getOrderNo: () => orderNo,
      );

      if (!mounted) return null;

      // Update global orderId/orderNo from the result
      orderId = result.orderId;
      lastOrderId = result.orderId;
      if (result.orderNo != null) {
        orderNo = result.orderNo;
      }

      _clearCustomerNameAtNewOrderTemp();

      // Clear current UI state for the new empty order
      clearOrderFields();
      // Restore orderId after clearing
      orderId = result.orderId;
      return result.orderId;
    } catch (e) {
      debugPrint('Error creating new tab: $e');
      if (mounted) {
        showErrorSnackBar(context, "creating_order_failed");
      }
      return null;
    }
  }

  Future<bool> _checkCustomerSelectionBeforePayment() async {
    final requireSelection = getLocalAdministrationByName(enableCustomerSelectionKey)?["administrationValue"] == "true";
    final bool hasCust = selectedCustomer != null && (selectedCustomer!.customerId).toString().trim().isNotEmpty && selectedCustomer!.customerId != walkingCustomerId;
    if (requireSelection && !hasCust) {
      showErrorSnackBar(context, Locales.string(context, 'please_select_a_customer'));
      
      final selectedCustomerData = await _showCustomerSelectionDialog();
      if (selectedCustomerData != null) {
        selectedCustomerForNewOrder = selectedCustomerData;
        selectedCustomer = Customer.fromJson(Map<String, dynamic>.from(selectedCustomerData));
        if (mounted) {
          setState(() {
            txtCustomer.text = '${selectedCustomer!.firstname} ${selectedCustomer!.surname}'.trim();
          });
        }
        return true;
      }
      return false;
    }
    return true;
  }

  Future<bool> _shouldShowCustomerSelectionBeforePayment() async {
    final showCustomerSelectionMethode =
        getLocalAdministrationByName(showCustomerSelectionMethodeKey);
    final selectionMethod = showCustomerSelectionMethode != null
        ? showCustomerSelectionMethode["administrationValue"]
        : "0";

    // Value 2 means show customer selection before payment
    return selectionMethod == "2";
  }

  Future<Map<String, dynamic>?> _showCustomerSelectionDialog() async {
    return await Navigator.push<Map<String, dynamic>>(
      context,
      CupertinoPageRoute(
        builder: (_) => const CustomerInfoPage(),
      ),
    );
  }

  Future<Map<String, dynamic>?> _showCustomerNameAtNewOrderDialog() async {
    return await showDialog<Map<String, dynamic>?>(
      context: context,
      barrierDismissible: false,
      builder: (_) => CustomerNameAtNewOrderDialog(
        initialName: _pendingCustomerNameAtNewOrder,
      ),
    );
  }

  /// When [customer_name_at_new_order] is on, require a typed customer name
  /// before the initial API [createOrder]. This must only happen when actually
  /// creating a brand-new order (not in initState, and not for existing orders).
  ///
  /// Set [respectNavigatorCustomerStep] false for an extra tab so we still
  /// prompt when the customer is still "walking".
  Future<bool> _guardCustomerNameBeforeInitialCreate({
    bool respectNavigatorCustomerStep = true,
  }) async {
    if (widget.order != null) return true;
    final need = getLocalAdministrationByName(
                customerNameAtNewOrderKey)?['administrationValue']
            ?.toString()
            .trim()
            .toLowerCase() ==
        'true';
    if (!need || !mounted) return true;
    // We no longer complete this step via navigation (CustomerInfoPage) for this
    // parameter, so never skip the dialog based on route flags.

    final walking = selectedCustomer == null ||
        selectedCustomer!.customerId == walkingCustomerId;

    if (!walking) return true;

    final data = await _showCustomerNameAtNewOrderDialog();
    if (!mounted) return false;
    if (data == null) return false;

    // The user picked a pre-existing customer from the dialog's list → use them
    // directly instead of creating a walking customer.
    final picked = data['customer'];
    if (picked is Map) {
      final map = Map<String, dynamic>.from(picked);
      try {
        selectedCustomer = Customer.fromJson(map);
      } catch (e) {
        debugPrint('Failed to parse picked customer: $e');
      }
      selectedCustomerForNewOrder = map;
      // A real customer was chosen, so there is no walking-name override.
      _pendingCustomerNameAtNewOrder = null;
      final display = (data['name'] ?? '').toString().trim();
      if (mounted) {
        setState(() {
          txtCustomer.text = display;
        });
        focusBarCode.requestFocus();
      }
      return true;
    }

    final name = (data['name'] ?? '').toString().trim();
    if (name.isEmpty) return false;

    _pendingCustomerNameAtNewOrder = name;
    // IMPORTANT: We still must create the order under the Walking Customer ID.
    // The typed name is stored only for `remarks` after createOrder succeeds.
    if (selectedCustomer == null ||
        selectedCustomer!.customerId == walkingCustomerId) {
      try {
        final walking = customers.cast<Map<String, dynamic>>().firstWhere(
            (c) =>
                (c['customerId'] ?? c['customer_id'] ?? '').toString() ==
                walkingCustomerId,
            orElse: () => <String, dynamic>{});
        if (walking.isNotEmpty) {
          selectedCustomer = Customer.fromJson(walking);
        } else {
          selectedCustomer = Customer.fromJson({
            'customerId': walkingCustomerId,
            'firstName': walkingCustomerName,
            'surname': '',
            'email': '',
            'contactMobilePhone': '',
            'contactHomePhone': '',
            'isCompany': false,
            'isActive': true,
          });
        }
      } catch (_) {}
    }

    selectedCustomerForNewOrder = <String, dynamic>{
      'customerId': walkingCustomerId,
      'name': name,
    };
    if (mounted) {
      setState(() {
        txtCustomer.text = name;
      });
    }
    if (mounted) focusBarCode.requestFocus();
    return true;
  }

  void _clearCustomerNameAtNewOrderTemp() {
    _pendingCustomerNameAtNewOrder = null;
    final m = selectedCustomerForNewOrder;
    if (m != null &&
        m.containsKey('name') &&
        (m['customerId']?.toString() == walkingCustomerId ||
            m['customer_id']?.toString() == walkingCustomerId)) {
      selectedCustomerForNewOrder = null;
    }
  }

  /// Table / position → dine-in first, then explicit delivery / pick-up,
  /// else default dine-in for restaurant POS (matches desktop [NewOrderScreen]).
  void syncOrderTypeTogglesFromNavigation() {
    if (widget.position != null) {
      _setOrderTypeToggleIndex(0);
      orderTypeId = 0;
      return;
    }
    if (widget.isDelivery == true) {
      _setOrderTypeToggleIndex(2);
      orderTypeId = 3;
      return;
    }
    if (widget.isPickUp == true) {
      _setOrderTypeToggleIndex(1);
      orderTypeId = 2;
      return;
    }
    // Brand-new order with no explicit order-type navigation ("Start New
    // Order"): default to Retail so it matches the desktop selector default.
    // For an existing order being reopened, the type is applied on load.
    if (widget.order == null &&
        (selectedAppType == AppType.Waiter ||
            selectedAppType == AppType.Restaurant)) {
      _setOrderTypeToggleIndex(3);
      orderTypeId = 7;
    }
  }

  void _setOrderTypeToggleIndex(int selectedIndex) {
    for (var i = 0; i < toggleValues.length; i++) {
      toggleValues[i] = i == selectedIndex;
    }
  }

  void _applyOrderTypeTogglesFromOrderTypeId(int id) {
    orderTypeId = id;
    if (id == 0) {
      _setOrderTypeToggleIndex(0);
    } else if (id == 2) {
      _setOrderTypeToggleIndex(1);
    } else if (id == 3) {
      _setOrderTypeToggleIndex(2);
    } else if (id == 7) {
      _setOrderTypeToggleIndex(3);
    } else {
      _setOrderTypeToggleIndex(0);
    }
  }

  @override
  void initState() {
    super.initState();
    // TODO: implement initState
    initNewOrder();

    // When multi-tabs are enabled, ensure we at least have one tab meta entry.
    if (_enableMultiTabsOrder) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        try {
          ref.read(orderTabsControllerProvider).ensureInitialTab(
                orderId: orderId,
                label: orderNo != null ? '#$orderNo' : 'Nueva orden',
              );
        } catch (_) {
          // Fail silently – we don't want to break init if tabs fail.
        }
      });
    }

    // Barcode field: hide soft keyboard when focused + auto-refocus when focus is lost (scanner wedge).
    focusBarCode.addListener(_handleFocusBarCodeChange);
  }

  void _handleFocusBarCodeChange() {
    if (focusBarCode.hasFocus) {
      // Keep the soft keyboard hidden for programmatic / hardware-scanner focus,
      // but let it appear when the user explicitly tapped the field to type.
      if (!_barcodeManualEntry) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || !focusBarCode.hasFocus || _barcodeManualEntry) return;
          SystemChannels.textInput.invokeMethod<void>('TextInput.hide');
        });
      }
      return;
    }

    // Focus left the field — return to scanner mode for the next focus.
    _barcodeManualEntry = false;
    _searchRefocusTimer?.cancel();
    if (_isLoadingOrder || !mounted || !_isPageActive()) return;

    _searchRefocusTimer = Timer(const Duration(milliseconds: 500), () {
      if (!mounted || _isLoadingOrder || !_isPageActive()) return;

      final currentFocus = FocusScope.of(context).focusedChild;
      if (currentFocus != null) {
        try {
          final focusedContext = currentFocus.context;
          if (focusedContext != null) {
            final focusedRoute = ModalRoute.of(focusedContext);
            final thisRoute = ModalRoute.of(context);
            if (focusedRoute != null &&
                thisRoute != null &&
                focusedRoute != thisRoute) {
              return;
            }
          }
        } catch (_) {
          return;
        }
      }

      final hasTextFocus = currentFocus != null &&
          (currentFocus.context?.widget is TextField ||
              currentFocus.context?.widget is TextFormField ||
              currentFocus.context?.widget is EditableText);

      if (!hasTextFocus &&
          !focusBarCode.hasFocus &&
          !_isLoadingOrder &&
          _isPageActive()) {
        focusBarCode.requestFocus();
      }
    });
  }

  bool _isPageActive() {
    // Check if this page is still the active route
    if (!mounted) return false;
    try {
      final route = ModalRoute.of(context);
      if (route == null) return false;

      // Check if route is the topmost route (isCurrent means it's the active route)
      if (!route.isCurrent) return false;

      // Additional check: verify that the currently focused widget (if any)
      // belongs to this route's context, not another route
      try {
        final focusScope = FocusScope.of(context);
        final focusedChild = focusScope.focusedChild;
        if (focusedChild != null) {
          // Check if the focused widget's context is a descendant of this route
          final focusedContext = focusedChild.context;
          if (focusedContext != null) {
            // Try to find this route's context in the focused widget's ancestor chain
            // If we can't find it, the focus is on a different route
            final focusedRoute = ModalRoute.of(focusedContext);
            if (focusedRoute != route) {
              // Focus is on a different route, so this page is not active
              return false;
            }
          }
        }
      } catch (e) {
        // If we can't determine, err on the side of caution and return false
        return false;
      }

      return true;
    } catch (e) {
      return false;
    }
  }

  void initNewOrder() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      globalDataProvider =
          myProvider.Provider.of<GlobalData>(context, listen: false);
      // orderStateProvider is no longer needed - using Riverpod state notifier instead
      // myProvider.Provider.of<PosOrderState>(context, listen: false);
      signedUser = globalDataProvider.signedUser;
      SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
          statusBarColor: kTransparentColor,
          statusBarIconBrightness: Brightness.dark));
      isDelivery = widget.isDelivery ?? false;
      isPickup = widget.isPickUp ?? false;
      selDate = getCurrentDate();

      syncOrderTypeTogglesFromNavigation();

      // Debug print
      print(
          'Mobile Order: Initializing with ${categories.length} categories and ${items.length} items');

      fetchCategories();
      if (widget.position != null) {
        selectedTable = widget.position;
        paymentVisible = widget.payFromDineIn ?? false;
        // Sync controller state
        ref
            .read(posOrderStateNotifierProvider.notifier)
            .setPaymentVisible(paymentVisible);
        orderTypeId = 0;

        // Initialize numberOfGuests from position data
        final entry = widget.position?["positionEntry"];
        final guestsFromEntry = entry?["guest_no"];
        final guestsFromPosition =
            widget.position?["guestNumber"] ?? widget.position?["guest_number"];
        final initialGuests = guestsFromEntry ?? guestsFromPosition ?? 1;
        numberOfGuests = int.tryParse(initialGuests.toString()) ?? 1;
        txtGuestNo.text = numberOfGuests.toString();

        clearOrderFields();
        for (int i = 1; i < numberOfGuests; i++) {
          ref.read(posOrderStateNotifierProvider.notifier).addSplit();
        }

        // No setState needed here - UI will update on next build cycle
        // Calling setState during initNewOrder() causes rebuild loops
      }
      if (widget.order != null) {
        // Disable auto-refocus during order loading
        _isLoadingOrder = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          getLastOrder().then((_) {
            // Re-enable auto-refocus after order is loaded
            _isLoadingOrder = false;
            // Small delay to ensure UI is stable before refocusing
            Future.delayed(const Duration(milliseconds: 300), () {
              if (mounted && !_isLoadingOrder && _isPageActive()) {
                focusBarCode.requestFocus();
              }
            });
          });
        });
        // Don't clear order fields here - getLastOrder() will load the data
        // clearOrderFields(); // REMOVED - this was clearing data after getLastOrder() loaded it!
      } else {
        // Auto-focus search field for new orders (only if not in onlyOrderline mode)
        final bool onlyOrderlineAtOrderScreen = getLocalAdministrationByName(
                onlyOrderlineAtOrderScreenKey)?["administrationValue"] ==
            "true";
        if (!onlyOrderlineAtOrderScreen) {
          Future.delayed(const Duration(milliseconds: 300), () {
            if (mounted && !_isLoadingOrder && _isPageActive()) {
              focusBarCode.requestFocus();
            }
          });
        }
      }
      if (getLocalAdministrationByName(defaultTipPercentageKey) != null) {
        tipPercentage = getLocalAdministrationByName(
            defaultTipPercentageKey)?["administrationValue"];
        txtTip.text = tipPercentage;
      }
      fetchPaymentTypes();
      // Starting a brand-new order must not inherit the customer that was
      // selected for the previous order. Clear the carried-over global
      // selection so the order begins fresh (default/walking customer) instead
      // of the last one. Editing a saved order or opening a table keeps its own
      // customer, so skip the reset in those cases.
      if (widget.order == null && widget.position == null) {
        selectedCustomer = null;
        selectedCustomerForNewOrder = null;
        txtCustomer.clear();
      }
      _ensureSelectedCustomer();
      signedBranch = globalDataProvider.branch;
      if (defaultTargetPlatform == TargetPlatform.android) {
        setUpSunmi();
      }

      // Multi-tabs: sync globals from the active tab before deciding whether
      // to auto-create the first order. This prevents stale global [orderId]
      // from blocking creation when the current tab has no order.
      if (_enableMultiTabsOrder) {
        try {
          final multiState = ref.read(multiOrderStateNotifierProvider);
          final activeTab = multiState.activeTab;
          if (activeTab != null) {
            orderId = activeTab.orderId;
            orderNo = activeTab.orderNo;
          }
        } catch (_) {}
      }

      saveInitialOrder();
    });
  }

  // void checkCustomerNameOnNewOrderParameter() {
  //   if (getLocalAdministrationByName(customerNameAtNewOrderKey)?["administrationValue"] ==
  //       "true") {
  //     showAddCustomerInfoDialog(
  //         context: context, txtCustomerName: txtCustomerName);
  //   }
  // }

  Future<bool?> _bindingPrinter() async {
    final bool? result = await SunmiPrinter.bindingPrinter();
    return result;
  }

  void setUpSunmi() {
    _bindingPrinter().then((bool? isBind) async {
      SunmiPrinter.paperSize().then((int size) {
        setState(() {
          paperSize = size;
        });
      });

      SunmiPrinter.printerVersion().then((String version) {
        setState(() {
          printerVersion = version;
        });
      });

      SunmiPrinter.serialNumber().then((String serial) {
        setState(() {
          serialNumber = serial;
        });
      });

      setState(() {
        printBinded = isBind!;
      });
    });
  }

  void fetchPaymentTypes() async {
    List allCurrencyTypes = currencyTypes;
    posPaymentTypes = paymentTypes
        .where((element) =>
            element["isActive"] == true && element["visible"] == true)
        .toList();
    posCurrencyTypes = allCurrencyTypes
        .where((element) => element["isActive"] == true)
        .toList();
    sortCurrencyTypesByDenomination(posCurrencyTypes);
    if (getLocalAdministrationByName(defaultPaymentTypeKey) != null) {
      selectedPaymentType = paymentTypes.firstWhere(
          (element) =>
              element["paymentTypeId"] ==
              getLocalAdministrationByName(
                  defaultPaymentTypeKey)!["administrationValue"],
          orElse: () => null);
      if (selectedPaymentType != null) {
        selectedPaymentIndex = paymentTypes.indexOf(selectedPaymentType);
      }
    }
  }

  Future<void> getLastOrder() async {
    try {
      if (!mounted) return;

      lastOrder = widget.order;
      if (lastOrder != null) {
        await _loadOrderFromMap(Map<String, dynamic>.from(lastOrder!));
      }
    } catch (e, stackTrace) {
      debugPrint('Error in getLastOrder: $e');
      await LogService().log(
          'ERROR', 'Failed to load last order: ${e.toString()}',
          stackTrace: stackTrace.toString());
      if (mounted) {
        showErrorSnackBar(context, 'Failed to load last order: $e');
      }
    }
  }

  Map<String, dynamic> _normalizeIncomingOrderMap(Map<String, dynamic> m) {
    final out = Map<String, dynamic>.from(m);
    out["order_id"] ??= out["orderId"];
    out["order_no"] ??= out["orderNo"];
    out["order_status_id"] ??= out["orderStatusId"];
    out["order_type_id"] ??= out["orderTypeId"];
    if (out["lines"] == null) {
      out["lines"] = out["Lines"] ?? out["orderLines"] ?? out["OrderLines"];
    }
    return out;
  }

  Map<String, dynamic> _normalizeIncomingOrderLineMap(Map<dynamic, dynamic> m) {
    final out = Map<String, dynamic>.from(m);
    // Normalize common variants used by different endpoints.
    out["order_lines_id"] ??= out["orderLineId"];
    out["order_id"] ??= out["orderId"];
    out["item_id"] ??= out["itemId"];
    out["product_name"] ??= out["name"];
    out["product_description"] ??= out["description"];
    out["customer_split"] ??= out["customerSplit"];
    out["parent_order_line_id"] ??= out["parentOrderLineId"];
    out["is_modifier"] ??= out["isModifier"];
    // Matrix id aliases
    out["item_matrix_id"] ??=
        out["itemMatrixId"] ?? out["itemMatrixID"] ?? out["r_item_matrix_id"];
    return out;
  }

  bool _isModifierLine(Map<String, dynamic> line) {
    final v = line["is_modifier"];
    if (v is bool) return v;
    if (v is num) return v != 0;
    final s = v?.toString().toLowerCase().trim();
    return s == "true" || s == "1" || s == "yes";
  }

  Future<void> _loadOrderFromMap(Map<String, dynamic> orderData) async {
    orderData = _normalizeIncomingOrderMap(orderData);

    // Ensure we start from a clean state (prevents mixing when reusing the same screen/tab).
    ref.read(posOrderStateNotifierProvider.notifier).clearPosOrderLines();
    ref.read(posOrderStateNotifierProvider.notifier).clearSelPaymentTypes();
    ref.read(posOrderStateNotifierProvider.notifier).clearSplitOrderLines();
    ref.read(posOrderStateNotifierProvider.notifier).clearSelectedSurcharges();
    ref.read(posOrderStateNotifierProvider.notifier).setDiscount(0.0);
    ref
        .read(posOrderStateNotifierProvider.notifier)
        .updateTotals(0.0, 0.0, 0.0);
    ref.read(posOrderStateNotifierProvider.notifier).setPaymentVisible(false);
    selectedSurcharges.clear();

    List modifiers = [];
    orderId = orderData["order_id"];
    orderNo = (orderData["order_no"] ?? 0).toString();

    final rawType = orderData['order_type_id'] ?? orderData['orderTypeId'];
    if (rawType != null) {
      final parsed = int.tryParse(rawType.toString());
      if (parsed != null) {
        _applyOrderTypeTogglesFromOrderTypeId(parsed);
      }
    }

    if (orderData["lines"] != null) {
      for (var orderLine in orderData['lines'] as List) {
        final lineMap = orderLine is Map
            ? _normalizeIncomingOrderLineMap(orderLine)
            : <String, dynamic>{};
        if (lineMap.isEmpty) continue;
        if (!_isModifierLine(lineMap)) {
          String? lineMatrixId = (orderLine["item_matrix_id"] ??
                  orderLine["itemMatrixId"] ??
                  orderLine["itemMatrixID"] ??
                  orderLine["r_item_matrix_id"] ??
                  orderLine["rItemMatrixId"])
              ?.toString();
          lineMatrixId = (lineMap["item_matrix_id"] ??
                  lineMap["itemMatrixId"] ??
                  lineMap["itemMatrixID"] ??
                  lineMap["r_item_matrix_id"] ??
                  lineMap["rItemMatrixId"])
              ?.toString();
          Map? matrix;
          if (lineMatrixId != null && lineMatrixId.isNotEmpty) {
            matrix = matrixes.firstWhere((element) {
              final mId = (element["item_matrix_id"] ??
                      element["itemMatrixId"] ??
                      element["itemMatrixID"] ??
                      element["r_item_matrix_id"] ??
                      element["rItemMatrixId"])
                  ?.toString();
              return mId != null && mId == lineMatrixId;
            }, orElse: () => null);
          }
          OrderLine newOrderLine = OrderLine.fromMap(lineMap);
          newOrderLine.matrix = matrix;
          ref
              .read(posOrderStateNotifierProvider.notifier)
              .addSplitOrderLines(newOrderLine, lineMap["customer_split"]);
          ref
              .read(posOrderStateNotifierProvider.notifier)
              .addPosOrderLine(newOrderLine);
        } else {
          modifiers.add(lineMap);
        }
      }
      final currentSplitLists =
          ref.read(posOrderStateNotifierProvider).splitLists;
      for (var linesList in currentSplitLists.values) {
        for (var orderLine in linesList) {
          for (var modifier in modifiers) {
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
      }
      calculateTotalAndSubTotal();
      scrollToEndOfList(orderLinesScrollController);
    }

    // Sync local state with controller state so UI displays the loaded order lines
    if (mounted) {
      final orderState = ref.read(posOrderStateNotifierProvider);
      setState(() {
        posOrderLines = orderState.posOrderLines;
        selPaymentTypes = orderState.selPaymentTypes;
        splitLists = orderState.splitLists.map(
          (key, value) => MapEntry(key, value as List),
        );
        totalOrder = orderState.totalOrder;
        subTotal = orderState.subTotal;
        totalTax = orderState.totalTax;
        paymentVisible = orderState.paymentVisible;
      });
    }

    if (_enableMultiTabsOrder) {
      final rawStatus =
          orderData['order_status_id'] ?? orderData['orderStatusId'];
      final parsedStatus = int.tryParse(rawStatus?.toString() ?? '');
      final st = ref.read(posOrderStateNotifierProvider);
      try {
        ref.read(orderTabsControllerProvider).updateActiveTabFromOrder(
              orderId: orderId?.toString(),
              orderNo: orderNo,
              label: orderNo != null ? '#$orderNo' : null,
              total: st.totalOrder,
              itemCount: st.posOrderLines.length,
              orderStatusId: parsedStatus,
            );
      } catch (_) {}
    }
  }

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

  Future<void> _openExistingOrderInNewTab(Map<String, dynamic> order) async {
    final rawId = order['order_id'] ?? order['orderId'];
    final orderIdStr = rawId?.toString().trim();
    if (orderIdStr == null || orderIdStr.isEmpty) return;

    final orderNoStr = (order['order_no'] ?? order['orderNo'] ?? '').toString();
    final tabsController = ref.read(orderTabsControllerProvider);

    tabsController.saveActiveTabOrderState();

    final empty = _buildEmptyOrderState();
    ref.read(posOrderStateNotifierProvider.notifier).updateState(empty);

    tabsController.registerBackendNewOrderTab(
      orderId: orderIdStr,
      orderNo: orderNoStr.trim().isNotEmpty ? orderNoStr : null,
      label: orderNoStr.trim().isNotEmpty ? '#$orderNoStr' : 'Order',
    );

    tabsController.saveActiveTabOrderState();

    await _loadOrderFromMap(order);

    final st = ref.read(posOrderStateNotifierProvider);
    final rawStatus = order['order_status_id'] ?? order['orderStatusId'];
    final parsedStatus = int.tryParse(rawStatus?.toString() ?? '');
    tabsController.updateActiveTabFromOrder(
      orderId: orderIdStr,
      orderNo: orderNoStr.trim().isNotEmpty ? orderNoStr : null,
      label: orderNoStr.trim().isNotEmpty ? '#$orderNoStr' : null,
      total: st.totalOrder,
      itemCount: st.posOrderLines.length,
      orderStatusId: parsedStatus,
    );
  }

  Future<void> _handleRecallOrders() async {
    if (!_enableMultiTabsOrder) {
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const OrdersPage()),
      );
      return;
    }

    final picked = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (_) => const OrdersPage(pickOrderMode: true)),
    );
    if (!mounted || picked == null) return;
    await _openExistingOrderInNewTab(picked);
  }

  void fetchItems() {
    try {
      print('Using global items: ${items.length}');

      // Filter items for menu products only

      print(
          'Found ${items.length} menu items out of ${items.length} total items');

      // IMPORTANT: clear first to avoid duplicates when fetchItems() is called multiple times
      posItems
        ..clear()
        ..addAll(items);
      helpingItems
        ..clear()
        ..addAll(items);
      setState(() {
        // isLoading = false;
      });
      // Modifiers load on demand when user opens modifier UI (no bulk preload to avoid DB load).
      print('Successfully loaded ${items.length} menu items');
    } catch (e) {
      print('Error processing items: $e');
      // Show error to user
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error processing items: $e')),
        );
      }
    }
  }

  void fetchCategories() {
    try {
      print('Using global categories: ${categories.length}');

      // Clear existing lists
      allCategories.clear();
      parentCategories.clear();

      // Filter categories for menu items only
      final menuCategories = categories
          .where((category) =>
              category['is_menu'] == true ||
              category['is_menu'] == 1 ||
              category['is_menu'] == '1')
          .toList();

      print(
          'Found ${menuCategories.length} menu categories out of ${categories.length} total categories');

      for (var category in menuCategories) {
        ItemCategory itemCategory = ItemCategory.fromJson(category);
        allCategories.add(itemCategory);
        if (itemCategory.parentCategoryId == itemCategory.categoryId ||
            itemCategory.parentCategoryId == nullId) {
          parentCategories.add(itemCategory);
        }
      }
      buildCategoryTree();
      setState(() {});
      fetchItems();
      print('Successfully loaded ${allCategories.length} menu categories');
    } catch (e) {
      print('Error processing categories: $e');
      // Show error to user
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error processing categories: $e')),
        );
      }
    }
  }

  Future<void> printInvoice() async {
    final bytes = await generatePdf();
    await Printing.layoutPdf(onLayout: (_) => bytes);
  }

  Future<Uint8List> generatePdf() async {
    // Create a PDF document
    print(defaultCompany);
    final doc = pw.Document();
    final image = await rootBundle.load('assets/images/cizaro_logo.jpg');
    // Add invoice content to the PDF (simplified)
    doc.addPage(
      pw.Page(
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Row(mainAxisAlignment: pw.MainAxisAlignment.center, children: [
                pw.Image(
                    defaultCompany != null
                        ? pw.MemoryImage(base64Decode(defaultCompany!["logo"]))
                        : pw.MemoryImage(image.buffer.asUint8List()),
                    width: 50,
                    height: 50,
                    fit: pw.BoxFit.cover),
              ]),
              pw.SizedBox(height: 10),
              pw.Text(
                  "=== " +
                      (defaultCompany != null
                          ? defaultCompany!["companyName"]
                          : "") +
                      " ===",
                  style: pw.TextStyle(
                      fontSize: 16, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.Text('Invoice No #122',
                  style: pw.TextStyle(
                      fontSize: 24, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 8),
              pw.Text(
                  "Date: " + getFormattedDateAndTime(DateTime.now().toString()),
                  style: pw.TextStyle(fontSize: 14)),
              pw.SizedBox(height: 8),
              pw.Row(children: [
                pw.Text(
                    "customer: ${selectedCustomer != null ? selectedCustomer!.firstname : "David kubler"}",
                    style: pw.TextStyle(fontSize: 12)),
              ]),
              pw.Text(
                'branch: ${signedBranch!["name"]}',
              ),
              // ... other invoice details

              pw.SizedBox(height: 10),
              pw.Row(children: [
                pw.Text(
                  "-------------------------------------------------------------------------------------------------------",
                ),
              ]),
              pw.SizedBox(height: 10),
              pw.Text("Items (${posOrderLines.length.toString()})",
                  style: pw.TextStyle(
                      fontSize: 24, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.Table.fromTextArray(
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                cellAlignment: pw.Alignment.centerLeft,
                cellPadding: pw.EdgeInsets.all(4),
                border: pw.TableBorder.symmetric(),
                cellStyle: pw.TextStyle(),
                data: [
                  [""],
                  ...posOrderLines.map((item) => [
                        item.name,
                        item.quantity.toString(),
                        "*",
                        '${Utils.formatPrice(item.price!)}',
                        "=      "
                            '${Utils.formatPrice(item.quantity! * item.price!)}'
                      ])
                ],
              ),
              pw.SizedBox(height: 10),
              pw.Row(children: [
                pw.Text(
                  "-------------------------------------------------------------------------------------------------------",
                ),
              ]),
              pw.SizedBox(height: 10),
              pw.Row(children: [
                pw.SizedBox(height: 20),
                pw.Row(children: [
                  pw.Text(''),
                  pw.Text('Total:',
                      style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold, fontSize: 18)),
                  pw.SizedBox(width: 20),
                  pw.Text(Utils.formatPrice(totalOrder),
                      style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold, fontSize: 18)),
                  pw.Text(''),
                ]),
              ]),
              pw.SizedBox(height: 10),
              pw.Row(mainAxisAlignment: pw.MainAxisAlignment.center, children: [
                pw.Text(
                    getLocalAdministrationByName(businessThankMessageKey) !=
                            null
                        ? (getLocalAdministrationByName(
                                    businessThankMessageKey)?[
                                "administrationValue"])
                            .toString()
                        : "",
                    textAlign: pw.TextAlign.center),
              ]),
            ],
          );
        },
      ),
    );

    // Return the PDF as a Uint8List
    final bytes = await doc.save();
    final appDir = await getApplicationDocumentsDirectory();
    final pdfFile = File('${appDir.path}/document.pdf');
    await pdfFile.writeAsBytes(bytes);
    PdfApi.openFile(pdfFile);
    return doc.save();
  }

  printSunmiInvoice() async {
    await SunmiPrinter.initPrinter();
    await SunmiPrinter.startTransactionPrint(true);
    await SunmiPrinter.lineWrap(2);
    await SunmiPrinter.setAlignment(SunmiPrintAlign.LEFT);
    await SunmiPrinter.printText(Locales.string(context, 'Payment receipt'));
    await SunmiPrinter.printText('Cizaro',
        style: SunmiStyle(
            fontSize: SunmiFontSize.XL,
            bold: true,
            align: SunmiPrintAlign.CENTER));
    // await SunmiPrinter.printText('Transfer',style: SunmiStyle(fontSize: SunmiFontSize.LG,bold: true,align: SunmiPrintAlign.CENTER));
    await SunmiPrinter.printText('branch: ${globalDataProvider.branch["name"]}',
        style: SunmiStyle(bold: true));
    // await SunmiPrinter.printText('Receiver: ${branchReceiver.name}',style: SunmiStyle(bold: true));
    // await SunmiPrinter.printText("Bill No #:${widget.order.id}",style: SunmiStyle(bold: true));
    await SunmiPrinter.printText("Date: ${getCurrentDate()}",
        style: SunmiStyle(bold: true));
    await SunmiPrinter.line();
    await SunmiPrinter.printText("Items",
        style: SunmiStyle(bold: true, align: SunmiPrintAlign.RIGHT));

    double total = 0;
    for (var oi in posOrderLines) {
      total += oi.quantity! * oi.price!;
      await SunmiPrinter.printText('${oi.name}',
          style: SunmiStyle(bold: true, align: SunmiPrintAlign.LEFT));
      await SunmiPrinter.printText(
          '${doFormat(oi.quantity!)} * ${doFormat(oi.price!)} = ${doFormat(oi.quantity! * oi.price!)}USD',
          style: SunmiStyle(align: SunmiPrintAlign.LEFT));
    }
    await SunmiPrinter.line();
    await SunmiPrinter.printRow(cols: [
      ColumnMaker(text: "TOTAL", width: 6),
      ColumnMaker(
          text: "${doFormat(totalOrder)} USD",
          width: 6,
          align: SunmiPrintAlign.LEFT),
    ]);
    await SunmiPrinter.printRow(cols: [
      ColumnMaker(text: "Discount", width: 6),
      ColumnMaker(
          text: "${discount}% (${doFormat(total * (discount / 100))})",
          width: 6,
          align: SunmiPrintAlign.LEFT),
    ]);
    await SunmiPrinter.printRow(cols: [
      ColumnMaker(text: "Grand Total", width: 6),
      ColumnMaker(
          text: "${doFormat(totalOrder * (1 - (discount / 100)))} USD",
          width: 6,
          align: SunmiPrintAlign.LEFT),
    ]);
    await SunmiPrinter.line();
    // await SunmiPrinter.printText("ملاحظات",style: SunmiStyle(bold: true,align: SunmiPrintAlign.RIGHT),linesAfter: 1);
    // await SunmiPrinter.printText(widget.order.remarks,style: SunmiStyle(align: SunmiPrintAlign.RIGHT),linesAfter: 1);
    // await SunmiPrinter.hr(ch: '-',linesAfter: 2);

    await SunmiPrinter.lineWrap(2);
    await SunmiPrinter.exitTransactionPrint(true);
    await SunmiPrinter.cut();
  }

  void calculateTip(String value) {
    if (value.isNotEmpty && value != "0") {
      final val = _safeParseDouble(value);
      if (val != null) {
        if (isTipPercentage) {
          double tip = (totalOrder * val) / 100;
          totalTip = tip;
          setState(() {});
        } else {
          totalTip = val;
          setState(() {});
        }
      }
    } else {
      setState(() {
        totalTip = 0;
      });
    }
  }

  void calculateDiscount(String value) {
    if (value.isNotEmpty && value != "0") {
      final val = _safeParseDouble(value);
      if (val != null) {
        if (isDiscountPercentage) {
          double disc = (totalOrder * val) / 100;
          discount = disc;
          setState(() {});
        } else {
          discount = val;
          setState(() {});
        }
      }
    } else {
      setState(() {
        discount = 0;
      });
    }
  }

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  Map<String, List> splitLists = {};
  bool _hasShownPaymentItemsSheet = false;

  @override
  Widget build(BuildContext context) {
    // Read from controller state - this is now the source of truth
    final orderState = ref.watch(posOrderStateNotifierProvider);

    // Update modifier zone when selected order line changes (show that order line's item modifiers)
    ref.listen(selectedOrderLineProvider, (prev, next) {
      if (next != null && _isDragDropEnabled) {
        _updateModifierZoneFromSelectedOrderLine(next);
      }
    });

    // Watch active tab and sync orderId/orderNo when tab changes (if multi-tabs enabled)
    if (_enableMultiTabsOrder) {
      final multiState = ref.watch(multiOrderStateNotifierProvider);
      final activeTab = multiState.activeTab;
      if (activeTab != null) {
        // Sync orderId and orderNo from active tab
        if (orderId != activeTab.orderId) {
          orderId = activeTab.orderId;
        }
        if (activeTab.orderNo != null && orderNo != activeTab.orderNo) {
          orderNo = activeTab.orderNo;
        }
      }
      // When active tab changes (e.g. user switched tab in only-orderline component),
      // sync local state and text controllers from restored pos state
      ref.listen<MultiOrderState>(multiOrderStateNotifierProvider,
          (prev, next) {
        if (prev?.activeTabId != next.activeTabId &&
            next.activeTab != null &&
            mounted) {
          setState(() {
            orderId = next.activeTab!.orderId;
            orderNo = next.activeTab!.orderNo;
            final posState = ref.read(posOrderStateNotifierProvider);
            posOrderLines = posState.posOrderLines;
            totalOrder = posState.totalOrder;
          });
          final posState = ref.read(posOrderStateNotifierProvider);
          txtTotalOrder.text = posState.totalOrder.toString();
          txtDue.text = posState.totalOrder.toString();
        }
      });
    }

    final showProductionPayment = ref.watch(showProductionPaymentProvider);

    // Check if only orderline should be shown
    final bool onlyOrderlineAtOrderScreen = getLocalAdministrationByName(
            onlyOrderlineAtOrderScreenKey)?["administrationValue"] ==
        "true";

    // Navigator.pop(context);
    return WillPopScope(
      onWillPop: () async {
        if (orderState.paymentVisible) {
          // Update controller state - UI will update automatically
          ref
              .read(posOrderStateNotifierProvider.notifier)
              .setPaymentVisible(false);
        } else {
          if (widget.order != null || widget.position != null) {
            clearOrderFields();
          }
          Navigator.pop(context);
        }
        return false;
      },
      child: DragDropBarrier(
        enabled: getLocalAdministrationByName(
                dragAndDropProductKey)?["administrationValue"] ==
            "true",
        animationsEnabled: _animationsEnabled,
        onDrop: (payload) {
          settleOrderLine(Product.fromJson(payload.product), fromDrag: true);
        },
        child: Scaffold(
          key: _scaffoldKey,
          appBar: AppBar(
            leading: CupertinoNavigationBarBackButton(
              color: Theme.of(context).colorScheme.onSurface,
              onPressed: () {
                if (orderState.paymentVisible) {
                  ref
                      .read(posOrderStateNotifierProvider.notifier)
                      .setPaymentVisible(false);
                  ref.read(showProductionPaymentProvider.notifier).state =
                      false;
                } else {
                  if (widget.order != null) {
                    clearOrderFields();
                  }
                  Navigator.pop(context);
                }
              },
            ),
            title: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LocaleText(
                  isDelivery
                      ? "Delivery"
                      : isPickup
                          ? "Pick up"
                          : "New order",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textNormalStyle.copyWith(
                      fontSize: 20, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    LocaleText(
                      "order no",
                      style: textNormalStyle.copyWith(
                          fontSize: 11,
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.6)),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      orderNo != null ? orderNo! : "",
                      style: textNormalStyle.copyWith(
                          fontSize: 12, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ],
            ),
            elevation: 0,
            actions: [
              selectedTable != null
                  ? Row(
                      children: [
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => SelectTablePage(
                                          onSelect: (value) {
                                            selectedTable = value;
                                            setState(() {});
                                          },
                                        )));
                          },
                          child: ChipTheme(
                            data: ChipThemeData(
                                side: BorderSide.none,
                                backgroundColor: Theme.of(context)
                                    .colorScheme
                                    .surfaceContainerHighest
                                    .withValues(alpha: 0.8)),
                            child: Chip(
                              label: Row(children: [
                                Text(
                                  "${Locales.string(context, "Table no")}: ",
                                  style: TextStyle(
                                      fontSize: textSmallStyle.fontSize,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface),
                                ),
                                Text(
                                  selectedTable!["number"],
                                  style: textNormalBlackStyle.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface,
                                      fontSize: textSmallStyle.fontSize),
                                ),
                              ]),
                              padding: EdgeInsets.zero,
                            ),
                          ),
                        ),
                        sizedBoxWidth(3),
                        GestureDetector(
                          onTap: _openNumberOfGuestsPicker,
                          child: ChipTheme(
                            data: ChipThemeData(
                                backgroundColor: Theme.of(context)
                                    .colorScheme
                                    .surfaceContainerHighest
                                    .withValues(alpha: 0.8),
                                side: BorderSide.none),
                            child: Chip(
                              padding: EdgeInsets.zero,
                              label: Row(
                                children: [
                                  LocaleText(
                                    "Number of guests",
                                    style: TextStyle(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurface,
                                        fontSize: textSmallStyle.fontSize),
                                  ),
                                  Text(
                                    ": ",
                                    style: TextStyle(
                                        fontSize: textSmallStyle.fontSize,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurface),
                                  ),
                                  Text(
                                    numberOfGuests.toString(),
                                    style: TextStyle(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurface,
                                        fontSize: textSmallStyle.fontSize),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  : Container(),
              if (!onlyOrderlineAtOrderScreen &&
                  getLocalAdministrationByName(
                              enableBarcodeScanningTextBoxKey)?[
                          "administrationValue"] ==
                      "true")
                Builder(
                  builder: (appBarCtx) {
                    final scheme = Theme.of(appBarCtx).colorScheme;
                    final primaryBorder = scheme.primary.withValues(alpha: 0.5);

                    return Padding(
                      padding:
                          EdgeInsets.symmetric(vertical: 6.0, horizontal: 4.0),
                      child: SizedBox(
                        width: (MediaQuery.sizeOf(appBarCtx).width * 0.5)
                            .clamp(160.0, 320.0),
                        child: IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: txtBarcode,
                                  readOnly: false,
                                  autofocus: false,
                                  autocorrect: false,
                                  enableSuggestions: false,
                                  textInputAction: TextInputAction.search,
                                  keyboardType: TextInputType.text,
                                  focusNode: focusBarCode,
                                  onTap: () {
                                    // User tapped to type — allow the soft
                                    // keyboard to appear for manual entry.
                                    _barcodeManualEntry = true;
                                    ref
                                        .read(
                                            selectedOrderLineProvider.notifier)
                                        .state = null;
                                    final currentNumPadValues = List<bool>.from(
                                        ref.read(numPadToggleValuesProvider));
                                    currentNumPadValues[2] = false;
                                    currentNumPadValues[1] = false;
                                    currentNumPadValues[0] = false;
                                    ref
                                        .read(
                                            numPadToggleValuesProvider.notifier)
                                        .state = currentNumPadValues;
                                  },
                                  onFieldSubmitted: (val) async {
                                    await _handleAppBarBarcodeSubmitted(val);
                                  },
                                  textAlignVertical: TextAlignVertical.center,
                                  maxLines: 1,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: scheme.onSurface,
                                  ),
                                  decoration: InputDecoration(
                                    hintText:
                                        Locales.string(context, 'Barcode'),
                                    hintStyle: TextStyle(
                                      fontSize: textSmallStyle.fontSize,
                                      color: scheme.onSurfaceVariant,
                                    ),
                                    hintMaxLines: 1,
                                    prefixIcon: Padding(
                                      padding:
                                          EdgeInsets.only(left: 6, right: 2),
                                      child: Icon(
                                        Icons.search,
                                        size: 18,
                                        color: scheme.primary,
                                      ),
                                    ),
                                    prefixIconConstraints: const BoxConstraints(
                                      minWidth: 32,
                                      maxWidth: 34,
                                      minHeight: 36,
                                      maxHeight: 64,
                                    ),
                                    contentPadding: EdgeInsets.symmetric(
                                        horizontal: 4, vertical: 6),
                                    suffix: InkWell(
                                      onTap: () => txtBarcode.clear(),
                                      child: Icon(
                                        CupertinoIcons.clear_circled_solid,
                                        size: 18,
                                        color: scheme.onSurfaceVariant,
                                      ),
                                    ),
                                    filled: true,
                                    fillColor: scheme.surfaceContainerHighest,
                                    border: OutlineInputBorder(
                                      borderRadius: roundedRadiusBy5,
                                      borderSide: BorderSide(
                                        color: primaryBorder,
                                        width: 1.5,
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: roundedRadiusBy5,
                                      borderSide: BorderSide(
                                        color: primaryBorder,
                                        width: 1.5,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: roundedRadiusBy5,
                                      borderSide: BorderSide(
                                        color: scheme.primary,
                                        width: 2,
                                      ),
                                    ),
                                    isDense: true,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              SizedBox(
                                width: 48,
                                child: _buildAppBarIconButton(
                                  context: appBarCtx,
                                  icon: Icons.search,
                                  selected: false,
                                  stretchToParentHeight: true,
                                  onTap: () => _showMobileProductSearchPopup(),
                                  tooltip:
                                      Locales.string(context, 'search_product'),
                                ),
                              ),
                              const SizedBox(width: 6),
                              SizedBox(
                                width: 48,
                                child: _buildAppBarIconButton(
                                  context: appBarCtx,
                                  icon: _infoModeEnabled
                                      ? Icons.info
                                      : Icons.info_outline,
                                  selected: _infoModeEnabled,
                                  stretchToParentHeight: true,
                                  onTap: () async => _onAppBarInfoButtonTap(),
                                  tooltip: 'Info',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              if (!onlyOrderlineAtOrderScreen &&
                  getLocalAdministrationByName(
                              enableBarcodeScanningTextBoxKey)?[
                          "administrationValue"] !=
                      "true")
                Builder(
                  builder: (appBarCtx) {
                    return Padding(
                      padding:
                          EdgeInsets.symmetric(vertical: 6.0, horizontal: 4.0),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildAppBarIconButton(
                            context: appBarCtx,
                            icon: Icons.search,
                            selected: false,
                            onTap: () => _showMobileProductSearchPopup(),
                            tooltip: Locales.string(context, 'search_product'),
                          ),
                          const SizedBox(width: 6),
                          _buildAppBarIconButton(
                            context: appBarCtx,
                            icon: _infoModeEnabled
                                ? Icons.info
                                : Icons.info_outline,
                            selected: _infoModeEnabled,
                            onTap: () async => _onAppBarInfoButtonTap(),
                            tooltip: 'Info',
                          ),
                        ],
                      ),
                    );
                  },
                ),
            ],
          ),
          body: onlyOrderlineAtOrderScreen && !orderState.paymentVisible
              ? _buildOrderLineOnlyView()
              : selectedAppType != AppType.Waiter && orderState.paymentVisible
                  ? Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Builder(
                            builder: (context) {
                              // Automatically show items bottom sheet once when payment becomes visible
                              if (!_hasShownPaymentItemsSheet) {
                                WidgetsBinding.instance
                                    .addPostFrameCallback((_) {
                                  if (mounted) {
                                    _hasShownPaymentItemsSheet = true;
                                    _showPaymentModeOrderLinesBottomSheet();
                                  }
                                });
                              }

                              return Stack(
                                children: [
                                  SizedBox(
                                    height: getHeight(context) - 60,
                                    child: showProductionPayment
                                        ? ProductionPaymentPanel(
                                            totalOrder: orderState.totalOrder,
                                            // double
                                            posPaymentTypes: posPaymentTypes,
                                            // List<Map<String,dynamic>>
                                            posCurrencyTypes: posCurrencyTypes,
                                            // List<Map<String,dynamic>>
                                            showSalesWithTips:
                                                getLocalAdministrationByName(
                                                            showSalesWithTipsKey)?[
                                                        'value'] ==
                                                    'true',
                                            showManualDiscount:
                                                getLocalAdministrationByName(
                                                            defaultManualDiscountMethodKey)?[
                                                        'value'] ==
                                                    'true',
                                            onPayAdded: (paymentInfo) {},
                                          )
                                        : PaymentPanel(
                                            totalOrder: orderState.totalOrder,
                                            // double
                                            posPaymentTypes: posPaymentTypes,
                                            // List<Map<String,dynamic>>
                                            posCurrencyTypes: posCurrencyTypes,
                                            // List<Map<String,dynamic>>
                                            showSalesWithTips:
                                                getLocalAdministrationByName(
                                                            showSalesWithTipsKey)?[
                                                        'value'] ==
                                                    'true',
                                            showManualDiscount:
                                                getLocalAdministrationByName(
                                                            defaultManualDiscountMethodKey)?[
                                                        'value'] ==
                                                    'true',
                                            onPayAdded: (paymentInfo) {},
                                            onFinalize: ({
                                              required payments,
                                              required totalOrder,
                                              required totalPaid,
                                              required change,
                                            }) async {
                                              // Run after dialog is closed so context/layout are valid (fixes mobile finalize)
                                              WidgetsBinding.instance
                                                  .addPostFrameCallback(
                                                      (_) async {
                                                try {
                                                  await settlePayment(
                                                      shouldPrint: false);
                                                } catch (e, st) {
                                                  debugPrint(
                                                      'onFinalize/settlePayment error: $e');
                                                  debugPrint('stack: $st');
                                                  if (mounted) {
                                                    orderId = null;
                                                    clearOrder();
                                                    await _closeActiveTabAfterPayment();
                                                    saveInitialOrder();
                                                  }
                                                }
                                              });
                                            },
                                            customerId:
                                                selectedCustomer?.customerId ??
                                                    walkingCustomerId,
                                            // Blank for generic/walk-in so the
                                            // cashier can type one manually.
                                            customerEmail:
                                                selectedCustomer?.customerId ==
                                                        walkingCustomerId
                                                    ? ''
                                                    : selectedCustomer?.email,
                                          ),
                                  ),
                                  // Small floating button to reopen items bottom sheet
                                  Positioned(
                                    right: 12,
                                    bottom: 12,
                                    child: FloatingActionButton.extended(
                                      heroTag: 'payment_items_fab',
                                      onPressed:
                                          _showPaymentModeOrderLinesBottomSheet,
                                      icon: const Icon(Icons.list_alt),
                                      label: LocaleText(
                                        "items",
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                      backgroundColor: Theme.of(context)
                                          .colorScheme
                                          .surfaceContainerHighest,
                                      foregroundColor: Theme.of(context)
                                          .colorScheme
                                          .onSurface,
                                      elevation: 4,
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ],
                    )
                  : Stack(
                      children: [
                        Column(
                          children: [
                            sizedBox5,
                            // Top controls row (back, categories toggle, customer, cancel)
                            Row(
                              children: [
                                // Back button similar to desktop BackButtonWide, adapted for mobile
                                BackButtonWide(
                                  buttonHeight: 40,
                                  onPressed: () {
                                    final orderState = _getOrderState();
                                    if (stack.isNotEmpty) {
                                      setState(() {
                                        stack.removeLast();
                                        productsVisible = false;
                                        modifiersVisible = false;
                                      });
                                      _drainAddOrderLineQueueIfAny();
                                    } else if (modifiersVisible) {
                                      setState(() {
                                        modifiersVisible = false;
                                      });
                                      _drainAddOrderLineQueueIfAny();
                                    } else if (productsVisible) {
                                      setState(() => productsVisible = false);
                                    } else if (showCategories) {
                                      setState(() {
                                        showCategories = false;
                                      });
                                    } else if (orderState.paymentVisible) {
                                      ref
                                          .read(posOrderStateNotifierProvider
                                              .notifier)
                                          .setPaymentVisible(false);
                                      ref
                                          .read(showProductionPaymentProvider
                                              .notifier)
                                          .state = false;
                                    } else {
                                      if (widget.order != null) {
                                        clearOrderFields();
                                      }
                                      Navigator.pop(context);
                                    }
                                  },
                                ),
                                sizedBoxWidth(5),
                                // Cancel order button (in front of back button in top row).
                                // Flexible + full-width keeps it from claiming the
                                // CustomButton default half-screen width (which
                                // overflowed the row on narrow phones).
                                Flexible(
                                  child: CustomButton(
                                    width: double.infinity,
                                    padding: 12,
                                    color: kRedColor,
                                    onTap: _showCancelOrderDialog,
                                    widget: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        const Icon(Icons.cancel_outlined,
                                            color: kWhiteColor, size: 16),
                                        const SizedBox(width: 4),
                                        Flexible(
                                          child: Text(
                                            Locales.string(
                                                context, "Cancel order"),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: textMediumStyle.copyWith(
                                                color: kWhiteColor,
                                                fontSize: 12),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                sizedBoxWidth(5),
                                if (isCategoryListLocationActive() ||
                                    _showProductsAndCategoriesHorizontal)
                                  Expanded(
                                    child: CustomButton(
                                      padding: 7,
                                      style: CustomButtonStyle.neutral,
                                      onTap: () {
                                        final wasShowingModifiers =
                                            modifiersVisible;
                                        setState(() {
                                          if (modifiersVisible) {
                                            modifiersVisible = false;
                                          } else {
                                            showCategories = !showCategories;
                                          }
                                        });
                                        if (wasShowingModifiers) {
                                          _drainAddOrderLineQueueIfAny();
                                        }
                                      },
                                      widget: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.category_rounded,
                                            size: 18,
                                            color: kTextWhiteColor,
                                          ),
                                          const SizedBox(width: 8),
                                          Flexible(
                                            child: Text(
                                              Locales.string(
                                                  context, "Categories"),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: textMediumStyle.copyWith(
                                                color: kTextWhiteColor,
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                                letterSpacing: 0.5,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                sizedBoxWidth(5),
                                (getLocalAdministrationByName(enableCustomerSelectionKey)?["administrationValue"] == "true" || getLocalAdministrationByName(customerNameAtNewOrderKey)?["administrationValue"] == "true")
                                    ? Expanded(
                                        child: GestureDetector(
                                          onTap: () {
                                            Navigator.push(
                                                context,
                                                CupertinoPageRoute(
                                                    builder: (_) =>
                                                        SelectCustomer(
                                                          onSelect: (value) {
                                                            selectedCustomer =
                                                                Customer
                                                                    .fromJson(
                                                                        value);
                                                            setState(() {
                                                              txtCustomer.text =
                                                                  '${selectedCustomer!.firstname} ${selectedCustomer!.surname}'
                                                                      .trim();
                                                            });
                                                          },
                                                        )));
                                          },
                                          child: LayoutBuilder(
                                            builder: (context, constraints) {
                                              final screenWidth =
                                                  MediaQuery.of(context)
                                                      .size
                                                      .width;
                                              final isNarrow =
                                                  screenWidth < 360;
                                              return Container(
                                                height: 40,
                                                constraints: BoxConstraints(
                                                  minWidth:
                                                      isNarrow ? 100 : 120,
                                                  maxWidth: (screenWidth * 0.5)
                                                      .clamp(130.0, 260.0),
                                                ),
                                                decoration: BoxDecoration(
                                                  borderRadius:
                                                      appSurfaceRadius,
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .surfaceContainerLow,
                                                  border: Border.all(
                                                    color: Theme.of(context)
                                                        .colorScheme
                                                        .outline
                                                        .withValues(alpha: 0.2),
                                                    width: 1,
                                                  ),
                                                  boxShadow: [
                                                    BoxShadow(
                                                      color: kBlackColor
                                                          .withValues(
                                                              alpha: 0.04),
                                                      blurRadius: 6,
                                                      offset:
                                                          const Offset(0, 2),
                                                    ),
                                                  ],
                                                ),
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: isNarrow ? 4 : 6,
                                                  vertical: 4,
                                                ),
                                                child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    Expanded(
                                                      child: TextField(
                                                        controller: txtCustomer,
                                                        enabled: false,
                                                        textAlign:
                                                            TextAlign.center,
                                                        textAlignVertical:
                                                            TextAlignVertical
                                                                .center,
                                                        style: TextStyle(
                                                          fontSize: isNarrow
                                                              ? 11
                                                              : 12,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                          color:
                                                              Theme.of(context)
                                                                  .colorScheme
                                                                  .onSurface,
                                                        ),
                                                        decoration:
                                                            InputDecoration(
                                                          border:
                                                              InputBorder.none,
                                                          enabledBorder:
                                                              InputBorder.none,
                                                          focusedBorder:
                                                              InputBorder.none,
                                                          contentPadding:
                                                              EdgeInsets
                                                                  .symmetric(
                                                                      vertical:
                                                                          7),
                                                          isDense: true,
                                                          hintStyle: TextStyle(
                                                            fontSize: isNarrow
                                                                ? 10
                                                                : 11,
                                                            color: Theme.of(
                                                                    context)
                                                                .colorScheme
                                                                .onSurfaceVariant
                                                                .withValues(
                                                                    alpha: 0.8),
                                                          ),
                                                          labelStyle: TextStyle(
                                                            fontSize: isNarrow
                                                                ? 10
                                                                : 11,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                            color: Theme.of(
                                                                    context)
                                                                .colorScheme
                                                                .onSurface,
                                                          ),
                                                          labelText:
                                                              Locales.string(
                                                                  context,
                                                                  'customer'),
                                                          floatingLabelBehavior:
                                                              FloatingLabelBehavior
                                                                  .never,
                                                        ),
                                                      ),
                                                    ),
                                                    SizedBox(
                                                        width:
                                                            isNarrow ? 2 : 6),
                                                  ],
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                      )
                                    : SizedBox.shrink(),
                                sizedBoxWidth(5),
                              ],
                            ),
                            if (_enableMultiTabsOrder) ...[
                              const SizedBox(height: 5),
                              OrderTabsBar(
                                onTabSelected: (tab) {
                                  _switchToTab(tab.id);
                                },
                                onRequestCloseTab: (tab) {
                                  _handleCloseTab(tab);
                                },
                                onRequestNewTab: () {
                                  _createNewOrderForNewTab();
                                },
                                isDarkMode: Theme.of(context).brightness ==
                                    Brightness.dark,
                              ),
                            ],
                            Expanded(
                              child: modifiersVisible && _showInlineModifiers
                                  ? Column(
                                      children: [
                                        Expanded(
                                          child: _buildInlineModifierZone(),
                                        ),
                                      ],
                                    )
                                  : Row(
                                      children: [
                                        (isCategoryListLocationActive() ||
                                                    _showProductsAndCategoriesHorizontal) &&
                                                showCategories
                                            ? Expanded(
                                                child: Padding(
                                                  padding: EdgeInsets.all(
                                                      kPaddingSmall),
                                                  child: Column(
                                                    children: [
                                                      Row(
                                                        children: [
                                                          Expanded(
                                                            child: LocaleText(
                                                              "Categories",
                                                              maxLines: 1,
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                              style: textNormalWhiteStyle.copyWith(
                                                                  fontSize: 16,
                                                                  color: isDarkMode
                                                                      ? kWhiteColor
                                                                      : Colors
                                                                          .black),
                                                            ),
                                                          )
                                                        ],
                                                      ),
                                                      Expanded(
                                                        child:
                                                            _buildCategoryLevelGrid(),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              )
                                            : SizedBox.shrink(),
                                        Expanded(
                                          flex: getWidth(context) < 600 ? 3 : 5,
                                          child: Column(
                                            children: [
                                              Expanded(
                                                child: productsVisible
                                                    ? GridView.builder(
                                                        padding:
                                                            EdgeInsets.zero,
                                                        controller:
                                                            scrollController,
                                                        shrinkWrap: true,
                                                        itemCount:
                                                            posItems.length,
                                                        gridDelegate:
                                                            SliverGridDelegateWithFixedCrossAxisCount(
                                                          crossAxisCount:
                                                              _showProductsAndCategoriesHorizontal
                                                                  ? (getWidth(context) >
                                                                          800
                                                                      ? 3
                                                                      : 2)
                                                                  : (getWidth(context) >
                                                                          800
                                                                      ? 6
                                                                      : 3),
                                                          mainAxisSpacing:
                                                              _showProductsAndCategoriesHorizontal
                                                                  ? 1
                                                                  : 0,
                                                          crossAxisSpacing:
                                                              _showProductsAndCategoriesHorizontal
                                                                  ? 1
                                                                  : 0,
                                                          childAspectRatio:
                                                              _showProductsAndCategoriesHorizontal
                                                                  ? 4.05
                                                                  : 1.0,
                                                        ),
                                                        itemBuilder:
                                                            (BuildContext
                                                                    context,
                                                                int index) {
                                                          final isDragAndDropEnabled =
                                                              _isDragDropEnabled;
                                                          final productWidget =
                                                              GestureDetector(
                                                            onTap: () async {
                                                              if (_infoModeEnabled) {
                                                                showGeneralDialog(
                                                                  barrierDismissible:
                                                                      true,
                                                                  barrierLabel:
                                                                      "",
                                                                  context:
                                                                      context,
                                                                  pageBuilder:
                                                                      (ctx, a1,
                                                                          a2) {
                                                                    return Container();
                                                                  },
                                                                  transitionBuilder:
                                                                      (ctx,
                                                                          a1,
                                                                          a2,
                                                                          child) {
                                                                    var curve = Curves
                                                                        .easeInOut
                                                                        .transform(
                                                                            a1.value);

                                                                    return Transform
                                                                        .scale(
                                                                      scale:
                                                                          curve,
                                                                      child:
                                                                          ProductInfoDialog(
                                                                        item: Map<
                                                                            String,
                                                                            dynamic>.from(posItems[index]),
                                                                        appType:
                                                                            selectedAppType,
                                                                      ),
                                                                    );
                                                                  },
                                                                );
                                                                setState(() {
                                                                  _infoModeEnabled = false;
                                                                });
                                                                return;
                                                              }

                                                              if (_isComboItem(
                                                                  posItems[
                                                                      index])) {
                                                                onComboTapped(
                                                                    posItems[
                                                                        index]);
                                                              } else {
                                                                showProductNoteDialog(
                                                                    posItems[index]
                                                                            [
                                                                            "note"] ??
                                                                        "",
                                                                    posItems[index]
                                                                            [
                                                                            "name"] ??
                                                                        "");
                                                                selQuantity =
                                                                    qtyAmounts[
                                                                            1]
                                                                        .toDouble();
                                                                settleOrderLine(
                                                                    Product.fromJson(
                                                                        posItems[
                                                                            index]));
                                                              }
                                                            },
                                                            onLongPress: () {
                                                              showGeneralDialog(
                                                                barrierDismissible:
                                                                    true,
                                                                barrierLabel:
                                                                    "",
                                                                context:
                                                                    context,
                                                                pageBuilder:
                                                                    (ctx, a1,
                                                                        a2) {
                                                                  return Container();
                                                                },
                                                                transitionBuilder:
                                                                    (ctx,
                                                                        a1,
                                                                        a2,
                                                                        child) {
                                                                  var curve = Curves
                                                                      .easeInOut
                                                                      .transform(
                                                                          a1.value);

                                                                  return Transform
                                                                      .scale(
                                                                    scale:
                                                                        curve,
                                                                    child:
                                                                        ProductInfoDialog(
                                                                      item: Map<
                                                                          String,
                                                                          dynamic>.from(posItems[index]),
                                                                      appType:
                                                                          selectedAppType,
                                                                    ),
                                                                  );
                                                                },
                                                                transitionDuration:
                                                                    const Duration(
                                                                        milliseconds:
                                                                            300),
                                                              );
                                                            },
                                                            child: PosItemCard(
                                                              item: posItems[
                                                                  index],
                                                              horizontal:
                                                                  _showProductsAndCategoriesHorizontal,
                                                            ).animate().slideY(
                                                                delay: Duration(
                                                                    milliseconds:
                                                                        10 *
                                                                            index)),
                                                          );

                                                          // Wrap in Draggable if drag and drop is enabled
                                                          if (isDragAndDropEnabled) {
                                                            final payload =
                                                                DragPayloadProduct(
                                                              productId: extractProductId(Map<
                                                                      String,
                                                                      dynamic>.from(
                                                                  posItems[
                                                                      index])),
                                                              product: Map<
                                                                      String,
                                                                      dynamic>.from(
                                                                  posItems[
                                                                      index]),
                                                            );

                                                            return Draggable<
                                                                DragPayload>(
                                                              data: payload,
                                                              onDragEnd:
                                                                  (details) {
                                                                ref
                                                                    .read(isDraggingProductProvider
                                                                        .notifier)
                                                                    .state = false;
                                                                if (mounted) {
                                                                  setState(
                                                                      () {});
                                                                }
                                                              },
                                                              onDragStarted:
                                                                  () {
                                                                ref
                                                                    .read(isDraggingProductProvider
                                                                        .notifier)
                                                                    .state = true;
                                                                if (_animationsEnabled) {
                                                                  HapticFeedback
                                                                      .lightImpact();
                                                                }
                                                              },
                                                              feedback: Transform
                                                                  .translate(
                                                                offset:
                                                                    const Offset(
                                                                        -35,
                                                                        -35),
                                                                child:
                                                                    DragFeedbackContainer(
                                                                  borderRadius:
                                                                      roundedRadiusBy5,
                                                                  child: posItems[index]["item_image"] !=
                                                                              null &&
                                                                          posItems[index]["item_image"]
                                                                              .toString()
                                                                              .isNotEmpty
                                                                      ? Material(
                                                                          elevation:
                                                                              8,
                                                                          borderRadius:
                                                                              roundedRadiusBy5,
                                                                          child:
                                                                              ClipRRect(
                                                                            borderRadius:
                                                                                roundedRadiusBy5,
                                                                            child:
                                                                                Image.memory(
                                                                              base64Decode(
                                                                                posItems[index]["item_image"].toString().contains(',') ? posItems[index]["item_image"].toString().split(',').last : posItems[index]["item_image"].toString(),
                                                                              ),
                                                                              fit: BoxFit.cover,
                                                                              width: 80,
                                                                              height: 80,
                                                                            ),
                                                                          ),
                                                                        )
                                                                      : Material(
                                                                          elevation:
                                                                              8,
                                                                          borderRadius:
                                                                              roundedRadiusBy5,
                                                                          child:
                                                                              Container(
                                                                            width:
                                                                                80,
                                                                            height:
                                                                                80,
                                                                            decoration:
                                                                                BoxDecoration(
                                                                              color: Theme.of(context).colorScheme.surfaceContainerHighest,
                                                                              borderRadius: roundedRadiusBy5,
                                                                            ),
                                                                            child:
                                                                                Center(
                                                                              child: Text(
                                                                                posItems[index]["name"] ?? "",
                                                                                style: const TextStyle(
                                                                                  color: kWhiteColor,
                                                                                  fontSize: 12,
                                                                                  fontWeight: FontWeight.bold,
                                                                                ),
                                                                                textAlign: TextAlign.center,
                                                                                maxLines: 2,
                                                                                overflow: TextOverflow.ellipsis,
                                                                              ),
                                                                            ),
                                                                          ),
                                                                        ),
                                                                ),
                                                              ),
                                                              childWhenDragging:
                                                                  DragGhost(
                                                                borderRadius:
                                                                    roundedRadiusBy5,
                                                                child:
                                                                    productWidget,
                                                              ),
                                                              child:
                                                                  productWidget,
                                                            );
                                                          }
                                                          return productWidget;
                                                        },
                                                      )
                                                    : (currentLevel.isEmpty
                                                        ? Center(
                                                            child: Text(
                                                              "No categories",
                                                              style: TextStyle(
                                                                color: isDarkMode
                                                                    ? kWhiteColor
                                                                        .withValues(
                                                                            alpha:
                                                                                0.70)
                                                                    : kBlackColor
                                                                        .withValues(
                                                                            alpha:
                                                                                0.54),
                                                                fontSize: 14,
                                                              ),
                                                            ),
                                                          )
                                                        : GridView.builder(
                                                            key: ValueKey(stack
                                                                .join(',')),
                                                            padding:
                                                                EdgeInsets.zero,
                                                            controller:
                                                                scrollController,
                                                            shrinkWrap: true,
                                                            itemCount:
                                                                currentLevel
                                                                    .length,
                                                            gridDelegate:
                                                                SliverGridDelegateWithFixedCrossAxisCount(
                                                              crossAxisCount:
                                                                  _showProductsAndCategoriesHorizontal
                                                                      ? (getWidth(context) >
                                                                              800
                                                                          ? 3
                                                                          : 2)
                                                                      : (getWidth(context) >
                                                                              800
                                                                          ? 6
                                                                          : 3),
                                                              mainAxisSpacing:
                                                                  _showProductsAndCategoriesHorizontal
                                                                      ? 1
                                                                      : 0,
                                                              crossAxisSpacing:
                                                                  _showProductsAndCategoriesHorizontal
                                                                      ? 1
                                                                      : 0,
                                                              childAspectRatio:
                                                                  _showProductsAndCategoriesHorizontal
                                                                      ? 4.05
                                                                      : 1.0,
                                                            ),
                                                            itemBuilder:
                                                                (BuildContext
                                                                        context,
                                                                    int index) {
                                                              final category =
                                                                  currentLevel[
                                                                      index];
                                                              final id = category
                                                                  .categoryId;
                                                              final hasChildren = id !=
                                                                      null &&
                                                                  categoryTree
                                                                      .containsKey(
                                                                          id);
                                                              return GestureDetector(
                                                                onTap: () {
                                                                  if (hasChildren) {
                                                                    setState(() =>
                                                                        stack.add(
                                                                            id));
                                                                  } else {
                                                                    setState(() =>
                                                                        filterItems(
                                                                            category.categoryId));
                                                                  }
                                                                },
                                                                child:
                                                                    PosCategoryCard(
                                                                  category:
                                                                      category,
                                                                  horizontal:
                                                                      _showProductsAndCategoriesHorizontal,
                                                                ),
                                                              );
                                                            },
                                                          )),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ],
                        ),
                      ],
                    ),
          persistentFooterButtons: [
            DragTarget<DragPayload>(
              onWillAcceptWithDetails: (item) {
                if (item.data is DragPayloadProduct) return true;
                if (item.data is DragPayloadModifier) {
                  final sel = ref.read(selectedOrderLineProvider);
                  return sel != null || orderState.posOrderLines.isNotEmpty;
                }
                return false;
              },
              onAcceptWithDetails: (details) async {
                if (details.data is DragPayloadProduct) {
                  settleOrderLine(
                      Product.fromJson(
                          (details.data as DragPayloadProduct).product),
                      fromDrag: true);
                  if (_animationsEnabled) {
                    HapticFeedback.mediumImpact();
                  }
                } else if (details.data is DragPayloadModifier) {
                  final payload = details.data as DragPayloadModifier;
                  OrderLine? target = ref.read(selectedOrderLineProvider);
                  if (target == null && orderState.posOrderLines.isNotEmpty) {
                    target = orderState.posOrderLines.last;
                    ref.read(selectedOrderLineProvider.notifier).state = target;
                  }
                  if (target != null) {
                    await _applyModifierToSelectedLine(
                        target, payload.modifier);
                    if (_animationsEnabled) {
                      HapticFeedback.mediumImpact();
                    }
                    if (mounted) setState(() {});
                  }
                }
              },
              builder: (BuildContext context, List<DragPayload?> candidateData,
                  List<dynamic> rejectedData) {
                final isDraggingOverDropZone = candidateData.isNotEmpty &&
                    candidateData.any((data) =>
                        data != null &&
                        (data is DragPayloadProduct ||
                            data is DragPayloadModifier));
                final isDraggingProduct =
                    ref.watch(isDraggingProductProvider) ||
                        isDraggingOverDropZone;

                // Persistent footer was only as tall as the FAB row (~56px), so the centered
                // "drop here" chip (taller) was clipped. Reserve a band above the buttons when dragging.
                const double _footerFabBand = 62;
                final double _footerStackHeight = isDraggingProduct ? 132 : 68;

                return SizedBox(
                  height: _footerStackHeight,
                  width: double.infinity,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // Animated background shade when dragging (above FAB row only)
                      if (isDraggingProduct)
                        Positioned(
                          top: 0,
                          left: 0,
                          right: 0,
                          bottom: _footerFabBand,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                            decoration: BoxDecoration(
                              color: Theme.of(context)
                                  .colorScheme
                                  .surfaceContainerHighest
                                  .withValues(alpha: 0.5),
                              borderRadius: roundedRadiusBy5,
                            ),
                          ),
                        ),
                      // Drop hint — kept above FABs so it is not clipped by a short Stack
                      if (isDraggingProduct)
                        Positioned(
                          top: 0,
                          left: 0,
                          right: 0,
                          bottom: _footerFabBand,
                          child: IgnorePointer(
                            child: Center(
                              child: TweenAnimationBuilder<double>(
                                tween: Tween(
                                    begin: 0.0,
                                    end: isDraggingProduct ? 1.0 : 0.0),
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.elasticOut,
                                builder: (context, value, child) {
                                  final clampedValue = value.clamp(0.0, 1.0);
                                  return Transform.scale(
                                    scale: 0.7 + (clampedValue * 0.3),
                                    child: Opacity(
                                      opacity: clampedValue,
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 20, vertical: 12),
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                            colors:
                                                Theme.of(context).brightness ==
                                                        Brightness.dark
                                                    ? [
                                                        const Color(0xFF4B5563),
                                                        const Color(0xFF374151),
                                                      ]
                                                    : [
                                                        const Color(0xFF374151),
                                                        const Color(0xFF1F2937),
                                                      ],
                                          ),
                                          borderRadius: roundedRadiusBy5,
                                          boxShadow: [
                                            BoxShadow(
                                              color: kBlackColor.withOpacity(
                                                  0.35 * clampedValue),
                                              blurRadius: 25 * clampedValue,
                                              spreadRadius: 5 * clampedValue,
                                              offset:
                                                  Offset(0, 6 * clampedValue),
                                            ),
                                            BoxShadow(
                                              color: kBlackColor.withOpacity(
                                                  0.2 * clampedValue),
                                              blurRadius: 15 * clampedValue,
                                              spreadRadius: 2 * clampedValue,
                                              offset:
                                                  Offset(0, 3 * clampedValue),
                                            ),
                                          ],
                                          border: Border.all(
                                            color: kWhiteColor.withOpacity(
                                                0.4 * clampedValue),
                                            width: 2.5,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            TweenAnimationBuilder<double>(
                                              tween: Tween(
                                                  begin: 0.0,
                                                  end: isDraggingProduct
                                                      ? 1.0
                                                      : 0.0),
                                              duration: const Duration(
                                                  milliseconds: 400),
                                              curve: Curves.elasticOut,
                                              builder:
                                                  (context, iconValue, child) {
                                                final clampedIconValue =
                                                    iconValue.clamp(0.0, 1.0);
                                                return Transform.rotate(
                                                  angle:
                                                      (1 - clampedIconValue) *
                                                          0.3,
                                                  child: Transform.scale(
                                                    scale: 0.5 +
                                                        (clampedIconValue *
                                                            0.5),
                                                    child: Icon(
                                                      Icons.shopping_cart,
                                                      color: kWhiteColor,
                                                      size: 32,
                                                    ),
                                                  ),
                                                );
                                              },
                                            ),
                                            const SizedBox(width: 12),
                                            SizedBox(
                                              width: (MediaQuery.sizeOf(context)
                                                          .width *
                                                      0.48)
                                                  .clamp(140.0, 260.0),
                                              child:
                                                  TweenAnimationBuilder<double>(
                                                tween: Tween(
                                                    begin: 0.0,
                                                    end: isDraggingProduct
                                                        ? 1.0
                                                        : 0.0),
                                                duration: const Duration(
                                                    milliseconds: 500),
                                                curve: Curves.easeOut,
                                                builder: (context, textValue,
                                                    child) {
                                                  final clampedTextValue =
                                                      textValue.clamp(0.0, 1.0);
                                                  return Opacity(
                                                    opacity: clampedTextValue,
                                                    child: Transform.translate(
                                                      offset: Offset(
                                                          0,
                                                          4 *
                                                              (1 -
                                                                  clampedTextValue)),
                                                      child: Text(
                                                        Locales.string(context,
                                                            "drop_item_here_to_add"),
                                                        style: TextStyle(
                                                          color: kWhiteColor,
                                                          fontSize: 14,
                                                          height: 1.25,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          letterSpacing: 0.5,
                                                          shadows: [
                                                            Shadow(
                                                              color: Colors
                                                                  .black
                                                                  .withOpacity(0.3 *
                                                                      clampedTextValue),
                                                              blurRadius: 4,
                                                              offset:
                                                                  const Offset(
                                                                      0, 2),
                                                            ),
                                                          ],
                                                        ),
                                                        maxLines: 2,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        textAlign:
                                                            TextAlign.center,
                                                      ),
                                                    ),
                                                  );
                                                },
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        height: _footerFabBand,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            FloatingActionButton(
                              heroTag: '2',
                              backgroundColor: Theme.of(context)
                                  .colorScheme
                                  .surfaceContainerHighest,
                              foregroundColor:
                                  Theme.of(context).colorScheme.onSurface,
                              onPressed: () async {
                                if (orderState.posOrderLines.isNotEmpty) {
                                  // For ShowCustomerSelectionMethode = 2, force customer selection before payment
                                  if (await _shouldShowCustomerSelectionBeforePayment()) {
                                    final selectedCustomerData =
                                        await _showCustomerSelectionDialog();
                                    if (selectedCustomerData != null) {
                                      selectedCustomerForNewOrder =
                                          selectedCustomerData;
                                      selectedCustomer = Customer.fromJson(
                                          Map<String, dynamic>.from(
                                              selectedCustomerData));
                                      if (mounted) {
                                        setState(() {
                                          txtCustomer.text =
                                              '${selectedCustomer!.firstname} ${selectedCustomer!.surname}'
                                                  .trim();
                                        });
                                        focusBarCode.requestFocus();
                                      }
                                    } else {
                                      // User cancelled, do not open payment panel
                                      return null;
                                    }
                                  }

                                  // Update controller state - UI will update automatically
                                  ref
                                      .read(posOrderStateNotifierProvider
                                          .notifier)
                                      .setPaymentVisible(true);
                                } else {
                                  showToast("Please select an item!");
                                }
                              },
                              child: Center(
                                child: LocaleText(
                                  "Pay",
                                ),
                              ),
                            )
                                .animate()
                                .slideX(delay: Duration(milliseconds: 400)),
                            const SizedBox(
                              width: 5,
                            ),
                            (getLocalAdministrationByName(
                                                showQuoteOrderButtonKey)?[
                                            "administrationValue"] ==
                                        "true") &&
                                    (selectedAppType == AppType.Jobber ||
                                        selectedAppType == AppType.Pharmacy ||
                                        selectedAppType == AppType.WholeSale)
                                ? Expanded(
                                    child: CustomButton(
                                        style: CustomButtonStyle.neutral,
                                        color: kTransparentColor,
                                        borderColor: Theme.of(context)
                                            .colorScheme
                                            .outline,
                                        padding: 10,
                                        borderRadius: 5,
                                        onTap: () async {
                                          final result = await _orderRepository
                                              .updateOrderStatus(orderId,
                                                  18); // Quote status ID = 18
                                          if (result['isSuccessful'] == true) {
                                            // Update tab status if multi-tabs enabled
                                            if (_enableMultiTabsOrder) {
                                              final tabsController = ref.read(
                                                  orderTabsControllerProvider);
                                              final orderData = result['data']
                                                  as Map<String, dynamic>?;
                                              final updatedStatusId =
                                                  orderData?['order_status_id']
                                                      as int?;
                                              tabsController
                                                  .updateActiveTabFromOrder(
                                                orderStatusId:
                                                    updatedStatusId ?? 18,
                                              );
                                            }
                                            if (mounted) {
                                              final message = result[
                                                      'message'] ??
                                                  'Order quoted successfully';
                                              showAlert(context, message);
                                            }
                                          } else {
                                            if (mounted) {
                                              final errorMsg = result[
                                                      'message'] ??
                                                  'Something went wrong, please try again';
                                              showErrorSnackBar(
                                                  context, errorMsg);
                                            }
                                          }
                                          // Status check is already handled above
                                        },
                                        widget: LocaleText(
                                          "Quote",
                                          style: textNormalStyle.copyWith(
                                              fontSize: 12),
                                        )),
                                  )
                                : SizedBox.shrink(),
                            (getLocalAdministrationByName(
                                                buttonPrintToKitchenKey)?[
                                            "administrationValue"] ==
                                        "true") &&
                                    (selectedAppType == AppType.Waiter ||
                                        selectedAppType == AppType.Restaurant ||
                                        selectedAppType == AppType.FastFood)
                                ? Expanded(
                                    child: Tooltip(
                                      message: "Print to kitchen",
                                      child: CustomButton(
                                          style: CustomButtonStyle.neutral,
                                          color: kTransparentColor,
                                          borderColor: Theme.of(context)
                                              .colorScheme
                                              .outline,
                                          padding: 10,
                                          onTap: () async {
                                            if (_isLoadingPrintToKitchen)
                                              return;
                                            if (orderId != null) {
                                              setState(() {
                                                _isLoadingPrintToKitchen = true;
                                              });
                                              try {
                                                if (!await ensureProceedWithPrintToKitchen(
                                                  context,
                                                  () => ref.read(
                                                      posOrderStateNotifierProvider),
                                                )) {
                                                  return;
                                                }
                                                int status =
                                                    await printToKitchen(
                                                            orderId!)
                                                        .catchError(
                                                            (err) async {
                                                  await LogService().log(
                                                      'ERROR',
                                                      'Failed to print to kitchen: ${err.message ?? err.toString()}');
                                                  showError(
                                                      err.message, context);
                                                  return 0;
                                                });
                                                if (status == 200) {
                                                  ref
                                                      .read(
                                                          posOrderStateNotifierProvider
                                                              .notifier)
                                                      .markAllOrderLinesPrintedToKitchen();
                                                  if (mounted) setState(() {});
                                                  if (mounted) {
                                                    showAlert(context,
                                                        "Printed to kitchen successfully!");
                                                  }
                                                }
                                              } finally {
                                                if (mounted) {
                                                  setState(() {
                                                    _isLoadingPrintToKitchen =
                                                        false;
                                                  });
                                                }
                                              }
                                            }
                                          },
                                          widget: _isLoadingPrintToKitchen
                                              ? const Center(
                                                  child: SizedBox(
                                                    width: 16,
                                                    height: 16,
                                                    child:
                                                        CupertinoActivityIndicator(),
                                                  ),
                                                )
                                              : Column(
                                                  mainAxisSize: MainAxisSize.min,
                                                  mainAxisAlignment: MainAxisAlignment.center,
                                                  children: [
                                                    Text(
                                                      "Print",
                                                      textAlign: TextAlign.center,
                                                      style: textNormalStyle.copyWith(
                                                        fontSize: textSmallStyle.fontSize,
                                                        fontWeight: FontWeight.w700,
                                                      ),
                                                    ),
                                                    Text(
                                                      "Kitchen",
                                                      textAlign: TextAlign.center,
                                                      style: textNormalStyle.copyWith(
                                                        fontSize: textSmallStyle.fontSize,
                                                        fontWeight: FontWeight.w700,
                                                      ),
                                                    ),
                                                  ],
                                                )),
                                    ),
                                  )
                                : SizedBox.shrink(),
                            sizedBoxWidth(5),
                            (getLocalAdministrationByName(
                                                buttonPrintPreReceiptKey)?[
                                            "administrationValue"] ==
                                        "true") &&
                                    (selectedAppType == AppType.Restaurant ||
                                        selectedAppType == AppType.Waiter ||
                                        selectedAppType == AppType.FastFood)
                                ? Expanded(
                                    child: Tooltip(
                                      message: "Print pre receipt",
                                      child: _PrintPreReceiptButton(
                                        onPrint: () async {
                                          final validOrderId =
                                              orderId ?? nullId;
                                          if (validOrderId == nullId) {
                                            showError(
                                              Locales.string(context,
                                                      "invalid_order_id_for_printing_receipt") ??
                                                  "Invalid order ID for printing receipt",
                                              context,
                                            );
                                            return;
                                          }

                                          final pdfResult =
                                              await printPreReceipt(
                                                  validOrderId, "pre receipt");
                                          if (pdfResult != null &&
                                              pdfResult.toString().isNotEmpty) {
                                            showAlert(context,
                                                "Printed Pre receipt successfully!");
                                            await printInvoiceReceipt(
                                                pdfResult, context);
                                          } else {
                                            showError(
                                              Locales.string(context,
                                                      "failed_to_generate_receipt_data") ??
                                                  "Failed to generate receipt data",
                                              context,
                                            );
                                          }
                                        },
                                      ),
                                    ),
                                  )
                                : SizedBox.shrink(),

                            // selectedAppType != AppType.Waiter
                            //     ? FloatingActionButton(
                            //         heroTag: '3',
                            //         onPressed: () async {
                            //           String code = await _scanBarcode();
                            //           if (code.isNotEmpty) {
                            //             Product? item =
                            //                 await getItemByBarcode(code, context);
                            //             if (item != null) {
                            //               addOrderLine(item);
                            //             } else {
                            //               showErrorSnackBar(
                            //                   context, "Invalid barcode!");
                            //             }
                            //           }
                            //         },
                            //         child: Icon(
                            //           CupertinoIcons.barcode,
                            //           color: kTextColor,
                            //           size: 28,
                            //         ),
                            //       )
                            //         .animate()
                            //         .slideX(delay: Duration(milliseconds: 200))
                            //     : Container(),
                            const SizedBox(
                              width: 5,
                            ),
                            // FloatingActionButton(
                            //   heroTag: "1",
                            //   onPressed: () async {
                            //     Navigator.push(
                            //         context,
                            //         CupertinoPageRoute(
                            //             builder: (_) => SelectProduct(
                            //                   onSelect: () {
                            //                     updateTotalAndSubTotal();
                            //                   },
                            //                   selQuantity: selQuantity,
                            //                 )));
                            //   },
                            //   child: Icon(
                            //     Icons.add_circle,
                            //     color: kTextColor,
                            //     size: 28,
                            //   ),
                            // ),
                            FloatingActionButton(
                              heroTag: "1",
                              backgroundColor: Theme.of(context)
                                  .colorScheme
                                  .surfaceContainerHighest,
                              foregroundColor:
                                  Theme.of(context).colorScheme.onSurface,
                              onPressed: () async {
                                showOrderLineBottomSheet();
                              },
                              child: Stack(
                                children: [
                                  Positioned(
                                      top: 15,
                                      left: 15,
                                      child: Icon(
                                        Icons.shopping_cart,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurface,
                                        size: 30,
                                      )),
                                  orderState.posOrderLines.isNotEmpty
                                      ? Positioned(
                                          top: 0,
                                          left: 18,
                                          child: SizedBox(
                                            height: 20,
                                            width: 20,
                                            child: Material(
                                              shape: RoundedRectangleBorder(
                                                borderRadius: roundedRadiusBy5,
                                              ),
                                              child: Center(
                                                child: Text(
                                                  orderState
                                                      .posOrderLines.length
                                                      .toString(),
                                                  style:
                                                      textSmallStyle.copyWith(
                                                          color: kRedColor,
                                                          fontSize: 12),
                                                ),
                                              ),
                                            ),
                                          ))
                                      : Container(),
                                ],
                              ),
                            )
                                .animate()
                                .slideX(delay: Duration(milliseconds: 100)),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // buildOrderLineCard(OrderLine orderLine, setModalState) {
  //   var height = MediaQuery.of(context).size.height;
  //   return InkWell(
  //     onTap: () {
  //       selectedOrderLine = orderLine;
  //       showItemBottomSheet(orderLine);
  //       setModalState(() {});
  //     },
  //     onLongPress: () {
  //       posOrderLines.removeWhere((oi) => oi.itemId == orderLine.itemId);
  //       setModalState(() {});
  //     },
  //     child: Container(
  //       margin: EdgeInsets.symmetric(horizontal: 5, vertical: 5),
  //       padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 5),
  //       decoration: BoxDecoration(
  //           color: kWhiteColor,
  //           borderRadius: appSurfaceRadius,
  //           boxShadow: const [BoxShadow(color: kGreyColor, blurRadius: 3)]),
  //       height: height * 0.1,
  //       child: Column(
  //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //         children: [
  //           Row(
  //             children: [
  //               SizedBox(
  //                 width: getWidth(context) / 1.2,
  //                 child: Text(
  //                   '${orderLine.name}',
  //                   overflow: TextOverflow.ellipsis,
  //                   style: const TextStyle(
  //                       fontSize: 14,
  //                       fontWeight: FontWeight.bold,
  //                       color: kBlackColor),
  //                 ),
  //               ),
  //             ],
  //           ),
  //           orderLine.note.isNotEmpty
  //               ? Row(
  //                   children: [
  //                     const Text(
  //                       'Note: ',
  //                       overflow: TextOverflow.ellipsis,
  //                       style: TextStyle(
  //                           fontSize: 12,
  //                           fontWeight: FontWeight.w500,
  //                           color: kBlackColor),
  //                     ),
  //                     Expanded(
  //                       child: Text(
  //                         orderLine.note,
  //                         overflow: TextOverflow.ellipsis,
  //                         style: const TextStyle(
  //                             fontSize: 14,
  //                             fontWeight: FontWeight.w600,
  //                             color: kBlackColor),
  //                       ),
  //                     ),
  //                   ],
  //                 )
  //               : SizedBox.shrink(),
  //           Row(
  //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //             children: [
  //               Text(
  //                 'Quantity: ${doFormat(orderLine.quantity!.toDouble())} *  Price: ${doFormat(orderLine.price!)}',
  //                 style: const TextStyle(fontSize: 12, color: kBlackColor),
  //               ),
  //               Text(
  //                 '${Locales.string(context, "total price")}: ${doFormat(orderLine.price! * orderLine.quantity!)}',
  //                 style: const TextStyle(
  //                     color: kGreenColor,
  //                     fontSize: 12,
  //                     fontWeight: FontWeight.bold),
  //                 textDirection: TextDirection.rtl,
  //                 textAlign: TextAlign.right,
  //               ),
  //             ],
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  getOrderDetails(setOrderLinesState) {
    // Read from Riverpod state (single source of truth)
    final orderState = _getOrderState();
    final currentPosOrderLines = orderState.posOrderLines;
    final currentDiscount = orderState.discount;

    double total = 0;
    for (var oi in currentPosOrderLines) {
      total += oi.quantity! * oi.price!;
    }
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 5, vertical: 5),
      padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 5),
      decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest,
          borderRadius: roundedRadiusBy5,
          border: Border.all(
            color: scheme.outline.withValues(alpha: 0.22),
          ),
          boxShadow: [
            BoxShadow(
              color: scheme.shadow.withValues(alpha: 0.08),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ]),
      child: Column(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${Locales.string(context, "total")}:  '
                          '${doFormat(total)} USD',
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: scheme.onSurface),
                          textDirection: TextDirection.rtl,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '${Locales.string(context, "item_count")}: '
                          '${currentPosOrderLines.length}',
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: scheme.onSurface),
                          textDirection: TextDirection.rtl,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: InkWell(
                      onTap: () {
                        showDatePicker(
                                context: context,
                                initialDate: DateTime.now(),
                                firstDate: DateTime(DateTime.now().year - 15),
                                lastDate: DateTime(DateTime.now().year + 15))
                            .then((value) => {
                                  if (value != null)
                                    setOrderLinesState(() {
                                      selDate =
                                          value.toString().substring(0, 10);
                                    })
                                });
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                CupertinoIcons.calendar_circle,
                                color: scheme.onSurface,
                              ),
                              const SizedBox(
                                width: 5,
                              ),
                              Text('${Locales.string(context, "date")}',
                                  style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: scheme.onSurface)),
                            ],
                          ),
                          Text(
                            selDate,
                            style: TextStyle(
                                fontSize: 12, color: scheme.onSurface),
                          )
                        ],
                      ),
                    ),
                  )
                ],
              ),
              // Row(
              //   children: [
              //     Text('${doFormat(total * (discount / 100))} USD',
              //         style: const TextStyle(
              //             fontSize: 12,
              //             fontWeight: FontWeight.bold,
              //             color: kBlackColor),
              //         textDirection: TextDirection.rtl),
              //     // const SizedBox(
              //     //   width: 10,
              //     // ),
              //     // Expanded(
              //     //   child: Directionality(
              //     //     textDirection: TextDirection.rtl,
              //     //     child: TextFormField(
              //     //         controller: discountCont,
              //     //         textAlignVertical: TextAlignVertical.center,
              //     //         maxLines: null,
              //     //         keyboardType: TextInputType.datetime,
              //     //         onChanged: (v) {
              //     //           setState(() {
              //     //             discount = intParser(discountCont.text);
              //     //             updateTotalAndSubTotal();
              //     //           });
              //     //         },
              //     //         decoration: InputDecoration(
              //     //           suffixText: '%',
              //     //           alignLabelWithHint: true,
              //     //           labelText: Locales.string(context, "discount"),
              //     //           labelStyle: const TextStyle(
              //     //               color: kTextColor, fontSize: 14),
              //     //           contentPadding:
              //     //               EdgeInsets.symmetric(horizontal: kPaddingMedium),
              //     //           border: outlineInputBorder,
              //     //           enabledBorder: OutlineInputBorder(
              //     //               borderSide: BorderSide(
              //     //                   color: kGreyColor.withValues(alpha: 0.2)),
              //     //               borderRadius: appSurfaceRadius),
              //     //           focusedBorder: OutlineInputBorder(
              //     //               borderSide: BorderSide(
              //     //                   color: kGreyColor.withValues(alpha: 0.2)),
              //     //               borderRadius: appSurfaceRadius),
              //     //         )),
              //     //   ),
              //     // ),
              //   ],
              // ),
              const SizedBox(
                height: 5,
              ),
              Text(
                '${Locales.string(context, "grand_total")}:${doFormat(total * (1 - currentDiscount / 100))} USD',
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: scheme.onSurface),
                textDirection: TextDirection.rtl,
              ),
            ],
          ),
          // Directionality(
          //   textDirection: TextDirection.rtl,
          //   child: TextFormField(
          //       textAlignVertical: TextAlignVertical.center,
          //       maxLines: null,
          //       controller: remarksCont,
          //       style: const TextStyle(color: kBlackColor, fontSize: 18),
          //       decoration: InputDecoration(
          //         alignLabelWithHint: true,
          //         labelText: Locales.string(context, 'description'),
          //         labelStyle:
          //             const TextStyle(color: kBlackColor, fontSize: 18),
          //         contentPadding: EdgeInsets.symmetric(horizontal: kPaddingMedium),
          //         border: outlineInputBorder,
          //         enabledBorder: outlineInputBorder,
          //         focusedBorder: outlineInputBorder,
          //       )),
          // )
          sizedBoxHeight(5),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              getLocalAdministrationByName(
                          showAddSurchargeButtonKey)?["administrationValue"] ==
                      "true"
                  ? Expanded(
                      child: CustomButton(
                          padding: 10,
                          style: CustomButtonStyle.neutral,
                          onTap: () async {
                            List? surcharges = await getAllSurchargesByBranch()
                                .catchError((error) async {
                              await LogService().log('ERROR',
                                  'Failed to get surcharges: ${error.message ?? error.toString()}');
                              showError(error.message, context);
                              return null;
                            });
                            if (surcharges != null) {
                              showSelectSurchargeDialog(
                                  context: context,
                                  surcharges: surcharges,
                                  onItemTap: (value) async {
                                    bool? isSuccessful =
                                        await _orderRepository.addSurcharge(
                                            orderId: orderId,
                                            surchargeId: value["surchargeId"],
                                            surchargeAmount: value["amount"],
                                            customerSplit: "Guest 0");
                                    if (isSuccessful == true) {
                                      selectedSurcharges.add(value);
                                      ref
                                          .read(posOrderStateNotifierProvider
                                              .notifier)
                                          .addSurcharge(value);
                                      setOrderLinesState(() {});
                                    } else {
                                      showError(
                                          "Failed to add surcharge", context);
                                    }
                                  },
                                  selectedSurcharges: selectedSurcharges);
                            }
                          },
                          widget: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: LocaleText(
                                "Add Surcharge",
                                maxLines: 1,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: scheme.onSurface,
                                ),
                              ),
                            ),
                          )),
                    )
                  : SizedBox.shrink(),
              if (selectedAppType != AppType.Waiter) ...[
                sizedBoxWidth(10),
                Expanded(
                  child: CustomButton(
                    padding: 10,
                    style: CustomButtonStyle.neutral,
                    onTap: () async {
                      final defaultBarcode = getLocalAdministrationByName(
                                  defaultGenericProductBarcodeKey)?[
                              "administrationValue"] ??
                          "123";
                      final barcodeText = txtBarcode.text.trim();

                      // Check if barcode field has a number (price)
                      double? priceFromBarcode;
                      if (barcodeText.isNotEmpty) {
                        try {
                          priceFromBarcode = double.parse(barcodeText);
                        } catch (e) {
                          // Not a valid number, treat as empty
                        }
                      }

                      if (priceFromBarcode != null && priceFromBarcode > 0) {
                        // Quick add: use number as price, barcode as item_id
                        final product = Product(
                          itemId: barcodeText, // Use entered barcode as item_id
                          name: "Generic Item",
                          price: priceFromBarcode,
                          pricewithTax: priceFromBarcode,
                          cost: 0.0,
                          barcode: barcodeText.isNotEmpty
                              ? barcodeText
                              : defaultBarcode,
                          requiresQuantity: false,
                          priceChangeAtSale: false,
                        );
                        // Generic product add is not part of drag&drop flow; allow add even if drag&drop is enabled.
                        await settleOrderLine(product, fromDrag: true);
                        txtBarcode.clear();
                      } else {
                        // Show dialog form
                        final parentContext = context; // Store parent context
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (dialogContext) => GenericProductDialog(
                            defaultBarcode: barcodeText.isNotEmpty
                                ? barcodeText
                                : defaultBarcode,
                            categories: allCategories,
                            onConfirm: (product, addAsNewProduct, taxId) async {
                              try {
                                if (addAsNewProduct) {
                                  // Add as new product first
                                  // Get actual values, not nullId if they're null
                                  final employeeIdValue =
                                      signedUser?.employeeId;
                                  final companyIdValue =
                                      signedBranch?["companyId"] ??
                                          defaultCompany?["companyId"];
                                  final branchIdValue =
                                      signedBranch?["branchId"];

                                  final productData = {
                                    "name": product.name ?? "Generic Item",
                                    "price": product.price ?? 0.0,
                                    "pricewithTax": product.pricewithTax ??
                                        product.price ??
                                        0.0,
                                    "cost": product.cost ?? 0.0,
                                    "barcode":
                                        product.barcode ?? defaultBarcode,
                                    "upc_sku": product.upcSku,
                                    "menu_category_id":
                                        product.menuCategoryId ?? nullId,
                                    "description": product.description,
                                    "employeeId": employeeIdValue ?? nullId,
                                    "companyId": companyIdValue ?? nullId,
                                    "branchId": branchIdValue ?? nullId,
                                    "tax_id": taxId ?? nullId,
                                    "requires_quantity": false,
                                    "price_change_at_sale": false,
                                    "enabled": true,
                                    "show_on_POS": true,
                                    "inventory_control": false,
                                    "is_active": true,
                                  };
                                  await ref
                                      .read(addProductProvider.notifier)
                                      .addProduct(productData);
                                  final addProductResult =
                                      ref.read(addProductProvider).value;
                                  if (addProductResult != null &&
                                      addProductResult['isSuccessful'] ==
                                          true &&
                                      addProductResult['data'] != null) {
                                    try {
                                      final newProduct = Product.fromJson(
                                          addProductResult['data']);
                                      debugPrint(
                                          'Settling order line with product: ${newProduct.itemId}, name: ${newProduct.name}, price: ${newProduct.price}');
                                      // Generic product add is not part of drag&drop flow; allow add even if drag&drop is enabled.
                                      await settleOrderLine(newProduct,
                                          fromDrag: true);
                                      debugPrint(
                                          'Order line settled successfully');
                                    } catch (settleError) {
                                      // Product was created but settling order line failed
                                      debugPrint(
                                          'Error settling order line: $settleError');
                                      debugPrint(
                                          'Stack trace: ${StackTrace.current}');
                                      try {
                                        showError(
                                            "Product created but failed to add to order: $settleError",
                                            parentContext);
                                      } catch (e) {
                                        // Context no longer valid
                                      }
                                      // Don't throw - product was created successfully
                                    }
                                  } else {
                                    // Use parent context for error display
                                    try {
                                      showError("Failed to add product",
                                          parentContext);
                                    } catch (e) {
                                      // Context no longer valid, error will be shown via dialog
                                    }
                                    throw Exception("Failed to add product");
                                  }
                                } else {
                                  // Just settle orderline - use new GUID as item_id (no DB product creation)
                                  final newGuid = const Uuid().v4();
                                  final productWithItemId = Product(
                                    itemId: newGuid, // Use new GUID as item_id
                                    name: product.name,
                                    price: product.price,
                                    pricewithTax: product.pricewithTax,
                                    cost: product.cost,
                                    barcode: product.barcode,
                                    upcSku: product.upcSku,
                                    menuCategoryId: product.menuCategoryId,
                                    description: product.description,
                                    requiresQuantity: product.requiresQuantity,
                                    priceChangeAtSale:
                                        product.priceChangeAtSale,
                                  );
                                  // Generic product add is not part of drag&drop flow; allow add even if drag&drop is enabled.
                                  await settleOrderLine(productWithItemId,
                                      fromDrag: true);
                                }
                              } catch (e) {
                                // Re-throw to let dialog handle it
                                rethrow;
                              }
                            },
                          ),
                        );
                      }
                    },
                    widget: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: LocaleText(
                          "generic_product",
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: scheme.onSurface,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
              if (selectedAppType != AppType.Waiter) sizedBoxWidth(10),
              selectedAppType != AppType.Waiter &&
                      (getLocalAdministrationByName(buttonFastPaymentCashKey)?[
                              "administrationValue"] ==
                          "true")
                  ? Expanded(
                      child: SizedBox(
                        height: 40,
                        child: CustomButton(
                            padding: 0,
                            style: CustomButtonStyle.neutral,
                            onTap: () async {
                              if (!isLoadingFastCashPayment) {
                                await _handleFastPayment(
                                  () => addFullPaymentCash(
                                      orderId, tipPercentage, cashTrayId),
                                  () => setOrderLinesState(() {
                                    isLoadingFastCashPayment = true;
                                  }),
                                  () => setOrderLinesState(() {
                                    isLoadingFastCashPayment = false;
                                  }),
                                );
                              }
                            },
                            widget: Center(
                              child: isLoadingFastCashPayment
                                  ? Center(
                                      child: CupertinoActivityIndicator(
                                        color: scheme.onSurface,
                                      ),
                                    )
                                  : FaIcon(
                                      FontAwesomeIcons.moneyBills,
                                      size: 15,
                                      color: scheme.onSurface,
                                    ),
                            )),
                      ),
                    )
                  : SizedBox.shrink(),
              sizedBoxWidth(5),
              selectedAppType != AppType.Waiter &&
                      (getLocalAdministrationByName(
                                  buttonFastPaymentCreditCardKey)?[
                              "administrationValue"] ==
                          "true")
                  ? Expanded(
                      child: SizedBox(
                        height: 40,
                        child: CustomButton(
                            padding: 0,
                            style: CustomButtonStyle.neutral,
                            onTap: () async {
                              if (!isLoadingFastCreditCardPayment) {
                                await _handleFastPayment(
                                  () => addFullPaymentCreditCard(
                                      orderId, tipPercentage, cashTrayId),
                                  () => setOrderLinesState(() {
                                    isLoadingFastCreditCardPayment = true;
                                  }),
                                  () => setOrderLinesState(() {
                                    isLoadingFastCreditCardPayment = false;
                                  }),
                                );
                              }
                            },
                            widget: isLoadingFastCreditCardPayment
                                ? CupertinoActivityIndicator(
                                    color: scheme.onSurface,
                                  )
                                : Center(
                                    child: FaIcon(
                                      FontAwesomeIcons.creditCard,
                                      color: scheme.onSurface,
                                      size: 20,
                                    ),
                                  )),
                      ),
                    )
                  : SizedBox.shrink(),
              sizedBoxWidth(10),
              selectedAppType != AppType.Waiter &&
                      (getLocalAdministrationByName(
                                  buttonFastPaymentOnAccountKey)?[
                              "administrationValue"] ==
                          "true")
                  ? Expanded(
                      child: SizedBox(
                        height: 40,
                        child: CustomButton(
                            padding: 0,
                            style: CustomButtonStyle.neutral,
                            onTap: () async {
                              if (!isLoadingFastOnAccountPayment) {
                                await _handleFastPayment(
                                  () => addFullPaymentOnCustomerAccount(
                                      orderId, tipPercentage, cashTrayId),
                                  () => setOrderLinesState(() {
                                    isLoadingFastOnAccountPayment = true;
                                  }),
                                  () => setOrderLinesState(() {
                                    isLoadingFastOnAccountPayment = false;
                                  }),
                                );
                              }
                            },
                            widget: isLoadingFastOnAccountPayment
                                ? CupertinoActivityIndicator(
                                    color: scheme.onSurface,
                                  )
                                : Center(
                                    child: Icon(
                                      Icons.account_balance_wallet_rounded,
                                      size: 20,
                                      color: scheme.onSurface,
                                    ),
                                  )),
                      ),
                    )
                  : SizedBox.shrink(),
            ],
          ),
          sizedBoxHeight(5),
        ],
      ),
    );
  }

  /// A combo row has no real `item_id` but carries an `id` (the combo id), or
  /// an explicit combo flag. Products carry both, so an `id`-only check would
  /// route every product through the combo flow.
  bool _isComboItem(Map item) {
    final hasItemId =
        item["item_id"] != null && item["item_id"].toString().trim().isNotEmpty;
    if (item["isCombo"] == true ||
        item["is_combo"] == true ||
        item["isMixMatch"] == true) {
      return true;
    }
    return !hasItemId &&
        item["id"] != null &&
        item["id"].toString().trim().isNotEmpty;
  }

  void onComboTapped(Map item) async {
    if (_isTapAddBlocked()) return;
    final comboId = item["id"]?.toString() ??
        item["mixMatchId"]?.toString() ??
        item["mix_match_id"]?.toString();

    // Don't open an empty combo picker repeatedly: if the list groups are
    // loaded and there's nothing selectable for this combo, inform the user.
    final loadedGroups = ref.read(comboListGroupProvider).asData?.value;
    if (loadedGroups != null) {
      final matching =
          loadedGroups.where((e) => e["mixMatchId"] == comboId).toList();
      final hasSelectable =
          matching.isNotEmpty && getComboGroupListItems(matching, 0).isNotEmpty;
      if (!hasSelectable) {
        showAlert(context, "This combo has no items configured.");
        return;
      }
    }

    showComboListGroupDialog(context, comboId ?? '', (selectedItems) async {
      for (var selected in selectedItems) {
        Product newItem = Product.fromJson(
            selected is Map ? Map.from(selected) : <String, dynamic>{});
        newItem.isCombo = true;
        newItem.mixMatchId = selected["mixMatchId"]?.toString() ??
            selected["mix_match_id"]?.toString() ??
            comboId;
        await settleOrderLine(newItem);
      }
    });
  }

  settleOrderLine(Product newItem, {bool fromDrag = false}) async {
    if (_isDragDropEnabled && !fromDrag) {
      if (mounted) {
        showErrorSnackBar(context, Locales.string(context, 'drag_and_drop_enabled_message'));
      }
      return;
    }
    final useMatrixAdminEnabled =
        (getLocalAdministrationByName(useMatrixKey)?["administrationValue"]
                    ?.toString()
                    .toLowerCase() ??
                "false") ==
            "true";
    final multiMatrixEnabled = getLocalAdministrationByName(
            multipleMatrixSaleSelectionKey)?["administrationValue"] ==
        "true";
    if (useMatrixAdminEnabled) {
      final matrixId = _resolveItemMatrixId(newItem);
      List matrixList = [];
      if (matrixId != null) {
        matrixList = matrixes
            .where((element) =>
                (element["r_item_matrix_id"] ??
                        element["rItemMatrixId"] ??
                        element["item_matrix_id"] ??
                        element["itemMatrixId"] ??
                        element["itemMatrixID"])
                    ?.toString() ==
                matrixId)
            .toList();
      }
      if (matrixList.isEmpty) {
        matrixList = matrixes
            .where((element) => element["item_id"] == newItem.itemId)
            .toList();
      }
      // MultipleMatrixSaleSelection only sets the dialog's default mode
      // (bulk table vs single selection); the user can switch inside it.
      // With bulk default the dialog opens for any variant product (current
      // behavior); with single default it opens only when there is a real
      // choice, and items with quantity/price prompts keep the legacy flow
      // so those prompts still run first.
      final bool openUnifiedDialog = multiMatrixEnabled
          ? matrixList.isNotEmpty
          : matrixList.length > 1 &&
              !newItem.requiresQuantity &&
              !(newItem.priceChangeAtSale ?? false);
      if (openUnifiedDialog) {
        showDialog(
            barrierDismissible: true,
            context: context,
            builder: (_) {
              return shared_matrix.showMatrixDialog(
                context,
                matrixList,
                newItem.toJson(),
                onCloseTapped: () => Navigator.pop(context),
                onTap: () {},
                posOrderLines: _getOrderState().posOrderLines,
                matrixDataGridController: matrixDataGridController,
                multipleSelection: multiMatrixEnabled,
                itemId: newItem.itemId,
                onMultipleSelection: (selections) async {
                  for (final entry in selections) {
                    final matrix = entry["matrix"] as Map?;
                    final qty = (entry["quantity"] as num?)?.toDouble() ?? 0.0;
                    if (matrix == null || qty <= 0) continue;
                    await manageSellInventoryPermissions(
                      newItem,
                      quantityOverride: qty,
                      forcedMatrix: Map<String, dynamic>.from(matrix),
                      skipMatrixDialog: true,
                    );
                  }
                },
              );
            });
        return;
      }
    }
    // List<String> measures = ["Kg", "Box", "Unit"];
    if ((newItem.requiresQuantity)) {
      showRequireQuantityDialog(
        txtQuantity: txtRequireQuantity,
        context: context,
        onTap: () {
          final qty =
              _safeParseDouble(txtRequireQuantity.text, defaultValue: 0) ?? 0;
          if (qty <= 0) {
            showErrorSnackBar(context, 'Please enter a valid quantity');
            return;
          }
          Navigator.pop(context);
          txtRequireQuantity.clear();
          manageSellInventoryPermissions(newItem, quantityOverride: qty);
        },
        // measures: measures
      );
    } else if ((newItem.priceChangeAtSale!)) {
      showRequestPriceChangeDialog(
          quantity: selQuantity.toInt(),
          context: context,
          onTap: () {
            final price = _safeParseDouble(txtRequirePrice.text);
            if (price != null && price >= 0) {
              newItem.price = price;
              Navigator.pop(context);
            } else {
              showErrorSnackBar(context, 'Please enter a valid price');
              return null;
            }
            txtRequireQuantity.clear();
            txtRequirePrice.clear();
            manageSellInventoryPermissions(newItem);
            // int status = await updateOrderLinePrice(orderLineId, reason, price, productName, quantity)
          },
          txtPrice: txtRequirePrice,
          txtQuantity: txtRequireQuantity,
          txtReason: txtReason,
          item: newItem);
    } else {
      manageSellInventoryPermissions(newItem);
    }
  }

  manageSellInventoryPermissions(
    Product newItem, {
    double? quantityOverride,
    Map<String, dynamic>? forcedMatrix,
    bool skipMatrixDialog = false,
  }) async {
    final effectiveQty = quantityOverride ?? selQuantity;
    if (!newItem.inventoryControl) {
      addOrderLine(
        newItem,
        quantityOverride: effectiveQty,
        forcedMatrix: forcedMatrix,
        skipMatrixDialog: skipMatrixDialog,
      );
      return;
    }
    int sellInventoryValue = _safeParseInt(
            getLocalAdministrationByName(
                sellInventoryMethodKey)?["administrationValue"],
            defaultValue: 3) ??
        3;
    if (sellInventoryValue == 3) {
      // Sale no meter no inventory contol
      addOrderLine(
        newItem,
        quantityOverride: effectiveQty,
        forcedMatrix: forcedMatrix,
        skipMatrixDialog: skipMatrixDialog,
      );
    } else if (sellInventoryValue ==
        0) // Strict - no sell at negative inventory
    {
      Map? inventoryBalance = await getInventoryBalance(
          newItem.itemId!,
          signedStation != null ? signedStation!["sell_inventory_id"] : nullId,
          nullId,
          // put also code for case of matrix!!!!!
          branchId);
      if (inventoryBalance != null &&
          inventoryBalance["quantity"] > effectiveQty) {
        addOrderLine(
          newItem,
          quantityOverride: effectiveQty,
          forcedMatrix: forcedMatrix,
          skipMatrixDialog: skipMatrixDialog,
        );
      } else {
        showCupertinoDialog(
            barrierDismissible: true,
            context: context,
            builder: (_) => SingleButtonAlertCupertinoOkDialog(
                  alertText: "",
                  contentText: "There is no inventory",
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ));
      }
    } else if (sellInventoryValue ==
        4) // AskSale - Request for permission from Administrator
    {
      Map? inventoryBalance = await getInventoryBalance(
          newItem.itemId!,
          signedStation != null ? signedStation!["sell_inventory_id"] : nullId,
          nullId,
          // put also code for case of matrix!!!!!
          branchId);
      if (inventoryBalance != null &&
          inventoryBalance["quantity"] > effectiveQty) {
        addOrderLine(
          newItem,
          quantityOverride: effectiveQty,
          forcedMatrix: forcedMatrix,
          skipMatrixDialog: skipMatrixDialog,
        );
      } else {
        showCupertinoDialog(
            context: context,
            builder: (_) => CustomCupertinoDialog(
                  alertText: "Negative inventory",
                  contentText: "Do you want to proceed anyway",
                  yesPressed: () {
                    Navigator.pop(context);
                    addOrderLine(
                      newItem,
                      quantityOverride: effectiveQty,
                      forcedMatrix: forcedMatrix,
                      skipMatrixDialog: skipMatrixDialog,
                    );
                  },
                  noPressed: () {
                    Navigator.pop(context);
                  },
                ));
      }
    } else if (sellInventoryValue == 2) {
      Map? inventoryBalance = await getInventoryBalance(
          newItem.itemId!,
          signedStation != null ? signedStation!["sell_inventory_id"] : nullId,
          nullId,
          branchId);
      if (inventoryBalance != null &&
          inventoryBalance["quantity"] > effectiveQty) {
        addOrderLine(
          newItem,
          quantityOverride: effectiveQty,
          forcedMatrix: forcedMatrix,
          skipMatrixDialog: skipMatrixDialog,
        );
      } else {
        showCupertinoDialog(
            context: context,
            builder: (_) => CustomCupertinoDialog(
                  alertText: "Negative inventory",
                  contentText: "Do you want to proceed anyway",
                  yesPressed: () {
                    Navigator.pop(context);
                    showSignInDialog(
                        context: context,
                        txtReason: txtReason,
                        isLogging: false,
                        txtPassword: txtPassword,
                        onTap: () async {
                          if (txtPassword.text.isEmpty) {
                            showErrorSnackBar(
                                context, "Please enter your password");
                            return null;
                          } else {
                            if (await login()) {
                              Navigator.pop(context);
                              addOrderLine(
                                newItem,
                                quantityOverride: effectiveQty,
                                forcedMatrix: forcedMatrix,
                                skipMatrixDialog: skipMatrixDialog,
                              );
                            } else {
                              showErrorSnackBar(context, "Incorrect password");
                            }
                          }
                        });
                  },
                  noPressed: () {
                    Navigator.pop(context);
                  },
                ));
      }
    }
  }

  /// Processes one queued [addOrderLine] after modifier dialog / inline zone finishes.
  void _drainAddOrderLineQueueIfAny() {
    if (!mounted || _addOrderLineQueue.isEmpty) return;
    final next = _addOrderLineQueue.removeAt(0);
    Future.microtask(() => addOrderLine(
          next.item,
          quantityOverride: next.quantityOverride,
          forcedMatrix: next.forcedMatrix,
          skipMatrixDialog: next.skipMatrixDialog,
        ));
  }

  Future<void> addOrderLine(
    Product newItem, {
    double? quantityOverride,
    Map<String, dynamic>? forcedMatrix,
    bool skipMatrixDialog = false,
  }) async {
    if (isAddingOrderLine) {
      _addOrderLineQueue.add(_PendingAddOrderLine(newItem,
          quantityOverride: quantityOverride,
          forcedMatrix: forcedMatrix,
          skipMatrixDialog: skipMatrixDialog));
      return;
    }
    isAddingOrderLine = true;
    final effectiveQty = quantityOverride ?? selQuantity;
    final forceNewLine = forcedMatrix != null;
    final Map<String, dynamic>? matrixSnapshot =
        forcedMatrix != null ? Map<String, dynamic>.from(forcedMatrix) : null;

    try {
      // Ensure orderId is synced and splitLists is initialized
      if (!await _ensureOrderInitialized()) {
        return;
      }

      // Read current state from Riverpod (after initialization)
      final orderState = _getOrderState();
      final currentSplitLists = orderState.splitLists;

      // Ensure splitLists has at least one entry (backup check)
      if (currentSplitLists.isEmpty) {
        ref
            .read(posOrderStateNotifierProvider.notifier)
            .updateState(orderState.copyWith(
              splitLists: {_initialGuestKey(): const <OrderLine>[]},
              numGuests: 1,
            ));
        // Re-read after update
        final updatedState = _getOrderState();
        final updatedSplitLists = updatedState.splitLists;
        final currentSelectedGuestIndex = ref.read(selectedGuestIndexProvider);

        // Validate selectedGuestIndex
        if (currentSelectedGuestIndex < 0 ||
            currentSelectedGuestIndex >= updatedSplitLists.length) {
          ref.read(selectedGuestIndexProvider.notifier).state = 0;
        }
      }

      // Re-read state after potential update
      final finalState = _getOrderState();
      final finalSplitLists = finalState.splitLists;
      final currentSelectedGuestIndex = ref.read(selectedGuestIndexProvider);

      // Validate index one more time
      if (currentSelectedGuestIndex < 0 ||
          currentSelectedGuestIndex >= finalSplitLists.length) {
        ref.read(selectedGuestIndexProvider.notifier).state = 0;
      }

      final safeSelectedGuestIndex = ref.read(selectedGuestIndexProvider);
      String selectedGuestKey =
          finalSplitLists.keys.elementAt(safeSelectedGuestIndex);

      OrderLine? foundOrderLine = forceNewLine
          ? null
          : finalSplitLists[selectedGuestKey]?.lastWhere(
              (oi) => oi.itemId == newItem.itemId,
              orElse: () => OrderLine(itemId: "", modifiers: []),
            );
      final orderLine = foundOrderLine ?? OrderLine(itemId: "", modifiers: []);
      bool didCreateNewOrderLineThisTap =
          orderLine.itemId == null || orderLine.itemId!.trim().isEmpty;
      bool shouldShowModifiersForQtyBump = false;

      if (orderLine.itemId!.isEmpty) {
        List<dynamic> modifiersForItem =
            modifiersForProductSyncOrEmpty(newItem);
        if (modifiersForItem.isEmpty) {
          modifiersForItem = getModifiersForItem(newItem.itemId);
        }
        if (modifiersForItem.isEmpty &&
            productRequestsModifiersFromApi(newItem)) {
          modifiersForItem = await loadModifiersForItem(newItem.itemId);
        }
        final bool hasModifiers = modifiersForItem.isNotEmpty;
        final bool useMatrixAdminEnabled =
            (getLocalAdministrationByName(useMatrixKey)?["administrationValue"]
                        ?.toString()
                        .toLowerCase() ??
                    "false") ==
                "true";
        final bool useOptimisticModifierFlow =
            hasModifiers && !useMatrixAdminEnabled;

        if (useOptimisticModifierFlow) {
          // Optimistic add: show modifier dialog immediately; save order line in background
          final String tempId = 'pending-${const Uuid().v4()}';
          OrderLine newOrderLine = OrderLine(
              orderLineId: tempId,
              itemId: newItem.itemId ?? '',
              name: newItem.name,
              orderId: orderId!,
              price: (newItem.pricewithTax ?? 0) * effectiveQty,
              quantity: effectiveQty,
              isCombo: newItem.isCombo,
              mixMatchId: newItem.mixMatchId,
              modifiers: [],
              customerSplit: selectedGuestKey,
              matrix: matrixSnapshot);

          ref
              .read(posOrderStateNotifierProvider.notifier)
              .addPosOrderLine(newOrderLine);
          ref
              .read(posOrderStateNotifierProvider.notifier)
              .addSplitOrderLines(newOrderLine, selectedGuestKey);
          calculateTotalAndSubTotal();
          scrollToEndOfList(orderLinesScrollController);
          final updatedState = _getOrderState();
          final updatedLines = updatedState.posOrderLines;
          if (updatedLines.isNotEmpty) {
            ref.read(selectedOrderLineProvider.notifier).state =
                updatedLines.last;
            ref.read(selectedOrderLineIndexProvider.notifier).state =
                updatedLines.length - 1;
          }

          final completer = Completer<String?>();
          _pendingOrderLineSaves[tempId] = completer;

          _orderRepository.saveOrderLine(newOrderLine).then((String? realId) {
            _pendingOrderLineSaves.remove(tempId);
            if (!mounted) return;
            if (realId != null && realId.isNotEmpty) {
              newOrderLine.orderLineId = realId;
              ref
                  .read(posOrderStateNotifierProvider.notifier)
                  .updateOrderLineInAll(newOrderLine);
              completer.complete(realId);
            } else {
              ref
                  .read(posOrderStateNotifierProvider.notifier)
                  .removeOrderLineFromAll(newOrderLine);
              completer.complete(null);
              calculateTotalAndSubTotal();
              showErrorSnackBar(context, 'Failed to save order line.');
            }
          }).catchError((err) {
            _pendingOrderLineSaves.remove(tempId);
            if (mounted) {
              ref
                  .read(posOrderStateNotifierProvider.notifier)
                  .removeOrderLineFromAll(newOrderLine);
              calculateTotalAndSubTotal();
              showErrorSnackBar(context, 'Failed to save order line.');
            }
            completer.complete(null);
          });

          // Show modifiers inline in the product area (no full-screen modal)
          // for both drag-and-drop and tap-select modes. The queue is drained
          // when the user finishes via the "Done" button.
          _deferAddOrderLineQueueDrainForModifier = true;
          unawaited(_setActiveModifierZone(newItem));

          final posMenuMoveHome =
              getLocalAdministrationByName(posMenuMoveHomeKey);
          final shouldMoveToHome = posMenuMoveHome != null &&
              posMenuMoveHome["administrationValue"] == "true";
          if (shouldMoveToHome && mounted) {
            setState(() {
              stack.clear();
              modifiersVisible = false;
            });
            _drainAddOrderLineQueueIfAny();
          }
          final finalOrderState = _getOrderState();
          sendToSecondScreen(finalOrderState.splitLists);
          return;
        }

        final String tempId = 'pending-${const Uuid().v4()}';
        OrderLine orderLine = OrderLine(
            orderLineId: tempId,
            itemId: newItem.itemId ?? '',
            name: newItem.name,
            orderId: orderId!,
            price: (newItem.pricewithTax ?? 0) * effectiveQty,
            quantity: effectiveQty,
            isCombo: newItem.isCombo,
            mixMatchId: newItem.mixMatchId,
            modifiers: [],
            customerSplit: selectedGuestKey,
            matrix: matrixSnapshot);
        // Insert immediately, then persist in background.
        ref
            .read(posOrderStateNotifierProvider.notifier)
            .addPosOrderLine(orderLine);
        ref
            .read(posOrderStateNotifierProvider.notifier)
            .addSplitOrderLines(orderLine, selectedGuestKey);
        calculateTotalAndSubTotal();
        scrollToEndOfList(orderLinesScrollController);
        orderLineGlobalKey.currentState?.setState(() {});

        final completer = Completer<String?>();
        _pendingOrderLineSaves[tempId] = completer;

        _orderRepository.saveOrderLine(orderLine).then((String? realId) async {
          _pendingOrderLineSaves.remove(tempId);
          if (!mounted) return;
          if (realId != null && realId.isNotEmpty) {
            orderLine.orderLineId = realId;
            ref
                .read(posOrderStateNotifierProvider.notifier)
                .updateOrderLineInAll(orderLine);
            orderLineGlobalKey.currentState?.setState(() {});
            completer.complete(realId);

            if (matrixSnapshot != null) {
              await addItemMatrix(matrixSnapshot, realId);
            }
          } else {
            ref
                .read(posOrderStateNotifierProvider.notifier)
                .removeOrderLineFromAll(orderLine);
            calculateTotalAndSubTotal();
            orderLineGlobalKey.currentState?.setState(() {});
            showErrorSnackBar(context, 'Failed to save order line.');
            completer.complete(null);
          }
        }).catchError((err) {
          _pendingOrderLineSaves.remove(tempId);
          if (mounted) {
            ref
                .read(posOrderStateNotifierProvider.notifier)
                .removeOrderLineFromAll(orderLine);
            calculateTotalAndSubTotal();
            orderLineGlobalKey.currentState?.setState(() {});
            showErrorSnackBar(context, 'Failed to save order line.');
          }
          completer.complete(null);
        });

        if (mounted) {
          final updatedState = _getOrderState();
          final updatedLines = updatedState.posOrderLines;
          if (updatedLines.isNotEmpty) {
            ref.read(selectedOrderLineProvider.notifier).state =
                updatedLines.last;
            ref.read(selectedOrderLineIndexProvider.notifier).state =
                updatedLines.length - 1;
          }
        }
        didCreateNewOrderLineThisTap = true;
        // Fall through to shared matrix + modifier handling.
      } else {
        //exist
        if (orderLine.modifiers.isNotEmpty) {
          final String tempId = 'pending-${const Uuid().v4()}';
          OrderLine pendingLine = OrderLine(
              orderLineId: tempId,
              itemId: newItem.itemId ?? '',
              orderId: orderId!,
              name: newItem.name,
              price: (newItem.pricewithTax ?? 0) * effectiveQty,
              quantity: effectiveQty,
              modifiers: [],
              isCombo: newItem.isCombo,
              mixMatchId: newItem.mixMatchId,
              customerSplit: selectedGuestKey,
              matrix: matrixSnapshot);
          // Insert immediately, then persist in background.
          ref
              .read(posOrderStateNotifierProvider.notifier)
              .addPosOrderLine(pendingLine);
          ref
              .read(posOrderStateNotifierProvider.notifier)
              .addSplitOrderLines(pendingLine, selectedGuestKey);
          calculateTotalAndSubTotal();
          scrollToEndOfList(orderLinesScrollController);
          orderLineGlobalKey.currentState?.setState(() {});

          final completer = Completer<String?>();
          _pendingOrderLineSaves[tempId] = completer;

          _orderRepository
              .saveOrderLine(pendingLine)
              .then((String? realId) async {
            _pendingOrderLineSaves.remove(tempId);
            if (!mounted) return;
            if (realId != null && realId.isNotEmpty) {
              pendingLine.orderLineId = realId;
              ref
                  .read(posOrderStateNotifierProvider.notifier)
                  .updateOrderLineInAll(pendingLine);
              orderLineGlobalKey.currentState?.setState(() {});
              completer.complete(realId);

              if (matrixSnapshot != null) {
                await addItemMatrix(matrixSnapshot, realId);
              }
            } else {
              ref
                  .read(posOrderStateNotifierProvider.notifier)
                  .removeOrderLineFromAll(pendingLine);
              calculateTotalAndSubTotal();
              orderLineGlobalKey.currentState?.setState(() {});
              showErrorSnackBar(context, 'Failed to save order line.');
              completer.complete(null);
            }
          }).catchError((err) {
            _pendingOrderLineSaves.remove(tempId);
            if (mounted) {
              ref
                  .read(posOrderStateNotifierProvider.notifier)
                  .removeOrderLineFromAll(pendingLine);
              calculateTotalAndSubTotal();
              orderLineGlobalKey.currentState?.setState(() {});
              showErrorSnackBar(context, 'Failed to save order line.');
            }
            completer.complete(null);
          });

          if (mounted) {
            final updatedState = _getOrderState();
            final updatedLines = updatedState.posOrderLines;
            if (updatedLines.isNotEmpty) {
              ref.read(selectedOrderLineProvider.notifier).state =
                  updatedLines.last;
              ref.read(selectedOrderLineIndexProvider.notifier).state =
                  updatedLines.length - 1;
            }
          }
          didCreateNewOrderLineThisTap = true;
          // Fall through to shared matrix + modifier handling.
        } else {
          // Update existing order line quantity
          orderLine.quantity = orderLine.quantity! + effectiveQty;
          orderLine.price =
              orderLine.price! + ((newItem.pricewithTax ?? 0) * effectiveQty);

          // Update in controller state
          ref
              .read(posOrderStateNotifierProvider.notifier)
              .updateOrderLineInAll(orderLine);

          // Recalculate totals
          calculateTotalAndSubTotal();

          await _orderRepository
              .updateOrderLineQuantity(
                  orderLine.orderLineId, orderLine.quantity!.truncate())
              .catchError((error) async {
            debugPrint('Error updating order line quantity: $error');
            await LogService().log('ERROR',
                'Failed to update order line quantity: ${error.toString()}');
            if (mounted) {
              showErrorSnackBar(
                context,
                Locales.string(context, 'failed_to_update_quantity'),
              );
            }
            isAddingOrderLine = false;
            return 0;
          });

          var mods = modifiersForProductSyncOrEmpty(newItem);
          if (mods.isEmpty) {
            mods = getModifiersForItem(newItem.itemId);
          }
          if (mods.isEmpty && productRequestsModifiersFromApi(newItem)) {
            mods = await loadModifiersForItem(newItem.itemId);
          }
          shouldShowModifiersForQtyBump = mods.isNotEmpty;
        }
      }

      if (!mounted) {
        return;
      }

      scrollToEndOfList(orderLinesScrollController);

      // Select order line: if incremented existing -> select it; else -> select last
      final updatedState = _getOrderState();
      final updatedLines = updatedState.posOrderLines;
      if (updatedLines.isNotEmpty) {
        OrderLine toSelect;
        int idx;
        if (orderLine.itemId!.isNotEmpty &&
            orderLine.modifiers.isEmpty &&
            foundOrderLine != null &&
            foundOrderLine.itemId == newItem.itemId) {
          toSelect = orderLine;
          idx = updatedLines.indexOf(orderLine);
        } else {
          toSelect = updatedLines.last;
          idx = updatedLines.length - 1;
        }
        ref.read(selectedOrderLineProvider.notifier).state = toSelect;
        ref.read(selectedOrderLineIndexProvider.notifier).state =
            idx >= 0 ? idx : 0;
      }

      final useMatrixAdminEnabled =
          (getLocalAdministrationByName(useMatrixKey)?["administrationValue"]
                      ?.toString()
                      .toLowerCase() ??
                  "false") ==
              "true";

      // Handle matrix selection – only when useMatrix administration is enabled AND item uses matrix
      if (useMatrixAdminEnabled && !skipMatrixDialog) {
        final matrixId = _resolveItemMatrixId(newItem);
        List value = [];
        if (matrixId != null) {
          value = matrixes
              .where((element) =>
                  (element["r_item_matrix_id"] ??
                          element["rItemMatrixId"] ??
                          element["item_matrix_id"] ??
                          element["itemMatrixId"] ??
                          element["itemMatrixID"])
                      ?.toString() ==
                  matrixId)
              .toList();
        }
        if (value.isEmpty) {
          value = matrixes
              .where((element) => element["item_id"] == newItem.itemId)
              .toList();
        }
        if (value.length > 1) {
          showDialog(
              barrierDismissible: false,
              context: context,
              builder: (_) {
                return shared_matrix.showMatrixDialog(
                  context,
                  value,
                  newItem.toJson(),
                  onCloseTapped: () => Navigator.pop(context),
                  onTap: () {},
                  posOrderLines: _getOrderState().posOrderLines,
                  matrixDataGridController: matrixDataGridController,
                );
              });
        } else {
          // Get order line from Riverpod state
          final currentOrderState = _getOrderState();
          OrderLine? orderLine = currentOrderState.posOrderLines.firstWhere(
              (element) => element.itemId == newItem.itemId,
              orElse: () => OrderLine(itemId: "", modifiers: []));
          if (orderLine.itemId!.isNotEmpty) {
            orderLine.matrix = value.isNotEmpty ? value[0] : null;
            // Update in controller
            ref
                .read(posOrderStateNotifierProvider.notifier)
                .updateOrderLineInAll(orderLine);
          }
        }
      }

      // Handle modifiers – only when NOT using matrix (prefer embedded on product)
      if (!(useMatrixAdminEnabled)) {
        selectedModifiers.clear();
        List<dynamic> modifiers = modifiersForProductSyncOrEmpty(newItem);
        if (modifiers.isEmpty) {
          modifiers = getModifiersForItem(newItem.itemId);
        }
        if (modifiers.isEmpty && productRequestsModifiersFromApi(newItem)) {
          modifiers = await loadModifiersForItem(newItem.itemId);
        }
        if (modifiers.isNotEmpty &&
            (didCreateNewOrderLineThisTap || shouldShowModifiersForQtyBump)) {
          _deferAddOrderLineQueueDrainForModifier = true;
          WidgetsBinding.instance.addPostFrameCallback((_) async {
            if (!mounted) {
              _drainAddOrderLineQueueIfAny();
              return;
            }
            try {
              // Inline modifiers in the product area for both modes.
              await _setActiveModifierZone(newItem);
            } finally {
              _drainAddOrderLineQueueIfAny();
            }
          });
        }
      }
      // If POSMenuMoveHome is enabled, return to root categories after adding item
      final posMenuMoveHome = getLocalAdministrationByName(posMenuMoveHomeKey);
      final shouldMoveToHome = posMenuMoveHome != null &&
          posMenuMoveHome["administrationValue"] == "true";
      if (shouldMoveToHome && mounted) {
        setState(() {
          stack.clear();
          modifiersVisible = false;
        });
        _drainAddOrderLineQueueIfAny();
      }

      // Get splitLists from Riverpod state before sending
      final finalOrderState = _getOrderState();
      sendToSecondScreen(finalOrderState.splitLists);
    } catch (e, stackTrace) {
      debugPrint('Error in addOrderLine: $e');
      await LogService().log(
          'ERROR', 'Failed to add item to order: ${e.toString()}',
          stackTrace: stackTrace.toString());
      if (mounted) {
        showErrorSnackBar(context,
            '${Locales.string(context, "failed_to_add_item_to_order")}: ${e.toString()}');
      }
    } finally {
      isAddingOrderLine = false;
      final skipDrain = _deferAddOrderLineQueueDrainForModifier;
      if (skipDrain) {
        _deferAddOrderLineQueueDrainForModifier = false;
      }
      if (!skipDrain && mounted && _addOrderLineQueue.isNotEmpty) {
        final next = _addOrderLineQueue.removeAt(0);
        Future.microtask(() => addOrderLine(next.item,
            quantityOverride: next.quantityOverride,
            forcedMatrix: next.forcedMatrix,
            skipMatrixDialog: next.skipMatrixDialog));
      }
    }
  }

  saveOrderLine(OrderLine orderLine) async {
    if (orderId != null) {
      String? orderLineId = await _orderRepository
          .saveOrderLine(orderLine)
          .catchError((err) async {
        await LogService().log('ERROR',
            'Error saving order line: ${err.message ?? err.toString()}');
        showError(err.message, context);
        return null;
      });
      orderLine.orderLineId = orderLineId;
      return orderLine;
    }
  }

  showItemBottomSheet(OrderLine item) {
    TextEditingController txtQuantity;
    final CounterCubit counterCubit = BlocProvider.of<CounterCubit>(context);
    TextEditingController txtNote;
    txtQuantity = TextEditingController(text: doFormat(item.quantity!));
    double prevValue = (item.quantity!);

    Map? product;
    for (var e in helpingItems) {
      final id = (e["item_id"] ?? e["id"])?.toString();
      if (id == item.itemId?.toString() && e is Map) {
        product = Map.from(e);
        break;
      }
    }
    final ingredients = parseIngredients(product?["ingredients"]);

    String displayNote = item.note;
    if (item.note.contains("__ING__")) {
      final parts = item.note.split("__ING__");
      displayNote = parts[0].trim();
      if (parts.length > 1) {
        try {
          final j = jsonDecode(parts[1]);
          item.ingredientsWithin = parseIngredients(j["w"]);
          item.ingredientsWithout = parseIngredients(j["o"]);
          item.ingredientsAside = parseIngredients(j["a"]);
          final d = j["d"];
          item.delayMinutes =
              d is int ? d : (d != null ? int.tryParse(d.toString()) : null);
        } catch (_) {}
      }
    }
    if (item.ingredientsWithin == null && ingredients.isNotEmpty) {
      item.ingredientsWithin = ingredients;
      item.ingredientsWithout = [];
      item.ingredientsAside = [];
    }
    txtNote = TextEditingController(text: displayNote);

    final hasIngredients = ingredients.isNotEmpty;
    final hasModifiers = item.modifiers.isNotEmpty;
    final showDetailsSection = hasIngredients || hasModifiers;
    // Keep enough max height so the sheet becomes "responsive by content"
    // (it should only scroll when content is truly too tall).
    final modalHeight = 1.0;

    showCupertinoModalPopup(
        context: context,
        builder: (context) => StatefulBuilder(
            builder: (context, setModalState) => Container(
                  width: double.infinity,
                  constraints: BoxConstraints(
                    maxHeight: getHeight(context) * modalHeight +
                        MediaQuery.of(context).viewInsets.bottom,
                  ),
                  padding: EdgeInsets.only(
                      bottom: MediaQuery.of(context).viewInsets.bottom),
                  decoration: BoxDecoration(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(24)),
                    boxShadow: [
                      BoxShadow(
                        color: kBlackColor.withValues(alpha: 0.2),
                        blurRadius: 16,
                        offset: const Offset(0, -4),
                      ),
                    ],
                  ),
                  child: Material(
                    color: kTransparentColor,
                    child: ListView(
                      shrinkWrap: true,
                      padding: EdgeInsets.only(bottom: 24),
                      physics: const ClampingScrollPhysics(),
                      children: [
                        const SizedBox(height: 12),
                        Center(
                          child: Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Padding(
                          padding:
                              EdgeInsets.symmetric(horizontal: kPaddingMedium),
                          child: Text(
                            '${item.name}',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(height: kPaddingMedium),
                        if (showDetailsSection)
                          Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: kPaddingMedium),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (item.modifiers.isNotEmpty) ...[
                                  LocaleText(
                                    "modifiers",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Container(
                                    decoration: BoxDecoration(
                                      color: Theme.of(context).brightness ==
                                              Brightness.dark
                                          ? kGreyColor.withValues(alpha: 0.8)
                                          : kGreyColor.withValues(alpha: 0.1),
                                      borderRadius: roundedRadiusBy5,
                                    ),
                                    padding: EdgeInsets.symmetric(
                                        horizontal: kPaddingSmall, vertical: 6),
                                    child: Column(
                                      children: item.modifiers.map<Widget>((e) {
                                        if (e == null) return const SizedBox();
                                        final numPrice =
                                            (e["price"] as num?) ?? 0;
                                        return Padding(
                                          padding: EdgeInsets.symmetric(
                                              vertical: 2.0),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  e["name"] ??
                                                      e["product_name"] ??
                                                      "",
                                                  style: TextStyle(
                                                      fontSize: 12,
                                                      color: Theme.of(context)
                                                          .colorScheme
                                                          .onSurface),
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                              if (_showModifiersWithPrice &&
                                                  numPrice != 0)
                                                Text(
                                                  "+${doFormat(numPrice.toDouble())}",
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: Theme.of(context)
                                                        .colorScheme
                                                        .onSurface,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                            ],
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ),
                                  const SizedBox(height: kPaddingMedium),
                                ],
                                if (hasIngredients)
                                  OrderLineIngredientsSelector(
                                    within: item.ingredientsWithin ?? [],
                                    without: item.ingredientsWithout ?? [],
                                    aside: item.ingredientsAside ?? [],
                                    onChanged: (within, without, aside) {
                                      item.ingredientsWithin = within;
                                      item.ingredientsWithout = without;
                                      item.ingredientsAside = aside;
                                      setModalState(() {});
                                    },
                                  ),
                                const SizedBox(height: kPaddingMedium),
                              ],
                            ),
                          ),
                        Padding(
                          padding:
                              EdgeInsets.symmetric(horizontal: kPaddingMedium),
                          child: Padding(
                            padding: EdgeInsets.only(bottom: kPaddingMedium),
                            child: OrderLineDelaySelector(
                              selectedMinutes: item.delayMinutes,
                              onChanged: (minutes) {
                                item.delayMinutes = minutes;
                                setModalState(() {});
                              },
                            ),
                          ),
                        ),
                        Padding(
                          padding:
                              EdgeInsets.symmetric(horizontal: kPaddingMedium),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              _qtyButton(
                                context,
                                icon: FontAwesomeIcons.minus,
                                onTap: () {
                                  if (item.quantity! > 1) {
                                    item.quantity = item.quantity! - 1;
                                  }
                                  txtQuantity.text = doFormat(item.quantity!);
                                  counterCubit.increment();
                                  setModalState(() {});
                                },
                              ),
                              const SizedBox(width: kPaddingSmall),
                              ConstrainedBox(
                                constraints: const BoxConstraints(
                                  minWidth: 120,
                                  maxWidth: 180,
                                ),
                                child: SizedBox(
                                  height: 44,
                                  child: ReusableInput(
                                    controller: txtQuantity,
                                    labelText: 'quantity',
                                    hintText: 'quantity',
                                    labelColor:
                                        Theme.of(context).colorScheme.onSurface,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                            decimal: true, signed: false),
                                    borderRadius: 10,
                                  ),
                                ),
                              ),
                              const SizedBox(width: kPaddingSmall),
                              _qtyButton(
                                context,
                                icon: FontAwesomeIcons.plus,
                                onTap: () {
                                  item.quantity = item.quantity! + 1;
                                  txtQuantity.text = doFormat(item.quantity!);
                                  setModalState(() {});
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: kPaddingMedium),
                        Padding(
                          padding:
                              EdgeInsets.symmetric(horizontal: kPaddingMedium),
                          child: TextField(
                            maxLines: 3,
                            textAlign: TextAlign.start,
                            controller: txtNote,
                            decoration: InputDecoration(
                                labelText: 'Note',
                                border: OutlineInputBorder(
                                  borderRadius: roundedRadiusBy5,
                                )),
                          ),
                        ),
                        const SizedBox(height: kPaddingLarge),
                        // Primary call-to-action: confirm the order line.
                        Padding(
                          padding:
                              EdgeInsets.symmetric(horizontal: kPaddingMedium),
                          child: CustomButton(
                            style: CustomButtonStyle.primary,
                            width: double.infinity,
                            onTap: () => Navigator.pop(context),
                            widget: Center(
                              child: LocaleText(
                                "Close",
                                style: textNormalWhiteStyle,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ))).then((value) async {
      String noteText = txtNote.text.trim();
      if (item.ingredientsWithin != null || item.delayMinutes != null) {
        noteText += "\n__ING__" +
            jsonEncode({
              "w": item.ingredientsWithin ?? [],
              "o": item.ingredientsWithout ?? [],
              "a": item.ingredientsAside ?? [],
              "d": item.delayMinutes,
            });
      }
      item.note = noteText;
      if (txtQuantity.text.isNotEmpty) {
        final qty = _safeParseDouble(txtQuantity.text, defaultValue: 1.0);
        if (qty != null && qty > 0) {
          item.quantity = qty;
          calculateTotalAndSubTotal();
          if (item.quantity != prevValue) {
            await updateOrderLineQuantity(
                item.orderLineId, item.quantity!.truncate());
          }
        } else {
          showErrorSnackBar(context, 'Please enter a valid quantity');
          item.quantity = prevValue;
        }
      } else {
        item.quantity = 1;
      }
      addOrderLineInfo(item.note, item.orderLineId);
      orderLineGlobalKey.currentState?.setState(() {});
      (() {});
    });
  }

  Widget _qtyButton(
    BuildContext context, {
    required FaIconData icon,
    required VoidCallback onTap,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: 44,
      height: 44,
      child: Material(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Center(
            child: FaIcon(
              icon,
              size: 16,
              color: colorScheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOrderLineOnlyView() {
    // Ensure splitLists has the correct typed structure for the reusable component
    final Map<String, List<OrderLine>> typedSplitLists = splitLists.map(
      (key, value) => MapEntry(
        key,
        (value as List).cast<OrderLine>(),
      ),
    );

    // Get controller from provider
    final controller = ref.watch(orderLineControllerProvider);

    // Sync controller state with local state (ensures controller has current data)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final stateNotifier = ref.read(posOrderStateNotifierProvider.notifier);
      final currentState = ref.read(posOrderStateNotifierProvider);

      // Only sync if state is different (avoid unnecessary updates)
      if (currentState.posOrderLines.length != posOrderLines.length ||
          currentState.splitLists.length != splitLists.length ||
          (currentState.totalOrder - totalOrder).abs() > 0.01 ||
          currentState.paymentVisible != paymentVisible) {
        // Update controller state to match local state
        stateNotifier.updateState(
          PosOrderStateData(
            splitLists: typedSplitLists,
            posOrderLines: posOrderLines,
            selPaymentTypes: selPaymentTypes,
            numGuests: splitLists.length,
            isLoadingUpdateOrderLine: currentState.isLoadingUpdateOrderLine,
            totalOrder: totalOrder,
            subTotal: subTotal,
            totalTax: totalTax,
            paymentVisible: paymentVisible,
            isLoadingFastCashPayment: isLoadingFastCashPayment,
            isLoadingFastCreditCardPayment: isLoadingFastCreditCardPayment,
            isLoadingFastOnAccountPayment: isLoadingFastOnAccountPayment,
            selectedSurcharges: selectedSurcharges,
            discount: discount,
            tip: 0.0, // Mobile version doesn't have tip variable
          ),
        );
      }
    });

    // Determine dark mode from theme
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        // Search bar: tap to open product search popup (only-orderline has no inline search)
        Material(
          elevation: 2,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              final isDragDropEnabled = getLocalAdministrationByName(
                      dragAndDropProductKey)?["administrationValue"] ==
                  "true";
              ProductSearchPopup.show(
                context,
                products: helpingItems,
                initialQuery: txtSearch.text,
                onProductSelected: (product) {
                  settleOrderLine(product, fromDrag: true);
                  Future.delayed(const Duration(milliseconds: 100), () {
                    if (mounted && _isPageActive()) {
                      focusBarCode?.requestFocus();
                    }
                  });
                },
                onShowProductInfo: (item) {
                  showProductInfoDialog(
                    context,
                    Map<String, dynamic>.from(item),
                    appType: selectedAppType,
                  );
                },
                appType: selectedAppType,
                isDragDropEnabled: isDragDropEnabled,
              );
            },
            child: Container(
              height: 44,
              width: double.infinity,
              padding:
                  EdgeInsets.symmetric(horizontal: 12, vertical: kPaddingSmall),
              alignment: Alignment.centerLeft,
              child: Row(
                children: [
                  Icon(
                    Icons.search,
                    size: 22,
                    color: isDarkMode
                        ? kWhiteColor.withValues(alpha: 0.70)
                        : kBlackColor.withValues(alpha: 0.54),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      Locales.string(context, 'search_product'),
                      style: TextStyle(
                        fontSize: 14,
                        color: isDarkMode
                            ? kWhiteColor.withValues(alpha: 0.70)
                            : kBlackColor.withValues(alpha: 0.54),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        // Note: OrderTabsBar is now handled by ReusableOrderLineComponent
        // when isOnlyOrderlineMode is true, so we don't need to add it here
        Expanded(
          child: ReusableOrderLineComponent(
            // Pass controller (new way)
            controller: controller,
            splitLists: typedSplitLists,
            posOrderLines: posOrderLines,
            totalOrder: totalOrder,
            subTotal: subTotal,
            totalTax: totalTax,
            paymentVisible: paymentVisible,
            isOnlyOrderlineMode: true,
            orderStatusLabel: widget.orderStatusId == null
                ? Locales.string(context, "New Order")
                : OrderStatuses.values[widget.orderStatusId!].name.toString(),
            orderNo: orderNo,
            orderLinesScrollController: orderLinesScrollController,
            orderLineGlobalKey: orderLineGlobalKey,
            isMobile: true,
            getHeight: getHeight,
            showModifiersWithPrice: _showModifiersWithPrice,
            txtKeyboardInput: txtKeyboardInput,
            txtBarcode: txtBarcode,
            selectedSurcharges: selectedSurcharges,
            selectedAppType: selectedAppType,
            isDarkMode: isDarkMode,
            currentCurrencyKey: currentCurrencyKey,
            infoModeEnabled: _infoModeEnabled,
            onToggleInfoMode: _toggleInfoMode,
            showModifiersDoneButton: _isDragDropEnabled &&
                modifiersVisible &&
                _showInlineModifiers &&
                _modifierDragSessionActive,
            onModifiersDone: _onInlineModifiersDone,
            // Callbacks
            onRemoveOrderLine: (orderLine, reason) =>
                handleRemoveOrderLine(orderLine, reason),
            onShowItemBottomSheet: (orderLine) =>
                showItemBottomSheet(orderLine),
            onCalculateTotals: () {
              // Sync local state from controller after handleDrop
              final orderState = ref.read(posOrderStateNotifierProvider);
              setState(() {
                posOrderLines = orderState.posOrderLines;
                splitLists = orderState.splitLists.map(
                  (key, value) => MapEntry(key, value as List),
                );
              });
              calculateTotalAndSubTotal();
            },
            onRecallOrder: () {
              Future.microtask(_handleRecallOrders);
            },
            onCancelOrder: _showCancelOrderDialog,
            onSplitOrder: () {
              final currentLines = _getOrderState().posOrderLines;
              if (currentLines.length >= 2) {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => SplitOrdersPage()),
                ).then((value) {
                  setState(() {});
                });
              } else {
                showError(
                  "Please select at least 2 items and modifiers",
                  context,
                );
              }
            },
            onVoidOrderLine: (orderLine) async {
              // Fallback to last order line like original logic when null
              if (orderLine == null && posOrderLines.isNotEmpty) {
                orderLine = posOrderLines.last;
              }

              if (orderLine == null) {
                showErrorSnackBar(context, 'No order lines to void');
                return;
              }

              if (orderLine.isPrintToKitchen) {
                requestRemovePrintedKitchenLineSignIn(
                  context: context,
                  txtPassword: txtPassword,
                  txtReason: txtReason,
                  txtPosAdminUsername: txtPosAdminUsername,
                  onRemoveApproved: (reason) async {
                    await handleRemoveOrderLine(orderLine!, reason);
                    ref.read(selectedOrderLineProvider.notifier).state = null;
                  },
                );
              } else {
                await handleRemoveOrderLine(orderLine, "Updating the order");
                ref.read(selectedOrderLineProvider.notifier).state = null;
              }
            },
            onAddNote: (orderLine) => showItemBottomSheet(orderLine),
            onAddModifier: (orderLine, modifier) async {
              await _applyModifierToSelectedLine(orderLine, modifier);
            },
            onCreateOrderForNewTab: _createNewOrderForNewTab,
            onRequestCloseTab: _handleCloseTab,
            onTabSwitchError: (error) {
              if (mounted) showErrorSnackBar(context, error);
            },
            onHoldOrder: () async {
              await _handleHoldUnholdOrder();
            },
            onShowKeyboard: (show) {
              // Keyboard visibility is managed inside the reusable component via Riverpod.
            },
            onNumPadToggle: (index) {
              // NumPad toggle is also managed inside the reusable component via Riverpod.
            },
            onAddSurcharge: () async {
              List? surcharges =
                  await getAllSurchargesByBranch().catchError((error) async {
                await LogService().log('ERROR',
                    'Failed to get surcharges: ${error.message ?? error.toString()}');
                showError(error.message, context);
                return null;
              });
              if (surcharges != null) {
                showSelectSurchargeDialog(
                  context: context,
                  surcharges: surcharges,
                  onItemTap: (value) async {
                    bool? isSuccessful = await _orderRepository.addSurcharge(
                      orderId: orderId,
                      surchargeId: value["surchargeId"],
                      surchargeAmount: value["amount"],
                      customerSplit: "Guest $selectedGuestIndex",
                    );
                    if (isSuccessful == true) {
                      selectedSurcharges.add(value);
                      ref
                          .read(posOrderStateNotifierProvider.notifier)
                          .addSurcharge(value);
                      setState(() {});
                    } else {
                      showError("Failed to add surcharge", context);
                    }
                  },
                  selectedSurcharges: selectedSurcharges,
                );
              }
            },
            onRemoveSurcharge: (surcharge) async {
              selectedSurcharges.removeWhere((s) =>
                  s is Map &&
                  surcharge is Map &&
                  s["surchargeId"] == surcharge["surchargeId"]);
              ref
                  .read(posOrderStateNotifierProvider.notifier)
                  .removeSurcharge(surcharge);
              setState(() {});
            },
            onGenericProduct: () async {
              final defaultBarcode = getLocalAdministrationByName(
                          defaultGenericProductBarcodeKey)?[
                      "administrationValue"] ??
                  "123";
              final barcodeText = txtBarcode.text.trim();

              // Check if barcode field has a number (price)
              double? priceFromBarcode;
              if (barcodeText.isNotEmpty) {
                try {
                  priceFromBarcode = double.parse(barcodeText);
                } catch (e) {
                  // Not a valid number, treat as empty
                }
              }

              if (priceFromBarcode != null && priceFromBarcode > 0) {
                // Quick add: use number as price
                final product = Product(
                  name: "Generic Item",
                  price: priceFromBarcode,
                  pricewithTax: priceFromBarcode,
                  cost: 0.0,
                  barcode: defaultBarcode,
                  requiresQuantity: false,
                  priceChangeAtSale: false,
                );
                // Generic product add is not part of drag&drop flow; allow add even if drag&drop is enabled.
                await settleOrderLine(product, fromDrag: true);
                txtBarcode.clear();
              } else {
                // Open the inline Generic Product panel (tab 2) so it shows in
                // the same place as Numpad/Surcharge instead of a separate popup.
                final current = ref.read(inlineNumpadTabProvider);
                ref.read(inlineNumpadTabProvider.notifier).state =
                    current == 2 ? null : 2;
              }
            },
            genericProductInlineBuilder: (onClose) {
              final defaultBarcode = getLocalAdministrationByName(
                          defaultGenericProductBarcodeKey)?[
                      "administrationValue"] ??
                  "123";
              final parentContext = context; // Store parent context
              return GenericProductDialog(
                isInline: true,
                onClose: onClose,
                defaultBarcode: defaultBarcode,
                categories: allCategories,
                onConfirm: (product, addAsNewProduct, taxId) async {
                      try {
                        if (addAsNewProduct) {
                          // Add as new product first
                          // Get actual values, not nullId if they're null
                          final employeeIdValue = signedUser?.employeeId;
                          final companyIdValue = signedBranch?["companyId"] ??
                              defaultCompany?["companyId"];
                          final branchIdValue = signedBranch?["branchId"];

                          final productData = {
                            "name": product.name ?? "Generic Item",
                            "price": product.price ?? 0.0,
                            "pricewithTax":
                                product.pricewithTax ?? product.price ?? 0.0,
                            "cost": product.cost ?? 0.0,
                            "barcode": product.barcode ?? defaultBarcode,
                            "upc_sku": product.upcSku,
                            "menu_category_id":
                                product.menuCategoryId ?? nullId,
                            "description": product.description,
                            "employeeId": employeeIdValue ?? nullId,
                            "companyId": companyIdValue ?? nullId,
                            "branchId": branchIdValue ?? nullId,
                            "tax_id": taxId ?? nullId,
                            "requires_quantity": false,
                            "price_change_at_sale": false,
                            "enabled": true,
                            "show_on_POS": true,
                            "inventory_control": false,
                            "is_active": true,
                          };
                          await ref
                              .read(addProductProvider.notifier)
                              .addProduct(productData);
                          final addProductResult =
                              ref.read(addProductProvider).value;
                          if (addProductResult != null &&
                              addProductResult['isSuccessful'] == true &&
                              addProductResult['data'] != null) {
                            try {
                              final newProduct =
                                  Product.fromJson(addProductResult['data']);
                              debugPrint(
                                  'Settling order line with product: ${newProduct.itemId}, name: ${newProduct.name}, price: ${newProduct.price}');
                              // Generic product add is not part of drag&drop flow; allow add even if drag&drop is enabled.
                              await settleOrderLine(newProduct, fromDrag: true);
                              debugPrint('Order line settled successfully');
                            } catch (settleError) {
                              // Product was created but settling order line failed
                              debugPrint(
                                  'Error settling order line: $settleError');
                              debugPrint('Stack trace: ${StackTrace.current}');
                              try {
                                showError(
                                    "Product created but failed to add to order: $settleError",
                                    parentContext);
                              } catch (e) {
                                // Context no longer valid
                              }
                              // Don't throw - product was created successfully
                            }
                          } else {
                            // Use parent context for error display
                            try {
                              showError("Failed to add product", parentContext);
                            } catch (e) {
                              // Context no longer valid, error will be shown via dialog
                            }
                            throw Exception("Failed to add product");
                          }
                        } else {
                          // Just settle orderline - use new GUID as item_id (no DB product creation)
                          final newGuid = const Uuid().v4();
                          final productWithItemId = Product(
                            itemId: newGuid, // Use new GUID as item_id
                            name: product.name,
                            price: product.price,
                            pricewithTax: product.pricewithTax,
                            cost: product.cost,
                            barcode: product.barcode,
                            upcSku: product.upcSku,
                            menuCategoryId: product.menuCategoryId,
                            description: product.description,
                            requiresQuantity: product.requiresQuantity,
                            priceChangeAtSale: product.priceChangeAtSale,
                          );
                          // Generic product add is not part of drag&drop flow; allow add even if drag&drop is enabled.
                          await settleOrderLine(productWithItemId,
                              fromDrag: true);
                        }
                      } catch (e) {
                        // Re-throw to let dialog handle it
                        rethrow;
                      }
                    },
              );
            },
            onBarcodeScan: (barcode) async {
              if (barcode.isEmpty) return;

              Map? item = posItems.firstWhere(
                (element) => element["barcode"] == barcode.trim(),
                orElse: () => null,
              );
              if (item != null) {
                settleOrderLine(Product.fromJson(item));
              } else {
                showError("Item not found", context);
              }
            },
            // Barcode field dependencies
            focusBarCode: focusBarCode,
            toggleValues: toggleValues,
            onBarcodeInfo: (barcode) async {
              // If barcode is null, it means we should use the selected order line
              if (barcode == null) {
                final selectedOrderLine = ref.read(selectedOrderLineProvider);
                if (selectedOrderLine != null &&
                    selectedOrderLine.itemId != null) {
                  // Find item by itemId from the selected order line
                  Map item = posItems.firstWhere(
                    (element) =>
                        element["item_id"] == selectedOrderLine.itemId ||
                        element["id"] == selectedOrderLine.itemId,
                    orElse: () => <String, dynamic>{},
                  );
                  // If not found in posItems, try items
                  if (item.isEmpty) {
                    item = items.firstWhere(
                      (element) =>
                          element["item_id"] == selectedOrderLine.itemId ||
                          element["id"] == selectedOrderLine.itemId,
                      orElse: () => <String, dynamic>{},
                    );
                  }
                  if (item.isNotEmpty) {
                    showProductInfoDialog(
                      context,
                      Map<String, dynamic>.from(item),
                      appType: selectedAppType,
                    );
                  } else {
                    showError(
                      '${Locales.string(context, "item_not_found")}. ${Locales.string(context, "please_enter_a_barcode_or_select_order_line")}',
                      context,
                    );
                  }
                } else {
                  showError(
                    Locales.string(
                        context, "please_enter_a_barcode_or_select_order_line"),
                    context,
                  );
                }
                return;
              }

              // Original behavior: find item by barcode
              Map item = posItems.firstWhere(
                (element) => element["barcode"] == barcode.trim(),
                orElse: () => <String, dynamic>{},
              );
              // If not found in posItems, try items
              if (item.isEmpty) {
                item = items.firstWhere(
                  (element) => element["barcode"] == barcode.trim(),
                  orElse: () => <String, dynamic>{},
                );
              }
              if (item.isNotEmpty) {
                showProductInfoDialog(
                  context,
                  Map<String, dynamic>.from(item),
                  appType: selectedAppType,
                );
              } else {
                showError(
                  '${Locales.string(context, "item_not_found")}. ${Locales.string(context, "please_scan_or_enter_a_valid_barcode")}',
                  context,
                );
              }
            },
            // Pay/Print buttons
            onPay: () async {
              if (!(await _checkCustomerSelectionBeforePayment())) return;
              if (posOrderLines.isNotEmpty) {
                if (getLocalAdministrationByName(
                        popupPromotionsKey)?["administrationValue"] ==
                    "true") {
                  final promotions = ref.read(activePromotionsProvider);
                  if (promotions.isNotEmpty) {
                    showPromotionsDialog(
                      context,
                      onOk: () {},
                      onPromotionTapped: (item) async {
                        await settleOrderLine(Product.fromJson(item));
                      },
                    );
                  }
                }

                setState(() {
                  paymentVisible = !paymentVisible;
                });

                // Sync controller state
                ref
                    .read(posOrderStateNotifierProvider.notifier)
                    .setPaymentVisible(paymentVisible);
              }
            },
            onPrintPreReceipt: () async {
              try {
                final validOrderId = orderId ?? nullId;
                if (validOrderId == nullId) {
                  showError(
                      Locales.string(context,
                              "invalid_order_id_for_printing_receipt") ??
                          "Invalid order ID for printing receipt",
                      context);
                  return;
                }

                final pdfResult =
                    await printPreReceipt(validOrderId, "pre receipt");
                if (pdfResult != null && pdfResult.toString().isNotEmpty) {
                  await printInvoiceReceipt(pdfResult, context);
                } else {
                  showError(
                      Locales.string(
                              context, "failed_to_generate_receipt_data") ??
                          "Failed to generate receipt data",
                      context);
                }
              } catch (e) {
                showError(
                    '${Locales.string(context, "error_printing_receipt") ?? "Error printing receipt"}: ${e.toString()}',
                    context);
                debugPrint("Print pre-receipt error: $e");
              }
            },
            onPrintToKitchen: () async {
              if (orderId != null) {
                if (!await ensureProceedWithPrintToKitchen(
                  context,
                  () => ref.read(posOrderStateNotifierProvider),
                )) {
                  return;
                }
                int status =
                    await printToKitchen(orderId!).catchError((err) async {
                  await LogService().log('ERROR',
                      'Failed to print to kitchen: ${err.message ?? err.toString()}');
                  showError(err?.message ?? err.toString(), context);
                  return 0;
                });
                if (status == 200) {
                  ref
                      .read(posOrderStateNotifierProvider.notifier)
                      .markAllOrderLinesPrintedToKitchen();
                  if (mounted) {
                    setState(() {});
                    showAlert(context, "Printed to kitchen successfully!");
                    // Dine-in/restaurant: return to the dining floor after firing
                    // the kitchen ticket. printToKitchen advances the table's
                    // reservation_status to Waiting_Kitchen (2) on the server,
                    // which the fresh floor fetch surfaces as "Waiting for
                    // Kitchen".
                    if (orderTypeId == 0 || orderTypeId == 9) {
                      _redirectToOrderTypeScreen();
                    }
                  }
                }
              }
            },
            onQuote: () async {
              final result = await _orderRepository.updateOrderStatus(
                  orderId, 18); // Quote status ID = 18
              if (result['isSuccessful'] == true) {
                // Update tab status if multi-tabs enabled
                if (_enableMultiTabsOrder) {
                  final tabsController = ref.read(orderTabsControllerProvider);
                  final orderData = result['data'] as Map<String, dynamic>?;
                  final updatedStatusId = orderData?['order_status_id'] as int?;
                  tabsController.updateActiveTabFromOrder(
                    orderStatusId: updatedStatusId ?? 18,
                  );
                }
                final message =
                    result['message'] ?? 'Order quoted successfully';
                showAlert(context, message);
              } else {
                final errorMsg = result['message'] ??
                    'Something went wrong, please try again';
                showErrorSnackBar(context, errorMsg);
              }
            },
            // Select Product dependencies
            selQuantity: selQuantity,
            onSelectProduct: (item, {fromDrag = false}) {
              settleOrderLine(Product.fromJson(item), fromDrag: fromDrag);
            },
            onShowProductSearch: (initialQuery) {
              final isDragDropEnabled = getLocalAdministrationByName(
                      dragAndDropProductKey)?["administrationValue"] ==
                  "true";
              ProductSearchPopup.show(
                context,
                products: helpingItems,
                initialQuery: initialQuery ?? txtSearch.text,
                onProductSelected: (product) {
                  settleOrderLine(product, fromDrag: true);
                  Future.delayed(const Duration(milliseconds: 100), () {
                    if (mounted && _isPageActive()) {
                      focusBarCode.requestFocus();
                    }
                  });
                },
                onShowProductInfo: (item) {
                  showProductInfoDialog(
                    context,
                    Map<String, dynamic>.from(item),
                    appType: selectedAppType,
                  );
                },
                appType: selectedAppType,
                isDragDropEnabled: isDragDropEnabled,
              );
            },
            // Backend commit callbacks
            onUpdateQuantity: (orderLine, newQty) async {
              int status = await _orderRepository.updateOrderLineQuantity(
                  orderLine.orderLineId, newQty.truncate());
              if (status == 200) {
                showAlert(context, "Successfully updated");
              } else {
                showErrorSnackBar(
                    context, "something_went_wrong_please_try_again");
              }
            },
            onUpdatePrice: (orderLine, newPrice) async {
              int status = await _orderRepository.updateOrderLinePrice(
                orderLineId: orderLine.orderLineId,
                reason: "Update price",
                price: newPrice,
                productName: orderLine.name!,
                quantity: orderLine.quantity!,
              );
              if (status == 200) {
                showAlert(context, "Successfully updated");
              } else {
                showErrorSnackBar(
                    context, "something_went_wrong_please_try_again");
              }
            },
            // Modifier removal
            onRemoveModifier: (modifierId, orderLineId) async {
              await _orderRepository.removeModifier(modifierId, orderLineId);
            },
            // Fast payment buttons
            isLoadingFastCashPayment: isLoadingFastCashPayment,
            isLoadingFastCreditCardPayment: isLoadingFastCreditCardPayment,
            isLoadingFastOnAccountPayment: isLoadingFastOnAccountPayment,
            onFastCashPayment: () async {
              if (!(await _checkCustomerSelectionBeforePayment())) return;
              if (!isLoadingFastCashPayment) {
                await _handleFastPayment(
                  () => addFullPaymentCash(orderId, tipPercentage, cashTrayId),
                  () => setState(() {
                    isLoadingFastCashPayment = true;
                  }),
                  () => setState(() {
                    isLoadingFastCashPayment = false;
                  }),
                );
              }
            },
            onFastCreditCardPayment: () async {
              if (!(await _checkCustomerSelectionBeforePayment())) return;
              if (!isLoadingFastCreditCardPayment) {
                await _handleFastPayment(
                  () => addFullPaymentCreditCard(
                      orderId, tipPercentage, cashTrayId),
                  () => setState(() {
                    isLoadingFastCreditCardPayment = true;
                  }),
                  () => setState(() {
                    isLoadingFastCreditCardPayment = false;
                  }),
                );
              }
            },
            onFastOnAccountPayment: () async {
              if (!(await _checkCustomerSelectionBeforePayment())) return;
              if (!isLoadingFastOnAccountPayment) {
                await _handleFastPayment(
                  () => addFullPaymentOnCustomerAccount(
                      orderId, tipPercentage, cashTrayId),
                  () => setState(() {
                    isLoadingFastOnAccountPayment = true;
                  }),
                  () => setState(() {
                    isLoadingFastOnAccountPayment = false;
                  }),
                );
              }
            },
          ),
        ),
      ],
    );
  }

  /// Shared internal handler for barcode scans used by the payment items bottom sheet.
  Future<void> _onBarcodeScanInternal(String barcode) async {
    if (barcode.isEmpty) return;

    Map? item = posItems.firstWhere(
      (element) => element["barcode"] == barcode.trim(),
      orElse: () => null,
    );
    if (item != null) {
      if (_infoModeEnabled) {
        showProductInfoDialog(context, Map<String, dynamic>.from(item), appType: selectedAppType);
        setState(() => _infoModeEnabled = false);
      } else {
        await settleOrderLine(Product.fromJson(item));
      }
    } else {
      showError("Item not found", context);
    }
  }

  /// Bottom sheet that shows order lines in note-like design during payment.
  Future<void> _showPaymentModeOrderLinesBottomSheet() async {
    // Ensure splitLists has the correct typed structure for the reusable component
    final Map<String, List<OrderLine>> typedSplitLists = splitLists.map(
      (key, value) => MapEntry(
        key,
        (value as List).cast<OrderLine>(),
      ),
    );

    final controller = ref.read(orderLineControllerProvider);

    // Determine dark mode from theme
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: kTransparentColor,
      builder: (ctx) {
        final height = MediaQuery.of(ctx).size.height * 0.75;
        return Container(
          height: height,
          decoration: BoxDecoration(
            color: Theme.of(ctx).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(16),
            ),
          ),
          child: Column(
            children: [
              // Drag handle + header
              Padding(
                padding: EdgeInsets.symmetric(
                    horizontal: 12, vertical: kPaddingSmall),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Theme.of(ctx)
                            .colorScheme
                            .onSurfaceVariant
                            .withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: LocaleText(
                        "order_items",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(ctx).colorScheme.onSurface,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.close,
                        color: Theme.of(ctx).colorScheme.onSurface,
                      ),
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ],
                ),
              ),
              Divider(
                height: 1,
                thickness: 1,
                color: Theme.of(ctx).colorScheme.outlineVariant,
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                      horizontal: kPaddingSmall, vertical: 4),
                  child: ReusableOrderLineComponent(
                    controller: controller,
                    splitLists: typedSplitLists,
                    posOrderLines: posOrderLines,
                    totalOrder: totalOrder,
                    subTotal: subTotal,
                    totalTax: totalTax,
                    paymentVisible: true,
                    isOnlyOrderlineMode: true,
                    orderStatusLabel: widget.orderStatusId == null
                        ? Locales.string(context, "New Order")
                        : OrderStatuses.values[widget.orderStatusId!].name
                            .toString(),
                    orderNo: orderNo,
                    orderLinesScrollController: orderLinesScrollController,
                    orderLineGlobalKey: orderLineGlobalKey,
                    isMobile: true,
                    getHeight: getHeight,
                    showModifiersWithPrice: _showModifiersWithPrice,
                    txtKeyboardInput: txtKeyboardInput,
                    txtBarcode: txtBarcode,
                    selectedSurcharges: selectedSurcharges,
                    selectedAppType: selectedAppType,
                    isDarkMode: isDarkMode,
                    currentCurrencyKey: currentCurrencyKey,
                    infoModeEnabled: _infoModeEnabled,
                    onToggleInfoMode: _toggleInfoMode,
                    onRemoveOrderLine: (orderLine, reason) =>
                        handleRemoveOrderLine(orderLine, reason),
                    onShowItemBottomSheet: (orderLine) =>
                        showItemBottomSheet(orderLine),
                    onCalculateTotals: () {},
                    onRecallOrder: () {
                      Future.delayed(Duration.zero, () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => OrdersPage()),
                        );
                      });
                    },
                    onCancelOrder: _showCancelOrderDialog,
                    onSplitOrder: () {},
                    onVoidOrderLine: (orderLine) async {
                      if (orderLine == null && posOrderLines.isNotEmpty) {
                        orderLine = posOrderLines.last;
                      }
                      if (orderLine == null) return;
                      if (orderLine.isPrintToKitchen) {
                        requestRemovePrintedKitchenLineSignIn(
                          context: context,
                          txtPassword: txtPassword,
                          txtReason: txtReason,
                          txtPosAdminUsername: txtPosAdminUsername,
                          onRemoveApproved: (reason) async {
                            await handleRemoveOrderLine(orderLine!, reason);
                            ref.read(selectedOrderLineProvider.notifier).state =
                                null;
                          },
                        );
                      } else {
                        await handleRemoveOrderLine(
                            orderLine, "Updating the order");
                        ref.read(selectedOrderLineProvider.notifier).state =
                            null;
                      }
                    },
                    onAddModifier: (orderLine, modifier) async {
                      await _applyModifierToSelectedLine(orderLine, modifier);
                    },
                    onAddNote: (orderLine) => showItemBottomSheet(orderLine),
                    onHoldOrder: () async {
                      await _handleHoldUnholdOrder();
                    },
                    onShowKeyboard: (show) {},
                    onNumPadToggle: (index) {},
                    onRemoveModifier: (modifierId, orderLineId) async {
                      // Fallback: treat modifier removal as order line update via existing flow.
                      try {
                        await _orderRepository.removeOrderLineWithReport(
                          orderLineId: orderLineId,
                          reason: "Removing modifier",
                          printDeletionReport: false,
                        );
                        calculateTotalAndSubTotal();
                      } catch (e) {
                        await LogService().log('ERROR', 
                            'Failed to remove modifier: ${e.toString()}');
                      }
                    },
                    onAddSurcharge: () async {
                      List? surcharges = await getAllSurchargesByBranch()
                          .catchError((error) async {
                        await LogService().log('ERROR',
                            'Failed to get surcharges: ${error.message ?? error.toString()}');
                        showError(error.message, context);
                        return null;
                      });
                      if (surcharges != null) {
                        showSelectSurchargeDialog(
                          context: context,
                          surcharges: surcharges,
                          onItemTap: (value) async {
                            bool? isSuccessful =
                                await _orderRepository.addSurcharge(
                              orderId: orderId,
                              surchargeId: value["surchargeId"],
                              surchargeAmount: value["amount"],
                              customerSplit: "Guest $selectedGuestIndex",
                            );
                            if (isSuccessful == true) {
                              selectedSurcharges.add(value);
                              ref
                                  .read(posOrderStateNotifierProvider.notifier)
                                  .addSurcharge(value);
                              setState(() {});
                            } else {
                              showError("Failed to add surcharge", context);
                            }
                          },
                          selectedSurcharges: selectedSurcharges,
                        );
                      }
                    },
                    onRemoveSurcharge: (surcharge) async {
                      selectedSurcharges.removeWhere((s) =>
                          s is Map &&
                          surcharge is Map &&
                          s["surchargeId"] == surcharge["surchargeId"]);
                      ref
                          .read(posOrderStateNotifierProvider.notifier)
                          .removeSurcharge(surcharge);
                      setState(() {});
                    },
                    onGenericProduct: () async {
                      final defaultBarcode = getLocalAdministrationByName(
                                  defaultGenericProductBarcodeKey)?[
                              "administrationValue"] ??
                          "123";
                      final barcodeText = txtBarcode.text.trim();

                      // Check if barcode field has a number (price)
                      double? priceFromBarcode;
                      if (barcodeText.isNotEmpty) {
                        try {
                          priceFromBarcode = double.parse(barcodeText);
                        } catch (e) {
                          // Not a valid number, treat as empty
                        }
                      }

                      if (priceFromBarcode != null && priceFromBarcode > 0) {
                        // Quick add: use number as price
                        final product = Product(
                          name: "Generic Item",
                          price: priceFromBarcode,
                          pricewithTax: priceFromBarcode,
                          cost: 0.0,
                          barcode: defaultBarcode,
                          requiresQuantity: false,
                          priceChangeAtSale: false,
                        );
                        await settleOrderLine(product);
                      } else {
                        // Fallback: normal generic product lookup
                        await _onBarcodeScanInternal(
                          txtBarcode.text.isEmpty
                              ? defaultBarcode
                              : txtBarcode.text,
                        );
                      }
                    },
                    onBarcodeScan: (code) async {
                      await _onBarcodeScanInternal(code);
                    },
                    onPay: () async {
                      if (!(await _checkCustomerSelectionBeforePayment())) return;
                      // Delegate to main onPay logic (toggle paymentVisible, etc.)
                      if (posOrderLines.isNotEmpty) {
                        if (getLocalAdministrationByName(
                                popupPromotionsKey)?["administrationValue"] ==
                            "true") {
                          final promotions = ref.read(activePromotionsProvider);
                          if (promotions.isNotEmpty) {
                            showPromotionsDialog(
                              context,
                              onOk: () {},
                              onPromotionTapped: (item) async {
                                await settleOrderLine(Product.fromJson(item));
                              },
                            );
                          }
                        }
                        setState(() {
                          paymentVisible = !paymentVisible;
                        });
                      }
                    },
                    onPrintPreReceipt: () async {},
                    onPrintToKitchen: () async {},
                    onQuote: () async {},
                    selQuantity: selQuantity,
                    onSelectProduct: (item, {fromDrag = false}) {
                      settleOrderLine(Product.fromJson(item),
                          fromDrag: fromDrag);
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  showOrderLineBottomSheet() {
    showCupertinoModalPopup(
        context: context,
        builder: (context) => StatefulBuilder(
            key: orderLineGlobalKey,
            builder: (context, setOrderLinesState) => Container(
                  width: getWidth(context),
                  height: getHeight(context) -
                      kToolbarHeight -
                      MediaQuery.of(context).viewInsets.bottom,
                  padding: EdgeInsets.only(
                      bottom: MediaQuery.of(context).viewInsets.bottom),
                  decoration: BoxDecoration(
                    borderRadius: roundedRadiusBy5,
                  ),
                  child: Material(
                    shape: RoundedRectangleBorder(
                      borderRadius: roundedRadiusBy5,
                    ),
                    child: Column(
                      children: [
                        const SizedBox(
                          height: 20,
                        ),
                        Padding(
                          padding:
                              EdgeInsets.symmetric(horizontal: kPaddingSmall),
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                SizedBox(
                                  width: 80,
                                  child: CustomButton(
                                      padding: 8,
                                      borderRadius: 5,
                                      color: kRedColor,
                                      onTap: () {
                                        Navigator.pop(context);
                                      },
                                      widget: Center(
                                        child: LocaleText(
                                          "Close",
                                          style: textNormalWhiteStyle.copyWith(
                                              fontSize: 12),
                                        ),
                                      )),
                                ),
                                sizedBoxWidth(8),
                                SizedBox(
                                  width: 100,
                                  child: CustomButton(
                                    padding: 8,
                                    borderRadius: 5,
                                    style: CustomButtonStyle.neutral,
                                    onTap: () {
                                      Future.delayed(Duration.zero, () {
                                        Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                                builder: (_) => OrdersPage()));
                                      });
                                    },
                                    widget: Center(
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: LocaleText(
                                          "recall_order",
                                          maxLines: 1,
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSurface,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                sizedBoxWidth(8),
                                (getLocalAdministrationByName(
                                                    buttonSplitGuestOrderKey)?[
                                                "administrationValue"] ==
                                            "true") &&
                                        (selectedAppType ==
                                                AppType.Restaurant ||
                                            selectedAppType == AppType.Waiter ||
                                            selectedAppType == AppType.FastFood)
                                    ? SizedBox(
                                        width: 100,
                                        child: CustomButton(
                                            padding: 8,
                                            borderRadius: 5,
                                            style: CustomButtonStyle.neutral,
                                            onTap: () async {
                                              final currentLines =
                                                  _getOrderState()
                                                      .posOrderLines;
                                              if (currentLines.length >= 2) {
                                                Navigator.push(
                                                        context,
                                                        MaterialPageRoute(
                                                            builder: (_) =>
                                                                SplitOrdersPage()))
                                                    .then((value) {
                                                  setOrderLinesState(() {});
                                                });
                                              } else {
                                                showError(
                                                    "Please select at least 2 items and modifiers",
                                                    context);
                                              }
                                            },
                                            widget: Center(
                                                child: FittedBox(
                                                    fit: BoxFit.scaleDown,
                                                    child: LocaleText(
                                                        "split_order",
                                                        maxLines: 1,
                                                        textAlign:
                                                            TextAlign.center,
                                                        style: TextStyle(
                                                          fontSize: 12,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          color:
                                                              Theme.of(context)
                                                                  .colorScheme
                                                                  .onSurface,
                                                        ))))))
                                    : SizedBox.shrink(),
                                sizedBoxWidth(8),
                                (getLocalAdministrationByName(
                                                    showHoldOrderButtonKey)?[
                                                "administrationValue"] ==
                                            "true") &&
                                        (selectedAppType == AppType.Retail ||
                                            selectedAppType ==
                                                AppType.GroceryStore ||
                                            selectedAppType == AppType.Boutique)
                                    ? SizedBox(
                                        width: 100,
                                        child: Consumer(
                                          builder: (context, ref, _) {
                                            // Watch tab state to make button text reactive
                                            String buttonText = 'Hold order';
                                            if (_enableMultiTabsOrder) {
                                              final multiState = ref.watch(
                                                  multiOrderStateNotifierProvider);
                                              final activeTab =
                                                  multiState.activeTab;
                                              final currentStatusId =
                                                  activeTab?.orderStatusId;

                                              // If on hold (17), show "Open order"
                                              if (currentStatusId == 17) {
                                                buttonText = 'Open order';
                                              }
                                            }

                                            return CustomButton(
                                                padding: 8,
                                                borderRadius: 5,
                                                onTap: () async {
                                                  await _handleHoldUnholdOrder();
                                                },
                                                widget: Center(
                                                    child: LocaleText(
                                                        buttonText,
                                                        textAlign:
                                                            TextAlign.center,
                                                        style:
                                                            textNormalWhiteStyle
                                                                .copyWith(
                                                                    fontSize:
                                                                        12))));
                                          },
                                        ))
                                    : SizedBox.shrink(),
                                sizedBoxWidth(8),
                                posOrderLines.isNotEmpty
                                    ? SizedBox(
                                        width: 100,
                                        child: CustomButton(
                                            padding: 8,
                                            borderRadius: 5,
                                            color: kRedColor,
                                            onTap: () async {
                                              OrderLine? line =
                                                  selectedOrderLine;
                                              if (line == null &&
                                                  posOrderLines.isNotEmpty) {
                                                line = posOrderLines.last;
                                              }
                                              if (line == null) return;
                                              if (line.isPrintToKitchen) {
                                                requestRemovePrintedKitchenLineSignIn(
                                                  context: context,
                                                  txtPassword: txtPassword,
                                                  txtReason: txtReason,
                                                  txtPosAdminUsername:
                                                      txtPosAdminUsername,
                                                  onRemoveApproved:
                                                      (reason) async {
                                                    await handleRemoveOrderLine(
                                                        line!, reason);
                                                    ref
                                                        .read(
                                                            selectedOrderLineProvider
                                                                .notifier)
                                                        .state = null;
                                                    setOrderLinesState(() {});
                                                  },
                                                );
                                              } else {
                                                await handleRemoveOrderLine(
                                                    line, "Updating the order");
                                                ref
                                                    .read(
                                                        selectedOrderLineProvider
                                                            .notifier)
                                                    .state = null;
                                                setOrderLinesState(() {});
                                              }
                                            },
                                            widget: Center(
                                                child: LocaleText("Void",
                                                    textAlign: TextAlign.center,
                                                    style: textNormalWhiteStyle
                                                        .copyWith(
                                                            fontSize: 12)))))
                                    : SizedBox.shrink()
                              ],
                            ),
                          ),
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              sizedBoxHeight(10),
                              posOrderLines.isNotEmpty
                                  ? Row(
                                      children: [
                                        Expanded(
                                          child: Container(
                                            padding: paddingBy5,
                                            decoration: BoxDecoration(
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .onSurface,
                                            ),
                                            child: Row(
                                              children: [
                                                Expanded(
                                                  flex: 3,
                                                  child: LocaleText(
                                                    "Product",
                                                    style: textNormalWhiteStyle
                                                        .copyWith(fontSize: 12),
                                                  ),
                                                ),
                                                Expanded(
                                                  flex: 1,
                                                  child: LocaleText("Qty",
                                                      textAlign: TextAlign
                                                          .center,
                                                      style:
                                                          textNormalWhiteStyle
                                                              .copyWith(
                                                                  fontSize:
                                                                      12)),
                                                ),
                                                Expanded(
                                                  flex: 1,
                                                  child: LocaleText("Price",
                                                      textAlign: TextAlign
                                                          .center,
                                                      style:
                                                          textNormalWhiteStyle
                                                              .copyWith(
                                                                  fontSize:
                                                                      12)),
                                                ),
                                                Expanded(
                                                  flex: 1,
                                                  child: LocaleText("Total",
                                                      textAlign: TextAlign
                                                          .center,
                                                      style:
                                                          textNormalWhiteStyle
                                                              .copyWith(
                                                                  fontSize:
                                                                      12)),
                                                )
                                              ],
                                            ),
                                          ),
                                        )
                                      ],
                                    )
                                  : SizedBox.shrink(),
                              //  orderlines drag and drop
                              Expanded(
                                flex: 2,

                                /// drag and drop product
                                child: Scrollbar(
                                  controller: orderLinesScrollController,
                                  thumbVisibility: true,
                                  interactive: true,
                                  trackVisibility: true,
                                  thickness: 15,
                                  radius: appSurfaceRadius.topLeft,
                                  child: Consumer(
                                    builder: (context, ref, child) {
                                      // Read from Riverpod state (single source of truth)
                                      final orderState = ref
                                          .watch(posOrderStateNotifierProvider);
                                      final currentSplitLists =
                                          orderState.splitLists;
                                      final currentPosOrderLines =
                                          orderState.posOrderLines;

                                      return ListView.builder(
                                        controller: orderLinesScrollController,
                                        itemCount: currentSplitLists.length,
                                        itemBuilder: (context, index) {
                                          String newGuestKey = currentSplitLists
                                              .keys
                                              .elementAt(index);

                                          /// drag and drop orderLines
                                          /// Single Group
                                          return DragTarget<DragPayload>(
                                            key: UniqueKey(),
                                            onWillAcceptWithDetails: (data) {
                                              print('dragging started');
                                              if (!_isDragDropEnabled) {
                                                return false;
                                              }
                                              if (data.data
                                                  is DragPayloadModifier) {
                                                final sel = ref.read(
                                                    selectedOrderLineProvider);
                                                return sel != null ||
                                                    currentPosOrderLines
                                                        .isNotEmpty;
                                              }
                                              return true; // Accept DragPayloadOrderLine, DragPayloadProduct
                                            },
                                            onLeave: (data) {
                                              log('Left');
                                            },
                                            onAcceptWithDetails: (data) async {
                                              log('Drag Received - Order Line');
                                              // Check if this is an order line (has "orderLine" key) or a product
                                              if (data.data
                                                  is DragPayloadOrderLine) {
                                                final payload = data.data
                                                    as DragPayloadOrderLine;
                                                // This is an order line being moved between guests
                                                ref
                                                    .read(
                                                        posOrderStateNotifierProvider
                                                            .notifier)
                                                    .handleDrop(
                                                        orderLine:
                                                            payload.orderLine,
                                                        fromGuestKey:
                                                            payload.fromGuestId,
                                                        toGuestKey:
                                                            newGuestKey);
                                                if (_animationsEnabled) {
                                                  HapticFeedback.mediumImpact();
                                                }
                                                // Sync local state and trigger rebuild - use Future.microtask to ensure state is updated
                                                Future.microtask(() {
                                                  final orderState = ref.read(
                                                      posOrderStateNotifierProvider);
                                                  setOrderLinesState(() {
                                                    posOrderLines = orderState
                                                        .posOrderLines;
                                                    splitLists = orderState
                                                        .splitLists
                                                        .map(
                                                      (key, value) => MapEntry(
                                                          key, value as List),
                                                    );
                                                  });
                                                  calculateTotalAndSubTotal();
                                                  // Force rebuild of the entire bottom sheet
                                                  if (orderLineGlobalKey
                                                          .currentState !=
                                                      null) {
                                                    orderLineGlobalKey
                                                        .currentState!
                                                        .setState(() {});
                                                  }
                                                });
                                              } else if (data.data
                                                  is DragPayloadProduct) {
                                                final payload = data.data
                                                    as DragPayloadProduct;
                                                // Product was dropped - add to order
                                                try {
                                                  settleOrderLine(
                                                      Product.fromJson(
                                                          payload.product),
                                                      fromDrag: true);
                                                  if (_animationsEnabled) {
                                                    HapticFeedback
                                                        .mediumImpact();
                                                  }
                                                  Future.microtask(() {
                                                    setOrderLinesState(() {});
                                                    calculateTotalAndSubTotal();
                                                    if (orderLineGlobalKey
                                                            .currentState !=
                                                        null) {
                                                      orderLineGlobalKey
                                                          .currentState!
                                                          .setState(() {});
                                                    }
                                                  });
                                                } catch (e) {
                                                  debugPrint(
                                                      'Error settling order line from drag: $e');
                                                }
                                              } else if (data.data
                                                  is DragPayloadModifier) {
                                                final payload = data.data
                                                    as DragPayloadModifier;
                                                OrderLine? targetLine = ref.read(
                                                    selectedOrderLineProvider);
                                                if (targetLine == null &&
                                                    currentPosOrderLines
                                                        .isNotEmpty) {
                                                  targetLine =
                                                      currentPosOrderLines.last;
                                                  ref
                                                      .read(
                                                          selectedOrderLineProvider
                                                              .notifier)
                                                      .state = targetLine;
                                                }
                                                if (targetLine != null) {
                                                  try {
                                                    await _applyModifierToSelectedLine(
                                                        targetLine,
                                                        payload.modifier);
                                                    if (_animationsEnabled) {
                                                      HapticFeedback
                                                          .mediumImpact();
                                                    }
                                                    Future.microtask(() {
                                                      setOrderLinesState(() {});
                                                      calculateTotalAndSubTotal();
                                                      if (orderLineGlobalKey
                                                              .currentState !=
                                                          null) {
                                                        orderLineGlobalKey
                                                            .currentState!
                                                            .setState(() {});
                                                      }
                                                    });
                                                  } catch (e) {
                                                    debugPrint(
                                                        'Error applying modifier from drag: $e');
                                                  }
                                                }
                                              }
                                            },
                                            builder: (BuildContext context,
                                                List<DragPayload?>
                                                    candidateData,
                                                List<dynamic> rejectedData) {
                                              final isOver = candidateData.any(
                                                  (payload) => payload != null);

                                              return AnimatedContainer(
                                                duration: _animationsEnabled
                                                    ? const Duration(
                                                        milliseconds: 200)
                                                    : Duration.zero,
                                                curve: Curves.easeInOut,
                                                decoration: BoxDecoration(
                                                  borderRadius:
                                                      roundedRadiusBy5,
                                                  border: isOver
                                                      ? Border.all(
                                                          color:
                                                              Theme.of(context)
                                                                  .colorScheme
                                                                  .outline,
                                                          width: 1.2,
                                                        )
                                                      : null,
                                                  boxShadow: isOver
                                                      ? [
                                                          BoxShadow(
                                                            color: Theme.of(
                                                                    context)
                                                                .colorScheme
                                                                .shadow
                                                                .withValues(
                                                                    alpha:
                                                                        0.18),
                                                            blurRadius: 16,
                                                            spreadRadius: 2,
                                                            offset:
                                                                const Offset(
                                                                    0, 4),
                                                          ),
                                                        ]
                                                      : null,
                                                ),
                                                child: Column(
                                                  key: UniqueKey(),
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    currentSplitLists.length >
                                                                1 &&
                                                            currentPosOrderLines
                                                                .isNotEmpty
                                                        ? SizedBox(
                                                            child: ChipTheme(
                                                              data:
                                                                  ChipThemeData(
                                                                side: BorderSide
                                                                    .none,
                                                                backgroundColor: selectedGuestIndex ==
                                                                        index
                                                                    ? Theme.of(
                                                                            context)
                                                                        .colorScheme
                                                                        .surfaceContainerHighest
                                                                    : Theme.of(
                                                                            context)
                                                                        .colorScheme
                                                                        .surfaceContainerHighest
                                                                        .withOpacity(
                                                                            0.5),
                                                              ),
                                                              child: InkWell(
                                                                onTap: () {
                                                                  selectedGuestIndex =
                                                                      index;
                                                                  setOrderLinesState(
                                                                      () {});
                                                                },
                                                                child: Chip(
                                                                  label: Row(
                                                                    mainAxisAlignment:
                                                                        MainAxisAlignment
                                                                            .center,
                                                                    children: [
                                                                      Text(
                                                                        newGuestKey,
                                                                        style: textNormalBlackStyle.copyWith(
                                                                            color: selectedGuestIndex == index
                                                                                ? Theme.of(context).colorScheme.onSurface
                                                                                : Theme.of(context).colorScheme.onSurface,
                                                                            fontSize: 12),
                                                                      ),
                                                                    ],
                                                                  ),
                                                                ),
                                                              ),
                                                            ),
                                                          )
                                                        : SizedBox.shrink(),
                                                    Column(
                                                      children: ((currentSplitLists[
                                                                          newGuestKey]
                                                                      as List?)
                                                                  ?.cast<
                                                                      OrderLine>() ??
                                                              [])
                                                          .asMap()
                                                          .entries
                                                          .map((entry) {
                                                        final lineIndex =
                                                            entry.key;
                                                        final orderLine =
                                                            entry.value;

                                                        ///Single Item
                                                        // Create unique key with index to prevent duplicates
                                                        final orderLineId = orderLine
                                                                .orderLineId ??
                                                            'temp_$lineIndex';
                                                        return Draggable<
                                                            DragPayload>(
                                                          key: Key(
                                                              '${orderLineId}_${newGuestKey}_idx$lineIndex'),
                                                          maxSimultaneousDrags:
                                                              _isDragDropEnabled
                                                                  ? 1
                                                                  : 0,
                                                          data:
                                                              DragPayloadOrderLine(
                                                            fromGuestId:
                                                                newGuestKey,
                                                            lineId: orderLineId,
                                                            orderLine:
                                                                orderLine,
                                                          ),
                                                          onDragEnd: (details) {
                                                            log('Drag completed in single item');
                                                            // Clear drag state to prevent items from getting stuck
                                                            if (mounted) {
                                                              setOrderLinesState(
                                                                  () {});
                                                              if (orderLineGlobalKey
                                                                      .currentState !=
                                                                  null) {
                                                                orderLineGlobalKey
                                                                    .currentState!
                                                                    .setState(
                                                                        () {});
                                                              }
                                                            }
                                                          },
                                                          onDragStarted: () {
                                                            log("Drag Started in single Item");
                                                            selectedGuestIndex =
                                                                index;
                                                            setOrderLinesState(
                                                                () {});
                                                            if (_animationsEnabled) {
                                                              HapticFeedback
                                                                  .lightImpact();
                                                            }
                                                          },
                                                          feedback:
                                                              DragFeedbackContainer(
                                                            borderRadius:
                                                                roundedRadiusBy5,
                                                            child: Container(
                                                              height: 50,
                                                              width: 250,
                                                              padding:
                                                                  EdgeInsets
                                                                      .all(8),
                                                              decoration:
                                                                  BoxDecoration(
                                                                color:
                                                                    kWhiteColor,
                                                                borderRadius:
                                                                    roundedRadiusBy5,
                                                                boxShadow: [
                                                                  BoxShadow(
                                                                    color: Colors
                                                                        .black
                                                                        .withOpacity(
                                                                            0.2),
                                                                    blurRadius:
                                                                        8,
                                                                    offset:
                                                                        const Offset(
                                                                            0,
                                                                            4),
                                                                  ),
                                                                ],
                                                              ),
                                                              child:
                                                                  OrderLineCard(
                                                                orderLine:
                                                                    orderLine,
                                                              ),
                                                            ),
                                                          ),
                                                          childWhenDragging:
                                                              DragGhost(
                                                            borderRadius:
                                                                roundedRadiusBy5,
                                                            child:
                                                                OrderLineCard(
                                                              orderLine:
                                                                  orderLine,
                                                            ),
                                                          ),
                                                          child:
                                                              GestureDetector(
                                                            onTap: () {
                                                              selectedOrderLine =
                                                                  orderLine;
                                                              selectedOrderLineIndex =
                                                                  index;
                                                              setOrderLinesState(
                                                                  () {});
                                                              txtKeyboardInput
                                                                  .text = "";
                                                            },
                                                            onLongPress: () {
                                                              showItemBottomSheet(
                                                                  orderLine);
                                                              // showCupertinoModalPopup(
                                                              //     context:
                                                              //     context,
                                                              //     builder: (_) =>
                                                              //         SimpleCupertinoDialog(
                                                              //           contentText:
                                                              //           "",
                                                              //           alertText:
                                                              //           "do_you_want_to_remove_the_order_item",
                                                              //           noPressed:
                                                              //               () {
                                                              //             Navigator.pop(context);
                                                              //           },
                                                              //           yesPressed:
                                                              //               () async {
                                                              //               // for (var modifier in orderLine.modifiers) {
                                                              //               //   await removeOrderLine(modifier["order_lines_id"], "updating", context);
                                                              //               // }
                                                              //               splitLists[index].remove(orderLine);
                                                              //               posOrderLines.remove(orderLine);
                                                              //               updateTotalAndSubTotal();
                                                              //               await removeOrderLine(orderLine.orderLineId, "Updating the order", context);
                                                              //               calculatePayment();
                                                              //               Navigator.pop(context);
                                                              //           },
                                                              //         ));
                                                            },
                                                            child: Column(
                                                              crossAxisAlignment:
                                                                  CrossAxisAlignment
                                                                      .start,
                                                              children: [
                                                                OrderLineCard(
                                                                    color: selectedOrderLine ==
                                                                            orderLine
                                                                        ? Theme.of(context)
                                                                            .colorScheme
                                                                            .inverseSurface
                                                                        : null,
                                                                    orderLine:
                                                                        orderLine),
                                                                orderLine.matrix !=
                                                                        null
                                                                    ? Container(
                                                                        color: Theme.of(context)
                                                                            .colorScheme
                                                                            .surfaceContainerHighest,
                                                                        padding:
                                                                            paddingBy10,
                                                                        child:
                                                                            Row(
                                                                          children: [
                                                                            Text(
                                                                              (orderLine.matrix?["matrix_atributes_name"] ?? "") as String,
                                                                              style: TextStyle(fontSize: textSmallStyle.fontSize, color: Theme.of(context).colorScheme.onSurface),
                                                                            ),
                                                                          ],
                                                                        ),
                                                                      )
                                                                    : Column(
                                                                        children: orderLine.modifiers.isNotEmpty
                                                                            ? orderLine.modifiers.map<Widget>((e) {
                                                                                return e != null
                                                                                    ? Container(
                                                                                        color: Theme.of(context).colorScheme.surfaceContainerHighest,
                                                                                        padding: paddingBy10,
                                                                                        child: Row(
                                                                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                                          children: [
                                                                                            Expanded(
                                                                                              child: Text(
                                                                                                e["name"] ?? e["product_name"],
                                                                                                style: TextStyle(fontSize: textSmallStyle.fontSize, color: Theme.of(context).colorScheme.onSurface),
                                                                                                overflow: TextOverflow.ellipsis,
                                                                                              ),
                                                                                            ),
                                                                                            if (_showModifiersWithPrice && (e["price"] ?? 0) != 0)
                                                                                              Padding(
                                                                                                padding: EdgeInsets.only(right: 8.0),
                                                                                                child: Text(
                                                                                                  "+${doFormat((e["price"] as num).toDouble())}",
                                                                                                  style: TextStyle(fontSize: textSmallStyle.fontSize, color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w600),
                                                                                                ),
                                                                                              ),
                                                                                            InkWell(
                                                                                                onTap: () async {
                                                                                                  orderLine.modifiers.remove(e);
                                                                                                  setOrderLinesState(() {});
                                                                                                  await _orderRepository.removeModifier(e["modifier_id"], orderLine.orderLineId);
                                                                                                },
                                                                                                child: SizedBox(
                                                                                                  width: kMinTouchTarget,
                                                                                                  height: kMinTouchTarget,
                                                                                                  child: const Icon(
                                                                                                    Icons.remove_circle,
                                                                                                    color: kRedColor,
                                                                                                  ),
                                                                                                ))
                                                                                          ],
                                                                                        ),
                                                                                      )
                                                                                    : Container();
                                                                              }).toList()
                                                                            : [])
                                                              ],
                                                            ),
                                                          ),
                                                        );
                                                      }).toList(),
                                                    )
                                                  ],
                                                ),
                                              );
                                            },
                                          );
                                        },
                                      );
                                    },
                                  ),
                                ),
                              ),
                              Divider(
                                height: 1,
                                thickness: 1,
                                color: Theme.of(context)
                                    .colorScheme
                                    .outlineVariant,
                              ),
                              Consumer(
                                builder: (context, ref, child) {
                                  final orderState =
                                      ref.watch(posOrderStateNotifierProvider);
                                  return orderState
                                          .selectedSurcharges.isNotEmpty
                                      ? Expanded(
                                          child: Container(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .surfaceContainerHighest,
                                            child: ListView.builder(
                                                itemCount: orderState
                                                    .selectedSurcharges.length,
                                                itemBuilder: (context, index) {
                                                  String name = orderState
                                                      .selectedSurcharges[index]
                                                          ["name"]
                                                      .toString()
                                                      .split(",")
                                                      .first;
                                                  return OrderLineCard(
                                                      orderLine: OrderLine(
                                                          name: name,
                                                          price: orderState
                                                                  .selectedSurcharges[
                                                              index]["amount"],
                                                          total: 0,
                                                          quantity: 0));
                                                }),
                                          ),
                                        )
                                      : const SizedBox.shrink();
                                },
                              ),
                              sizedBox10,
                              Consumer(
                                builder: (context, ref, child) {
                                  // Read from Riverpod state (single source of truth)
                                  final orderState =
                                      ref.watch(posOrderStateNotifierProvider);
                                  final currentPosOrderLines =
                                      orderState.posOrderLines;
                                  final currentDiscount = orderState.discount;

                                  double total = 0;
                                  for (var oi in currentPosOrderLines) {
                                    total += oi.quantity! * oi.price!;
                                  }

                                  final scheme = Theme.of(context).colorScheme;
                                  return Container(
                                    margin: EdgeInsets.symmetric(
                                        horizontal: 5, vertical: 5),
                                    padding: EdgeInsets.symmetric(
                                        horizontal: kPaddingSmall, vertical: 5),
                                    decoration: BoxDecoration(
                                        color: scheme.surfaceContainerHighest,
                                        borderRadius: roundedRadiusBy5,
                                        border: Border.all(
                                          color: scheme.outline
                                              .withValues(alpha: 0.22),
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: scheme.shadow
                                                .withValues(alpha: 0.08),
                                            blurRadius: 4,
                                            offset: const Offset(0, 1),
                                          ),
                                        ]),
                                    child: Column(
                                      children: [
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.end,
                                                  children: [
                                                    Text(
                                                      '${Locales.string(context, "total")}:  '
                                                      '${doFormat(total)} USD',
                                                      style: TextStyle(
                                                          fontSize: 12,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color:
                                                              scheme.onSurface),
                                                      textDirection:
                                                          TextDirection.rtl,
                                                    ),
                                                    Text(
                                                      '${Locales.string(context, "item_count")}: '
                                                      '${currentPosOrderLines.length}',
                                                      style: TextStyle(
                                                          fontSize: 12,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color:
                                                              scheme.onSurface),
                                                      textDirection:
                                                          TextDirection.rtl,
                                                    ),
                                                  ],
                                                ),
                                                InkWell(
                                                  onTap: () {
                                                    showDatePicker(
                                                            context: context,
                                                            initialDate:
                                                                DateTime.now(),
                                                            firstDate: DateTime(
                                                                DateTime.now()
                                                                        .year -
                                                                    15),
                                                            lastDate: DateTime(
                                                                DateTime.now()
                                                                        .year +
                                                                    15))
                                                        .then((value) => {
                                                              if (value != null)
                                                                setOrderLinesState(
                                                                    () {
                                                                  selDate = value
                                                                      .toString()
                                                                      .substring(
                                                                          0,
                                                                          10);
                                                                })
                                                            });
                                                  },
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Row(
                                                        children: [
                                                          Icon(
                                                            CupertinoIcons
                                                                .calendar_circle,
                                                            color: scheme
                                                                .onSurface,
                                                          ),
                                                          const SizedBox(
                                                            width: 5,
                                                          ),
                                                          Text(
                                                              '${Locales.string(context, "date")}',
                                                              style: TextStyle(
                                                                  fontSize: 12,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                  color: scheme
                                                                      .onSurface)),
                                                        ],
                                                      ),
                                                      Text(
                                                        selDate,
                                                        style: TextStyle(
                                                            fontSize: 12,
                                                            color: scheme
                                                                .onSurface),
                                                      )
                                                    ],
                                                  ),
                                                )
                                              ],
                                            ),
                                            const SizedBox(
                                              height: 5,
                                            ),
                                            Text(
                                              '${Locales.string(context, "grand_total")}:${doFormat(total * (1 - currentDiscount / 100))} USD',
                                              style: TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.bold,
                                                  color: scheme.onSurface),
                                              textDirection: TextDirection.rtl,
                                            ),
                                          ],
                                        ),
                                        sizedBoxHeight(5),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            getLocalAdministrationByName(
                                                            showAddSurchargeButtonKey)?[
                                                        "administrationValue"] ==
                                                    "true"
                                                ? Expanded(
                                                    child: CustomButton(
                                                        padding: 10,
                                                        style: CustomButtonStyle
                                                            .neutral,
                                                        onTap: () async {
                                                          List? surcharges =
                                                              await getAllSurchargesByBranch()
                                                                  .catchError(
                                                                      (error) async {
                                                            await LogService().log(
                                                                'ERROR',
                                                                'Failed to get surcharges: ${error.message ?? error.toString()}');
                                                            showError(
                                                                error.message,
                                                                context);
                                                            return null;
                                                          });
                                                          if (surcharges !=
                                                              null) {
                                                            showSelectSurchargeDialog(
                                                                context:
                                                                    context,
                                                                surcharges:
                                                                    surcharges,
                                                                onItemTap:
                                                                    (value) async {
                                                                  bool? isSuccessful = await _orderRepository.addSurcharge(
                                                                      orderId:
                                                                          orderId,
                                                                      surchargeId:
                                                                          value[
                                                                              "surchargeId"],
                                                                      surchargeAmount:
                                                                          value[
                                                                              "amount"],
                                                                      customerSplit:
                                                                          "Guest 0");
                                                                  if (isSuccessful ==
                                                                      true) {
                                                                    selectedSurcharges
                                                                        .add(
                                                                            value);
                                                                    ref
                                                                        .read(posOrderStateNotifierProvider
                                                                            .notifier)
                                                                        .addSurcharge(
                                                                            value);
                                                                    setOrderLinesState(
                                                                        () {});
                                                                  } else {
                                                                    showError(
                                                                        "Failed to add surcharge",
                                                                        context);
                                                                  }
                                                                },
                                                                selectedSurcharges:
                                                                    selectedSurcharges);
                                                          }
                                                        },
                                                        widget: Center(
                                                          child: Row(
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .center,
                                                            children: [
                                                              LocaleText(
                                                                "Add Surcharge",
                                                                style:
                                                                    TextStyle(
                                                                  fontSize: 12,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w600,
                                                                  color: scheme
                                                                      .onSurface,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        )),
                                                  )
                                                : SizedBox.shrink(),
                                            sizedBoxWidth(10),
                                            selectedAppType != AppType.Waiter &&
                                                    (getLocalAdministrationByName(
                                                                buttonFastPaymentCashKey)?[
                                                            "administrationValue"] ==
                                                        "true")
                                                ? Expanded(
                                                    child: SizedBox(
                                                      height: 40,
                                                      child: CustomButton(
                                                          padding: 0,
                                                          style:
                                                              CustomButtonStyle
                                                                  .neutral,
                                                          onTap: () async {
                                                            if (!isLoadingFastCashPayment) {
                                                              await _handleFastPayment(
                                                                () => addFullPaymentCash(
                                                                    orderId,
                                                                    tipPercentage,
                                                                    cashTrayId),
                                                                () =>
                                                                    setOrderLinesState(
                                                                        () {
                                                                  isLoadingFastCashPayment =
                                                                      true;
                                                                }),
                                                                () =>
                                                                    setOrderLinesState(
                                                                        () {
                                                                  isLoadingFastCashPayment =
                                                                      false;
                                                                }),
                                                              );
                                                            }
                                                          },
                                                          widget: Center(
                                                            child:
                                                                isLoadingFastCashPayment
                                                                    ? Center(
                                                                        child:
                                                                            CupertinoActivityIndicator(
                                                                          color:
                                                                              scheme.onSurface,
                                                                        ),
                                                                      )
                                                                    : FaIcon(
                                                                        FontAwesomeIcons
                                                                            .moneyBills,
                                                                        size:
                                                                            15,
                                                                        color: scheme
                                                                            .onSurface,
                                                                      ),
                                                          )),
                                                    ),
                                                  )
                                                : SizedBox.shrink(),
                                            sizedBoxWidth(5),
                                            selectedAppType != AppType.Waiter &&
                                                    (getLocalAdministrationByName(
                                                                buttonFastPaymentCreditCardKey)?[
                                                            "administrationValue"] ==
                                                        "true")
                                                ? Expanded(
                                                    child: SizedBox(
                                                      height: 40,
                                                      child: CustomButton(
                                                          padding: 0,
                                                          style:
                                                              CustomButtonStyle
                                                                  .neutral,
                                                          onTap: () async {
                                                            if (!isLoadingFastCreditCardPayment) {
                                                              await _handleFastPayment(
                                                                () => addFullPaymentCreditCard(
                                                                    orderId,
                                                                    tipPercentage,
                                                                    cashTrayId),
                                                                () =>
                                                                    setOrderLinesState(
                                                                        () {
                                                                  isLoadingFastCreditCardPayment =
                                                                      true;
                                                                }),
                                                                () =>
                                                                    setOrderLinesState(
                                                                        () {
                                                                  isLoadingFastCreditCardPayment =
                                                                      false;
                                                                }),
                                                              );
                                                            }
                                                          },
                                                          widget: isLoadingFastCreditCardPayment
                                                              ? CupertinoActivityIndicator(
                                                                  color: scheme
                                                                      .onSurface,
                                                                )
                                                              : Center(
                                                                  child: FaIcon(
                                                                    FontAwesomeIcons
                                                                        .creditCard,
                                                                    color: scheme
                                                                        .onSurface,
                                                                    size: 20,
                                                                  ),
                                                                )),
                                                    ),
                                                  )
                                                : SizedBox.shrink(),
                                            sizedBoxWidth(10),
                                            selectedAppType != AppType.Waiter &&
                                                    (getLocalAdministrationByName(
                                                                buttonFastPaymentOnAccountKey)?[
                                                            "administrationValue"] ==
                                                        "true")
                                                ? Expanded(
                                                    child: SizedBox(
                                                      height: 40,
                                                      child: CustomButton(
                                                          padding: 0,
                                                          style:
                                                              CustomButtonStyle
                                                                  .neutral,
                                                          onTap: () async {
                                                            if (!isLoadingFastOnAccountPayment) {
                                                              await _handleFastPayment(
                                                                () => addFullPaymentOnCustomerAccount(
                                                                    orderId,
                                                                    tipPercentage,
                                                                    cashTrayId),
                                                                () =>
                                                                    setOrderLinesState(
                                                                        () {
                                                                  isLoadingFastOnAccountPayment =
                                                                      true;
                                                                }),
                                                                () =>
                                                                    setOrderLinesState(
                                                                        () {
                                                                  isLoadingFastOnAccountPayment =
                                                                      false;
                                                                }),
                                                              );
                                                            }
                                                          },
                                                          widget: isLoadingFastOnAccountPayment
                                                              ? CupertinoActivityIndicator(
                                                                  color: scheme
                                                                      .onSurface,
                                                                )
                                                              : Center(
                                                                  child: Icon(
                                                                    Icons
                                                                        .account_balance_wallet_rounded,
                                                                    size: 20,
                                                                    color: scheme
                                                                        .onSurface,
                                                                  ),
                                                                )),
                                                    ),
                                                  )
                                                : SizedBox.shrink(),
                                          ],
                                        ),
                                        sizedBoxHeight(5),
                                      ],
                                    ),
                                  );
                                },
                              ),
                              Consumer(
                                builder: (context, ref, child) {
                                  final orderState =
                                      ref.watch(posOrderStateNotifierProvider);
                                  return Row(
                                    children: [
                                      Expanded(
                                        child: InkWell(
                                          onTap: () {
                                            setState(() {});
                                            setOrderLinesState(() {});
                                          },
                                          child: Container(
                                            margin: EdgeInsets.symmetric(
                                                horizontal: 5, vertical: 5),
                                            padding: EdgeInsets.symmetric(
                                                vertical: kPaddingSmall),
                                            decoration: BoxDecoration(
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .surfaceContainerHighest,
                                              borderRadius: roundedRadiusBy5,
                                              border: Border.all(
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .outline
                                                    .withValues(alpha: 0.35),
                                                width: 1,
                                              ),
                                            ),
                                            child: Center(
                                                child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                LocaleText(
                                                  'Refresh',
                                                  style: TextStyle(
                                                      color: Theme.of(context)
                                                          .colorScheme
                                                          .onSurface,
                                                      fontWeight:
                                                          FontWeight.bold),
                                                ),
                                                const SizedBox(
                                                  width: 5,
                                                ),
                                                FaIcon(
                                                  FontAwesomeIcons.arrowsRotate,
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .onSurface,
                                                  size: 22,
                                                ),
                                              ],
                                            )),
                                          ),
                                        ),
                                      ),
                                      sizedBoxWidth10,
                                      selectedAppType != AppType.Waiter
                                          ? Expanded(
                                              child: InkWell(
                                                onTap: () async {
                                                  if (orderState.posOrderLines
                                                      .isNotEmpty) {
                                                    // Check if we need to show customer selection before payment
                                                    if (await _shouldShowCustomerSelectionBeforePayment()) {
                                                      final selectedCustomerData =
                                                          await _showCustomerSelectionDialog();
                                                      if (selectedCustomerData !=
                                                          null) {
                                                        selectedCustomerForNewOrder =
                                                            selectedCustomerData;
                                                        selectedCustomer =
                                                            Customer.fromJson(Map<
                                                                    String,
                                                                    dynamic>.from(
                                                                selectedCustomerData));
                                                        if (mounted) {
                                                          setState(() {
                                                            txtCustomer.text =
                                                                '${selectedCustomer!.firstname} ${selectedCustomer!.surname}'
                                                                    .trim();
                                                          });
                                                        }
                                                      } else {
                                                        // User cancelled, don't show payment panel
                                                        return null;
                                                      }
                                                    }

                                                    if (mounted) {
                                                      setState(() {
                                                        paymentVisible = true;
                                                      });
                                                      // Sync controller state
                                                      ref
                                                          .read(
                                                              posOrderStateNotifierProvider
                                                                  .notifier)
                                                          .setPaymentVisible(
                                                              true);
                                                      Navigator.pop(context);
                                                    }
                                                  } else {
                                                    showToast(
                                                        "Please select an item!");
                                                  }
                                                },
                                                child: Container(
                                                  margin: EdgeInsets.symmetric(
                                                      horizontal: 5,
                                                      vertical: 5),
                                                  padding: EdgeInsets.symmetric(
                                                      vertical: kPaddingSmall),
                                                  decoration: BoxDecoration(
                                                    color: kGreenColor,
                                                    borderRadius:
                                                        roundedRadiusBy5,
                                                  ),
                                                  child: Center(
                                                      child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    children: [
                                                      LocaleText(
                                                        'Pay',
                                                        style: TextStyle(
                                                            color: kWhiteColor,
                                                            fontWeight:
                                                                FontWeight
                                                                    .bold),
                                                      ),
                                                      const SizedBox(
                                                        width: 5,
                                                      ),
                                                      FaIcon(
                                                        FontAwesomeIcons
                                                            .cashRegister,
                                                        color: kWhiteColor,
                                                        size: 22,
                                                      ),
                                                    ],
                                                  )),
                                                ),
                                              ),
                                            )
                                          : const SizedBox.shrink(),
                                    ],
                                  );
                                },
                              )
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ))).then((value) => {});
  }

  isValidateOrder() {
    if (posOrderLines.isEmpty) {
      showErrorSnackBar(context, 'Please select order items and modifiers');
      return false;
    }
    return true;
  }

  saveInitialOrder() async {
    if (widget.order == null && orderId == null) {
      if (!await _guardCustomerNameBeforeInitialCreate()) return null;
      if (!mounted) return null;
      print("saving initial order");
      final resolvedSaleEmp = await resolveSaleEmployeeIdForNewOrder(context);
      if (!mounted) return null;
      if (salesmanPickerWasCancelled(resolvedSaleEmp)) return null;
      final saleEmployeeId =
          resolvedSaleEmp ?? signedUser?.employeeId ?? nullId;

      showLoadingProgress(context);
      orderId = await _orderRepository
          .createOrder(
              saleEmployeeId: saleEmployeeId,
              branchId: signedBranch!["branchId"],
              stationId: signedStation!["stationConfigId"],
              userId: signedUser!.userId!,
              customerId: selectedCustomer != null
                  ? selectedCustomer!.customerId
                  : nullId,
              note: _pendingCustomerNameAtNewOrder,
              orderType: widget.position != null ? 0 : orderTypeId,
              positionEntryId: widget.position != null
                  ? (widget.position!["positionEntry"]
                          ?["position_entry_id"] ??
                      nullId)
                  : nullId)
          .catchError((error) async {
        await LogService()
            .log('ERROR', 'Error creating order: ${error.toString()}');
        showError(error.toString(), context);
        return null;
      });
      if (orderId == null) {
        showErrorSnackBar(context, "creating_order_failed");
        Navigator.pop(context);
        return null;
      } else {
        lastOrderId = orderId;
        Navigator.pop(context);
        _clearCustomerNameAtNewOrderTemp();
      }

      // Update active tab with order info if multi-tabs enabled
      if (mounted && _enableMultiTabsOrder) {
        try {
          final tabsController = ref.read(orderTabsControllerProvider);
          final activeTab = tabsController.activeTab;
          if (activeTab != null && activeTab.orderId == null) {
            // Update the existing active tab with the new order info
            tabsController.updateActiveTabFromOrder(
              orderId: orderId!,
              orderNo: orderNo,
              label: orderNo != null ? '#$orderNo' : 'Nueva orden',
            );
          }
        } catch (e) {
          debugPrint('Error updating tab with order: $e');
        }
      }

      if (mounted) {
        setState(() {});
      }
    } else if (widget.order == null && widget.position != null) {
      if (!await _guardCustomerNameBeforeInitialCreate()) return null;
      if (!mounted) return null;
      print(
          "saving initial order from else if *************************************");
      final resolvedSaleEmp = await resolveSaleEmployeeIdForNewOrder(context);
      if (!mounted) return null;
      if (salesmanPickerWasCancelled(resolvedSaleEmp)) return null;
      final saleEmployeeId =
          resolvedSaleEmp ?? signedUser?.employeeId ?? nullId;

      showLoadingProgress(context);
      orderId = await _orderRepository
          .createOrder(
              saleEmployeeId: saleEmployeeId,
              branchId: signedBranch!["branchId"],
              stationId: signedStation != null
                  ? signedStation!["stationConfigId"]
                  : nullId,
              userId: signedUser!.userId!,
              customerId: selectedCustomer != null
                  ? selectedCustomer!.customerId
                  : nullId,
              orderType: widget.position != null ? 0 : orderTypeId,
              positionEntryId: widget.position != null
                  ? (widget.position!["positionEntry"]
                          ?["position_entry_id"] ??
                      nullId)
                  : nullId)
          .catchError((error) async {
        await LogService().log(
            'ERROR', 'Error creating order (else if): ${error.toString()}');
        showError(error.toString(), context);
        return null;
      });
      if (orderId == null) {
        showErrorSnackBar(context, "creating_order_failed");
        Navigator.pop(context);
        return null;
      } else {
        lastOrderId = orderId;
        Navigator.pop(context);
        await applyCustomerNameToOrderRemarksIfNeeded(orderId: orderId);
        _clearCustomerNameAtNewOrderTemp();
      }

      // Update active tab with order info if multi-tabs enabled
      if (mounted && _enableMultiTabsOrder) {
        try {
          final tabsController = ref.read(orderTabsControllerProvider);
          final activeTab = tabsController.activeTab;
          if (activeTab != null && activeTab.orderId == null) {
            // Update the existing active tab with the new order info
            tabsController.updateActiveTabFromOrder(
              orderId: orderId!,
              orderNo: orderNo,
              label: orderNo != null ? '#$orderNo' : 'Nueva orden',
            );
          }
        } catch (e) {
          debugPrint('Error updating tab with order: $e');
        }
      }

      if (mounted) {
        setState(() {});
      }
    } else {
      calculateTotalAndSubTotal();
    }
    // checkCustomerNameOnNewOrderParameter();
  }

  bool isValidatePayment() {
    if (selectedPaymentType == null) {
      showErrorSnackBar(context, "please select a payment type");
      return false;
    }
    if (totalOrder >
        double.parse(txtReceived.text.isEmpty ? "0" : txtReceived.text)) {
      isPartiallyPaid = true;
    }
    return true;
  }

  bool isValidateSinglePay() {
    if (txtReceived.text == "0" || txtReceived.text.isEmpty) {
      showErrorSnackBar(context, "please enter a valid value");
      return false;
    }
    if (selectedPaymentType == null) {
      showErrorSnackBar(context, "please select a payment type");
      return false;
    }
    return true;
  }

  holdOrder() async {
    // String orderId = const Uuid().v4();
    // await addOrder({
    //   "created_by": globalDataProvider
    //       .signedEmployee
    //       .employeeId,
    //   "order_id": orderId,
    //   "order_status_id": 17,
    //   "order_no": 1,
    //   // "is_open": 1,
    //   "branch_id":
    //       globalDataProvider.branch["branchId"],
    //   "total_order": subTotal + totalTax,
    //   "totalwithDisocunt": totalOrder,
    //   "discount": discount,
    //   "customer_id": selectedCustomer != null
    //       ? selectedCustomer!.customerId
    //       :nullId,
    //   "tax": totalTax,
    //   "order_date": DateTime.now().toString().substring(0, 10),
    //   "sale_employee_id": globalDataProvider
    //       .signedEmployee
    //       .employeeId,
    //   "position_entry_id": selectedTable != null
    //       ? selectedTable!["position_id"]
    //       :nullId,
    // });
    // for (OrderLine ol in posOrderLines) {
    //   ol.orderId = orderId;
    //   await addOrderLineToDb(ol, orderId, context);
    //   for (var modifier in ol.modifiers) {
    //     await addItemModifier(modifier["modifier_id"], ol.orderLineId, context);
    //   }
    // }
    // clearOrder();
  }

  // update order
  updateOrder() async {
    await updateDbOrder({
      // "updated_on":DateTime.now().toString().substring(0, 10),
      "created_by": globalDataProvider.signedEmployee.employeeId,
      "order_id": orderId,
      "order_no": lastOrder!["order_no"],
      "branch_id": globalDataProvider.branch["branchId"],
      "total_order": subTotal + totalTax,
      "totalwithDisocunt": totalOrder,
      "discount": discount,
      "customer_id":
          selectedCustomer != null ? selectedCustomer!.customerId : nullId,
      "tax": totalTax,
      "order_date": lastOrder!["order_date"],
      "sale_employee_id": globalDataProvider.signedEmployee.employeeId,
      "position_entry_id": selectedTable != null
          ? (selectedTable!["positionEntry"]?["position_entry_id"] ?? nullId)
          : nullId,
    });

    /// removing the orderLines:
    for (OrderLine ol in oldOrderLines) {
      for (var modifier in ol.modifiers) {
        await _orderRepository.removeOrderLine(
            modifier["order_lines_id"], "update", context);
      }
      await _orderRepository.removeOrderLine(ol.orderLineId, "Update", context);
    }

    /// adding orderLines:
    for (OrderLine ol in posOrderLines) {
      ol.orderId = orderId;
      ol.orderLineId = const Uuid().v4();
      await _orderRepository.saveOrderLine(ol);
      for (var modifier in ol.modifiers) {
        await _orderRepository.addModifier(
            modifier["purchase_product_id"], ol.orderLineId);
      }
    }
    clearOrder();
  }

  void calculateTotalAndSubTotal() {
    // Read current state from Riverpod
    final orderState = _getOrderState();

    // Use OrderCalculatorService to calculate totals
    final calculationResult = OrderCalculatorService.calculateOrderTotalsSimple(
      orderLines: orderState.posOrderLines,
      discount: orderState.discount,
    );

    // Update controller state with calculated totals
    ref.read(posOrderStateNotifierProvider.notifier).updateTotals(
          calculationResult.subTotal,
          calculationResult.totalTax,
          calculationResult.totalOrder,
        );

    // Update text controllers from calculated results
    txtTotalOrder.text = calculationResult.totalOrder.toString();
    txtDue.text = calculationResult.totalOrder.toString();
  }

  savePayment() async {
    Map<String, dynamic> pay = {
      "customer_id": selectedCustomer!.customerId,
      "payments_type_id": selectedPaymentType!["payment_type_id"] ?? nullId,
      // "cashTray",
      "payment_Value": double.parse(txtReceived.text.trim()),
      "Date": DateTime.now().toString().substring(0, 10),
      // "bank_account_id",
      // "account_number" ,
      // "checkNumber",
      // "credit_Card_Type",
      // "credit_CardNO",
      // "description",
      "totalWithTaxes": totalOrder + totalTax,
      "totalBeforeTaxes": totalOrder,
      "receivedAmount": double.parse(txtTotalPayed.text.trim()),
      "changes":
          double.parse(txtChange.text.isEmpty ? "0" : txtChange.text.trim()),
      "paid": isPayed ? true : false,
      "payment_status": isPayed
          ? 1
          : isPartiallyPaid
              ? 2
              : 0,
      // "account_id",
      // "contract_no",
      "is_confirmed": false,
      "status": 0,
      "created_company_id":
          defaultCompany != null ? defaultCompany!["companyName"] : ""
      // "card_account_type",
      // "deposite_date_payment",
      // "paymentOrders"
    };
    String? payId = await addPayment(pay, context);
    if (payId != null) {
      isPayed = true;
    }
  }

  clearOrder() {
    if (orderId != null) {
      if (widget.order == null) {
        // Fire-and-forget with error swallowed — kept for call-sites that
        // can't await (e.g. dispose). Prefer _cancelOrderOnServer() +
        // _clearOrderLocalState() for user-initiated cancel flows.
        _orderRepository.cancelOrder(orderId).catchError((e) {
          debugPrint('clearOrder cancelOrder error: $e');
          return null;
        });
        orderId = null;
      }
    }

    // Clear controller state - this is the single source of truth
    ref.read(posOrderStateNotifierProvider.notifier).clearPosOrderLines();
    ref.read(posOrderStateNotifierProvider.notifier).clearSelPaymentTypes();
    ref.read(posOrderStateNotifierProvider.notifier).clearSplitOrderLines();
    ref.read(posOrderStateNotifierProvider.notifier).clearSelectedSurcharges();
    ref.read(posOrderStateNotifierProvider.notifier).setDiscount(0.0);
    ref
        .read(posOrderStateNotifierProvider.notifier)
        .updateTotals(0.0, 0.0, 0.0);
    ref.read(posOrderStateNotifierProvider.notifier).setPaymentVisible(false);

    // Update text controllers and clear payment types (match desktop so finalize behaves the same)
    setState(() {
      selDate = getCurrentDate();
      discount = 0;
      selectedTable = null;
      selQuantity = 1;
      selectedSurcharges.clear();
      ref.read(selPaymentTypesProvider.notifier).clear();
      // Sync text controllers with cleared state
      txtTotalOrder.text = '0';
      txtDue.text = '0';
      txtDiscount.text = '0';
      txtTip.text = '0';
    });
  }

  /// Clear all local order state without touching the backend.
  /// Use this after [_cancelOrderOnServer] has already been awaited, so the
  /// local UI is reset independently of the API result.
  void _clearOrderLocalState() {
    orderId = null;
    ref.read(posOrderStateNotifierProvider.notifier).clearPosOrderLines();
    ref.read(posOrderStateNotifierProvider.notifier).clearSelPaymentTypes();
    ref.read(posOrderStateNotifierProvider.notifier).clearSplitOrderLines();
    ref.read(posOrderStateNotifierProvider.notifier).clearSelectedSurcharges();
    ref.read(posOrderStateNotifierProvider.notifier).setDiscount(0.0);
    ref.read(posOrderStateNotifierProvider.notifier).updateTotals(0.0, 0.0, 0.0);
    ref.read(posOrderStateNotifierProvider.notifier).setPaymentVisible(false);
    if (mounted) {
      setState(() {
        selDate = getCurrentDate();
        discount = 0;
        selectedTable = null;
        selQuantity = 1;
        selectedSurcharges.clear();
        ref.read(selPaymentTypesProvider.notifier).clear();
        txtTotalOrder.text = '0';
        txtDue.text = '0';
        txtDiscount.text = '0';
        txtTip.text = '0';
      });
    }
  }

  clearOrderFields() {
    // Clear via controller state
    ref.read(posOrderStateNotifierProvider.notifier).clearPosOrderLines();
    ref.read(posOrderStateNotifierProvider.notifier).clearSelPaymentTypes();
    ref.read(posOrderStateNotifierProvider.notifier).clearSplitOrderLines();
    ref.read(posOrderStateNotifierProvider.notifier).clearSelectedSurcharges();
    ref.read(posOrderStateNotifierProvider.notifier).setDiscount(0.0);
    ref
        .read(posOrderStateNotifierProvider.notifier)
        .updateTotals(0.0, 0.0, 0.0);
    ref.read(posOrderStateNotifierProvider.notifier).setPaymentVisible(false);

    // Update text controllers and other UI-only state
    setState(() {
      selDate = getCurrentDate();
      discount = 0;
      selectedTable = null;
      selQuantity = 1;
      selectedSurcharges.clear();
    });
  }

  @override
  void dispose() {
    _addOrderLineQueue.clear();
    _deferAddOrderLineQueueDrainForModifier = false;

    // Cancel timers
    _searchDebounce?.cancel();
    _searchRefocusTimer?.cancel();

    // Dispose TextEditingControllers
    txtSearch.dispose();
    txtCustomer.dispose();
    txtTax.dispose();
    txtCustomQtyAmount.dispose();
    txtTotalOrder.dispose();
    txtReceived.dispose();
    txtDue.dispose();
    txtChange.dispose();

    _searchRefocusTimer?.cancel();
    txtGuestNo.dispose();
    txtTip.dispose();
    txtDiscount.dispose();
    txtTotalPayed.dispose();
    txtPassword.dispose();
    txtPosAdminUsername.dispose();
    txtReason.dispose();
    txtRequireQuantity.dispose();
    txtRequirePrice.dispose();
    txtKeyboardInput.dispose();
    txtBarcode.dispose();
    focusBarCode.removeListener(_handleFocusBarCodeChange);
    focusBarCode.dispose();
    txtCustomerName.dispose();
    txtCustomerPhone.dispose();
    txtCustomerEmail.dispose();

    // Dispose ScrollControllers
    scrollController.dispose();
    categoryScrollController.dispose();
    orderLinesScrollController.dispose();
    matrixDataGridController.dispose();

    super.dispose();
  }

  /// App bar: opens the same product picker as the old search field.
  void _showMobileProductSearchPopup() {
    final isDragDropEnabled = getLocalAdministrationByName(
            dragAndDropProductKey)?["administrationValue"] ==
        "true";
    ProductSearchPopup.show(
      context,
      products: helpingItems,
      initialQuery: txtSearch.text,
      onProductSelected: (product) {
        settleOrderLine(product, fromDrag: true);
        Future.delayed(const Duration(milliseconds: 100), () {
          if (mounted && _isPageActive()) {
            focusBarCode.requestFocus();
          }
        });
      },
      onShowProductInfo: (item) {
        showProductInfoDialog(
          context,
          Map<String, dynamic>.from(item),
          appType: selectedAppType,
        );
      },
      appType: selectedAppType,
      isDragDropEnabled: isDragDropEnabled,
    );
  }

  Future<void> _handleAppBarBarcodeSubmitted(String raw) async {
    final val = raw.trim();
    if (val.isEmpty) return;

    final BarcodeClassifier classifier = BarcodeClassifier();
    final BarcodeScanResult result = classifier.classify(val);

    if (result.type == BarcodeType.none) {
      final code = val;
      Map item = posItems.firstWhere(
        (element) =>
            (element["barcode"]?.toString().trim() ?? "") == code ||
            (element["upc_sku"]?.toString().trim() ?? "") == code,
        orElse: () => <String, dynamic>{},
      );
      if (item.isEmpty) {
        item = items.firstWhere(
          (element) =>
              (element["barcode"]?.toString().trim() ?? "") == code ||
              (element["upc_sku"]?.toString().trim() ?? "") == code,
          orElse: () => <String, dynamic>{},
        );
      }
      if (item.isNotEmpty) {
        await settleOrderLine(Product.fromJson(item));
      } else {
        showError("Item not found", context);
      }
      txtBarcode.text = code;
      txtBarcode.selection = TextSelection(
        baseOffset: 0,
        extentOffset: txtBarcode.text.length,
      );
      focusBarCode.requestFocus();
      return;
    }

    if (result.type == BarcodeType.scale) {
      final ScaleBarcodeResult scaleResult = result as ScaleBarcodeResult;
      final String plu = scaleResult.plu;
      final double value = scaleResult.value;

      Map? matchedItem = posItems.firstWhere(
        (element) =>
            (element["plu"]?.toString() ?? '') == plu ||
            (element["item_plu"]?.toString() ?? '') == plu,
        orElse: () => null,
      );

      if (matchedItem != null) {
        final Product product = Product.fromJson(matchedItem);
        if (scaleResult.valueType == ScaleValueType.weight) {
          selQuantity = value;
        } else {
          selQuantity = 1;
          product.price = value;
        }
        await settleOrderLine(product);
      } else {
        showError("Scale item not found for PLU $plu", context);
      }
      focusBarCode.requestFocus();
      return;
    }

    final ProductBarcodeResult productResult = result as ProductBarcodeResult;
    final scanned = productResult.code.trim();
    Map item = posItems.firstWhere(
      (element) =>
          (element["barcode"]?.toString().trim() ?? "") == scanned ||
          (element["upc_sku"]?.toString().trim() ?? "") == scanned,
      orElse: () => <String, dynamic>{},
    );
    if (item.isEmpty) {
      item = items.firstWhere(
        (element) =>
            (element["barcode"]?.toString().trim() ?? "") == scanned ||
            (element["upc_sku"]?.toString().trim() ?? "") == scanned,
        orElse: () => <String, dynamic>{},
      );
    }
    if (item.isNotEmpty) {
      await settleOrderLine(Product.fromJson(item));
    } else {
      showError("Item not found", context);
    }
    txtBarcode.text = scanned;
    txtBarcode.selection = TextSelection(
      baseOffset: 0,
      extentOffset: txtBarcode.text.length,
    );
    focusBarCode.requestFocus();
  }

  Future<void> _onAppBarInfoButtonTap() async {
    final barcodeText = txtBarcode.text.trim();
    if (barcodeText.isEmpty) {
      final selectedLine = ref.read(selectedOrderLineProvider);
      final selectedItemId = selectedLine?.itemId;
      final hasItemId =
          selectedItemId != null && selectedItemId.toString().trim().isNotEmpty;
      if (hasItemId) {
        Map item = posItems.firstWhere(
          (element) =>
              element["item_id"] == selectedItemId ||
              element["id"] == selectedItemId,
          orElse: () => <String, dynamic>{},
        );
        if (item.isEmpty) {
          item = items.firstWhere(
            (element) =>
                element["item_id"] == selectedItemId ||
                element["id"] == selectedItemId,
            orElse: () => <String, dynamic>{},
          );
        }
        if (item.isNotEmpty) {
          showProductInfoDialog(
            context,
            Map<String, dynamic>.from(item),
            appType: selectedAppType,
          );
        } else {
          showError(
            '${Locales.string(context, "item_not_found")}. ${Locales.string(context, "please_enter_a_barcode_or_select_order_line")}',
            context,
          );
        }
      }
      _toggleInfoMode();
      return;
    }

    Map item = posItems.firstWhere(
      (element) => element["barcode"] == barcodeText,
      orElse: () => <String, dynamic>{},
    );
    if (item.isEmpty) {
      item = items.firstWhere(
        (element) => element["barcode"] == barcodeText,
        orElse: () => <String, dynamic>{},
      );
    }
    if (item.isNotEmpty) {
      showProductInfoDialog(
        context,
        Map<String, dynamic>.from(item),
        appType: selectedAppType,
      );
    } else {
      showError(
        '${Locales.string(context, "item_not_found")}. ${Locales.string(context, "please_scan_or_enter_a_valid_barcode")}',
        context,
      );
    }
    _toggleInfoMode();
  }

  static const double _kAppBarIconButtonExtent = 48.0;

  Widget _buildAppBarIconButton({
    required BuildContext context,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
    String? tooltip,

    /// When true (barcode row), fill the height of the sibling [TextFormField].
    bool stretchToParentHeight = false,
  }) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final appBarTheme = theme.appBarTheme;
    // App bar uses primary background; do not use [onSurface] here (wrong contrast).
    final Color fg = appBarTheme.iconTheme?.color ??
        appBarTheme.foregroundColor ??
        scheme.onPrimary;
    final bg = fg.withValues(alpha: selected ? 0.32 : 0.22);
    final borderColor = fg.withValues(alpha: 0.55);

    final iconWidget =
        Icon(icon, color: fg, size: stretchToParentHeight ? 24 : 22);

    return Tooltip(
      message: tooltip ?? '',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: roundedRadiusBy5,
          border: Border.all(color: borderColor, width: 1),
        ),
        child: Material(
          color: kTransparentColor,
          borderRadius: roundedRadiusBy5,
          child: InkWell(
            onTap: onTap,
            borderRadius: roundedRadiusBy5,
            splashColor: fg.withValues(alpha: 0.2),
            highlightColor: fg.withValues(alpha: 0.12),
            child: stretchToParentHeight
                ? SizedBox.expand(
                    child: Center(child: iconWidget),
                  )
                : SizedBox(
                    width: _kAppBarIconButtonExtent,
                    height: _kAppBarIconButtonExtent,
                    child: Center(child: iconWidget),
                  ),
          ),
        ),
      ),
    );
  }

  void _toggleInfoMode() {
    setState(() {
      _infoModeEnabled = !_infoModeEnabled;
    });
  }

  // Helper function to handle remove order line with success/error handling
  Future<void> handleRemoveOrderLine(OrderLine orderLine, String reason) async {
    try {
      final result = await _orderRepository.removeOrderLine(
          orderLine.orderLineId, reason, context);

      if (result['isSuccessful'] == true) {
        // Remove via controller state
        ref
            .read(posOrderStateNotifierProvider.notifier)
            .removeOrderLineFromAll(orderLine);

        // Also remove from local state (will be synced from controller)
        posOrderLines.remove(orderLine);

        // Remove from splitList if it exists
        // Try to remove from all split lists to be safe
        for (var key in splitLists.keys) {
          splitLists[key]?.remove(orderLine);
        }

        // Update state
        calculateTotalAndSubTotal();
        orderLineGlobalKey.currentState?.setState(() {});

        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              Locales.string(context, 'order_line_removed_successfully'),
            ),
            backgroundColor: kGreenColor,
            duration: Duration(seconds: 2),
          ),
        );

        // Update orderlines bottom sheet if it exists
        if (orderLineGlobalKey.currentState != null) {
          orderLineGlobalKey.currentState!.setState(() {});
        }
      } else {
        // Show error message
        final errorMsg = result['message'] ?? 'Failed to remove order line';
        await LogService().log('ERROR', 'Remove order line failed: $errorMsg',
            stackTrace:
                'OrderLineId: ${orderLine.orderLineId}, Reason: $reason');
        showErrorSnackBar(context, errorMsg);
      }
    } catch (e, stackTrace) {
      // Handle API error
      await LogService().log(
          'ERROR', 'Error removing order line: ${e.toString()}',
          stackTrace: stackTrace.toString());
      showErrorSnackBar(context, 'Error removing order line: ${e.toString()}');
    }
  }

  List selectedModifiers = [];
  int orderTypeId = selectedAppType == AppType.Retail
      ? OrderType.Retail.index
      : selectedAppType == AppType.Restaurant
          ? OrderType.Restaurant.index
          : 0;
  OrderLine? selectedOrderLine;
  var txtPassword = TextEditingController();
  var txtPosAdminUsername = TextEditingController();
  var txtReason = TextEditingController();
  var txtRequireQuantity = TextEditingController();
  var txtRequirePrice = TextEditingController();
  var txtKeyboardInput = TextEditingController();

  bool isAddingOrderLine = false;
  final GlobalKey orderLineGlobalKey = GlobalKey();
  int selectedGuestIndex = 0;

  int selectedOrderLineIndex = 0;

  var txtCustomerName = TextEditingController();
  var txtCustomerPhone = TextEditingController();
  var txtCustomerEmail = TextEditingController();

  void buildCategoryTree() {
    categoryTree.clear();
    for (var cat in allCategories) {
      final parentId = cat.parentCategoryId;
      categoryTree.putIfAbsent(parentId ?? nullId, () => []).add(cat);
    }
  }

  List<ItemCategory> get currentLevel {
    final parentId = stack.isEmpty ? nullId : stack.last;
    return categoryTree[parentId] ?? [];
  }

  Widget _buildCategoryLevelGrid() {
    if (currentLevel.isEmpty) {
      return Center(
        child: Text(
          "No categories",
          style: TextStyle(
            color: isDarkMode
                ? kWhiteColor.withValues(alpha: 0.70)
                : kBlackColor.withValues(alpha: 0.54),
            fontSize: 14,
          ),
        ),
      );
    }
    return GridView.builder(
      padding: EdgeInsets.zero,
      shrinkWrap: true,
      itemCount: currentLevel.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 1,
        childAspectRatio: 0.85,
        crossAxisSpacing: 6,
        mainAxisSpacing: 6,
      ),
      itemBuilder: (context, index) {
        final category = currentLevel[index];
        final id = category.categoryId;
        final hasChildren = id != null && categoryTree.containsKey(id);
        return GestureDetector(
          onTap: () {
            if (hasChildren) {
              setState(() => stack.add(id));
            } else {
              setState(() => filterItems(category.categoryId));
            }
          },
          child: PosCategoryCard(
            category: category,
            horizontal: _showProductsAndCategoriesHorizontal,
          ),
        );
      },
    );
  }

  void filterItems(categoryId) {
    posItems = helpingItems;
    posItems = posItems
        .where((item) => item["menu_category_id"] == categoryId)
        .toList();
    if (posItems.isEmpty) {
      setState(() {
        posItems = helpingItems;
      });
    }
    setState(() {
      productsVisible = true;
    });
  }

  Widget _buildCategoryImage(String imageBase64, double width) {
    Uint8List? imgBytes;
    try {
      final cleaned =
          imageBase64.contains(',') ? imageBase64.split(',').last : imageBase64;
      if (cleaned.isNotEmpty) {
        imgBytes = base64Decode(cleaned);
      }
    } catch (e) {
      // Invalid base64 data, return placeholder
      return _buildCategoryPlaceholder(width);
    }

    if (imgBytes == null || imgBytes.isEmpty) {
      return _buildCategoryPlaceholder(width);
    }

    return Image.memory(
      imgBytes,
      width: width,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) =>
          _buildCategoryPlaceholder(width),
    );
  }

  Widget _buildCategoryPlaceholder(double width) {
    return Container(
      width: width,
      decoration: BoxDecoration(
        color: kGreyColor.withValues(alpha: 0.2),
        borderRadius: roundedRadiusBy5,
      ),
      child: Icon(
        Icons.category,
        color: kGreyColor.withValues(alpha: 0.4),
        size: width * 0.5,
      ),
    );
  }

  Widget buildCategoryItem(
      {required ItemCategory category,
      Color? textColor,
      Color? backgroundColor}) {
    List<ItemCategory> children = getCategoryChildren(category);
    return ExpansionTile(
      showTrailingIcon: false,
      tilePadding: EdgeInsets.zero,
      onExpansionChanged: (value) {
        selectedCategory = category;
        if (value) {
          filterItems(category.categoryId);
        }
      },
      childrenPadding: EdgeInsets.only(left: 10),
      collapsedShape: RoundedRectangleBorder(
        borderRadius: roundedRadiusBy5,
      ),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          category.image != null && category.image!.isNotEmpty
              ? Material(
                  shape: RoundedRectangleBorder(
                    borderRadius: roundedRadiusBy5,
                  ),
                  child: ClipRRect(
                    borderRadius: roundedRadiusBy5,
                    child: _buildCategoryImage(
                      category.image!,
                      getWidth(context) < 600
                          ? getWidth(context) / 5
                          : getWidth(context) / 10,
                    ),
                  ),
                )
              : Container(),
        ],
      ),
      subtitle: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
              child: Center(
                  child: Text(
            category.categoryName!,
            textAlign: TextAlign.center,
            style: textNormalStyle.copyWith(
                color: textColor ?? kTextColor,
                fontSize: 12,
                fontWeight: FontWeight.w400),
          ))),
        ],
      ),
      children: children.isNotEmpty
          ? children
              .map((category) => Container(
                  child: buildCategoryItem(
                      category: category,
                      textColor: Theme.of(context).colorScheme.onSurface,
                      backgroundColor: Theme.of(context)
                          .colorScheme
                          .surfaceContainerHighest)))
              .toList()
          : List.empty(),
      // Show nested list if there are children
      trailing: const SizedBox.shrink(),
    );
  }

  Widget showProductNoteDialog(String note, String name) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: roundedRadiusBy5,
      ),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(name),
        ],
      ),
      content: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                note,
                style: textNormalWhiteStyle.copyWith(color: kTextColor),
              )
            ],
          )
        ],
      ),
      actions: <Widget>[
        Padding(
          padding: EdgeInsets.only(left: 20.0, right: 20, bottom: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: CustomButton(
                  padding: 10,
                  style: CustomButtonStyle.neutral,
                  widget: LocaleText(
                    'Ok',
                    style: textNormalWhiteStyle.copyWith(
                        color: Theme.of(context).colorScheme.onSurface),
                  ),
                  onTap: () async {
                    Navigator.pop(context);
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  List<ItemCategory> getCategoryChildren(ItemCategory parentCategory) {
    return allCategories
        .where((category) =>
            category.parentCategoryId == parentCategory.categoryId &&
            category.categoryId != parentCategory.categoryId)
        .toList();
  }

  void deleteSelPayment(int index) {
    double totalPayed =
        double.parse(txtTotalPayed.text.isEmpty ? "0" : txtTotalPayed.text);
    double deletedValue = selPaymentTypes[index]["amount"];
    double total = totalPayed - deletedValue;
    txtTotalPayed.text = total.toString();
    txtDue.text =
        (totalOrder - total) > 0 ? (totalOrder - total).toString() : "0";
    double change = totalOrder - total;
    if (change < 0) {
      txtChange.text = change.toString();
    } else {
      txtChange.text = "0";
    }
    // Use controller state notifier (replaces old PosOrderState)
    ref
        .read(posOrderStateNotifierProvider.notifier)
        .removeSelPaymentType(selPaymentTypes[index]);
    selPaymentIndexes.remove(index);
    if (selPaymentTypes.isEmpty) {
      selectedPaymentType = null;
      selectedPaymentIndex = null;
      txtReceived.clear();
      txtDue.clear();
      txtChange.clear();
      txtTotalPayed.clear();
    }
  }

  void clearPayment() {
    selectedPaymentType = null;
    selectedPaymentIndex = null;
    txtReceived.clear();
    txtDue.clear();
    txtChange.clear();
    txtTotalPayed.clear();
  }

  void calculatePayment() async {
    if (selectedPaymentIndex != null) {
      double received =
          double.parse(txtReceived.text.isEmpty ? "0" : txtReceived.text);
      double totalPayed =
          double.parse(txtTotalPayed.text.isEmpty ? "0" : txtTotalPayed.text);
      double total = (received + totalPayed);
      txtTotalPayed.text = total.toString();
      txtDue.text =
          (totalOrder - total) > 0 ? (totalOrder - total).toString() : "0";
      double change = totalOrder - total;
      if (change < 0) {
        txtChange.text = change.toString();
      }
      setState(() {});
      if (total >= totalOrder) {
        showLoadingProgress(context);
        if (isUpdating) {
          // await updateOrder();
        } else {
          if (isValidatePayment()) {
            await savePayment();
            showAlert(context, 'Payment saved successfully');
          }
        }
        Navigator.pop(context);
        if (selectedTable != null) {
          Navigator.pop(context);
          Navigator.pop(context);
        }
      }
    }
  }

  Future login() async {
    bool canLogin =
        await loginUser(signedUser!.username!, txtPassword.text.trim());
    return canLogin;
  }

  /// Centralized payment settlement function
  /// For PaymentPanel: printing is handled in the panel based on POSShowSummaryForm
  /// For fast payments: always print since order is finished
  Future<void> settlePayment({bool shouldPrint = true}) async {
    final validOrderId = orderId ?? nullId;

    try {
      // Handle printing - for fast payments, call print receipt after payment saved, then clear
      // For PaymentPanel, printing is handled in the panel itself
      if (shouldPrint && validOrderId != nullId) {
        try {
          // NOTE: Temporarily disabled per request (receipt API not working).
          // Only the `printReceipt` API call is disabled; order settlement must continue normally.
          //
          // TODO: Re-enable once backend `printReceipt` is fixed.
          // final pdfResult = await printReceipt(validOrderId);
          // if (mounted && pdfResult != null && pdfResult.toString().isNotEmpty) {
          //   await printInvoiceReceipt(pdfResult, context);
          // }
        } catch (e) {
          print("Print receipt error: $e");
          // Continue with settlement even if printing fails
        }
      }

      if (mounted) showAlert(context, "Order payed successfully");
      orderId = null;
      clearOrder();
      if (!mounted) return;
      await _closeActiveTabAfterPayment();
      if (!mounted) return;

      // 1) Dine-in opened from the tables floor: always return to that existing
      //    tables screen instead of pushing a new one. This takes precedence
      //    over the clock-out flag below so a dine-in sale never logs the user
      //    out — they land back on the floor, ready for the next table.
      if (widget.position != null) {
        Navigator.pop(context, true);
        return;
      }

      // 2) Explicit admin choice to clock-out/lock after every (non-dine-in) sale.
      if (getLocalAdministrationByName(
              checkoutAfterSaleKey)?["administrationValue"] ==
          "true") {
        Navigator.pushAndRemoveUntil(
            context,
            CupertinoPageRoute(builder: (_) => TimeClockScreen()),
            (route) => false);
        return;
      }

      // 3) Return to entry screen after sale if enabled by admin.
      if (getLocalAdministrationByName(
              backToEntryScreenAfterSaleKey)?["administrationValue"] ==
          "true") {
        Navigator.pop(context);
        return;
      }

      // 4) Return to the screen matching the order's type.
      //    _redirectToOrderTypeScreen always redirects (Delivery, PickUp, DineIn,
      //    Restaurant → type screens; everything else → Current Orders).
      _redirectToOrderTypeScreen();
    } catch (e, st) {
      debugPrint('settlePayment error: $e');
      debugPrint('stack: $st');
      // Always clear order and hide payment so mobile UI matches desktop finalize
      orderId = null;
      clearOrder();
      if (mounted) {
        await _closeActiveTabAfterPayment();
        saveInitialOrder();
      }
    }
  }

  /// Helper function to handle fast payment buttons
  Future<void> _handleFastPayment(
    Future<dynamic> Function() paymentFunction,
    VoidCallback setLoadingState,
    VoidCallback clearLoadingState,
  ) async {
    setLoadingState();
    try {
      final body = await paymentFunction().catchError((err) async {
        await LogService().log('ERROR',
            'Payment function error: ${err.message ?? err.toString()}');
        clearLoadingState();
        showError(err.message, context);
        return null;
      });

      clearLoadingState();

      if (body == null) return;

      // Check if payment was successful
      // addFullPaymentCash and addFullPaymentCreditCard return Map with isSuccessful
      // addFullPaymentOnCustomerAccount returns int (status code) - 200 means success
      final isSuccessful = body is Map
          ? (body["isSuccessful"] == true ||
              body["isSuccessful"] == "true" ||
              body["isSuccessful"] == 1)
          : body is int && (body == 200 || body >= 200 && body < 300);

      if (isSuccessful) {
        // Settle payment with printing
        await settlePayment(shouldPrint: true);
      } else {
        final message = body is Map
            ? (body["message"]?.toString() ?? "Payment failed")
            : "Payment failed";
        showError(message, context);
      }
    } catch (e, stackTrace) {
      await LogService().log(
          'ERROR', 'Error in _handleFastPayment: ${e.toString()}',
          stackTrace: stackTrace.toString());
      clearLoadingState();
      showError(e.toString(), context);
    }
  }

  // Helper method to build compact action buttons for mobile
}

class _PrintPreReceiptButton extends StatefulWidget {
  const _PrintPreReceiptButton({required this.onPrint});

  final Future<void> Function() onPrint;

  @override
  State<_PrintPreReceiptButton> createState() => _PrintPreReceiptButtonState();
}

class _PrintPreReceiptButtonState extends State<_PrintPreReceiptButton> {
  bool _isPrinting = false;

  Future<void> _handleTap() async {
    if (_isPrinting) return;
    setState(() => _isPrinting = true);
    try {
      await widget.onPrint();
    } finally {
      if (mounted) {
        setState(() => _isPrinting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return CustomButton(
      style: CustomButtonStyle.neutral,
      color: kTransparentColor,
      borderColor: Theme.of(context).colorScheme.outline,
      padding: 0,
      onTap: _handleTap,
      widget: _isPrinting
          ? const Center(
              child: SizedBox(
                width: 16,
                height: 16,
                child: CupertinoActivityIndicator(),
              ),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Print",
                  textAlign: TextAlign.center,
                  style: textNormalStyle.copyWith(
                    fontSize: textSmallStyle.fontSize,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  "Pre-Receipt",
                  textAlign: TextAlign.center,
                  style: textNormalStyle.copyWith(
                    fontSize: textSmallStyle.fontSize,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
    );
  }
}
