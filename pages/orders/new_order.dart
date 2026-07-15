// ignore_for_file: use_build_context_synchronously
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart' as myProvider;
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/models/category.dart';
import 'package:resturantpos/models/customer.dart';
import 'package:resturantpos/pages/auth/customer_info.dart';
import 'package:resturantpos/pages/management/customer%20management/select_customer.dart';
import 'package:resturantpos/pages/orders/orders.dart';
import 'package:resturantpos/pages/orders/current_orders.dart';
import 'package:resturantpos/pages/orders/payments/pos_payment_panel.dart';
import 'package:resturantpos/pages/orders/payments/production_payment_panel.dart';
import 'package:resturantpos/pages/restaurant/restaurant_tables.dart';
import 'package:resturantpos/pages/restaurant/select_table.dart';
import 'package:resturantpos/pages/restaurant/ui/table_dialogs.dart';
import 'package:resturantpos/pages/users%20and%20employees/time_clock.dart';
import 'package:resturantpos/services/api_services.dart';
import 'package:resturantpos/services/log_service.dart';
import 'package:resturantpos/services/order/order_calculator_service.dart';
import 'package:resturantpos/repositories/orders/order_repository.dart';
import 'package:resturantpos/utils.dart';
import 'package:resturantpos/utils/print_to_kitchen_helpers.dart';
import 'package:resturantpos/widgets/components/product_search_popup.dart';
import 'package:resturantpos/widgets/components/number_of_guests_dialog.dart';
import 'package:resturantpos/widgets/components/customer_name_at_new_order_dialog.dart';
import 'package:resturantpos/widgets/components/drag_drop_barrier.dart';
import 'package:resturantpos/pages/orders/split_order.dart';
import 'package:resturantpos/widgets/components/combo_list_group_dialog.dart';
import 'package:resturantpos/widgets/components/order%20components/modifier_drag_zone.dart';
import 'package:resturantpos/controllers/combos/combo_list_groups_provider.dart';
import 'package:resturantpos/widgets/components/promotions/promotion_popup_component.dart';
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
import '../../controllers/promotions/promotions_provider.dart';
import '../../controllers/order/orderline_ui_providers.dart';
import '../../controllers/order/order_line_controller.dart';
import '../../controllers/order/pos_order_state_notifier.dart';
import '../../controllers/order/multi_order_state_notifier.dart';
import '../../controllers/order/order_tabs_controller.dart';
import '../../controllers/items/item_providers.dart';
import '../../models/order_tab.dart';
import '../../data/product_data_source.dart';
import '../../global/global_data.dart';
import '../../global/global_functions.dart';
import '../../global/salesman_selection.dart';
import '../../models/item.dart';
import '../../models/order_line.dart';
import '../../models/user.dart';
import '../../widgets/components/general/custom_back_button.dart';
import '../../widgets/components/global_components.dart';
import '../../widgets/components/product_info_dialog.dart';
import '../../widgets/components/generic_product_dialog.dart';
import '../../widgets/components/order components/catetory_list.dart';
import '../../widgets/components/order components/order_controls_bar.dart';
import '../../widgets/components/order components/order_tabs_bar.dart';
import '../../widgets/components/order components/reusable_order_line_component.dart';
import '../../widgets/components/order components/drag_payloads.dart';
import '../../widgets/components/order components/drag_drop_widgets.dart';
import '../../widgets/components/order components/modifier_drag_zone.dart';
import '../../widgets/components/order components/order_line_delay_selector.dart';
import '../../widgets/components/order components/order_line_ingredients_selector.dart';
import '../../widgets/components/pos_item_card.dart';
import '../../widgets/components/pos_category_card.dart';
import '../../utils/order_helpers.dart';
import '../../utils/product_modifiers_helpers.dart';
import '../../widgets/custom_cupertino_dialog.dart';
import '../../widgets/restaurant/tables_and_zones_browser.dart';
import '../../widgets/simple_cupertino_dialog.dart';
import '../../widgets/single_button_alert_cupertino_ok_dialog.dart';
import '../../widgets/reusable_input.dart';
import '../printing page/pdf_api.dart';
import '../users and employees/change_user.dart';
import "package:pdf/widgets.dart" as pw;
import 'package:printing/printing.dart';
import 'package:resturantpos/barcode_engine/barcode_engine.dart';

import 'components/matrix_component.dart';

/// Queued add request when user taps products faster than addOrderLine completes.
class _PendingAddOrderLine {
  final Product item;
  final double? quantityOverride;
  final Map<String, dynamic>? forcedMatrix;
  final bool skipMatrixDialog;
  _PendingAddOrderLine(this.item,
      {this.quantityOverride, this.forcedMatrix, this.skipMatrixDialog = false});
}

class NewOrderScreen extends ConsumerStatefulWidget {
  const NewOrderScreen(
      {this.position,
      this.order,
      this.payFromDineIn,
      this.orderStatusId,
      this.isPickUp,
      this.isDelivery,
      this.customerNameStepCompleted = false});

  final Map? position;
  final Map? order;
  final bool? payFromDineIn;
  final int? orderStatusId;
  final bool? isPickUp;
  final bool? isDelivery;

  /// True when [CustomerInfoPage] was already shown (e.g. from home / current orders).
  final bool customerNameStepCompleted;

  @override
  _NewOrderScreenState createState() => _NewOrderScreenState();
}

class _NewOrderScreenState extends ConsumerState<NewOrderScreen> {
  int offset = 0;
  List posItems = [];
  List helpingItems = [];
  int? selectedIndex;
  double selQuantity = 1;
  Timer? _searchDebounce;
  Timer? _barcodeRefocusTimer;
  bool _isLoadingOrder =
      false; // Flag to prevent auto-refocus during order loading
  String? _pendingCustomerNameAtNewOrder;
  final focusSearch = FocusNode(); // FocusNode for search field
  final scrollController = ScrollController();
  final combosScrollController = ScrollController();
  final categoryScrollController = ScrollController();
  final orderLinesScrollController = ScrollController();
  final List<int> qtyAmounts = [0, 1, 2, 3, 4, 6, 7, 8, 9, 10, 11];
  TextEditingController txtTax = TextEditingController(text: "0");
  late TextEditingController txtDescription;
  late String selDate;
  int tip = 0;
  var txtSearch = TextEditingController();
  var txtCustomer = TextEditingController();
  var txtCustomQtyAmount = TextEditingController();
  double selectedCashCard = 0.0;
  final txtTotalOrder = TextEditingController();
  final txtReceived = TextEditingController(text: "0");
  final txtDue = TextEditingController();
  final txtChange = TextEditingController(text: "0");
  double? _orderPanelWidth;

  // Global toggle for "info" mode (i button)
  bool _infoModeEnabled = false;

  Map? lastOrder;
  Map? selectedTable;
  Map<String, dynamic>? _activeModifierItem;
  List _activeItemModifiers = [];
  bool _tableTabInitialized = false;
  List<ItemCategory> allCategories = [];
  var oldOrderLines = [];
  var txtGuestNo = TextEditingController(text: numberOfGuests.toString());
  List<ItemCategory> parentCategories = [];
  // Order-type segmented toggle: 0 Dine in, 1 Pick up, 2 Delivery, 3 Retail.
  List<bool> toggleValues = List.generate(4, (_) => false);
  // Set when the user taps Pay without choosing an order type; drives the red
  // error border on the Dine in / Pick up / Delivery / Retail selector.
  bool _orderTypeError = false;
  List<bool> numPadToggleValues = List.generate(3, (_) => false);
  List posPaymentTypes = [];
  List posCurrencyTypes = [];
  Map? selectedPaymentType;
  int? selectedPaymentIndex;
  double currencyValue = 0.0;
  bool isPayed = false;
  bool isPartiallyPaid = false;
  var txtTotalPayed = TextEditingController(text: "0");
  bool noRetailCustomerSale = false;

  String tipPercentage = "";
  var txtTip = TextEditingController(text: "0");
  var txtDiscount = TextEditingController(text: "0");

  var isProductDragging = false;
  var isTipPercentage = false;
  var isDiscountPercentage = false;
  double totalTip = 0;
  bool productsVisible = false;
  bool modifiersVisible = false;

  /// True while an inline product search is showing results in the main content
  /// area (replaces the old full-screen ProductSearchPopup).
  bool _isProductSearchActive = false;

  /// Snapshot of [posItems] taken when an inline search starts, so clearing the
  /// search restores whatever was shown before (a category's products, etc.).
  List? _preSearchPosItems;

  /// After user starts dragging from inline modifier zone; Done is on the selected order line card.
  bool _modifierDragSessionActive = false;
  List<ItemCategory> helpingCategories = [];
  String printedToKitchenDate = '';
  ItemCategory? selectedCategory;
  ScrollController dataGridController = ScrollController();
  ScrollController matrixDataGridController = ScrollController();
  DataGridController sfController = DataGridController();
  bool showKeyboard = false;
  var txtBarcode = TextEditingController();
  var txtKeyboardInput = TextEditingController();
  OrderLine? selectedOrderLine;
  int selectedOrderLineIndex = 0;
  bool isPrintLoading = false;
  User? signedUser;
  Map? signedBranch;
  int orderTypeId = selectedAppType == AppType.Retail
      ? 7
      : selectedAppType == AppType.Restaurant
          ? 9
          : 0;
  late GlobalData globalDataProvider;
  final OrderRepository _orderRepository = OrderRepository();

  /// Pending order line saves (temp id -> completer). Used for optimistic add: show modifier dialog immediately while save runs in background.
  final Map<String, Completer<String?>> _pendingOrderLineSaves = {};

  /// Queue for addOrderLine when user taps products faster than saves complete; process one after another.
  final List<_PendingAddOrderLine> _addOrderLineQueue = [];

  /// When true, [addOrderLine]'s `finally` skips draining the queue until modifier
  /// UI finishes (dialog dismiss or inline [ModifierDragZone] hidden).
  bool _deferAddOrderLineQueueDrainForModifier = false;

  /// Shows a brief loading indicator in the content area while an add is taking
  /// longer than [_addingOverlayDelay] (e.g. first item of a new order needs the
  /// backend to create the order). Avoids a frozen-looking UI with no feedback.
  bool _isAddingOrderLineOverlay = false;
  Timer? _addingOverlayTimer;
  static const Duration _addingOverlayDelay = Duration(milliseconds: 300);

  // Administration flag: whether to show & calculate modifier prices
  bool get _showModifiersWithPrice =>
      getLocalAdministrationByName(showModifiersWithPriceKey)?['value'] ==
      'true';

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

  // Inline modifiers render in the product-grid area for BOTH modes:
  // drag-and-drop (drag tiles onto the order line) and tap-select (tap tiles).
  bool get _showInlineModifiers =>
      _activeModifierItem != null && _activeItemModifiers.isNotEmpty;

  bool get _showProductsAndCategoriesHorizontal =>
      getLocalAdministrationByName(showProductsAndCategoriesHorizontalKey)?[
              "administrationValue"] ==
          "true";

  /// True when the main (center) panel shows the category grid/tree, not products.
  /// In that case the side/bottom [CategoryList] is redundant and should be hidden.
  bool get _isCategoryTreeMainViewActive {
    if (modifiersVisible &&
        _showInlineModifiers &&
        _activeModifierItem != null) {
      return false;
    }
    if (productsVisible || _isProductSearchActive) return false;
    return allCategories.isNotEmpty;
  }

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

  /// Placeholder face when employee has no photo — soft fill, no ring (avoids heavy border look).
  Widget _buildChangeUserAvatarPlaceholder(
    BuildContext context,
    String initials,
    double diameter,
  ) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        color: cs.primary, // app primary (kPrimaryColor) — consistent accent
        borderRadius: BorderRadius.circular(16),
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: TextStyle(
          fontSize: (diameter * 0.35).clamp(14.0, 20.0),
          fontWeight: FontWeight.w700,
          color: Colors.white,
          letterSpacing: -0.5,
          height: 1,
        ),
      ),
    );
  }

  /// Change user: larger avatar, soft elevation only (no colored outer ring).
  /// Empty/no-results state for the product grid (e.g. a search with no matches),
  /// so the area never reads as a blank/broken panel.
  Widget _buildNoProductsFound() {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ExcludeSemantics(
            child: Icon(Icons.search_off,
                size: 56, color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 12),
          Text(
            Locales.string(context, "no_products_found"),
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: cs.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  /// One segment of the order-type toggle. Adds a check icon (not color alone)
  /// to the selected segment and keeps text readable against the fill.
  Widget _orderTypeSegment(
      String label, EdgeInsets pad, double fontSize, bool selected) {
    final Color fg = selected ? kWhiteColor : kBlackColor;
    return Padding(
      padding: pad,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (selected) ...[
            Icon(Icons.check, size: fontSize + 2, color: fg),
            const SizedBox(width: 4),
          ],
          LocaleText(
            label,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChangeUserButton() {
    Map<String, dynamic>? emp;
    try {
      if (signedUser?.employeeId != null &&
          signedUser!.employeeId!.isNotEmpty) {
        emp = employees.firstWhere(
          (e) => e["employeeId"] == signedUser!.employeeId,
          orElse: () => <String, dynamic>{},
        );
      }
    } catch (_) {
      emp = null;
    }
    final String? photoB64 = emp?["photo"] as String?;
    final String initials = Utils.usernameInitials(signedUser?.username);
    final bool hasPhotoRaw = photoB64 != null &&
        photoB64.trim().isNotEmpty &&
        photoB64 != "null";

    Uint8List? photoBytes;
    if (hasPhotoRaw) {
      try {
        final raw = photoB64.trim();
        final cleaned = raw.contains(',') ? raw.split(',').last.trim() : raw;
        photoBytes = base64Decode(cleaned);
        if (photoBytes.isEmpty) photoBytes = null;
      } catch (_) {
        photoBytes = null;
      }
    }

    final colorScheme = Theme.of(context).colorScheme;
    const double faceDiameter = 44.0;

    final Widget face = ClipRRect(
      borderRadius: BorderRadius.circular(12), // Adjusted radius for smaller size
      child: SizedBox(
        width: faceDiameter,
        height: faceDiameter,
        child: photoBytes != null
            ? Image.memory(
                photoBytes,
                fit: BoxFit.cover,
                gaplessPlayback: true,
                filterQuality: FilterQuality.medium,
                errorBuilder: (_, __, ___) =>
                    _buildChangeUserAvatarPlaceholder(
                  context,
                  initials,
                  faceDiameter,
                ),
              )
            : _buildChangeUserAvatarPlaceholder(
                context,
                initials,
                faceDiameter,
              ),
      ),
    );

    return Tooltip(
      message: Locales.string(context, "Change user"),
      child: Material(
        color: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              CupertinoPageRoute(
                builder: (_) =>
                    const ChangeUserScreen(isLogging: false),
              ),
            );
          },
          customBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: SizedBox(
            width: faceDiameter,
            height: faceDiameter,
            child: face,
          ),
        ),
      ),
    );
  }

  /// Wraps each SfDataGrid product row cell in a Draggable when grid view is enabled (whole row draggable from any cell).
  Widget _buildDraggableDataGridRow(int index, Widget cell) {
    if (index < 0 || index >= posItems.length) return cell;
    final product = Map<String, dynamic>.from(posItems[index]);
    return Draggable<DragPayload>(
      data: DragPayloadProduct(
        productId: extractProductId(product),
        product: product,
      ),
      onDragEnd: (detail) {
        ref.read(isDraggingProductProvider.notifier).state = false;
        if (orderLineGlobalKey.currentState != null) {
          orderLineGlobalKey.currentState!.setState(() {
            isProductDragging = false;
          });
        }
      },
      onDragStarted: () {
        ref.read(isDraggingProductProvider.notifier).state = true;
        isProductDragging = true;
        if (_animationsEnabled) {
          HapticFeedback.lightImpact();
        }
      },
      feedback: Transform.translate(
        offset: const Offset(-35, -35),
        child: DragFeedbackContainer(
          borderRadius: roundedRadiusBy5,
          child: product["item_image"] != null &&
                  product["item_image"].toString().isNotEmpty
              ? ClipRRect(
                  borderRadius: roundedRadiusBy10,
                  child: Image.memory(
                    base64Decode(
                      product["item_image"].toString().contains(',')
                          ? product["item_image"].toString().split(',').last
                          : product["item_image"].toString(),
                    ),
                    fit: BoxFit.cover,
                    width: 80,
                    height: 80,
                  ),
                )
              : Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: roundedRadiusBy5,
                  ),
                  child: Center(
                    child: Text(
                      product["name"] ?? "",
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
      childWhenDragging: DragGhost(
        borderRadius: roundedRadiusBy5,
        child: cell,
      ),
      child: cell,
    );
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
        // Walk backwards to remove empty splits first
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
      _clampSelectedGuestIndex();
    }
  }

  // Helper function to handle remove order line with success/error handling (with splitList support)
  Future<void> handleRemoveOrderLine(OrderLine orderLine, String reason) async {
    // Show deletion confirmation dialog
    if (!context.mounted) return;
    
    bool printReport = false;
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Confirm Deletion'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Are you sure you want to delete this order line?'),
                const SizedBox(height: 12),
                if (reason.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Reason:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(reason, style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                  ),
                const SizedBox(height: 16),
                CheckboxListTile(
                  title: const Text('Print Deletion Report'),
                  subtitle: const Text('Generate audit report for deletion'),
                  value: printReport,
                  onChanged: (value) {
                    setState(() {
                      printReport = value ?? false;
                    });
                  },
                  contentPadding: EdgeInsets.zero,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Delete'),
            ),
          ],
        ),
      ),
    ) ?? false;

    if (!confirmed) return;

    try {
      final result = await _orderRepository.removeOrderLineWithReport(
        orderLineId: orderLine.orderLineId,
        reason: reason,
        printDeletionReport: printReport,
      );

      if (result['isSuccessful'] == true) {
        // Remove via controller state (this handles both posOrderLines and splitLists)
        ref
            .read(posOrderStateNotifierProvider.notifier)
            .removeOrderLineFromAll(orderLine);

        // Recalculate totals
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

    // Select the latest order line for this item to receive modifiers
    final orderState = _getOrderState();
    OrderLine? latestOrderLine;
    try {
      latestOrderLine = orderState.posOrderLines.lastWhere(
          (line) => line.itemId == item.itemId,
          orElse: () => OrderLine(itemId: ""));
      if (latestOrderLine.itemId != null &&
          latestOrderLine.itemId!.isNotEmpty) {
        ref.read(selectedOrderLineProvider.notifier).state = latestOrderLine;
      }
    } catch (_) {}

    // Show modifier dialog
    if (mounted) {
      await showDialog(
        context: context,
        builder: (context) => _ModifierDialog(
          item: Map<String, dynamic>.from(item.toJson()),
          itemModifiers: List.from(modifiers),
          initialOrderLine: latestOrderLine,
          onModifierTap: _onInlineModifierTap,
          onDone: () {
            Navigator.pop(context);
            _drainAddOrderLineQueueIfAny();
          },
        ),
      );
    }
  }

  Future<void> _updateModifierZoneFromSelectedOrderLine(OrderLine? orderLine) async {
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
    Product? product;
    if (found != null) {
      itemMap = found is Map
          ? Map<String, dynamic>.from(found)
          : Map<String, dynamic>.from((found as Product).toJson());
      if (found is Product) {
        product = found;
      }
    } else {
      itemMap = {
        "item_id": itemId,
        "name": orderLine.name ?? "",
        "id": itemId,
      };
    }

    List<dynamic> modifiers = [];
    if (product != null) {
      modifiers = modifiersForProductSyncOrEmpty(product);
      if (modifiers.isEmpty) {
        modifiers = getModifiersForItem(itemId);
      }
      if (modifiers.isEmpty && productRequestsModifiersFromApi(product)) {
        modifiers = await loadModifiersForItem(itemId);
      }
    }

    if (modifiers.isEmpty || !mounted) return;

    // Show modifier dialog
    await showDialog(
      context: context,
      builder: (context) => _ModifierDialog(
        item: itemMap,
        itemModifiers: List.from(modifiers),
        initialOrderLine: orderLine,
        onModifierTap: _onInlineModifierTap,
        onDone: () => Navigator.pop(context),
      ),
    );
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
            showErrorSnackBar(context, 'Order line is still saving. Please try again in a moment.');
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
    _syncSelectedOrderLine(orderLine);
    calculateTotalAndSubTotal();
  }

  /// Removes [modifier] from [orderLine] (inline tap-select untap) and persists.
  /// Optimistically adds [modifier] to [orderLine]: the UI updates instantly,
  /// then the change is persisted in the background and rolled back on failure.
  /// Returns when the background save resolves (so callers can show a sync hint).
  void _syncSelectedOrderLine(OrderLine orderLine) {
    final selected = ref.read(selectedOrderLineProvider);
    final selectedId = selected?.orderLineId?.toString() ?? '';
    final lineId = orderLine.orderLineId?.toString() ?? '';
    final isSameLine = identical(selected, orderLine) ||
        (selectedId.isNotEmpty && selectedId == lineId);
    
    if (isSameLine) {
      // First set to null to trigger the listener even for same line
      ref.read(selectedOrderLineProvider.notifier).state = null;
      Future.microtask(() {
        if (mounted) {
          ref.read(selectedOrderLineProvider.notifier).state = orderLine;
        }
      });
    } else {
      // Different line, just set normally
      ref.read(selectedOrderLineProvider.notifier).state = orderLine;
    }
  }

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
    _syncSelectedOrderLine(orderLine);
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
    _syncSelectedOrderLine(orderLine);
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

  /// Builds the inline modifier panel shown in the product-grid area. Supports
  /// both drag-and-drop and tap-select depending on the administration flag.
  /// Brief loading feedback shown in the content area while an order line is
  /// being added and the operation is slow (mainly first-item order creation).
  Widget _buildAddingItemLoader() {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 36,
            height: 36,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: AlwaysStoppedAnimation<Color>(kPrimaryColor),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            Locales.string(context, 'loading'),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: cs.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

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

  Future<void> _voidOrderLine(OrderLine? orderLine) async {
    if (orderLine == null) {
      showErrorSnackBar(context, 'Please choose an order line');
      return;
    }

    if (orderLine.isPrintToKitchen) {
      requestRemovePrintedKitchenLineSignIn(
        context: context,
        txtPassword: txtPassword,
        txtReason: txtReason,
        txtPosAdminUsername: txtPosAdminUsername,
        onRemoveApproved: (reason) async {
          await handleRemoveOrderLine(orderLine, reason);
          ref.read(selectedOrderLineProvider.notifier).state = null;
        },
      );
    } else {
      await handleRemoveOrderLine(orderLine, "void");
      ref.read(selectedOrderLineProvider.notifier).state = null;
    }
  }

  @override
  void initState() {
    super.initState();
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

    // Listen to barcode field focus changes and auto-refocus when it loses focus
    // (but only if no other text field has focus)
    focusBarCode.addListener(_handleBarcodeFocusChange);
  }

  /// Cancel the active tab's order and close the tab (if multi-tabs enabled and >1 tab).
  /// Returns true if tab was cancelled, false if we should use normal clearOrder flow.
  /// Uses the controller's closeTabWithOrder method for consistency.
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
          showError(error, context);
        }
      },
      onClearOrderFields: () {
        if (mounted) {
          clearOrderFields();
        }
      },
      onSwitchToTab: (newTabId) {
        if (mounted) {
          _switchToTab(newTabId);
        }
      },
    );

    return result.wasClosed;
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
  /// Switch to a different tab using the controller.
  /// The controller handles all state saving/restoration automatically.
  /// This method just updates local variables based on the result.
  Future<void> _switchToTab(String tabId) async {
    if (!_enableMultiTabsOrder) return;
    try {
      final tabsController = ref.read(orderTabsControllerProvider);

      // Use controller's switchToTab method - it handles everything automatically
      final result = tabsController.switchToTab(tabId);

      // Update global orderId/orderNo from the target tab
      orderId = result.targetTab.orderId;
      if (result.targetTab.orderNo != null) {
        orderNo = result.targetTab.orderNo;
      }

      // State is already updated in Riverpod by controller, just sync text controllers
      final restoredState = result.restoredState;
      txtTotalOrder.text = restoredState.totalOrder.toString();
      txtDue.text = restoredState.totalOrder.toString();
      txtDiscount.text = restoredState.discount.toString();
      txtTip.text = restoredState.tip.toInt().toString();
      setState(() {
        selectedSurcharges = List.from(restoredState.selectedSurcharges);
        // Restore this tab's order type into the local toggles.
        _applyOrderTypeLocallyFromId(restoredState.orderTypeId);
      });
    } catch (e) {
      debugPrint('Error switching tab: $e');
    }
  }

  /// After a completed action (Pay / Print to Kitchen) route the user back to
  /// the screen that matches the order's type:
  ///   * Delivery         -> Delivery list  (CurrentOrders filtered to Delivery)
  ///   * Pick-up          -> Pick-up list   (CurrentOrders filtered to PickUp)
  ///   * Dine-in          -> Dining floor   (RestaurantTablesPage)
  ///   * Restaurant (9)   -> Dining floor   (RestaurantTablesPage)
  ///   * Bar / TakeOut    -> All current orders (CurrentOrders, no type filter)
  ///
  /// Always returns true so callers know a redirect was performed.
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

    // Drop everything above the home dashboard and land on the type screen.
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

  /// Handle a request from the tab bar to close a specific tab using the controller.
  /// The controller handles all state saving, order cancellation, and tab closing automatically.
  /// This method just provides UI callbacks and updates local variables based on the result.
  Future<void> _handleCloseTab(OrderTab tab) async {
    if (!_enableMultiTabsOrder || !mounted) return;

    final tabsController = ref.read(orderTabsControllerProvider);

    // Use controller's closeTabWithOrder method - it handles everything automatically
    final result = await tabsController.closeTabWithOrder(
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
          showError(error, context);
        }
      },
      onClearOrderFields: () {
        if (mounted) {
          clearOrderFields();
        }
      },
      onSwitchToTab: (newTabId) {
        if (mounted) {
          _switchToTab(newTabId);
        }
      },
    );

    // If tab was closed and we need to switch, the callback already handled it
    // But we can also check the result for any additional UI updates if needed
    if (result.wasClosed &&
        result.newActiveTab != null &&
        result.wasActiveTab) {
      // The onSwitchToTab callback already handled switching, but we can do
      // additional cleanup here if needed
    }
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

  void _handleBarcodeFocusChange() {
    if (focusBarCode.hasFocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !focusBarCode.hasFocus) return;
        SystemChannels.textInput.invokeMethod<void>('TextInput.hide');
      });
    }
    // Cancel any pending refocus timer
    _barcodeRefocusTimer?.cancel();

    // Don't auto-refocus if we're loading an order, widget is not mounted, or page is not active
    if (_isLoadingOrder || !mounted || !_isPageActive()) return;

    // If barcode field lost focus, wait a bit before refocusing
    // This allows time for other interactive elements to gain focus
    if (!focusBarCode.hasFocus && mounted) {
      _barcodeRefocusTimer = Timer(const Duration(milliseconds: 500), () {
        // Check again if page is still active before refocusing
        if (!mounted || _isLoadingOrder || !_isPageActive()) return;

        // Don't refocus if search field has focus (user is searching)
        if (focusSearch.hasFocus) return;

        // Check if any text field currently has focus
        final currentFocus = FocusScope.of(context).focusedChild;
        if (currentFocus != null) {
          // Check if the focused widget belongs to a different route
          try {
            final focusedContext = currentFocus.context;
            if (focusedContext != null) {
              final focusedRoute = ModalRoute.of(focusedContext);
              final thisRoute = ModalRoute.of(context);
              // If focused widget is on a different route, don't refocus
              if (focusedRoute != null &&
                  thisRoute != null &&
                  focusedRoute != thisRoute) {
                return;
              }
            }
          } catch (e) {
            // If we can't determine, err on the side of caution and don't refocus
            return;
          }
        }

        final hasTextFocus = currentFocus != null &&
            (currentFocus.context?.widget is TextField ||
                currentFocus.context?.widget is TextFormField ||
                currentFocus.context?.widget is EditableText);

        // Only refocus if no text field has focus (user clicked on non-interactive area)
        // and we're not loading an order, and search field doesn't have focus
        // and the page is still active
        if (!hasTextFocus &&
            !focusBarCode.hasFocus &&
            !_isLoadingOrder &&
            !focusSearch.hasFocus &&
            _isPageActive()) {
          focusBarCode.requestFocus();
        }
      });
    }
  }

  final List<String> stack = [];
  Map<String, List<ItemCategory>> categoryTree = {};

  void buildCategoryTree() {
    categoryTree.clear();

    for (var cat in allCategories) {
      final parentId = cat.parentCategoryId;
      categoryTree.putIfAbsent(parentId ?? nullId, () => []).add(cat);
    }
  }

  List<ItemCategory> get currentLevel {
    final parentId = stack.isEmpty ? nullId : stack.last;
    final level = categoryTree[parentId] ?? [];

    return level;
  }

  void initNewOrder() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      try {
        // Don't request focus if loading an order (will be handled after order loads)
        if (widget.order == null && _isPageActive()) {
          focusBarCode.requestFocus();
        }
        syncOrderTypeTogglesFromNavigation();
        globalDataProvider =
            myProvider.Provider.of<GlobalData>(context, listen: false);
        signedUser = globalDataProvider.signedUser;
        signedBranch = globalDataProvider.branch;
        selDate = getCurrentDate();
        txtDescription = TextEditingController();

        // Initialize data with error handling
        _initializeData();

        if (widget.position != null) {
          selectedTable = widget.position;
          final paymentVisibleValue = widget.payFromDineIn ?? false;
          // Sync controller state
          ref
              .read(posOrderStateNotifierProvider.notifier)
              .setPaymentVisible(paymentVisibleValue);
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

          if (!_tableTabInitialized) {
            _tableTabInitialized = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted && widget.position != null) {
                _handleTableTapAction(Map<String, dynamic>.from(
                    widget.position as Map<String, dynamic>));
              }
            });
          }
        }
        if (widget.order != null) {
          clearOrderFields();
          // Disable auto-refocus during order loading
          _isLoadingOrder = true;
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
        } else {
          // Only request focus if not loading an order and page is active
          if (!_isLoadingOrder && _isPageActive()) {
            focusBarCode.requestFocus();
          }
        }

        // Initialize tip percentage
        if (getLocalAdministrationByName(defaultTipPercentageKey) != null) {
          tipPercentage = getLocalAdministrationByName(
              defaultTipPercentageKey)?["administrationValue"];
          txtTip.text = tipPercentage;
        }

        // Initialize payment types and customer settings
        fetchPaymentTypes();
        Map? noRetailCustomer =
            getLocalAdministrationByName(noRetailCustomerSaleKey);
        noRetailCustomerSale = noRetailCustomer != null
            ? noRetailCustomer["administrationValue"] == "true"
                ? true
                : false
            : false;

        // Starting a brand-new order must not inherit the customer that was
        // selected for the previous order. Clear the carried-over global
        // selection so the order begins fresh (default/walking customer)
        // instead of the last one. Editing a saved order or opening a table
        // keeps its own customer, so skip the reset in those cases.
        if (widget.order == null && widget.position == null) {
          selectedCustomer = null;
          selectedCustomerForNewOrder = null;
          txtCustomer.clear();
        }

        _ensureSelectedCustomer();
        if (selectedAppType == AppType.Waiter ||
            selectedAppType == AppType.Restaurant) {
          manageDefaultCustomer();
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

        // Save initial order with error handling
        saveInitialOrder();
      } catch (e, stackTrace) {
        debugPrint('Error in initNewOrder: $e');
        LogService().log('ERROR', 'Failed to initialize order: ${e.toString()}',
            stackTrace: stackTrace.toString());
        if (mounted) {
          showErrorSnackBar(context, 'Failed to initialize order: $e');
        }
      }
    });
  }

  Future<void> _initializeData() async {
    try {
      await fetchCategories();
    } catch (e, stackTrace) {
      debugPrint('Error fetching categories: $e');
      await LogService().log(
          'ERROR', 'Failed to load categories: ${e.toString()}',
          stackTrace: stackTrace.toString());
      if (mounted) {
        showErrorSnackBar(context, 'Failed to load categories');
      }
    }
  }

  // void checkCustomerNameOnNewOrderParameter() {
  //   if (getLocalAdministrationByName(customerNameAtNewOrderKey)?["administrationValue"] ==
  //       "true") {
  //     showAddCustomerInfoDialog(
  //         context: context, txtCustomerName: txtCustomerName);
  //   }
  // }

  /// One-hot toggles + [orderTypeId] from navigation.
  ///
  /// IMPORTANT: Do not auto-select "Dine in" just because of app type.
  /// Only preselect when navigation explicitly implies an order type.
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
    // No explicit order-type navigation. For a brand-new order (i.e. "Start
    // New Order", not an existing order being reopened) default the order type
    // to Retail so it lands pre-selected in the Dine in / Pick up / Delivery /
    // Retail selector (shown for Waiter / Restaurant).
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

  /// Update local [orderTypeId] + [toggleValues] from an API order type
  /// (0 dine-in, 2 pick-up, 3 delivery). Does NOT touch per-tab state.
  void _applyOrderTypeLocallyFromId(int id) {
    orderTypeId = id;
    if (id == 2) {
      _setOrderTypeToggleIndex(1);
    } else if (id == 3) {
      _setOrderTypeToggleIndex(2);
    } else if (id == 7) {
      _setOrderTypeToggleIndex(3);
    } else {
      _setOrderTypeToggleIndex(0);
    }
  }

  /// Align toggles with API order type and mirror it into the per-tab order
  /// state so it is auto-saved/restored when switching tabs.
  void _applyOrderTypeTogglesFromOrderTypeId(int id) {
    _applyOrderTypeLocallyFromId(id);
    ref.read(posOrderStateNotifierProvider.notifier).setOrderTypeId(orderTypeId);
  }

  /// Shared handler for the order-type segmented toggle
  /// (index 0 dine-in, 1 pick-up, 2 delivery). Used by both the Restaurant and
  /// Waiter layouts so their behaviour cannot drift apart.
  /// Opens the lightweight "pick an existing customer OR type a name" dialog
  /// from the customer chip next to the order tabs, then applies the choice so
  /// the chip always reflects the currently-assigned customer and lets the user
  /// change it (select a customer, or just put a name for a walking customer).
  Future<void> _changeCustomerFromChip() async {
    final current = txtCustomer.text.trim();
    final data = await showDialog<Map<String, dynamic>?>(
      context: context,
      barrierDismissible: false,
      builder: (_) => CustomerNameAtNewOrderDialog(
        initialName: current.isEmpty ? null : current,
      ),
    );
    if (data == null || !mounted) return;

    // The user picked a pre-existing customer from the list.
    final picked = data['customer'];
    if (picked is Map) {
      final map = Map<String, dynamic>.from(picked);
      try {
        selectedCustomer = Customer.fromJson(map);
      } catch (e) {
        debugPrint('Failed to parse picked customer: $e');
      }
      selectedCustomerForNewOrder = map;
      _pendingCustomerNameAtNewOrder = null;
      final display = (data['name'] ?? '').toString().trim();
      setState(() {
        txtCustomer.text = display.isNotEmpty
            ? display
            : (selectedCustomer != null
                ? _customerDisplayName(selectedCustomer!)
                : '');
      });
      return;
    }

    // The user typed a free name → keep the order under the walking customer
    // but display (and later store) the typed name.
    final name = (data['name'] ?? '').toString().trim();
    if (name.isEmpty) return;
    _pendingCustomerNameAtNewOrder = name;
    if (selectedCustomer == null ||
        selectedCustomer!.customerId == walkingCustomerId) {
      try {
        final walking = customers.cast<Map<String, dynamic>>().firstWhere(
              (c) =>
                  (c['customerId'] ?? c['customer_id'] ?? '').toString() ==
                  walkingCustomerId,
              orElse: () => <String, dynamic>{},
            );
        selectedCustomer = walking.isNotEmpty
            ? Customer.fromJson(walking)
            : Customer.fromJson({
                'customerId': walkingCustomerId,
                'firstName': walkingCustomerName,
                'surname': '',
                'email': '',
                'contactMobilePhone': '',
                'contactHomePhone': '',
                'isCompany': false,
                'isActive': true,
              });
      } catch (_) {}
    }
    selectedCustomerForNewOrder = <String, dynamic>{
      'customerId': walkingCustomerId,
      'name': name,
    };
    setState(() {
      txtCustomer.text = name;
    });
  }

  Widget _buildCustomerSelectorWidget() {
    final bool requireSelection = getLocalAdministrationByName(enableCustomerSelectionKey)?["administrationValue"] == "true";
    final bool promptName = getLocalAdministrationByName(customerNameAtNewOrderKey)?["administrationValue"] == "true";
    if (!requireSelection && !promptName) {
      return const SizedBox.shrink();
    }
    // When a customer is assigned the chip reads as "assigned" (filled person
    // icon + name); otherwise it shows a muted "Add Customer" placeholder.
    final assignedName = txtCustomer.text.trim();
    final hasCustomer = assignedName.isNotEmpty;
    return SizedBox(
      height: 36,
      child: Semantics(
        button: true,
        label: Locales.string(context, 'customer'),
        value: txtCustomer.text,
        child: GestureDetector(
          onTap: _changeCustomerFromChip,
          child: Container(
            constraints: const BoxConstraints(
              minWidth: 150,
              maxWidth: 200,
            ),
            decoration: BoxDecoration(
              borderRadius: appSurfaceRadius,
              color: Theme.of(context).brightness == Brightness.dark
                  ? kGreyColor.withValues(alpha: 0.16)
                  : Theme.of(context).colorScheme.surfaceContainerLow,
              border: Border.all(
                color: hasCustomer
                    ? kPrimaryColor.withValues(alpha: 0.55)
                    : (Theme.of(context).brightness == Brightness.dark
                        ? kGreyColor.withValues(alpha: 0.55)
                        : Theme.of(context).colorScheme.outline.withValues(alpha: 0.2)),
                width: hasCustomer
                    ? 1.2
                    : (Theme.of(context).brightness == Brightness.dark ? 1.2 : 1),
              ),
            ),
            padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  hasCustomer ? Icons.person : Icons.person_add_alt_1,
                  size: 16,
                  color: hasCustomer
                      ? kPrimaryColor
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 4),
                Flexible(
                  fit: FlexFit.loose,
                  child: Text(
                    hasCustomer
                        ? assignedName
                        : Locales.string(context, 'add_customer'),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: hasCustomer ? FontWeight.w700 : FontWeight.w500,
                      color: hasCustomer
                          ? (Theme.of(context).brightness == Brightness.dark
                              ? kWhiteColor
                              : kBlackColor)
                          : Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: 2),
                Icon(
                  Icons.expand_more,
                  size: 16,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// True when the Dine in / Pick up / Delivery selector is shown for the
  /// current app type (Restaurant / Waiter).
  bool get _orderTypeSelectionRequired =>
      selectedAppType == AppType.Waiter ||
      selectedAppType == AppType.Restaurant;

  /// Ensures an order type is chosen before payment. Shows feedback and turns
  /// the selector border red when nothing is selected. Returns false to block.
  bool _ensureOrderTypeSelected() {
    if (_orderTypeSelectionRequired && !toggleValues.any((v) => v)) {
      setState(() => _orderTypeError = true);
      // Show the toast directly: showError() is globally suppressed in demo
      // mode (suppressErrorPopups), so this validation prompt must not rely on
      // it. A warning-styled floating SnackBar pairs with the red border.
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.info_outline, color: kWhiteColor, size: 20),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    Locales.string(context, "please_select_order_type"),
                    style: const TextStyle(
                      color: kWhiteColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
              ],
            ),
            backgroundColor: kOrangeColor,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 3),
            showCloseIcon: true,
          ),
        );
      return false;
    }
    return true;
  }

  void _onOrderTypeToggle(int index) {
    setState(() {
      for (int i = 0; i < toggleValues.length; i++) {
        toggleValues[i] = i == index;
      }
      // A type is now selected; clear the validation error.
      _orderTypeError = false;
      manageDefaultCustomer();
    });

    if (index == 2 && selectedCustomer == null) {
      selectedTable = null;
      Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => SelectCustomer(
                    onSelect: (value) {
                      selectedCustomer = Customer.fromJson(value);
                      setState(() {
                        txtCustomer.text =
                            _customerDisplayName(selectedCustomer!);
                      });
                    },
                  )));
    } else if (index == 0 && selectedTable == null) {
      Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => SelectTablePage(
                    onSelect: (value) {
                      selectedTable = value;
                      setState(() {});
                    },
                  )));
    } else {
      selectedTable = null;
      setState(() {});
    }

    switch (index) {
      case 1:
        orderTypeId = 2;
        break;
      case 2:
        orderTypeId = 3;
        break;
      case 3:
        orderTypeId = 7;
        break;
      case 0:
      default:
        orderTypeId = 0;
        break;
    }

    // Mirror into per-tab order state so it is auto-saved/restored per tab.
    ref.read(posOrderStateNotifierProvider.notifier).setOrderTypeId(orderTypeId);

    // Persist the change to an already-created backend order.
    _persistOrderType();
  }

  /// Persist the current [orderTypeId] to the backend for the active order.
  ///
  /// For a brand-new order that has no backend id yet, this is a no-op: the
  /// type is sent at creation time via [OrderRepository.createOrder].
  ///
  /// For dine-in (table) orders the API returns 405 on this endpoint, so we
  /// skip the call entirely — the type was already fixed at creation time.
  Future<void> _persistOrderType() async {
    if (widget.position != null) return; // table orders: type fixed at creation
    final id = orderId;
    if (id == null || id.toString().isEmpty || id.toString() == nullId) {
      return;
    }
    try {
      await _orderRepository.updateOrder({
        'order_id': id,
        'order_type_id': orderTypeId,
      });
    } catch (e) {
      debugPrint('Error updating order type: $e');
      await LogService()
          .log('ERROR', 'Error updating order type: ${e.toString()}');
    }
  }

  Future<void> printInvoice() async {
    final bytes = await generatePdf();
    await Printing.layoutPdf(onLayout: (_) => bytes);
  }

  Future<Uint8List> generatePdf() async {
    // Phase 2C: Read from Riverpod state instead of local variables
    final orderState = ref.read(posOrderStateNotifierProvider);
    final pdfOrderLines = orderState.posOrderLines;
    final pdfTotalOrder = orderState.totalOrder;

    // Create a PDF document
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
                    (defaultCompany != null && defaultCompany!["logo"] != null)
                        ? pw.MemoryImage(base64Decode(defaultCompany?["logo"]))
                        : pw.MemoryImage(image.buffer.asUint8List()),
                    width: 50,
                    height: 50,
                    fit: pw.BoxFit.cover),
              ]),
              pw.SizedBox(height: 10),
              defaultCompany != null ? defaultCompany!["companyName"] : "",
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
              pw.Text("Items (${pdfOrderLines.length.toString()})",
                  style: pw.TextStyle(
                      fontSize: 24, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              pw.TableHelper.fromTextArray(
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                cellAlignment: pw.Alignment.centerLeft,
                cellPadding: pw.EdgeInsets.all(4),
                border: pw.TableBorder.symmetric(),
                cellStyle: pw.TextStyle(),
                data: [
                  [""],
                  ...pdfOrderLines.map((item) => [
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
                  pw.Text(Utils.formatPrice(pdfTotalOrder),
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
                        ? getLocalAdministrationByName(
                            businessThankMessageKey)!["administrationValue"]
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
    final orderState = _getOrderState();
    await SunmiPrinter.printText('Cizaro',
        style: SunmiStyle(
            fontSize: SunmiFontSize.XL,
            bold: true,
            align: SunmiPrintAlign.CENTER));
    // await SunmiPrinter.printText('Transfer',style: SunmiStyle(fontSize: SunmiFontSize.LG,bold: true,align: SunmiPrintAlign.CENTER));
    await SunmiPrinter.printText(
        '${Locales.string(context, "branch")}: ${globalDataProvider.branch["name"]}',
        style: SunmiStyle(bold: true));
    // await SunmiPrinter.printText('Receiver: ${branchReceiver.name}',style: SunmiStyle(bold: true));
    // await SunmiPrinter.printText("Bill No #:${widget.order.id}",style: SunmiStyle(bold: true));
    await SunmiPrinter.printText(
        "${Locales.string(context, "Date")}: ${getCurrentDate()}",
        style: SunmiStyle(bold: true));

    // await SunmiPrinter.(ch: '-');
    await SunmiPrinter.printText(Locales.string(context, "Items"),
        style: SunmiStyle(bold: true, align: SunmiPrintAlign.RIGHT));

    double total = 0;
    for (var oi in orderState.posOrderLines) {
      total += oi.quantity! * oi.price!;
      await SunmiPrinter.printText('${oi.name}',
          style: SunmiStyle(bold: true, align: SunmiPrintAlign.RIGHT));
      await SunmiPrinter.printText(
          '${doFormat(oi.quantity!)} * ${doFormat(oi.price!)} = ${doFormat(oi.quantity! * oi.price!)}${getLocalAdministrationByName(currentCurrencyKey) != null ? getLocalAdministrationByName(currentCurrencyKey)!['value'] : ""}',
          style: SunmiStyle(align: SunmiPrintAlign.LEFT));
    }
    // await SunmiPrinter.(ch: '-');
    await SunmiPrinter.printRow(cols: [
      ColumnMaker(text: Locales.string(context, "TOTAL"), width: 6),
      ColumnMaker(
          text:
              "${doFormat(orderState.totalOrder)} ${getLocalAdministrationByName(currentCurrencyKey) != null ? getLocalAdministrationByName(currentCurrencyKey)!['value'] : ""}",
          width: 6,
          align: SunmiPrintAlign.RIGHT),
    ]);
    // await SunmiPrinter.text(
    //   'Hello, World!',
    //   styles: PosStyles(align: PosAlign.center),
    // );
    await SunmiPrinter.printRow(cols: [
      ColumnMaker(text: Locales.string(context, "Discount"), width: 6),
      ColumnMaker(
          text:
              "${orderState.discount}% (${doFormat(total * (orderState.discount / 100))})",
          width: 6,
          align: SunmiPrintAlign.RIGHT),
    ]);
    await SunmiPrinter.printRow(cols: [
      ColumnMaker(text: Locales.string(context, "Grand Total"), width: 6),
      ColumnMaker(
          text:
              "${doFormat(orderState.totalOrder * (1 - (orderState.discount / 100)))} ${getLocalAdministrationByName(currentCurrencyKey) != null ? getLocalAdministrationByName(currentCurrencyKey)!['value'] : ""}",
          width: 6,
          align: SunmiPrintAlign.RIGHT),
    ]);
    // await SunmiPrinter.hr(ch: '-',linesAfter: 2);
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
    // Normalize id/no/status/type key variants commonly returned by different endpoints.
    out["order_id"] ??= out["orderId"];
    out["order_no"] ??= out["orderNo"];
    out["order_status_id"] ??= out["orderStatusId"];
    out["order_type_id"] ??= out["orderTypeId"];

    // Normalize lines key variants.
    if (out["lines"] == null) {
      out["lines"] = out["Lines"] ?? out["orderLines"] ?? out["OrderLines"];
    }
    return out;
  }

  Future<void> _loadOrderFromMap(Map<String, dynamic> orderData) async {
    orderData = _normalizeIncomingOrderMap(orderData);

    // Ensure we start from a clean state (prevents mixing when reusing the same screen/tab).
    ref.read(posOrderStateNotifierProvider.notifier).clearPosOrderLines();
    ref.read(posOrderStateNotifierProvider.notifier).clearSelPaymentTypes();
    ref.read(posOrderStateNotifierProvider.notifier).clearSplitOrderLines();
    ref.read(posOrderStateNotifierProvider.notifier).clearSelectedSurcharges();
    ref.read(posOrderStateNotifierProvider.notifier).setDiscount(0.0);
    ref.read(posOrderStateNotifierProvider.notifier).updateTotals(0.0, 0.0, 0.0);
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
    // Table/dine-in orders must always use type 0 (DineIn), regardless of
    // what the server returned. Loaded orders may carry Restaurant(9) from an
    // earlier mis-creation; override that here so nothing downstream re-persists 9.
    if (widget.position != null) {
      _applyOrderTypeLocallyFromId(0);
    }

    if (orderData["lines"] != null) {
      for (var orderLine in orderData['lines'] as List) {
        if (!(orderLine["is_modifier"])) {
          String? lineMatrixId = (orderLine["item_matrix_id"] ??
                  orderLine["itemMatrixId"] ??
                  orderLine["itemMatrixID"] ??
                  orderLine["r_item_matrix_id"] ??
                  orderLine["rItemMatrixId"])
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
          OrderLine newOrderLine = OrderLine.fromMap(orderLine);
          newOrderLine.matrix = matrix;
          ref
              .read(posOrderStateNotifierProvider.notifier)
              .addSplitOrderLines(newOrderLine, orderLine["customer_split"]);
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
      goToEndOfOrderLinesList();
    }

    // Keep tab meta accurate for semantic colors (e.g., OnHold=17).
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
    if (mounted) setState(() {});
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

    // Persist current active tab state before switching.
    tabsController.saveActiveTabOrderState();

    // Ensure the Riverpod order state is empty before we activate the new tab,
    // so we never save the current order into the new tab by accident.
    final empty = _buildEmptyOrderState();
    ref.read(posOrderStateNotifierProvider.notifier).updateState(empty);

    tabsController.registerBackendNewOrderTab(
      orderId: orderIdStr,
      orderNo: orderNoStr.trim().isNotEmpty ? orderNoStr : null,
      label: orderNoStr.trim().isNotEmpty ? '#$orderNoStr' : 'Order',
    );

    // Save empty state for the new tab as its baseline.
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

  bool _isTableAvailable(Map<String, dynamic> tablePosition) {
    final entry = tablePosition["positionEntry"];
    // Available when there is no active entry, or the table is in a turnover
    // state (Waiting_Kitchen / Need_Cleaning).
    return entry == null ||
        entry["reservation_status"] == ReservationStatus.WaitingKitchen.value ||
        entry["reservation_status"] == ReservationStatus.NeedCleaning.value;
  }

  int _getGuestCountFromPosition(Map<String, dynamic> tablePosition) {
    final entry = tablePosition["positionEntry"];
    final guestsFromEntry = entry?["guest_no"];
    final guestsFromPosition =
        tablePosition["guestNumber"] ?? tablePosition["guest_number"];
    final initialGuests = guestsFromEntry ?? guestsFromPosition ?? 1;
    final parsed = int.tryParse(initialGuests.toString()) ?? 1;
    return parsed < 1 ? 1 : parsed;
  }

  String _buildTableTabLabel(Map<String, dynamic> tablePosition,
      {String? orderNo}) {
    final tableNumber = tablePosition["number"]?.toString();
    if (tableNumber != null && tableNumber.isNotEmpty) {
      return "Table $tableNumber";
    }
    if (orderNo != null && orderNo.isNotEmpty) {
      return '#$orderNo';
    }
    return Locales.string(context, "new order");
  }

  Future<Map?> _checkInTableForPosition(
      Map<String, dynamic> tablePosition) async {
    final tableId = tablePosition["positionId"] ?? tablePosition["position_id"];
    final result = await checkInTable(
      tableId,
      branchId,
      signedUser != null ? signedUser!.employeeId : nullId,
    ).catchError((e) {
      showError(e.toString(), context);
      return null;
    });
    final data = result is Map ? (result["data"] ?? result) : null;
    if (data is Map) {
      tablePosition["positionEntry"] = data;
      // Second step every other check-in path performs (SetBusy): flag the
      // table occupied with its guest count. Without it the table is
      // checked-in but not marked busy, so the floor's getCurrentTableEntries
      // may not surface it and the card falls back to "Clean". Non-fatal —
      // CheckIn already succeeded.
      final guests = _getGuestCountFromPosition(tablePosition);
      await setTableBusy(tableId, guests, context).catchError((e) {
        debugPrint('setTableBusy error: $e');
        return null;
      });
    }
    return result as Map?;
  }

  Future<void> _openTableDialog(Map<String, dynamic> tablePosition) async {
    await showNomanDialog(
      context: context,
      tablePosition: tablePosition,
      tablePositions: positions,
      allPositions: positions,
      onStateChanged: () {
        if (mounted) setState(() => selectedTable = tablePosition);
      },
      onShowProductsPressed: () {
        // In NewOrder, products are already on this screen: just switch to the table tab (if needed).
        Future.microtask(() async {
          await _handleTableTapAction(tablePosition);
          if (mounted) {
            selectedTable = tablePosition;
            setState(() {});
          }
        });
      },
      onAddOrderPressed: (_) => _handleTableTapAction(tablePosition),
      onCheckInPressed: (_) async {
        await _checkInTableForPosition(tablePosition);
        if (mounted) setState(() {});
      },
      onMakePaymentPressed: (_) async {
        // Ensure we are on the correct table tab, then show payment panel without reloading order.
        await _handleTableTapAction(tablePosition);
        ref
            .read(posOrderStateNotifierProvider.notifier)
            .setPaymentVisible(true);
      },
      onSplitOrderPressed: (_) async {
        await _handleTableTapAction(tablePosition);
        final orderState = _getOrderState();
        if (orderState.posOrderLines.isNotEmpty) {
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
      onPrintPreReceiptPressed: (_) async {
        await _handleTableTapAction(tablePosition);
        try {
          final validOrderId = orderId ?? nullId;
          if (validOrderId == nullId) {
            showError(
                Locales.string(
                    context, "invalid_order_id_for_printing_receipt"),
                context);
            return;
          }

          final pdfResult = await printPreReceipt(validOrderId, "pre receipt");
          if (pdfResult != null && pdfResult.toString().isNotEmpty) {
            await printInvoiceReceipt(pdfResult, context);
          } else {
            showError(
                Locales.string(context, "failed_to_generate_receipt_data"),
                context);
          }
        } catch (e) {
          showError(
              '${Locales.string(context, "error_printing_receipt")}: ${e.toString()}',
              context);
          debugPrint("Print pre-receipt error: $e");
        }
      },
      onPrintToKitchenPressed: (_) async {
        await _handleTableTapAction(tablePosition);
        if (orderId != null) {
          if (!await ensureProceedWithPrintToKitchen(
              context,
              () => ref.read(posOrderStateNotifierProvider),
            ))
            return;
          int status = await printToKitchen(orderId!).catchError((err) async {
            await LogService().log('ERROR',
                'Failed to print to kitchen: ${err.message ?? err.toString()}');
            showError(err?.message ?? err.toString(), context);
            return 0;
          });
          if (status == 200) {
            ref
                .read(posOrderStateNotifierProvider.notifier)
                .markAllOrderLinesPrintedToKitchen();
            setState(() {});
          }
        }
      },
    );
  }

  Future<void> _handleTableTapAction(Map<String, dynamic> tablePosition) async {
    if (!_enableMultiTabsOrder) {
      setState(() => selectedTable = tablePosition);
      return;
    }

    final tabsController = ref.read(orderTabsControllerProvider);
    final positionId =
        (tablePosition["positionId"] ?? tablePosition["position_id"])
                ?.toString() ??
            '';
    final isAvailable = _isTableAvailable(tablePosition);

    if (isAvailable) {
      await tabsController.createTabForTable(
        tablePosition: tablePosition,
        orderRepository: _orderRepository,
        checkInTable: () => _checkInTableForPosition(tablePosition),
        orderParams: NewOrderParams(
          saleEmployeeId: signedUser!.employeeId!,
          branchId: signedBranch!["branchId"],
          stationId: signedStation != null
              ? signedStation!["stationConfigId"]
              : nullId,
          userId: signedUser!.userId!,
          customerId:
              selectedCustomer != null ? selectedCustomer!.customerId : nullId,
          orderType: 0, // DineIn — table orders are always type 0
          positionEntryId: nullId,
        ),
        getLabel: (orderNo) =>
            _buildTableTabLabel(tablePosition, orderNo: orderNo),
        getOrderNo: () => orderNo,
        guestCount: _getGuestCountFromPosition(tablePosition),
        onLoading: () {
          if (mounted) showLoadingProgress(context);
        },
        onLoadingComplete: () {
          if (mounted) Navigator.pop(context);
        },
        onError: (error) {
          if (mounted) showError(error, context);
        },
      );
    } else {
      final switched = tabsController.switchToTableTab(positionId);
      if (switched == null) {
        try {
          final result = await tabsController.loadOrderAndCreateTabForTable(
            tablePosition: tablePosition,
            getLastOrderOfPosition: () => getLastOrderOfPosition(
                tablePosition["positionEntry"]?["position_entry_id"] ?? nullId,
                0,
                context),
            getLabel: (orderNo) =>
                _buildTableTabLabel(tablePosition, orderNo: orderNo),
            onLoading: () {
              if (mounted) showLoadingProgress(context);
            },
            onLoadingComplete: () {
              if (mounted) Navigator.pop(context);
            },
            onError: (error) {
              if (mounted) showError(error, context);
            },
          );
          if (result.orderData != null) {
            await _loadOrderFromMap(result.orderData!);
          }
        } on StateError catch (e) {
          // Table can be checked-in with no order yet; in that case create a new order/tab.
          if (e.message == 'No order found for this table') {
            await tabsController.createTabForTable(
              tablePosition: tablePosition,
              orderRepository: _orderRepository,
              checkInTable: () async => tablePosition["positionEntry"],
              orderParams: NewOrderParams(
                saleEmployeeId: signedUser!.employeeId!,
                branchId: signedBranch!["branchId"],
                stationId: signedStation != null
                    ? signedStation!["stationConfigId"]
                    : nullId,
                userId: signedUser!.userId!,
                customerId: selectedCustomer != null
                    ? selectedCustomer!.customerId
                    : nullId,
                orderType: 0, // DineIn — table orders are always type 0
                positionEntryId: nullId,
              ),
              getLabel: (orderNo) =>
                  _buildTableTabLabel(tablePosition, orderNo: orderNo),
              getOrderNo: () => orderNo,
              guestCount: _getGuestCountFromPosition(tablePosition),
              onLoading: () {
                if (mounted) showLoadingProgress(context);
              },
              onLoadingComplete: () {
                if (mounted) Navigator.pop(context);
              },
              onError: (error) {
                if (mounted) showError(error, context);
              },
            );
          } else {
            rethrow;
          }
        }
      }
    }

    if (mounted) {
      setState(() => selectedTable = tablePosition);
    }
  }

  Future<void> _handleTableLongPress(Map<String, dynamic> tablePosition) async {
    if (!_enableMultiTabsOrder) {
      setState(() => selectedTable = tablePosition);
      return;
    }

    await _handleTableTapAction(tablePosition);
  }

  // void scrollListener() async {
  //   if (isLoadingMore) return;
  //   if (scrollController.position.pixels >=
  //       scrollController.position.maxScrollExtent * (70 / 100)) {
  //     offset += 15;
  //     setState(() {
  //       isLoadingMore = true;
  //     });
  //     fetchItems();
  //     setState(() {
  //       isLoadingMore = false;
  //     });
  //   }
  // }

  void fetchItems() {
    posItems.clear();
    helpingItems.clear();
    posItems.addAll(items);
    helpingItems.addAll(items);
    debugPrint('Items loaded: ${items.length}');
    debugPrint('posItems count: ${posItems.length}');
    setState(() {
      // isLoading = false;
    });
    // Modifiers load on demand when user opens modifier UI (no bulk preload to avoid DB load).
  }

  Future<void> fetchCategories() async {
    try {
      if (!mounted) return;

      // Clear existing categories first
      allCategories.clear();
      helpingCategories.clear();
      parentCategories.clear();

      // Filter categories for menu items only
      final menuCategories = categories
          .where((category) =>
              category['is_menu'] == true ||
              category['is_menu'] == 1 ||
              category['is_menu'] == '1')
          .toList();

      debugPrint('Total categories from global: ${categories.length}');
      debugPrint('Menu categories found: ${menuCategories.length}');

      for (var category in menuCategories) {
        ItemCategory itemCategory = ItemCategory.fromJson(category);
        allCategories.add(itemCategory);
        helpingCategories.add(itemCategory);
        if (itemCategory.parentCategoryId == itemCategory.categoryId ||
            itemCategory.parentCategoryId == nullId) {
          parentCategories.add(itemCategory);
        }
      }
      buildCategoryTree();

      debugPrint('allCategories count: ${allCategories.length}');
      debugPrint('currentLevel count: ${currentLevel.length}');

      if (mounted) {
        setState(() {});
        fetchItems();
      }
    } catch (e, stackTrace) {
      debugPrint('Error in fetchCategories: $e');
      await LogService().log(
          'ERROR', 'Failed to load categories: ${e.toString()}',
          stackTrace: stackTrace.toString());
      if (mounted) {
        showErrorSnackBar(context, 'Failed to load categories: $e');
      }
    }
  }

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final GlobalKey orderLineGlobalKey = GlobalKey();
  OverlayEntry? _itemBottomSheetOverlay;
  VoidCallback? _closeBottomSheetCallback;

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
        debugPrint('Failed to parse selected customer: $e');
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
          debugPrint('Failed to assign walking customer: $e');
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
          debugPrint('Failed to assign walking customer: $e');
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
      txtCustomer.text = _customerDisplayName(selectedCustomer!);
      if (mounted) {
        setState(() {});
      }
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
            txtCustomer.text = _customerDisplayName(selectedCustomer!);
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
    final need = getLocalAdministrationByName(customerNameAtNewOrderKey)
            ?['administrationValue']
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

  String _customerDisplayName(Customer customer) {
    if (customer.isCompany) {
      final companyName = customer.company.trim();
      if (companyName.isNotEmpty) {
        return companyName;
      }
    }
    return '${customer.firstname} ${customer.surname}'.trim();
  }

  /// Guest bucket key for the cart chip the user last selected.
  String _resolveSelectedGuestKey() {
    final splitLists = _getOrderState().splitLists;
    if (splitLists.isEmpty) return _initialGuestKey();

    var index = ref.read(selectedGuestIndexProvider);
    if (index < 0 || index >= splitLists.length) {
      index = 0;
      ref.read(selectedGuestIndexProvider.notifier).state = 0;
    }
    return splitLists.keys.elementAt(index);
  }

  void _clampSelectedGuestIndex() {
    final splitLists = _getOrderState().splitLists;
    if (splitLists.isEmpty) return;
    final index = ref.read(selectedGuestIndexProvider);
    if (index < 0 || index >= splitLists.length) {
      ref.read(selectedGuestIndexProvider.notifier).state = 0;
    }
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
      final name = _customerDisplayName(c).trim();
      if (name.isNotEmpty) return name;
    }
    return "Guest-1";
  }

  void manageDefaultCustomer() {
    if (!noRetailCustomerSale) {
      Map<String, dynamic>? customer;
      if (toggleValues[0]) {
        customer = customers.firstWhere(
            (element) => element["customer_id"] == dineInCustomer,
            orElse: () => null);
      } else if (toggleValues[1]) {
        customer = customers.firstWhere(
            (element) => element["customer_id"] == pickUpCustomer,
            orElse: () => null);
      } else {
        customer = customers.firstWhere(
            (element) => element["customer_id"] == deliveryCustomer,
            orElse: () => null);
      }
      if (customer != null) {
        selectedCustomer =
            Customer.fromJson(Map<String, dynamic>.from(customer));
        selectedCustomerForNewOrder ??= customer;
        txtCustomer.text = _customerDisplayName(selectedCustomer!);
      }
    }
  }

  /// end of part 1

  @override
  Widget build(BuildContext context) {
    // 3376787
    // 3725639
    // 3063380
    // 4203027
    // 2275325
    // 0220240656445
    //2645791
    //02202406244052
    // Read from controller state - this is now the source of truth
    final orderState = ref.watch(posOrderStateNotifierProvider);
    // Update modifier zone when selected order line changes (show that order line's item modifiers)
    ref.listen(selectedOrderLineProvider, (prev, next) {
      if (next != null) {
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
      // sync text controllers from restored pos state so payment/totals stay correct
      ref.listen<MultiOrderState>(multiOrderStateNotifierProvider,
          (prev, next) {
        if (prev?.activeTabId != next.activeTabId &&
            next.activeTab != null &&
            mounted) {
          setState(() {
            orderId = next.activeTab!.orderId;
            orderNo = next.activeTab!.orderNo;
          });
          final posState = ref.read(posOrderStateNotifierProvider);
          txtTotalOrder.text = posState.totalOrder.toString();
          txtDue.text = posState.totalOrder.toString();
          txtDiscount.text = posState.discount.toString();
          txtTip.text = posState.tip.toInt().toString();
        }
      });
    }
    ProductDataSource dataSource = ProductDataSource(
      products: posItems,
      wrapCell: _isDragDropEnabled
          ? (int index, Widget cell) => _buildDraggableDataGridRow(index, cell)
          : null,
    );

    /// setting variables
    bool showOrderLinesInTheRight = getLocalAdministrationByName(
            posOrderLinePositionKey)?["administrationValue"] ==
        "RIGHT";
    final showProductionPayment = ref.watch(showProductionPaymentProvider);

    // Check if only orderline should be shown
    final bool onlyOrderlineAtOrderScreen = getLocalAdministrationByName(
            onlyOrderlineAtOrderScreenKey)?["administrationValue"] ==
        "true";
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (event) {
        if (_closeBottomSheetCallback != null) {
          _closeBottomSheetCallback!();
        }
      },
      child: WillPopScope(
      onWillPop: () async {
        showDialog(
            context: context,
            builder: (context) => CupertinoAlertDialog(
                  title: const LocaleText('Do you want to close the order'),
                  actions: [
                    TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                          Navigator.pop(context);
                        },
                        child: const LocaleText('Yes')),
                    TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: const LocaleText('No')),
                  ],
                ));
        return false;
      },
      child: DragDropBarrier(
        enabled: _isDragDropEnabled,
        animationsEnabled: _animationsEnabled,
        onDrop: (payload) {
          settleOrderLine(Product.fromJson(payload.product), fromDrag: true);
        },
        child: Scaffold(
          key: _scaffoldKey,
          body: onlyOrderlineAtOrderScreen && !orderState.paymentVisible
              ? Column(
                  children: [
                    Material(
                      elevation: 10,
                      child: Container(
                        padding: EdgeInsets.only(left: 16, top: 4, bottom: 4, right: 16),
                        // Reduced header height for more vertical space
                        height: 50,
                        width: getWidth(context),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                BackButtonWide(
                                  width: 100,
                                  onPressed: () {
                                    if (productsVisible) {
                                      setState(() {
                                        productsVisible = false;
                                        _dismissInlineModifierZone();
                                      });
                                    } else if (orderState.paymentVisible) {
                                      // Update controller state - UI will update automatically
                                      ref
                                          .read(posOrderStateNotifierProvider
                                              .notifier)
                                          .setPaymentVisible(false);
                                      ref
                                          .read(showProductionPaymentProvider
                                              .notifier)
                                          .state = false;
                                    } else if (stack.isNotEmpty) {
                                      stack.removeLast();
                                      setState(() {});
                                    } else {
                                      if (widget.order != null) {
                                        clearOrderFields();
                                      }
                                      Navigator.pop(context);
                                    }
                                  },
                                ),
                                const SizedBox(width: 8),
                                Builder(
                                  builder: (context) {
                                    final table = selectedTable;
                                    if (table == null) return Container();

                                    final theme = Theme.of(context);
                                    final isDark = theme.brightness == Brightness.dark;
                                    final decoration = BoxDecoration(
                                      borderRadius: BorderRadius.circular(12),
                                      color: isDark ? const Color(0xFF2C2C35) : Colors.white,
                                      boxShadow: <BoxShadow>[
                                        BoxShadow(
                                          color: isDark 
                                            ? Colors.black.withValues(alpha: 0.2) 
                                            : Colors.black.withValues(alpha: 0.05),
                                          blurRadius: 8,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                      border: Border.all(
                                        color: isDark 
                                          ? Colors.white.withValues(alpha: 0.08) 
                                          : theme.colorScheme.outline.withValues(alpha: 0.1),
                                        width: 1,
                                      ),
                                    );

                                    return Row(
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
                                                ),
                                              ),
                                            );
                                          },
                                          child: Container(
                                            height: 44.0,
                                            padding: const EdgeInsets.symmetric(horizontal: 14),
                                            decoration: decoration,
                                            alignment: Alignment.center,
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text(
                                                  "${Locales.string(context, "Table no")}: ",
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w600,
                                                    color: theme.colorScheme.onSurface,
                                                    letterSpacing: -0.2,
                                                  ),
                                                ),
                                                Text(
                                                  (table["number"] ?? "").toString(),
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w600,
                                                    color: theme.colorScheme.onSurface,
                                                    letterSpacing: -0.2,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        sizedBoxWidth(8),
                                        GestureDetector(
                                          onTap: _openNumberOfGuestsPicker,
                                          child: Container(
                                            height: 44.0,
                                            padding: const EdgeInsets.symmetric(horizontal: 14),
                                            decoration: decoration,
                                            alignment: Alignment.center,
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                LocaleText(
                                                  "Number of guests",
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w600,
                                                    color: theme.colorScheme.onSurface,
                                                    letterSpacing: -0.2,
                                                  ),
                                                ),
                                                Text(
                                                  ": ",
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w600,
                                                    color: theme.colorScheme.onSurface,
                                                    letterSpacing: -0.2,
                                                  ),
                                                ),
                                                Text(
                                                  numberOfGuests.toString(),
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w600,
                                                    color: theme.colorScheme.onSurface,
                                                    letterSpacing: -0.2,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                              ],
                            ),
                            sizedBoxWidth(3),
                            Row(
                              children: [
                                sizedBoxWidth(5),
                                selectedAppType == AppType.Waiter ||
                                        selectedAppType == AppType.Restaurant
                                    ? Container(
                                      child: LayoutBuilder(
                                          builder: (context, constraints) {
                                            final bool isTight = constraints.maxWidth < 360;
                                            const double minW = 0;
                                            final EdgeInsets childPad = EdgeInsets.symmetric(
                                              horizontal: isTight ? 10 : 14,
                                              vertical: kPaddingSmall,
                                            );
                                            final double fontSize = isTight ? 12 : 12;

                                            return Material(
                                              color: kTransparentColor,
                                              elevation: 3,
                                              shadowColor: kBlackColor.withValues(alpha: 0.18),
                                              shape: RoundedRectangleBorder(
                                                borderRadius: appButtonRadius,
                                                side: BorderSide(
                                                  color: _orderTypeError
                                                      ? kRedColor
                                                      : (Theme.of(context).brightness == Brightness.dark
                                                          ? kGreyColor.withValues(alpha: 0.45)
                                                          : kWhiteColor.withValues(alpha: 0.45)),
                                                  width: _orderTypeError ? 1.6 : 1.1,
                                                ),
                                              ),
                                              child: ToggleButtonsTheme(
                                                data: ToggleButtonsThemeData(
                                                  // High-contrast segmented style + visible separators
                                                  color: kBlackColor,
                                                  selectedColor: kWhiteColor,
                                                  fillColor: kPrimaryColor,
                                                  borderColor: Theme.of(context).brightness == Brightness.dark
                                                      ? kGreyColor.withValues(alpha: 0.35)
                                                      : kWhiteColor.withValues(alpha: 0.45),
                                                  selectedBorderColor: Theme.of(context).brightness == Brightness.dark
                                                      ? kGreyColor.withValues(alpha: 0.55)
                                                      : kWhiteColor,
                                                  borderWidth: 1.1,
                                                  constraints: BoxConstraints(
                                                    minHeight: kMinTouchTarget,
                                                    minWidth: minW,
                                                  ),
                                                ),
                                                child: ToggleButtons(
                                                  borderRadius: appButtonRadius,
                                                  children: [
                                                    _orderTypeSegment(
                                                        "dine_in",
                                                        childPad,
                                                        fontSize,
                                                        toggleValues.length > 0 &&
                                                            toggleValues[0]),
                                                    _orderTypeSegment(
                                                        "pick_up",
                                                        childPad,
                                                        fontSize,
                                                        toggleValues.length > 1 &&
                                                            toggleValues[1]),
                                                    _orderTypeSegment(
                                                        "delivery",
                                                        childPad,
                                                        fontSize,
                                                        toggleValues.length > 2 &&
                                                            toggleValues[2]),
                                                    _orderTypeSegment(
                                                        "retail",
                                                        childPad,
                                                        fontSize,
                                                        toggleValues.length > 3 &&
                                                            toggleValues[3]),
                                                  ],
                                                  isSelected: toggleValues,
                                                  onPressed: (index) =>
                                                      _onOrderTypeToggle(index),
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                    )
                                    : SizedBox.shrink(),
                                sizedBoxWidth(3),
                                (!_enableMultiTabsOrder && (getLocalAdministrationByName(enableCustomerSelectionKey)?["administrationValue"] == "true" || getLocalAdministrationByName(customerNameAtNewOrderKey)?["administrationValue"] == "true"))
                                    ? Column(
                                        children: [
                                          Expanded(
                                            child: Semantics(
                                              button: true,
                                              label: Locales.string(
                                                  context, 'customer'),
                                              value: txtCustomer.text,
                                              child: GestureDetector(
                                              onTap: () {
                                                Navigator.push(
                                                    context,
                                                    CupertinoPageRoute(
                                                        builder:
                                                            (_) =>
                                                                SelectCustomer(
                                                                  onSelect:
                                                                      (value) {
                                                                    selectedCustomer =
                                                                        Customer.fromJson(
                                                                            value);
                                                                    setState(
                                                                        () {
                                                                      txtCustomer.text = _customerDisplayName(selectedCustomer!);
                                                                    });
                                                                  },
                                                                )));
                                              },
                                              child: Container(
                                                constraints: const BoxConstraints(
                                                  minWidth: 150,
                                                  maxWidth: 150,
                                                ),
                                                decoration: BoxDecoration(
                                                  borderRadius: appSurfaceRadius,
                                                  color: Theme.of(context).brightness == Brightness.dark
                                                      ? kGreyColor.withValues(alpha: 0.16)
                                                      : Theme.of(context).colorScheme.surfaceContainerLow,
                                                  border: Border.all(
                                                    color: Theme.of(context).brightness == Brightness.dark
                                                        ? kGreyColor.withValues(alpha: 0.55)
                                                        : Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
                                                    width: Theme.of(context).brightness == Brightness.dark ? 1.2 : 1,
                                                  ),
                                                  boxShadow: [
                                                    BoxShadow(
                                                      color: Theme.of(context).brightness == Brightness.dark
                                                          ? kBlackColor.withValues(alpha: 0.28)
                                                          : kBlackColor.withValues(alpha: 0.04),
                                                      blurRadius: Theme.of(context).brightness == Brightness.dark ? 10 : 6,
                                                      offset: const Offset(0, 2),
                                                    ),
                                                  ],
                                                ),
                                                padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                                                child: Row(
                                                  mainAxisSize: MainAxisSize.min,
                                                  mainAxisAlignment: MainAxisAlignment.center,
                                                  children: [
                                                    Icon(
                                                      Icons.person_outline,
                                                      size: 16,
                                                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                                                    ),
                                                    const SizedBox(width: 4),
                                                    Flexible(
                                                      fit: FlexFit.loose,
                                                      child: TextField(
                                                        controller: txtCustomer,
                                                        enabled: false,
                                                              textAlign: TextAlign.center,
                                                              textAlignVertical: TextAlignVertical.center,
                                                              style: TextStyle(
                                                                fontSize: 12,
                                                                fontWeight: FontWeight.w600,
                                                                color: Theme.of(context).brightness == Brightness.dark
                                                                    ? kWhiteColor
                                                                    : kBlackColor,
                                                              ),
                                                              decoration: InputDecoration(
                                                                border: InputBorder.none,
                                                                enabledBorder: InputBorder.none,
                                                                focusedBorder: InputBorder.none,
                                                                contentPadding: EdgeInsets.symmetric(vertical: 6),
                                                                isDense: true,
                                                                hintStyle: TextStyle(
                                                                  fontSize: 12,
                                                                  color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.8),
                                                                ),
                                                                labelStyle: TextStyle(
                                                                  fontSize: 12,
                                                                  fontWeight: FontWeight.w600,
                                                                  color: Theme.of(context).brightness == Brightness.dark
                                                                      ? kWhiteColor.withValues(alpha: 0.9)
                                                                      : kBlackColor,
                                                                ),
                                                                labelText: Locales.string(context, 'customer'),
                                                                floatingLabelBehavior: FloatingLabelBehavior.never,
                                                              ),
                                                      ),
                                                    ),
                                                    const SizedBox(width: 2),
                                                    Icon(
                                                      Icons.expand_more,
                                                      size: 16,
                                                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                            ),
                                          ),
                                        ],
                                      )
                                : SizedBox.shrink(),
                                const SizedBox(width: 12),
                                SizedBox(
                                  width: 130,
                                  height: 44,
                                  child: CustomButton(
                                      color: Theme.of(context).colorScheme.error.withValues(alpha: 0.1),
                                      borderColor: Theme.of(context).colorScheme.error.withValues(alpha: 0.3),
                                      borderRadius: 16,
                                      padding: 12,
                                      onTap: () async {
                                        showCupertinoDialog(
                                            barrierDismissible: true,
                                            context: context,
                                            builder: (_) =>
                                                SimpleCupertinoDialog(
                                                  alertText:
                                                      "Do you want to cancel the order",
                                                  contentText:
                                                      "The order items and modifiers will be lost",
                                                  yesPressed: () async {
                                                    Navigator.pop(
                                                        context); // Close dialog first

                                                    // If multi-tabs enabled and more than 1 tab, cancel only active tab
                                                    final tabCancelled =
                                                        await _cancelActiveTabOrder();

                                                    if (!tabCancelled) {
                                                      // Normal flow: single tab or multi-tabs disabled
                                                      clearOrder(forceCancel: true);
                                                      if (_enableMultiTabsOrder) {
                                                        try {
                                                          ref
                                                              .read(
                                                                  orderTabsControllerProvider)
                                                              .clearAllTabsAndStates();
                                                        } catch (e) {
                                                          debugPrint(
                                                              'Error clearing tab state: $e');
                                                        }
                                                      } // Clear tab logic when popping
                                                      // Only pop once - the dialog is already closed above
                                                      if (Navigator.canPop(
                                                          context)) {
                                                        Navigator.pop(
                                                            context,
                                                            widget.order != null
                                                                ? false
                                                                : true);
                                                      }
                                                    }
                                                    // If tabCancelled is true, we already handled tab switching
                                                    // and don't need to pop navigators
                                                  },
                                                  noPressed: () =>
                                                      Navigator.pop(context),
                                                ));
                                      },
                                      widget: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.close,
                                            size: 16,
                                            color: Theme.of(context).brightness == Brightness.dark 
                                                ? Colors.white 
                                                : Theme.of(context).colorScheme.error,
                                          ),
                                          const SizedBox(width: 4),
                                          Flexible(
                                            child: LocaleText(
                                              "Cancel order",
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                color: Theme.of(context).brightness == Brightness.dark 
                                                    ? Colors.white 
                                                    : Theme.of(context).colorScheme.error,
                                                fontWeight: FontWeight.w700,
                                                fontSize: 13,
                                              ),
                                            ),
                                          ),
                                        ],
                                  )),
                                ),
                                const SizedBox(width: 12),
                                _buildChangeUserButton(),

                                /// this is option for tracking internet connection.
                                // sizedBoxWidth10,
                                // Directionality(
                                //   textDirection: Locales.lang == "he"
                                //       ? TextDirection.rtl
                                //       : TextDirection.ltr,
                                //   child: BlocBuilder<InternetCubit, bool>(
                                //     builder: (context, state) {
                                //       return Image.asset(
                                //         state
                                //             ? "assets/images/connected.png"
                                //             : "assets/images/notConnected.png",
                                //         width: 40,
                                //         color: state
                                //             ? CupertinoColors.activeGreen
                                //             : CupertinoColors.destructiveRed,
                                //       );
                                //     },
                                //   ),
                                // ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: orderLineComponent(isOnlyOrderlineMode: true),
                    ),
                  ],
                )
              : SizedBox(
                  height: getHeight(context),
                  width: getWidth(context),
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Material(
                            elevation: 10,
                            child: Container(
                              padding: EdgeInsets.only(left: 16, top: 4, bottom: 4, right: 16),
                              // Reduced header height for more vertical space
                              height: 50,
                              width: getWidth(context),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.start,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        BackButtonWide(
                                        width: 100,
                                        onPressed: () {
                                          final orderState = _getOrderState();
                                          if (orderState.paymentVisible) {
                                            // Update controller state - UI will update automatically
                                            ref
                                                .read(
                                                    posOrderStateNotifierProvider
                                                        .notifier)
                                                .setPaymentVisible(false);
                                            ref
                                                .read(
                                                    showProductionPaymentProvider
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
                                      const SizedBox(width: 8),
                                      Builder(
                                        builder: (context) {
                                          final table = selectedTable;
                                          if (table == null) return Container();

                                          final theme = Theme.of(context);
                                          final isDark = theme.brightness == Brightness.dark;
                                          final decoration = BoxDecoration(
                                            borderRadius: BorderRadius.circular(12),
                                            color: isDark ? const Color(0xFF2C2C35) : Colors.white,
                                            boxShadow: <BoxShadow>[
                                              BoxShadow(
                                                color: isDark 
                                                  ? Colors.black.withValues(alpha: 0.2) 
                                                  : Colors.black.withValues(alpha: 0.05),
                                                blurRadius: 8,
                                                offset: const Offset(0, 2),
                                              ),
                                            ],
                                            border: Border.all(
                                              color: isDark 
                                                ? Colors.white.withValues(alpha: 0.08) 
                                                : theme.colorScheme.outline.withValues(alpha: 0.1),
                                              width: 1,
                                            ),
                                          );

                                          return Row(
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
                                                      ),
                                                    ),
                                                  );
                                                },
                                                child: Container(
                                                  height: 44.0,
                                                  padding: const EdgeInsets.symmetric(horizontal: 14),
                                                  decoration: decoration,
                                                  alignment: Alignment.center,
                                                  child: Row(
                                                    mainAxisSize: MainAxisSize.min,
                                                    children: [
                                                      Text(
                                                        "${Locales.string(context, "Table no")}: ",
                                                        style: TextStyle(
                                                          fontSize: 14,
                                                          fontWeight: FontWeight.w600,
                                                          color: theme.colorScheme.onSurface,
                                                          letterSpacing: -0.2,
                                                        ),
                                                      ),
                                                      Text(
                                                        (table["number"] ?? "").toString(),
                                                        style: TextStyle(
                                                          fontSize: 14,
                                                          fontWeight: FontWeight.w600,
                                                          color: theme.colorScheme.onSurface,
                                                          letterSpacing: -0.2,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                              sizedBoxWidth(8),
                                              GestureDetector(
                                                onTap: _openNumberOfGuestsPicker,
                                                child: Container(
                                                  height: 44.0,
                                                  padding: const EdgeInsets.symmetric(horizontal: 14),
                                                  decoration: decoration,
                                                  alignment: Alignment.center,
                                                  child: Row(
                                                    mainAxisSize: MainAxisSize.min,
                                                    children: [
                                                      LocaleText(
                                                        "Number of guests",
                                                        style: TextStyle(
                                                          fontSize: 14,
                                                          fontWeight: FontWeight.w600,
                                                          color: theme.colorScheme.onSurface,
                                                          letterSpacing: -0.2,
                                                        ),
                                                      ),
                                                      Text(
                                                        ": ",
                                                        style: TextStyle(
                                                          fontSize: 14,
                                                          fontWeight: FontWeight.w600,
                                                          color: theme.colorScheme.onSurface,
                                                          letterSpacing: -0.2,
                                                        ),
                                                      ),
                                                      Text(
                                                        numberOfGuests.toString(),
                                                        style: TextStyle(
                                                          fontSize: 14,
                                                          fontWeight: FontWeight.w600,
                                                          color: theme.colorScheme.onSurface,
                                                          letterSpacing: -0.2,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ],
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                  ),
                                  sizedBoxWidth(3),
                                  Row(
                                    children: [
                                      const SizedBox(width: 12),
                                      selectedAppType == AppType.Waiter ||
                                              selectedAppType ==
                                                  AppType.Restaurant
                                          ? SizedBox(
                                              height: 44,
                                              child: Container(
                                                decoration: BoxDecoration(
                                                color: Theme.of(context).brightness == Brightness.dark
                                                    ? const Color(0xFF1B1A28)
                                                    : kWhiteColor,
                                                borderRadius: BorderRadius.circular(10),
                                                border: Border.all(
                                                  color: _orderTypeError
                                                      ? kRedColor
                                                      : (Theme.of(context).brightness == Brightness.dark
                                                          ? kWhiteColor.withValues(alpha: 0.08)
                                                          : kBlackColor.withValues(alpha: 0.1)),
                                                  width: _orderTypeError ? 1.6 : 1,
                                                ),
                                              ),
                                              padding: const EdgeInsets.all(3),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: List.generate(4, (index) {
                                                  final titles = ["Dine in", "pick up", "delivery", "retail"];
                                                  final isSelected = toggleValues[index];
                                                  final isDark = Theme.of(context).brightness == Brightness.dark;
                                                  return GestureDetector(
                                                    onTap: () => _onOrderTypeToggle(index),
                                                    child: AnimatedContainer(
                                                      duration: const Duration(milliseconds: 200),
                                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                                      decoration: BoxDecoration(
                                                        color: isSelected
                                                            ? Theme.of(context).colorScheme.primary
                                                            : Colors.transparent,
                                                        borderRadius: appButtonRadius,
                                                      ),
                                                      child: LocaleText(
                                                        titles[index],
                                                        style: TextStyle(
                                                          fontSize: 12,
                                                          fontWeight: FontWeight.w600,
                                                          color: isSelected
                                                              ? kWhiteColor
                                                              : (isDark ? kWhiteColor.withValues(alpha: 0.7) : kBlackColor),
                                                        ),
                                                      ),
                                                    ),
                                                  );
                                                }),
                                              ),
                                            ),
                                          )
                                          : SizedBox.shrink(),
                                      sizedBoxWidth(3),
                                      (!_enableMultiTabsOrder && (getLocalAdministrationByName(enableCustomerSelectionKey)?["administrationValue"] == "true" || getLocalAdministrationByName(customerNameAtNewOrderKey)?["administrationValue"] == "true"))
                                          ? SizedBox(
                                        width: 120,
                                            child: Column(
                                                children: [
                                                  Expanded(
                                                    child: GestureDetector(
                                                      onTap: () {
                                                        Navigator.push(
                                                            context,
                                                            CupertinoPageRoute(
                                                                builder: (_) =>
                                                                    SelectCustomer(
                                                                      onSelect:
                                                                          (value) {
                                                                        selectedCustomer =
                                                                            Customer.fromJson(
                                                                                value);
                                                                        setState(
                                                                            () {
                                                                          txtCustomer.text = _customerDisplayName(selectedCustomer!);
                                                                        });
                                                                      },
                                                                    )));
                                                      },
                                                      child: Container(

                                                        constraints: const BoxConstraints(
                                                          minWidth: 130,
                                                          maxWidth: 280,
                                                        ),
                                                        decoration: BoxDecoration(

                                                          borderRadius: appSurfaceRadius,
                                                          color: Theme.of(context).brightness == Brightness.dark
                                                              ? kGreyColor.withValues(alpha: 0.16)
                                                              : Theme.of(context).colorScheme.surfaceContainerLow,
                                                          border: Border.all(
                                                            color: Theme.of(context).brightness == Brightness.dark
                                                                ? kGreyColor.withValues(alpha: 0.55)
                                                                : Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
                                                            width: Theme.of(context).brightness == Brightness.dark ? 1.2 : 1,
                                                          ),
                                                          boxShadow: [
                                                            BoxShadow(
                                                              color: Theme.of(context).brightness == Brightness.dark
                                                                  ? kBlackColor.withValues(alpha: 0.28)
                                                                  : kBlackColor.withValues(alpha: 0.1),
                                                              blurRadius: Theme.of(context).brightness == Brightness.dark ? 10 : 6,
                                                              offset: const Offset(0, 2),
                                                            ),
                                                          ],
                                                        ),
                                                        padding: EdgeInsets.symmetric(horizontal: 4),
                                                        child: Row(
                                                          mainAxisAlignment: MainAxisAlignment.center,
                                                          crossAxisAlignment: CrossAxisAlignment.start,
                                                          children: [
                                                            Flexible(
                                                              fit: FlexFit.loose,
                                                              child: TextField(
                                                                controller: txtCustomer,
                                                                enabled: false,
                                                                textAlign: TextAlign.center,
                                                                textAlignVertical: TextAlignVertical.center,
                                                                style: TextStyle(
                                                                  fontSize: 12,
                                                                  fontWeight: FontWeight.w600,
                                                                  color: Theme.of(context).brightness == Brightness.dark
                                                                      ? kWhiteColor
                                                                      : kBlackColor,
                                                                ),
                                                                decoration: InputDecoration(
                                                                  border: InputBorder.none,
                                                                  enabledBorder: InputBorder.none,
                                                                  focusedBorder: InputBorder.none,
                                                                  isDense: true,
                                                                  hintStyle: TextStyle(
                                                                    fontSize: 12,
                                                                    color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.8),
                                                                  ),
                                                                  labelStyle: TextStyle(
                                                                    fontSize: 12,
                                                                    fontWeight: FontWeight.w600,
                                                                    color: Theme.of(context).brightness == Brightness.dark
                                                                        ? kWhiteColor.withValues(alpha: 0.9)
                                                                        : kBlackColor,
                                                                  ),
                                                                  labelText: Locales.string(context, 'customer'),
                                                                  floatingLabelBehavior: FloatingLabelBehavior.never,
                                                                ),
                                                              ),
                                                            ),
                                                            const SizedBox(width: 4),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                          )
                                          : SizedBox.shrink(),
                                      const SizedBox(width: 12),
                                      SizedBox(
                                        width: 112,
                                        height: 44,
                                        child: CustomButton(
                                            color: Theme.of(context).colorScheme.error.withValues(alpha: 0.1),
                                            borderColor: Theme.of(context).colorScheme.error.withValues(alpha: 0.3),
                                            borderRadius: 16,
                                            padding: 12,
                                            onTap: () async {
                                              showCupertinoDialog(
                                                  barrierDismissible: true,
                                                  context: context,
                                                  builder: (_) =>
                                                      SimpleCupertinoDialog(
                                                        alertText:
                                                            "Do you want to cancel the order",
                                                        contentText:
                                                            "The order items and modifiers will be lost",
                                                        yesPressed: () async {
                                                          Navigator.pop(
                                                              context); // Close dialog first

                                                          // If multi-tabs enabled and more than 1 tab, cancel only active tab
                                                          final tabCancelled =
                                                              await _cancelActiveTabOrder();

                                                          if (!tabCancelled) {
                                                            // Normal flow: single tab or multi-tabs disabled
                                                            clearOrder(forceCancel: true);
                                                            if (_enableMultiTabsOrder) {
                                                              try {
                                                                ref
                                                                    .read(
                                                                        orderTabsControllerProvider)
                                                                    .clearAllTabsAndStates();
                                                              } catch (e) {
                                                                debugPrint(
                                                                    'Error clearing tab state: $e');
                                                              }
                                                            } // Clear tab logic when popping
                                                            // Only pop once - the dialog is already closed above
                                                            if (Navigator
                                                                .canPop(
                                                                    context)) {
                                                              Navigator.pop(
                                                                  context,
                                                                  widget.order !=
                                                                          null
                                                                      ? false
                                                                      : true);
                                                            }
                                                          }
                                                          // If tabCancelled is true, we already handled tab switching
                                                          // and don't need to pop navigators
                                                        },
                                                        noPressed: () =>
                                                            Navigator.pop(
                                                                context),
                                                      ));
                                            },
                                            widget: Center(
                                                child: LocaleText(
                                              "Cancel order",
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                  color: Theme.of(context).brightness == Brightness.dark 
                                                      ? Colors.white 
                                                      : Theme.of(context).colorScheme.error,
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 13),
                                            ))),
                                      ),
                                      const SizedBox(width: 12),
                                      _buildChangeUserButton(),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(
                            height: getHeight(context) - 60,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                !showOrderLinesInTheRight
                                    ? SizedBox(
                                        width: _orderPanelWidth ?? (MediaQuery.of(context).size.width * (orderState.paymentVisible ? 0.25 : 0.333)),
                                        child: orderLineComponent(),
                                      )
                                    : SizedBox.shrink(),
                                !showOrderLinesInTheRight
                                    ? MouseRegion(
                                        cursor: SystemMouseCursors.resizeLeftRight,
                                        child: GestureDetector(
                                          behavior: HitTestBehavior.translucent,
                                          onHorizontalDragUpdate: (details) {
                                            setState(() {
                                              _orderPanelWidth = (_orderPanelWidth ?? MediaQuery.of(context).size.width * (orderState.paymentVisible ? 0.25 : 0.333)) + details.delta.dx;
                                              if (_orderPanelWidth! < 200) _orderPanelWidth = 200;
                                              if (_orderPanelWidth! > MediaQuery.of(context).size.width * 0.7) _orderPanelWidth = MediaQuery.of(context).size.width * 0.7;
                                              _itemBottomSheetOverlay?.markNeedsBuild();
                                            });
                                          },
                                          child: Container(
                                            width: 16,
                                            color: Colors.transparent,
                                            child: Center(
                                              child: Container(
                                                width: 4,
                                                height: 40,
                                                decoration: BoxDecoration(
                                                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.2),
                                                  borderRadius: BorderRadius.circular(2),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      )
                                    : SizedBox.shrink(),
                                selectedAppType != AppType.Waiter &&
                                        orderState.paymentVisible
                                    ? Expanded(
                                        flex: 3,
                                        child: SizedBox(
                                          height: getHeight(context) - 60,
                                          child: showProductionPayment
                                              ? ProductionPaymentPanel(
                                                  totalOrder:
                                                      orderState.totalOrder,
                                                  // double
                                                  posPaymentTypes:
                                                      posPaymentTypes,
                                                  // List<Map<String,dynamic>>
                                                  posCurrencyTypes:
                                                      posCurrencyTypes,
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
                                                  totalOrder:
                                                      orderState.totalOrder,
                                                  // double
                                                  posPaymentTypes:
                                                      posPaymentTypes,
                                                  // List<Map<String,dynamic>>
                                                  posCurrencyTypes:
                                                      posCurrencyTypes,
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
                                                    // Payment panel handles printing in onFinishOrder
                                                    // We just need to settle the payment without printing
                                                    await settlePayment(
                                                        shouldPrint: false);
                                                  },
                                                  customerId: selectedCustomer
                                                          ?.customerId ??
                                                      walkingCustomerId,
                                                  // Blank for generic/walk-in
                                                  // so the cashier can type one.
                                                  customerEmail: selectedCustomer
                                                              ?.customerId ==
                                                          walkingCustomerId
                                                      ? ''
                                                      : selectedCustomer?.email,
                                                ),
                                        ),
                                      )
                                    : const SizedBox.shrink(),
                                (getLocalAdministrationByName(
                                                    categoryListLocationKey)?[
                                                "administrationValue"] ==
                                            "LEFT" &&
                                            !_showProductsAndCategoriesHorizontal &&
                                            !_isCategoryTreeMainViewActive &&
                                            !orderState.paymentVisible)
                                    ? Expanded(
                                        child: SizedBox(
                                          height: getHeight(context) - 50,
                                          // Same elevation as the products panel so the
                                          // divider shadow on both sides of the category
                                          // strip is identical (consistent left/right lines).
                                          child: Material(
                                            elevation: 10,
                                            child: _buildOrderLineRemoveDropZone(
                                              child: CategoryList(
                                                allCategories: allCategories,
                                                categoryScrollController:
                                                    categoryScrollController,
                                                onCategoryTapped: (category) {
                                                  print("tapped");
                                                  filterItems(category.categoryId);
                                                },
                                              ),
                                            ),
                                          ),
                                        ),
                                      )
                                    : SizedBox.shrink(),
                                !orderState.paymentVisible
                                    ? Expanded(
                                        flex: getWidth(context) > 1000 ? 4 : 3,
                                        child: _buildOrderLineRemoveDropZone(
                                          child: SizedBox(
                                            height: getHeight(context) - 50,
                                            child: Material(
                                              elevation: 10,
                                              child: Column(
                                                children: [
                                                  if (_enableMultiTabsOrder) ...[
                                                    OrderTabsBar(
                                                      isDarkMode: isDarkMode,
                                                      trailingWidget: _buildCustomerSelectorWidget(),
                                                      onTabSelected: (tab) {
                                                        _switchToTab(tab.id);
                                                      },
                                                      onRequestCloseTab:
                                                          (tab) =>
                                                              _handleCloseTab(
                                                                  tab),
                                                      onRequestNewTab: () {
                                                        _createNewOrderForNewTab();
                                                      },
                                                    ),
                                                    const SizedBox(height: 4),
                                                  ],
                                                  OrderControlsBar(
                                                    selectedQuantity:
                                                        selQuantity,
                                                    onQuantityChanged: (v) =>
                                                        setState(() =>
                                                            selQuantity = v),
                                                    customQtyController:
                                                        txtCustomQtyAmount,
                                                  ),
                                                  Padding(
                                                          // Align with the top toolbar (left: 16)
                                                          // so the search row shares the same left
                                                          // edge as the Back / Dine-in buttons above.
                                                          padding:
                                                              EdgeInsets
                                                                  .symmetric(
                                                                  horizontal: kPaddingMedium),
                                                          child: Row(
                                                            mainAxisAlignment: MainAxisAlignment.center,
                                                            children: [
                                                              modifiersVisible
                                                                  ? BackButtonWide(
                                                                      width: 100,
                                                                      onPressed:
                                                                          () {
                                                                        setState(
                                                                            () {
                                                                          modifiersVisible =
                                                                              false;
                                                                        });
                                                                        _drainAddOrderLineQueueIfAny();
                                                                      },
                                                                    )
                                                                  : (productsVisible || stack.isNotEmpty || _isProductSearchActive) ? BackButtonWide(
                                                                      width:
                                                                          100,
                                                                      onPressed:
                                                                          () {
                                                                        // An active inline search takes priority:
                                                                        // Back clears the search and returns to the
                                                                        // previous view before touching navigation.
                                                                        if (_isProductSearchActive) {
                                                                          _searchDebounce?.cancel();
                                                                          txtSearch.clear();
                                                                          _performSearch('');
                                                                        } else if (productsVisible) {
                                                                          setState(
                                                                              () {
                                                                                productsVisible =
                                                                                    false;
                                                                                _dismissInlineModifierZone();
                                                                              });
                                                                        } else if (modifiersVisible) {
                                                                          setState(
                                                                              () {
                                                                                modifiersVisible =
                                                                                    false;
                                                                              });
                                                                          _drainAddOrderLineQueueIfAny();
                                                                        } else if (stack
                                                                            .isNotEmpty) {
                                                                          stack
                                                                              .removeLast();
                                                                          setState(
                                                                              () {});
                                                                          _drainAddOrderLineQueueIfAny();
                                                                        }
                                                                      },
                                                                    ) : SizedBox.shrink(),
                                                              if (productsVisible || _isProductSearchActive) ...[
                                                              sizedBoxWidth(5),
                                                              // Grid / List segment toggle
                                                              _ViewToggleSegmentedControl(
                                                                isGridSelected: screenViewValue,
                                                                onGridTap: () async {
                                                                  if (!screenViewValue) {
                                                                    screenViewValue = true;
                                                                    final admin = getLocalAdministrationByName(posProductMenuasGridKey);
                                                                    if (admin != null) {
                                                                      admin["administrationValue"] = "true";
                                                                      await updateAdministration(admin, signedUser!.employeeId ?? nullId);
                                                                    }
                                                                    setState(() {});
                                                                  }
                                                                },
                                                                onListTap: () async {
                                                                  if (screenViewValue) {
                                                                    screenViewValue = false;
                                                                    final admin = getLocalAdministrationByName(posProductMenuasGridKey);
                                                                    if (admin != null) {
                                                                      admin["administrationValue"] = "false";
                                                                      await updateAdministration(admin, signedUser!.employeeId ?? nullId);
                                                                    }
                                                                    setState(() {});
                                                                  }
                                                                },
                                                              ),
                                                              ],
                                                              // Only space the leading controls when one is
                                                              // actually shown; otherwise the search box would
                                                              // start 5px right of the column's left edge.
                                                              if (modifiersVisible ||
                                                                  productsVisible ||
                                                                  stack.isNotEmpty)
                                                                sizedBoxWidth5,
                                                              getLocalAdministrationByName(
                                                                              showFavoriteProductsButtonKey)?[
                                                                          "administrationValue"] ==
                                                                      "true"
                                                                  ? Expanded(
                                                                      child: CustomButton(
                                                                        padding: 5,
                                                                        color: kBlackColor,
                                                                        onTap: () {
                                                                          setState(() {
                                                                            _dismissInlineModifierZone();
                                                                            productsVisible = true;
                                                                            posItems = helpingItems.where((element) => element["is_favorite"] == "true").toList();
                                                                          });
                                                                          _drainAddOrderLineQueueIfAny();
                                                                        },
                                                                        widget: Center(
                                                                          child: Row(
                                                                            mainAxisSize: MainAxisSize.min,
                                                                            children: [
                                                                              Icon(Icons.star_border_rounded, size: 18, color: kWhiteColor),
                                                                              sizedBoxWidth(6),
                                                                              LocaleText(
                                                                                "Favorite",
                                                                                style: textNormalWhiteStyle,
                                                                              ),
                                                                            ],
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    )
                                                                  : SizedBox.shrink(),
                                                              // Gap before the search box only when the favorite
                                                              // button precedes it; keeps the box flush at 16px.
                                                              if (getLocalAdministrationByName(
                                                                          showFavoriteProductsButtonKey)?[
                                                                      "administrationValue"] ==
                                                                  "true")
                                                                sizedBoxWidth(5),
                                                              Expanded(
                                                                child: Container(
                                                                      height: 44,
                                                                      width: double.infinity,
                                                                      decoration: BoxDecoration(
                                                                        borderRadius: BorderRadius.circular(6),
                                                                        color: Theme.of(context).colorScheme.surfaceContainerHighest,
                                                                        border: Border.all(
                                                                          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
                                                                          width: 1,
                                                                        ),
                                                                      ),
                                                                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                                                                      child: Row(
                                                                        children: [
                                                                          Icon(
                                                                            Icons.search_rounded,
                                                                            size: 20,
                                                                            color: isDarkMode
                                                                              ? Colors.white.withValues(alpha: 0.6)
                                                                              : Colors.black87,
                                                                          ),
                                                                          const SizedBox(width: 8),
                                                                          Expanded(
                                                                            child: SizedBox(
                                                                                height: 26,
                                                                                child: TextField(
                                                                                  controller: txtSearch,
                                                                                  focusNode: focusSearch,
                                                                                  maxLines: 1,
                                                                                  textInputAction: TextInputAction.search,
                                                                                  textAlignVertical: TextAlignVertical.center,
                                                                                  style: TextStyle(
                                                                                    fontSize: 14,
                                                                                    fontWeight: FontWeight.w500,
                                                                                    color: isDarkMode ? Colors.white : Colors.black87,
                                                                                  ),
                                                                                  onChanged: (String v) {
                                                                                    _searchDebounce?.cancel();
                                                                                    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
                                                                                      if (!mounted) return;
                                                                                      _performSearch(v);
                                                                                      });
                                                                                  },
                                                                                  decoration: InputDecoration(
                                                                                    isDense: true,
                                                                                    contentPadding: EdgeInsets.symmetric(horizontal: 0, vertical: 6),
                                                                                    border: InputBorder.none,
                                                                                    enabledBorder: InputBorder.none,
                                                                                    focusedBorder: InputBorder.none,
                                                                                    hintMaxLines: 1,
                                                                                    hintStyle: TextStyle(
                                                                                        fontSize: 13,
                                                                                        fontWeight: FontWeight.w400,
                                                                                        overflow: TextOverflow.ellipsis,
                                                                                        color: isDarkMode ? Colors.white.withValues(alpha: 0.5) : Colors.black.withValues(alpha: 0.35),
                                                                                      ),
                                                                                    hintText: Locales.string(context, 'search_product'),
                                                                                  ),
                                                                                ),
                                                                              ),
                                                                          ),
                                                                          // Clear button: only while a query is present.
                                                                          ValueListenableBuilder<TextEditingValue>(
                                                                            valueListenable: txtSearch,
                                                                            builder: (context, value, _) {
                                                                              if (value.text.isEmpty) {
                                                                                return const SizedBox.shrink();
                                                                              }
                                                                              return InkWell(
                                                                                onTap: () {
                                                                                  _searchDebounce?.cancel();
                                                                                  txtSearch.clear();
                                                                                  _performSearch('');
                                                                                  if (mounted) focusSearch.requestFocus();
                                                                                },
                                                                                borderRadius: BorderRadius.circular(20),
                                                                                child: Padding(
                                                                                  padding: const EdgeInsets.all(4),
                                                                                  child: Icon(
                                                                                    Icons.clear_rounded,
                                                                                    size: 18,
                                                                                    color: isDarkMode
                                                                                        ? Colors.white.withValues(alpha: 0.6)
                                                                                        : Colors.black54,
                                                                                  ),
                                                                                ),
                                                                              );
                                                                            },
                                                                          ),
                                                                        ],
                                                                      ),
                                                                    ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                  sizedBox10,
                                                  // Show horizontal categories when _showProductsAndCategoriesHorizontal is true
                                                  if (_showProductsAndCategoriesHorizontal && !_isCategoryTreeMainViewActive && !orderState.paymentVisible)
                                                    SizedBox(
                                                      height: 160,
                                                      child: _buildOrderLineRemoveDropZone(
                                                        child: CategoryList(
                                                          allCategories: allCategories,
                                                          categoryScrollController: categoryScrollController,
                                                          onCategoryTapped: (category) {
                                                            filterItems(category.categoryId);
                                                          },
                                                        ),
                                                      ),
                                                    ),
                                                  if (_showProductsAndCategoriesHorizontal && !_isCategoryTreeMainViewActive && !orderState.paymentVisible)
                                                    sizedBox10,
                                                  _isAddingOrderLineOverlay
                                                      ? Expanded(
                                                          flex: 4,
                                                          child: _buildAddingItemLoader(),
                                                        )
                                                      : modifiersVisible &&
                                                          _showInlineModifiers &&
                                                          _activeModifierItem !=
                                                              null
                                                      ? Expanded(
                                                          flex: 4,
                                                          child: Column(
                                                            children: [
                                                              Expanded(
                                                                child:
                                                                    _buildInlineModifierZone(),
                                                              ),
                                                            ],
                                                          ),
                                                        )
                                                      : (productsVisible ||
                                                              _isProductSearchActive)
                                                          ? (!screenViewValue)
                                                              ? Expanded(
                                                                  flex: 4,
                                                                  child:
                                                                      SfDataGridTheme(
                                                                    data: SfDataGridThemeData(
                                                                        headerColor:
                                                                            Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                                                                        sortIconColor:
                                                                            Theme.of(context).colorScheme.onSurfaceVariant),
                                                                    child:
                                                                        SfDataGrid(
                                                                      verticalScrollController:
                                                                          dataGridController,
                                                                      rowHeight: 70, // Added to increase padding top and bottom for each row
                                                                      highlightRowOnHover:
                                                                          true,
                                                                      allowColumnsResizing:
                                                                          true,
                                                                      allowSorting:
                                                                          true,
                                                                      isScrollbarAlwaysShown:
                                                                          true,
                                                                      allowFiltering:
                                                                          true,
                                                                      showSortNumbers:
                                                                          true,
                                                                      columnWidthMode:
                                                                          ColumnWidthMode
                                                                              .lastColumnFill,
                                                                      source:
                                                                          dataSource,
                                                                      onCellTap:
                                                                          (CellDetail) {
                                                                        if (CellDetail.rowColumnIndex.rowIndex >
                                                                            0) {
                                                                          int index =
                                                                              CellDetail.rowColumnIndex.rowIndex - 1;
                                                                          print(
                                                                              posItems[index]);
                                                                          if (_isComboItem(posItems[index])) {
                                                                            onComboTapped(posItems[index]);
                                                                          } else {
                                                                            onProductTapped(index);
                                                                          }
                                                                        }
                                                                      },
                                                                      columns: <GridColumn>[
                                                                        GridColumn(
                                                                            columnName:
                                                                                "Image",
                                                                            label: Container(
                                                                                alignment: Alignment.center,
                                                                                child: LocaleText(
                                                                                  'Image',
                                                                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurfaceVariant, letterSpacing: 0.5),
                                                                                ))),
                                                                        GridColumn(
                                                                            columnName:
                                                                                'Name',
                                                                            label: Container(
                                                                                alignment: Alignment.center,
                                                                                child: LocaleText(
                                                                                  'Name',
                                                                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurfaceVariant, letterSpacing: 0.5),
                                                                                ))),
                                                                        GridColumn(
                                                                            columnName:
                                                                                'upc_sku',
                                                                            label: Container(
                                                                                alignment: Alignment.center,
                                                                                child: LocaleText(
                                                                                  'UPC sku',
                                                                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurfaceVariant, letterSpacing: 0.5),
                                                                                ))),
                                                                        GridColumn(
                                                                            columnName:
                                                                                'Barcode',
                                                                            label: Container(
                                                                                alignment: Alignment.center,
                                                                                child: LocaleText(
                                                                                  'Barcode',
                                                                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurfaceVariant, letterSpacing: 0.5),
                                                                                ))),
                                                                      ],
                                                                    ),
                                                                  ),
                                                                )
                                                              : Expanded(
                                                                  flex: 4,
                                                                  child: posItems
                                                                          .isEmpty
                                                                      ? _buildNoProductsFound()
                                                                      : GridView
                                                                      .builder(
                                                                    padding:
                                                                        EdgeInsets
                                                                            .zero,
                                                                    controller:
                                                                        scrollController,
                                                                    shrinkWrap:
                                                                        true,
                                                                    itemCount:
                                                                        posItems
                                                                            .length,
                                                                    gridDelegate:
                                                                        _showProductsAndCategoriesHorizontal
                                                                            ? SliverGridDelegateWithFixedCrossAxisCount(
                                                                                crossAxisCount: getWidth(context) > 800 ? 3 : 2,
                                                                                mainAxisSpacing: 1,
                                                                                crossAxisSpacing: 1,
                                                                                childAspectRatio: 4.05,
                                                                              )
                                                                            : SliverGridDelegateWithMaxCrossAxisExtent(
                                                                        maxCrossAxisExtent: 190,
                                                                        crossAxisSpacing: 2,
                                                                        mainAxisSpacing: 2,
                                                                      ),
                                                                    itemBuilder:
                                                                        (BuildContext
                                                                                context,
                                                                            int index) {
                                                                      // if (index < productItems.length) {
                                                                      return GestureDetector(
                                                                        onTap:
                                                                            () async {
                                                                          if (_isComboItem(posItems[index])) {
                                                                            onComboTapped(posItems[index]);
                                                                          } else {
                                                                            onProductTapped(index);
                                                                          }
                                                                        },
                                                                        onLongPress:
                                                                            () {
                                                                          showProductInfoDialog(
                                                                              context,
                                                                              Map<String, dynamic>.from(posItems[index]),
                                                                              appType: selectedAppType);
                                                                        },
                                                                        child: _isDragDropEnabled
                                                                            ? Draggable<DragPayload>(
                                                                                data: DragPayloadProduct(
                                                                                  productId: extractProductId(Map<String, dynamic>.from(posItems[index])),
                                                                                  product: Map<String, dynamic>.from(posItems[index]),
                                                                                ),
                                                                                onDragEnd: (detail) {
                                                                                  // Clear drag state to prevent items from getting stuck
                                                                                  ref.read(isDraggingProductProvider.notifier).state = false;
                                                                                  if (orderLineGlobalKey.currentState != null) {
                                                                                    orderLineGlobalKey.currentState!.setState(() {
                                                                                      isProductDragging = false;
                                                                                    });
                                                                                  }
                                                                                },
                                                                                onDragStarted: () {
                                                                                  ref.read(isDraggingProductProvider.notifier).state = true;
                                                                                  isProductDragging = true;
                                                                                  if (_animationsEnabled) {
                                                                                    HapticFeedback.lightImpact();
                                                                                  }
                                                                                },
                                                                                feedback: Transform.translate(
                                                                                  offset: const Offset(-35, -35),
                                                                                  child: DragFeedbackContainer(
                                                                                    borderRadius: roundedRadiusBy5,
                                                                                    child: posItems[index]["item_image"] != null && posItems[index]["item_image"].toString().isNotEmpty
                                                                                        ? ClipRRect(
                                                                                            borderRadius: roundedRadiusBy10,
                                                                                            child: Image.memory(
                                                                                              base64Decode(
                                                                                                posItems[index]["item_image"].toString().contains(',') ? posItems[index]["item_image"].toString().split(',').last : posItems[index]["item_image"].toString(),
                                                                                              ),
                                                                                              fit: BoxFit.cover,
                                                                                              width: 80,
                                                                                              height: 80,
                                                                                            ),
                                                                                          )
                                                                                        : Container(
                                                                                            width: 80,
                                                                                            height: 80,
                                                                                            decoration: BoxDecoration(
                                                                                              color: Theme.of(context).colorScheme.surfaceContainerHighest,
                                                                                              borderRadius: roundedRadiusBy5,
                                                                                            ),
                                                                                            child: Center(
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
                                                                                childWhenDragging: DragGhost(
                                                                                  borderRadius: roundedRadiusBy5,
                                                                                  child: PosItemCard(
                                                                                    item: posItems[index],
                                                                                    horizontal: _showProductsAndCategoriesHorizontal,
                                                                                  ),
                                                                                ),
                                                                                child: PosItemCard(
                                                                                  item: posItems[index],
                                                                                  horizontal: _showProductsAndCategoriesHorizontal,
                                                                                ),
                                                                              )
                                                                            : PosItemCard(
                                                                                item: posItems[index],
                                                                                horizontal: _showProductsAndCategoriesHorizontal,
                                                                              ),
                                                                      );
                                                                    },
                                                                  ),
                                                                )
                                                          : _isCategoryTreeMainViewActive
                                                              ? Expanded(
                                                                  flex: 4,
                                                                  child: _buildCategoryTreeView(),
                                                                )
                                                              : const SizedBox.shrink(),
                                                  (getLocalAdministrationByName(
                                                                  categoryListLocationKey)?[
                                                              "administrationValue"] ==
                                                          "BOTTOM" &&
                                                      !_showProductsAndCategoriesHorizontal &&
                                                      !_isCategoryTreeMainViewActive &&
                                                      !orderState.paymentVisible)
                                                      ? Expanded(
                                                          child:
                                                              _buildOrderLineRemoveDropZone(
                                                            child: CategoryList(
                                                              allCategories:
                                                                  allCategories,
                                                              categoryScrollController:
                                                                  categoryScrollController,
                                                              onCategoryTapped:
                                                                  (category) {
                                                                filterItems(category
                                                                    .categoryId);
                                                              },
                                                            ),
                                                          ),
                                                        )
                                                      : SizedBox.shrink(),
                                                  // Example usage (inside any build):
                                                  getLocalAdministrationByName(
                                                                  showTablesOnOrderScreenKey)?[
                                                              "administrationValue"] ==
                                                          "true" &&
                                                          orderTypeId == 0
                                                      ? TableZoneStrip(
                                                          positions: positions,
                                                          zones: zones,
                                                          // can be null or []
                                                          initialZoneId:
                                                              signedStation?[
                                                                  "default_zone_id"],
                                                          // optional
                                                          onTableTap:
                                                              _openTableDialog,
                                                          onTableLongPress:
                                                              _handleTableLongPress,
                                                          onZoneChanged:
                                                              (zone) {
                                                            // optional: do something when zone changes
                                                          },
                                                        )
                                                      : SizedBox.shrink(),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                    )
                                    : Container(),
                                (getLocalAdministrationByName(
                                                categoryListLocationKey)?[
                                            "administrationValue"] ==
                                        "RIGHT" &&
                                    !_showProductsAndCategoriesHorizontal &&
                                    !_isCategoryTreeMainViewActive &&
                                    !orderState.paymentVisible)
                                    ? Expanded(
                                        child: _buildOrderLineRemoveDropZone(
                                          child: CategoryList(
                                            allCategories: allCategories,
                                            categoryScrollController:
                                                categoryScrollController,
                                            onCategoryTapped: (category) {
                                              filterItems(category.categoryId);
                                            },
                                          ),
                                        ),
                                      )
                                    : SizedBox.shrink(),
                                showOrderLinesInTheRight
                                    ? MouseRegion(
                                        cursor: SystemMouseCursors.resizeLeftRight,
                                        child: GestureDetector(
                                          behavior: HitTestBehavior.translucent,
                                          onHorizontalDragUpdate: (details) {
                                            setState(() {
                                              _orderPanelWidth = (_orderPanelWidth ?? MediaQuery.of(context).size.width * (orderState.paymentVisible ? 0.25 : 0.333)) - details.delta.dx;
                                              if (_orderPanelWidth! < 200) _orderPanelWidth = 200;
                                              if (_orderPanelWidth! > MediaQuery.of(context).size.width * 0.7) _orderPanelWidth = MediaQuery.of(context).size.width * 0.7;
                                              _itemBottomSheetOverlay?.markNeedsBuild();
                                            });
                                          },
                                          child: Container(
                                            width: 16,
                                            color: Colors.transparent,
                                            child: Center(
                                              child: Container(
                                                width: 4,
                                                height: 40,
                                                decoration: BoxDecoration(
                                                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.2),
                                                  borderRadius: BorderRadius.circular(2),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      )
                                    : SizedBox.shrink(),
                                showOrderLinesInTheRight
                                    ? SizedBox(
                                        width: _orderPanelWidth ?? (MediaQuery.of(context).size.width * (orderState.paymentVisible ? 0.25 : 0.333)),
                                        child: orderLineComponent(),
                                      )
                                    : SizedBox.shrink(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
        ),
      ),
    ),
    );
  }

  Widget orderLineComponent({bool isOnlyOrderlineMode = false}) {
    // Phase 2C: Read directly from Riverpod state instead of local variables
    final orderState = ref.watch(posOrderStateNotifierProvider);

    // Ensure splitLists has the correct typed structure for the reusable component
    final Map<String, List<OrderLine>> typedSplitLists =
        orderState.splitLists.map(
      (key, value) => MapEntry(
        key,
        (value as List).cast<OrderLine>(),
      ),
    );

    // Get controller from provider
    final controller = ref.watch(orderLineControllerProvider);

    return ReusableOrderLineComponent(
      // Pass controller (new way)
      controller: controller,
      splitLists: typedSplitLists,
      posOrderLines: orderState.posOrderLines,
      totalOrder: orderState.totalOrder,
      subTotal: orderState.subTotal,
      totalTax: orderState.totalTax,
      paymentVisible: orderState.paymentVisible,
      isOnlyOrderlineMode: isOnlyOrderlineMode,
      orderStatusLabel: widget.orderStatusId == null
          ? Locales.string(context, "New Order")
          : OrderStatuses.values[widget.orderStatusId!].name.toString(),
      orderNo: orderNo,
      orderLinesScrollController: orderLinesScrollController,
      orderLineGlobalKey: orderLineGlobalKey,
      isMobile: false,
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
      onShowItemBottomSheet: (orderLine) => showItemBottomSheet(orderLine),
      onCalculateTotals: () {
        // Recalculate totals after state changes
        calculateTotalAndSubTotal();
      },
      onRecallOrder: () {
        Future.microtask(_handleRecallOrders);
      },
      onCancelOrder: () async {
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
                // Normal flow: single tab or multi-tabs disabled
                clearOrder(forceCancel: true);
                if (_enableMultiTabsOrder) {
                  try {
                    ref
                        .read(orderTabsControllerProvider)
                        .clearAllTabsAndStates();
                  } catch (e) {
                    debugPrint('Error clearing tab state: $e');
                  }
                }
                if (Navigator.canPop(context)) {
                  Navigator.pop(context, widget.order != null ? false : true);
                }
              }
              // If tabCancelled is true, we already handled tab switching
            },
            noPressed: () => Navigator.pop(context),
          ),
        );
      },
      onSplitOrder: () {
        final orderState = _getOrderState();
        if (orderState.posOrderLines.isNotEmpty) {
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
        await _voidOrderLine(orderLine);
      },
      onAddModifier: (orderLine, modifier) async {
        await _applyModifierToSelectedLine(orderLine, modifier);
      },
      onAddNote: (orderLine) => showItemBottomSheet(orderLine),
      onHoldOrder: () async {
        await _handleHoldUnholdOrder();
      },
      onShowKeyboard: (show) {
        // Keyboard visibility is managed inside the reusable component via Riverpod,
        // so this callback is kept for API completeness but is not used here.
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
                customerSplit: _resolveSelectedGuestKey(),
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
      getAllSurchargesForSheet: () => getAllSurchargesByBranch(),
      onApplySurcharge: (value) async {
        bool? isSuccessful = await _orderRepository.addSurcharge(
          orderId: orderId,
          surchargeId: value["surchargeId"],
          surchargeAmount: value["amount"],
          customerSplit: _resolveSelectedGuestKey(),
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
      onGenericProduct: () async {
        final defaultBarcode = getLocalAdministrationByName(
                defaultGenericProductBarcodeKey)?["administrationValue"] ??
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
            itemId: barcodeText,
            // Use entered barcode as item_id
            name: "Generic Item",
            price: priceFromBarcode,
            pricewithTax: priceFromBarcode,
            cost: 0.0,
            barcode: barcodeText.isNotEmpty ? barcodeText : defaultBarcode,
            requiresQuantity: false,
            priceChangeAtSale: false,
          );
          // Generic product add is not part of drag&drop flow; allow add even if drag&drop is enabled.
          await settleOrderLine(product, fromDrag: true);
          txtBarcode.clear();
        } else {
          // Open the inline Generic Product panel (tab 2) so it shows in the
          // same place as Numpad/Surcharge instead of a separate popup.
          final current = ref.read(inlineNumpadTabProvider);
          ref.read(inlineNumpadTabProvider.notifier).state =
              current == 2 ? null : 2;
        }
      },
      genericProductInlineBuilder: (onClose) {
        final defaultBarcode = getLocalAdministrationByName(
                defaultGenericProductBarcodeKey)?["administrationValue"] ??
            "123";
        final barcodeText = txtBarcode.text.trim();
        final parentContext = context; // Store parent context
        return GenericProductDialog(
          isInline: true,
          onClose: onClose,
          defaultBarcode:
              barcodeText.isNotEmpty ? barcodeText : defaultBarcode,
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
                      "menu_category_id": product.menuCategoryId ?? nullId,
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
                    final addProductResult = ref.read(addProductProvider).value;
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
                        debugPrint('Error settling order line: $settleError');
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
                      itemId: newGuid,
                      // Use new GUID as item_id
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
                    await settleOrderLine(productWithItemId, fromDrag: true);
                  }
                } catch (e) {
                  // Re-throw to let dialog handle it
                  rethrow;
                }
              },
        );
      },
      onBarcodeScan: (barcode) async {
        final BarcodeClassifier classifier = BarcodeClassifier();
        final BarcodeScanResult result = classifier.classify(barcode);

        if (result.type == BarcodeType.none) {
          final code = barcode.trim();
          if (code.isEmpty) return;

          Map item = posItems.firstWhere(
            (element) =>
                (element["barcode"]?.toString().trim() ?? "") == code ||
                (element["upc_sku"]?.toString().trim() ?? "") == code,
            orElse: () => <String, dynamic>{},
          );

          // Fallback: search full items list if not in current posItems filter
          if (item.isEmpty) {
            item = items.firstWhere(
              (element) =>
                  (element["barcode"]?.toString().trim() ?? "") == code ||
                  (element["upc_sku"]?.toString().trim() ?? "") == code,
              orElse: () => <String, dynamic>{},
            );
          }

          if (item.isNotEmpty) {
            if (_infoModeEnabled) {
              showProductInfoDialog(context, Map<String, dynamic>.from(item), appType: selectedAppType);
              setState(() => _infoModeEnabled = false);
            } else {
              await settleOrderLine(Product.fromJson(item));
            }
          } else {
            showError("Item not found", context);
          }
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
            if (_infoModeEnabled) {
              showProductInfoDialog(context, Map<String, dynamic>.from(matchedItem), appType: selectedAppType);
              setState(() => _infoModeEnabled = false);
            } else {
              final Product product = Product.fromJson(matchedItem);
              if (scaleResult.valueType == ScaleValueType.weight) {
                selQuantity = value;
              } else {
                selQuantity = 1;
                product.price = value;
              }
              await settleOrderLine(product);
            }
          } else {
            showError(
              "Scale item not found for PLU $plu",
              context,
            );
          }
          return;
        }

        final ProductBarcodeResult productResult =
            result as ProductBarcodeResult;

        final scanned = productResult.code.trim();
        Map item = posItems.firstWhere(
          (element) =>
              (element["barcode"]?.toString().trim() ?? "") == scanned ||
              (element["upc_sku"]?.toString().trim() ?? "") == scanned,
          orElse: () => <String, dynamic>{},
        );

        // Fallback: search full items list if not in current posItems filter
        if (item.isEmpty) {
          item = items.firstWhere(
            (element) =>
                (element["barcode"]?.toString().trim() ?? "") == scanned ||
                (element["upc_sku"]?.toString().trim() ?? "") == scanned,
            orElse: () => <String, dynamic>{},
          );
        }
        if (item.isNotEmpty) {
          if (_infoModeEnabled) {
            showProductInfoDialog(context, Map<String, dynamic>.from(item), appType: selectedAppType);
            setState(() => _infoModeEnabled = false);
          } else {
            settleOrderLine(Product.fromJson(item));
          }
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
          if (selectedOrderLine != null && selectedOrderLine.itemId != null) {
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
                Locales.string(context, "item_not_found"),
                context,
              );
            }
          } else {
            showError(
              Locales.string(
                context,
                "please_enter_a_barcode_or_select_order_line",
              ),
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
          // showError uses a plain Text widget (not LocaleText),
          // so we can safely concatenate translated strings.
          final msg =
              '${Locales.string(context, "item_not_found")}. ${Locales.string(context, "please_scan_or_enter_a_valid_barcode")}';
          showError(msg, context);
        }
      },
      // Pay/Print buttons
      onPay: () async {
        if (!_ensureOrderTypeSelected()) return;
        if (!(await _checkCustomerSelectionBeforePayment())) return;
        final orderState = _getOrderState();
        if (orderState.posOrderLines.isNotEmpty) {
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

          // Check if we need to show customer selection before payment
          final currentOrderState = _getOrderState();
          if (!currentOrderState.paymentVisible &&
              await _shouldShowCustomerSelectionBeforePayment()) {
            final selectedCustomerData = await _showCustomerSelectionDialog();
            if (selectedCustomerData != null) {
              selectedCustomerForNewOrder = selectedCustomerData;
              selectedCustomer = Customer.fromJson(
                  Map<String, dynamic>.from(selectedCustomerData));
              if (mounted) {
                setState(() {
                  txtCustomer.text = _customerDisplayName(selectedCustomer!);
                });
                focusBarCode.requestFocus();
              }
            } else {
              // User cancelled, don't show payment panel
              return;
            }
          }

          // Update controller state - UI will update automatically
          ref
              .read(posOrderStateNotifierProvider.notifier)
              .setPaymentVisible(!currentOrderState.paymentVisible);
        }
      },
      onPrintPreReceipt: () async {
        try {
          final validOrderId = orderId ?? nullId;
          if (validOrderId == nullId) {
            showError(
                Locales.string(
                    context, "invalid_order_id_for_printing_receipt"),
                context);
            return;
          }

          final pdfResult = await printPreReceipt(validOrderId, "pre receipt");
          if (pdfResult != null && pdfResult.toString().isNotEmpty) {
            await printInvoiceReceipt(pdfResult, context);
          } else {
            showError(
                Locales.string(context, "failed_to_generate_receipt_data"),
                context);
          }
        } catch (e) {
          showError(
              '${Locales.string(context, "error_printing_receipt")}: ${e.toString()}',
              context);
          debugPrint("Print pre-receipt error: $e");
        }
      },
      onPrintToKitchen: () async {
        if (orderId != null) {
          if (!await ensureProceedWithPrintToKitchen(
              context,
              () => ref.read(posOrderStateNotifierProvider),
            ))
            return;
          int status = await printToKitchen(orderId!).catchError((err) async {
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
              // For a dine-in/restaurant order, firing the kitchen ticket sends
              // the user back to the dining floor. printToKitchen advances the
              // table's reservation_status to Waiting_Kitchen (2) on the server,
              // and the fresh floor re-fetches current entries so the table
              // renders with its "Waiting for Kitchen" status.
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
          try {
            final validOrderId = orderId ?? nullId;
            if (validOrderId != nullId) {
              final pdfResult = await printToQuot(validOrderId);
              if (pdfResult != null && pdfResult.toString().isNotEmpty) {
                await printInvoiceReceipt(pdfResult, context);
                final message =
                    result['message'] ?? 'Order quoted successfully';
                showAlert(context, message);
              } else {
                final message =
                    result['message'] ?? 'Order quoted successfully';
                showAlert(context, message);
                showErrorSnackBar(context, "Failed to generate quote data");
              }
            } else {
              final message = result['message'] ?? 'Order quoted successfully';
              showAlert(context, message);
            }
          } catch (e) {
            final message = result['message'] ?? 'Order quoted successfully';
            showAlert(context, message);
            showErrorSnackBar(context, 'Error printing quote: ${e.toString()}');
            debugPrint("Print quote error: $e");
          }
        } else {
          final errorMsg =
              result['message'] ?? 'Something went wrong, please try again';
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
              if (mounted) focusBarCode.requestFocus();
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
          showErrorSnackBar(context, "something_went_wrong_please_try_again");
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
          showErrorSnackBar(context, "something_went_wrong_please_try_again");
        }
      },
      // Modifier removal
      onRemoveModifier: (modifierId, orderLineId) async {
        await _orderRepository.removeModifier(modifierId, orderLineId);
      },
      // Tab operations (only-orderline mode): create backend order for new tab, close tab with dialog + cancel
      onCreateOrderForNewTab: _createNewOrderForNewTab,
      onRequestCloseTab: _handleCloseTab,
      onTabSwitchError: (error) {
        if (mounted) showErrorSnackBar(context, error);
      },
      // Fast payment buttons
      isLoadingFastCashPayment: isLoadingFastCashPayment,
      isLoadingFastCreditCardPayment: isLoadingFastCreditCardPayment,
      isLoadingFastOnAccountPayment: isLoadingFastOnAccountPayment,
      onFastCashPayment: () async {
        if (!_ensureOrderTypeSelected()) return;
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
        if (!_ensureOrderTypeSelected()) return;
        if (!(await _checkCustomerSelectionBeforePayment())) return;
        if (!isLoadingFastCreditCardPayment) {
          await _handleFastPayment(
            () => addFullPaymentCreditCard(orderId, tipPercentage, cashTrayId),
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
        if (!_ensureOrderTypeSelected()) return;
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
    );
  }

  Widget _buildOrderLineRemoveDropZone({
    required Widget child,
  }) {
    final isDraggingOrderLine = ref.watch(isDraggingOrderLineProvider);

    if (!_isDragDropEnabled) {
      return child;
    }

    return DropZone(
      enabled: _isDragDropEnabled,
      animationsEnabled: _animationsEnabled,
      borderRadius: roundedRadiusBy5,
      canAccept: (payload) => payload is DragPayloadOrderLine,
      onAccept: (payload) async {
        if (payload is! DragPayloadOrderLine) return;
        ref.read(isDraggingOrderLineProvider.notifier).state = false;
        if (_animationsEnabled) {
          HapticFeedback.mediumImpact();
        }
        await _voidOrderLine(payload.orderLine);
      },
      child: Builder(
        builder: (context) {
          if (!isDraggingOrderLine) {
            return child;
          }

          return Stack(
            children: [
              child,
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedContainer(
                    duration: _animationsEnabled
                        ? const Duration(milliseconds: 200)
                        : Duration.zero,
                    curve: Curves.easeInOut,
                    alignment: Alignment.center,
                    color: kRedColor.withValues(alpha: 0.45),
                    child: Padding(
                      padding: EdgeInsets.all(kPaddingSmall),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.delete_outline,
                            size: 22,
                            color: kWhiteColor,
                          ),
                          const SizedBox(height: 4),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              Locales.string(context, "drop_here_to_remove"),
                              style: TextStyle(
                                color: kWhiteColor,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                shadows: [
                                  Shadow(
                                    color: kBlackColor.withValues(alpha: 0.3),
                                    offset: const Offset(0, 2),
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  getItemCard(OrderLine item) {
    var height = MediaQuery.of(context).size.height;
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: () {
        showItemBottomSheet(item);
      },
      onLongPress: () async {
        if (!(await _checkCustomerSelectionBeforePayment())) return;
        setState(() {
          // Remove via controller state
          final orderState = _getOrderState();
          final itemsToRemove = orderState.posOrderLines
              .where((oi) => oi.itemId == item.itemId)
              .toList();
          for (var orderLine in itemsToRemove) {
            ref
                .read(posOrderStateNotifierProvider.notifier)
                .removeOrderLineFromAll(orderLine);
          }
        });
      },
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 5, vertical: 5),
        padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 5),
        decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: roundedRadiusBy5,
            boxShadow: const [BoxShadow(color: kGreyColor, blurRadius: 3)]),
        height: height * 0.1,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                SizedBox(
                  width: getWidth(context) / 1.2,
                  child: Text(
                    '${item.name}',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: kBlackColor),
                  ),
                ),
              ],
            ),
            Row(
              children: [
                const Text(
                  'Note: ',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: kBlackColor),
                ),
                Expanded(
                  child: Text(
                    item.displayNote,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: kBlackColor),
                  ),
                ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Quantity: ${doFormat(item.quantity!.toDouble())} *  Price: ${doFormat(item.price!)} ${getLocalAdministrationByName(currentCurrencyKey) != null ? getLocalAdministrationByName(currentCurrencyKey)!['value'] : ""}',
                  style: const TextStyle(fontSize: 12, color: kBlackColor),
                ),
                Text(
                  '${Locales.string(context, "total price")}: ${doFormat(item.price! * item.quantity!)} ${getLocalAdministrationByName(currentCurrencyKey) != null ? getLocalAdministrationByName(currentCurrencyKey)!['value'] : ""}',
                  style: const TextStyle(
                      color: kGreenColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold),
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  getOrderDetails() {
    final orderState = _getOrderState();
    double total = 0;
    for (var oi in orderState.posOrderLines) {
      total += oi.quantity! * oi.price!;
    }
    return Builder(
        builder: (context) {
          final cs = Theme.of(context).colorScheme;
          return Container(
              margin: EdgeInsets.symmetric(horizontal: 5, vertical: 5),
              padding: EdgeInsets.all(kPaddingSmall),
              decoration: BoxDecoration(
                  color: cs.surface,
                  borderRadius: roundedRadiusBy5,
                  boxShadow: const [
                    BoxShadow(color: kGreyColor, blurRadius: 1)
                  ]),
              child: Column(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        textDirection: TextDirection.rtl,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '${Locales.string(context, "total")}:  '
                                '${doFormat(total)} ${getLocalAdministrationByName(currentCurrencyKey) != null ? getLocalAdministrationByName(currentCurrencyKey)!['value'] : ""}',
                                style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: kBlackColor),
                                textDirection: TextDirection.rtl,
                              ),
                              Text(
                                '${Locales.string(context, "item_count")}: '
                                '${orderState.posOrderLines.length}',
                                style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: kBlackColor),
                                textDirection: TextDirection.rtl,
                              ),
                            ],
                          ),
                          InkWell(
                            onTap: () {
                              showDatePicker(
                                      context: context,
                                      initialDate: DateTime.now(),
                                      firstDate:
                                          DateTime(DateTime.now().year - 15),
                                      lastDate:
                                          DateTime(DateTime.now().year + 15))
                                  .then((value) => {
                                        if (value != null)
                                          setState(() {
                                            selDate = value
                                                .toString()
                                                .substring(0, 10);
                                          })
                                      });
                            },
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(CupertinoIcons.calendar_circle),
                                    const SizedBox(
                                      width: 5,
                                    ),
                                    Text(
                                      '${Locales.string(context, "date")}',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: kBlackColor,
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  selDate,
                                  style: textNormalWhiteStyle.copyWith(
                                    color: kBlackColor,
                                  ),
                                ),
                              ],
                            ),
                          ),

                      ],
                          ),
                          const SizedBox(
                        height: 10,
                      ),
                      Row(
                        children: [
                          Text(
                              '${doFormat(total * (orderState.discount / 100))} ${getLocalAdministrationByName(currentCurrencyKey) != null ? getLocalAdministrationByName(currentCurrencyKey)!['value'] : ""}',
                              style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: kBlackColor),
                              textDirection: TextDirection.rtl),
                          // const SizedBox(
                          //   width: 10,
                          // ),
                          // Expanded(
                          //   child: Directionality(
                          //     textDirection: TextDirection.rtl,
                          //     child: TextFormField(
                          //         controller: discountCont,
                          //         textAlignVertical: TextAlignVertical.center,
                          //         maxLines: null,
                          //         keyboardType: TextInputType.datetime,
                          //         onChanged: (v) {
                          //           setState(() {
                          //             discount = intParser(discountCont.text);
                          //             updateTotalAndSubTotal();
                          //           });
                          //         },
                          //         decoration: InputDecoration(
                          //           suffixText: '%',
                          //           alignLabelWithHint: true,
                          //           labelText: Locales.string(context, "discount"),
                          //           labelStyle: const TextStyle(
                          //               color: kTextColor, fontSize: 14),
                          //           contentPadding:
                          //               EdgeInsets.symmetric(horizontal: kPaddingMedium),
                          //           border: outlineInputBorder,
                          //           enabledBorder: OutlineInputBorder(
                          //               borderSide: BorderSide(
                          //                   color: kGreyColor.withValues(alpha: 0.2)),
                          //               borderRadius: appSurfaceRadius),
                          //           focusedBorder: OutlineInputBorder(
                          //               borderSide: BorderSide(
                          //                   color: kGreyColor.withValues(alpha: 0.2)),
                          //               borderRadius: appSurfaceRadius),
                          //         )),
                          //   ),
                          // ),
                        ],
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      Text(
                        '${Locales.string(context, "grand_total")}:${doFormat(total * (1 - orderState.discount / 100))} ${getLocalAdministrationByName(currentCurrencyKey) != null ? getLocalAdministrationByName(currentCurrencyKey)!['value'] : ""}',
                        style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: kBlackColor),
                        textDirection: TextDirection.rtl,
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  Directionality(
                    textDirection: TextDirection.rtl,
                    child: TextFormField(
                        textAlignVertical: TextAlignVertical.center,
                        maxLines: null,
                        controller: txtDescription,
                        style:
                            const TextStyle(color: kBlackColor, fontSize: 18),
                        decoration: InputDecoration(
                          alignLabelWithHint: true,
                          labelText: Locales.string(context, 'description'),
                          labelStyle: const TextStyle(
                              color: kBlackColor, fontSize: 18),
                          contentPadding:
                              EdgeInsets.symmetric(horizontal: kPaddingMedium),
                          border: outlineInputBorder,
                          enabledBorder: outlineInputBorder,
                          focusedBorder: outlineInputBorder,
                        )),
                  )
                ],
              ),
            );
        });
  }

  Future<void> settleOrderLine(Product newItem, {bool fromDrag = false}) async {
    if (_isDragDropEnabled && !fromDrag) {
      if (mounted) {
        showErrorSnackBar(context, Locales.string(context, 'drag_and_drop_enabled_message'));
      }
      return;
    }
    final useMatrixAdminEnabled =
        (getLocalAdministrationByName(useMatrixKey)?["administrationValue"]) ==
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
            return showMatrixDialog(
              context,
              matrixList,
              newItem.toJson(),
              onCloseTapped: () {
                orderLineGlobalKey.currentState?.setState(() {});
                Navigator.pop(context);
              },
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
                orderLineGlobalKey.currentState?.setState(() {});
              },
            );
          },
        );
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
    }
    else if ((newItem.priceChangeAtSale!)) {
      showRequestPriceChangeDialog(
          quantity: selQuantity.toInt(),
          context: context,
          onTap: () {
            final price = _safeParseDouble(txtRequirePrice.text);
            if (price != null && price >= 0) {
              newItem.price = price;
              Navigator.pop(context);
              txtRequireQuantity.clear();
              txtRequirePrice.clear();
              manageSellInventoryPermissions(newItem);
            } else {
              showErrorSnackBar(context, 'Please enter a valid price');
              return;
            }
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

  Future<void> manageSellInventoryPermissions(
    Product newItem, {
    double? quantityOverride,
    Map<String, dynamic>? forcedMatrix,
    bool skipMatrixDialog = false,
  }) async {
    try {
      if (!mounted) return;
      final effectiveQty = quantityOverride ?? selQuantity;

      if (!newItem.inventoryControl) {
        await addOrderLine(
          newItem,
          quantityOverride: effectiveQty,
          forcedMatrix: forcedMatrix,
          skipMatrixDialog: skipMatrixDialog,
        );
        return;
      }

      int sellInventoryValue = int.parse((getLocalAdministrationByName(
                      sellInventoryMethodKey)?["administrationValue"] ??
                  "3")
              .isNotEmpty
          ? (getLocalAdministrationByName(
                  sellInventoryMethodKey)?["administrationValue"] ??
              "3")
          : "3");

      if (sellInventoryValue == 3) {
        //  no inventory control
        await addOrderLine(
          newItem,
          quantityOverride: effectiveQty,
          forcedMatrix: forcedMatrix,
          skipMatrixDialog: skipMatrixDialog,
        );
      } else {
        Map? inventoryBalance = await getInventoryBalance(
            newItem.itemId!,
            signedStation != null
                ? signedStation!["sell_inventory_id"]
                : nullId,
            nullId,
            branchId);

        if (sellInventoryValue == 0) {
          // Strict - no sell at negative inventory
          if (inventoryBalance != null &&
              inventoryBalance["quantity"] > effectiveQty) {
            await addOrderLine(
              newItem,
              quantityOverride: effectiveQty,
              forcedMatrix: forcedMatrix,
              skipMatrixDialog: skipMatrixDialog,
            );
          } else {
            if (!mounted) return;
            showCupertinoDialog(
                barrierDismissible: true,
                context: context,
                builder: (_) => SingleButtonAlertCupertinoOkDialog(
                      alertText: "",
                      contentText: "There is no inventory",
                      onPressed: () {
                        if (mounted) Navigator.pop(context);
                      },
                    ));
          }
        } else if (sellInventoryValue == 4) {
          // AskSale - Request for permission from Administrator
          if (inventoryBalance != null &&
              inventoryBalance["quantity"] > effectiveQty) {
            await addOrderLine(
              newItem,
              quantityOverride: effectiveQty,
              forcedMatrix: forcedMatrix,
              skipMatrixDialog: skipMatrixDialog,
            );
          } else {
            if (!mounted) return;
            showCupertinoDialog(
                context: context,
                builder: (_) => CustomCupertinoDialog(
                      alertText: "Negative inventory",
                      contentText: "Do you want to proceed anyway",
                      yesPressed: () async {
                        if (mounted) {
                          Navigator.pop(context);
                          await addOrderLine(
                            newItem,
                            quantityOverride: effectiveQty,
                            forcedMatrix: forcedMatrix,
                            skipMatrixDialog: skipMatrixDialog,
                          );
                        }
                      },
                      noPressed: () {
                        if (mounted) Navigator.pop(context);
                      },
                    ));
          }
        } else if (sellInventoryValue == 2) {
          if (inventoryBalance != null &&
              inventoryBalance["quantity"] > effectiveQty) {
            await addOrderLine(
              newItem,
              quantityOverride: effectiveQty,
              forcedMatrix: forcedMatrix,
              skipMatrixDialog: skipMatrixDialog,
            );
          } else {
            if (!mounted) return;
            showCupertinoDialog(
                context: context,
                builder: (_) => CustomCupertinoDialog(
                      alertText: "Negative inventory",
                      contentText: "Do you want to proceed anyway",
                      yesPressed: () {
                        if (mounted) {
                          Navigator.pop(context);
                          showSignInDialog(
                              context: context,
                              txtReason: txtReason,
                              isLogging: false,
                              txtPassword: txtPassword,
                              onTap: () async {
                                try {
                                  if (!mounted) return;
                                  if (txtPassword.text.isEmpty) {
                                    showErrorSnackBar(
                                        context, "Please enter your password");
                                    return;
                                  } else {
                                    if (await login()) {
                                      if (mounted) {
                                        Navigator.pop(context);
                                        await addOrderLine(
                                          newItem,
                                          quantityOverride: effectiveQty,
                                          forcedMatrix: forcedMatrix,
                                          skipMatrixDialog: skipMatrixDialog,
                                        );
                                      }
                                    } else {
                                      if (mounted) {
                                        showErrorSnackBar(
                                            context, "Incorrect password");
                                      }
                                    }
                                  }
                                } catch (e, stackTrace) {
                                  debugPrint('Error in login: $e');
                                  await LogService().log(
                                      'ERROR', 'Login failed: ${e.toString()}',
                                      stackTrace: stackTrace.toString());
                                  if (mounted) {
                                    showErrorSnackBar(
                                        context, 'Login failed: $e');
                                  }
                                }
                              });
                        }
                      },
                      noPressed: () {
                        if (mounted) Navigator.pop(context);
                      },
                    ));
          }
        }
      }
    } catch (e, stackTrace) {
      debugPrint('Error in manageSellInventoryPermissions: $e');
      await LogService().log(
          'ERROR', 'Failed to check inventory: ${e.toString()}',
          stackTrace: stackTrace.toString());
      if (mounted) {
        showErrorSnackBar(context, 'Failed to check inventory: $e');
      }
    }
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

    // Validate selected guest index against current split buckets.
    _clampSelectedGuestIndex();

    return true;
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
    if (!mounted) return;
    if (isAddingOrderLine) {
      _addOrderLineQueue.add(_PendingAddOrderLine(newItem,
          quantityOverride: quantityOverride,
          forcedMatrix: forcedMatrix,
          skipMatrixDialog: skipMatrixDialog));
      return;
    }
    isAddingOrderLine = true;
    // Show a loading indicator only if the add takes longer than a short grace
    // period (e.g. creating the order on the backend for the very first item).
    // Fast optimistic adds finish before the timer fires, so there's no flicker.
    _addingOverlayTimer?.cancel();
    _addingOverlayTimer = Timer(_addingOverlayDelay, () {
      if (mounted && isAddingOrderLine && !_isAddingOrderLineOverlay) {
        setState(() => _isAddingOrderLineOverlay = true);
      }
    });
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

      // Add to the guest chip the user selected in the cart (not always guest 1).
      final selectedGuestKey = _resolveSelectedGuestKey();

      OrderLine? foundOrderLine = forceNewLine
          ? null
          : currentSplitLists[selectedGuestKey]?.lastWhere(
              (oi) => oi.itemId == newItem.itemId,
              orElse: () => OrderLine(itemId: "", modifiers: []),
            );
      final orderLine = foundOrderLine ?? OrderLine(itemId: "", modifiers: []);

      if (!forceNewLine &&
          orderLine.itemId != null &&
          orderLine.itemId!.isNotEmpty &&
          orderLine.modifiers.isNotEmpty) {
        ref.read(selectedOrderLineProvider.notifier).state = orderLine;
        final idx = _getOrderState().posOrderLines.indexOf(orderLine);
        ref.read(selectedOrderLineIndexProvider.notifier).state =
            idx >= 0 ? idx : 0;
        await _setActiveModifierZone(newItem);
        return;
      }


      // True when this tap created a new order line row (not a quantity bump).
      // This includes:
      // - first time adding the item for this guest
      // - adding a new row because the existing row has modifiers
      bool didCreateNewOrderLineThisTap =
          orderLine.itemId == null || orderLine.itemId!.trim().isEmpty;
      // True when this tap only increments quantity on an existing row, but we still want
      // to show modifier UI for this item (user expectation: adding again should allow modifiers).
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
            (getLocalAdministrationByName(useMatrixKey)?["administrationValue"]) ==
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
              modifiers: [],
              isCombo: newItem.isCombo,
              mixMatchId: newItem.mixMatchId,
              customerSplit: selectedGuestKey,
              matrix: matrixSnapshot);

          ref
              .read(posOrderStateNotifierProvider.notifier)
              .addPosOrderLine(newOrderLine);
          ref
              .read(posOrderStateNotifierProvider.notifier)
              .addSplitOrderLines(newOrderLine, selectedGuestKey);
          calculateTotalAndSubTotal();
          goToEndOfOrderLinesList();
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
              _syncSelectedOrderLine(newOrderLine);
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

          // Show modifiers inline in the product-grid area (no full-screen
          // modal) for both drag-and-drop and tap-select modes. The queue is
          // drained when the user finishes via the "Done" button.
          _deferAddOrderLineQueueDrainForModifier = true;
          // Show modifiers in place. We deliberately skip the "move to home"
          // reset here: this product HAS modifiers, so the inline zone replaces
          // the product grid. Resetting to the category root would flash the
          // category screen and then send the user back to categories on Done.
          unawaited(_setActiveModifierZone(newItem));
          final orderState = _getOrderState();
          sendToSecondScreen(orderState.splitLists);
          return;
        }

        // Create new order line (non-optimistic path)
        final String tempId = 'pending-${const Uuid().v4()}';
        OrderLine newOrderLine = OrderLine(
            orderLineId: tempId,
            itemId: newItem.itemId ?? '',
            name: newItem.name,
            orderId: orderId!,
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
            .addPosOrderLine(newOrderLine);
        ref
            .read(posOrderStateNotifierProvider.notifier)
            .addSplitOrderLines(newOrderLine, selectedGuestKey);
        calculateTotalAndSubTotal();
        goToEndOfOrderLinesList();
        orderLineGlobalKey.currentState?.setState(() {});

        final completer = Completer<String?>();
        _pendingOrderLineSaves[tempId] = completer;

        _orderRepository.saveOrderLine(newOrderLine).then((String? realId) async {
          _pendingOrderLineSaves.remove(tempId);
          if (!mounted) return;
          if (realId != null && realId.isNotEmpty) {
            newOrderLine.orderLineId = realId;
            ref
                .read(posOrderStateNotifierProvider.notifier)
                .updateOrderLineInAll(newOrderLine);
            _syncSelectedOrderLine(newOrderLine);
            orderLineGlobalKey.currentState?.setState(() {});
            completer.complete(realId);

            if (matrixSnapshot != null) {
              await addItemMatrix(matrixSnapshot, realId);
            }
          } else {
            ref
                .read(posOrderStateNotifierProvider.notifier)
                .removeOrderLineFromAll(newOrderLine);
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
                .removeOrderLineFromAll(newOrderLine);
            calculateTotalAndSubTotal();
            orderLineGlobalKey.currentState?.setState(() {});
            showErrorSnackBar(context, 'Failed to save order line.');
          }
          completer.complete(null);
        });

        if (mounted) {
          // Select the pending line immediately.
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
        // Existing order line
        if (orderLine.modifiers.isNotEmpty) {
          // Create new order line with modifiers (insert immediately, then persist in background)
          final String tempId = 'pending-${const Uuid().v4()}';
          OrderLine newOrderLine = OrderLine(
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

          ref
              .read(posOrderStateNotifierProvider.notifier)
              .addPosOrderLine(newOrderLine);
          ref
              .read(posOrderStateNotifierProvider.notifier)
              .addSplitOrderLines(newOrderLine, selectedGuestKey);
          calculateTotalAndSubTotal();
          goToEndOfOrderLinesList();
          orderLineGlobalKey.currentState?.setState(() {});

          final completer = Completer<String?>();
          _pendingOrderLineSaves[tempId] = completer;

          _orderRepository.saveOrderLine(newOrderLine).then((String? realId) async {
            _pendingOrderLineSaves.remove(tempId);
            if (!mounted) return;
            if (realId != null && realId.isNotEmpty) {
              newOrderLine.orderLineId = realId;
              ref
                  .read(posOrderStateNotifierProvider.notifier)
                  .updateOrderLineInAll(newOrderLine);
              _syncSelectedOrderLine(newOrderLine);
              orderLineGlobalKey.currentState?.setState(() {});
              completer.complete(realId);

              if (matrixSnapshot != null) {
                await addItemMatrix(matrixSnapshot, realId);
              }
            } else {
              ref
                  .read(posOrderStateNotifierProvider.notifier)
                  .removeOrderLineFromAll(newOrderLine);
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
                  .removeOrderLineFromAll(newOrderLine);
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

          // Persist the new quantity in the background. The UI state is already
          // updated above, so do NOT await this — awaiting the backend here was
          // what froze the screen for 2-3s before the modifier zone appeared.
          unawaited(_orderRepository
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
            return 0;
          }));

          // Quantity bump path: if this item has modifiers available, open modifiers UI too.
          // Use cached/embedded first; fall back to API only when the product flags indicate it.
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

      if (mounted) {
        // State is already updated via controller methods above
        // Just recalculate totals and scroll
        calculateTotalAndSubTotal();
        goToEndOfOrderLinesList();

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

        // Will this tap open the inline modifier zone? If so, we must NOT run
        // the "move to home" reset below: it would flash the category screen
        // before the modifiers appear and then drop the user on categories
        // (instead of the product list) when they press Done/Back.
        final bool useMatrixForModifierCheck =
            (getLocalAdministrationByName(useMatrixKey)?["administrationValue"]) ==
                "true";
        List<dynamic> modifiersForGuard =
            modifiersForProductSyncOrEmpty(newItem);
        if (modifiersForGuard.isEmpty) {
          modifiersForGuard = getModifiersForItem(newItem.itemId);
        }
        final bool willShowInlineModifiers = !useMatrixForModifierCheck &&
            modifiersForGuard.isNotEmpty &&
            (didCreateNewOrderLineThisTap || shouldShowModifiersForQtyBump);

        // Check POSMenuMoveHome administration
        final posMenuMoveHome =
            getLocalAdministrationByName(posMenuMoveHomeKey);
        final shouldMoveToHome = posMenuMoveHome != null &&
            posMenuMoveHome["administrationValue"] == "true";

        if (shouldMoveToHome && !willShowInlineModifiers) {
          // Clear the stack to go back to root categories
          setState(() {
            stack.clear();
            productsVisible = false;
            modifiersVisible = false;
            _isProductSearchActive = false;
            _preSearchPosItems = null;
            txtSearch.clear();
          });
          _drainAddOrderLineQueueIfAny();
        }
        // If false, stay at the same category level (stack remains unchanged)
      }

      final useMatrixAdminEnabled =
        (getLocalAdministrationByName(useMatrixKey)?["administrationValue"]) ==
            "true";

    // Matrix handling – only when useMatrix administration is enabled AND item uses matrix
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
            barrierDismissible: true,
            context: context,
            builder: (_) {
              return showMatrixDialog(context, value, newItem.toJson(),
                  onCloseTapped: () {
                orderLineGlobalKey.currentState?.setState(() {});
                Navigator.pop(context);
              }, onTap: () {
                orderLineGlobalKey.currentState?.setState(() {});
              },
                  posOrderLines: _getOrderState().posOrderLines,
                  matrixDataGridController: matrixDataGridController);
            });
      } else {
        final orderState = _getOrderState();
        OrderLine? orderLine = orderState.posOrderLines.firstWhere(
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

    // Modifiers handling – only when NOT using matrix (prefer embedded on product)
    if (!(useMatrixAdminEnabled)) {
      List<dynamic> modifiers = modifiersForProductSyncOrEmpty(newItem);
      if (modifiers.isEmpty) {
        modifiers = getModifiersForItem(newItem.itemId);
      }
      if (modifiers.isEmpty && productRequestsModifiersFromApi(newItem)) {
        modifiers = await loadModifiersForItem(newItem.itemId);
      }
      // Only when this tap created a new order line row.
      if (modifiers.isNotEmpty &&
          (didCreateNewOrderLineThisTap || shouldShowModifiersForQtyBump)) {
        _deferAddOrderLineQueueDrainForModifier = true;
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          if (!mounted) {
            _drainAddOrderLineQueueIfAny();
            return;
          }
          try {
            // Inline modifiers in the product-grid area for both modes.
            await _setActiveModifierZone(newItem);
          } finally {
            _drainAddOrderLineQueueIfAny();
          }
        });
      }
    }
    // Get splitLists from Riverpod state before sending
    final splitState = _getOrderState();
    sendToSecondScreen(splitState.splitLists);
    } catch (e, stackTrace) {
      debugPrint('Error in addOrderLine: $e');
      await LogService().log(
          'ERROR', 'Failed to add item to order: ${e.toString()}',
          stackTrace: stackTrace.toString());
      if (mounted) {
        showError(
          '${Locales.string(context, "failed_to_add_item_to_order")}: ${e.toString()}',
          context,
        );
      }
    } finally {
      isAddingOrderLine = false;
      // Tear down the loading indicator regardless of how we exited.
      _addingOverlayTimer?.cancel();
      _addingOverlayTimer = null;
      if (_isAddingOrderLineOverlay && mounted) {
        setState(() => _isAddingOrderLineOverlay = false);
      }
      final skipDrain = _deferAddOrderLineQueueDrainForModifier;
      if (skipDrain) {
        _deferAddOrderLineQueueDrainForModifier = false;
      }
      if (!skipDrain &&
          mounted &&
          _addOrderLineQueue.isNotEmpty) {
        final next = _addOrderLineQueue.removeAt(0);
        Future.microtask(() => addOrderLine(next.item,
            quantityOverride: next.quantityOverride,
            forcedMatrix: next.forcedMatrix,
            skipMatrixDialog: next.skipMatrixDialog));
      }
    }
  }

  void goToEndOfOrderLinesList() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !orderLinesScrollController.hasClients) return;
      orderLinesScrollController.animateTo(
        orderLinesScrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  showItemBottomSheet(OrderLine item) {
    TextEditingController txtQuantity;
    final CounterCubit counterCubit = BlocProvider.of<CounterCubit>(context);
    TextEditingController txtNote;
    txtQuantity = TextEditingController(text: doFormat(item.quantity!));
    double prevValue = (item.quantity!);

    // Resolve product for ingredients
    Map? product;
    for (var e in helpingItems) {
      final id = (e["item_id"] ?? e["id"])?.toString();
      if (id == item.itemId?.toString() && e is Map) {
        product = Map.from(e);
        break;
      }
    }
    final ingredients = parseIngredients(product?["ingredients"]);

    // Parse note for persisted ingredients (__ING__{json})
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
          item.delayMinutes = d is int ? d : (d != null ? int.tryParse(d.toString()) : null);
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
    // Smaller & more responsive sheet when there is nothing to show above the note.
    // Keep enough max height so the sheet becomes "responsive by content"
    // (it should only scroll when content is truly too tall).
    final modalHeight = 1.0;

    bool showOrderLinesInTheRight = getLocalAdministrationByName("UI Layout")?["administrationValue"] == "RIGHT" ||
        getLocalAdministrationByName("UI Layout")?["administrationValue"] == null;

    void closeOverlay() async {
      if (_itemBottomSheetOverlay != null) {
        _itemBottomSheetOverlay!.remove();
        _itemBottomSheetOverlay = null;
        _closeBottomSheetCallback = null;
      }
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
            await _orderRepository.updateOrderLineQuantity(
                item.orderLineId, item.quantity!.truncate());
          }
        } else {
          if (mounted) showErrorSnackBar(context, 'Please enter a valid quantity');
          item.quantity = prevValue;
        }
      } else {
        item.quantity = 1;
      }
      _orderRepository.addOrderLineInfo(item.note, item.orderLineId);
      orderLineGlobalKey.currentState?.setState(() {});
    }

    _closeBottomSheetCallback = closeOverlay;

    if (_itemBottomSheetOverlay != null) {
      _itemBottomSheetOverlay!.remove();
      _itemBottomSheetOverlay = null;
    }

    _itemBottomSheetOverlay = OverlayEntry(
      builder: (overlayContext) => Builder(
        builder: (context) {
          double dynamicSheetWidth = double.infinity;
          if (getWidth(context) > 800) {
            dynamicSheetWidth = (_orderPanelWidth ?? getWidth(context) * (_getOrderState().paymentVisible ? 0.25 : 0.333)) + 16;
          }
          return Positioned(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: showOrderLinesInTheRight ? null : 0,
            right: showOrderLinesInTheRight ? 0 : null,
            child: StatefulBuilder(
              builder: (context, setModalState) => TapRegion(
                groupId: 'item_bottom_sheet',
                onTapOutside: (event) {
                  closeOverlay();
                },
                child: Container(
                  width: dynamicSheetWidth,
                  constraints: BoxConstraints(
                    maxHeight: getHeight(context) * modalHeight,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(20)),
                      boxShadow: [
                        BoxShadow(
                          color: kBlackColor.withValues(alpha: 0.15),
                        blurRadius: 12,
                        offset: const Offset(0, -4),
                      ),
                    ],
                  ),
                  child: Material(
                    color: kTransparentColor,
                    child: ListView(
                      shrinkWrap: true,
                      padding: EdgeInsets.fromLTRB(kPaddingMedium, 20, kPaddingMedium, 24),
                      physics: const ClampingScrollPhysics(),
                      children: [
                        Text(
                          '${item.name}',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: kPaddingMedium),
                        if (showDetailsSection)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Modifiers list (optional prices)
                                    if (item.modifiers.isNotEmpty) ...[
                                      LocaleText(
                                        "modifiers",
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color:
                                              Theme.of(context).colorScheme.onSurface,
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
                                          children: item.modifiers
                                              .map<Widget>((e) {
                                            if (e == null) {
                                              return const SizedBox();
                                            }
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
                                                          fontWeight:
                                                              FontWeight.w600),
                                                    ),
                                                ],
                                              ),
                                            );
                                          }).toList(),
                                        ),
                                      ),
                                      const SizedBox(height: 10),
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
                                    if (hasIngredients)
                                      const SizedBox(height: kPaddingMedium),
                                  ],
                                ),
                        // Delay selector (keep, but don't let it create empty space when details are absent)
                        Padding(
                          padding: EdgeInsets.only(bottom: kPaddingMedium),
                          child: OrderLineDelaySelector(
                            selectedMinutes: item.delayMinutes,
                            onChanged: (minutes) {
                              item.delayMinutes = minutes;
                              setModalState(() {});
                            },
                          ),
                        ),
                        Row(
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
                        const SizedBox(height: kPaddingMedium),
                        TextField(
                          maxLines: 3,
                          textAlign: TextAlign.start,
                          controller: txtNote,
                          decoration: InputDecoration(
                              labelText: 'Note',
                              border: OutlineInputBorder(
                                borderRadius: roundedRadiusBy5,
                              )),
                        ),
                        const SizedBox(height: kPaddingLarge),
                        // Primary call-to-action: confirm the order line.
                        ElevatedButton(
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
                          onPressed: () => closeOverlay(),
                          child: LocaleText(
                            "Ok",
                            style: textNormalWhiteStyle.copyWith(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
    Overlay.of(context).insert(_itemBottomSheetOverlay!);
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

  isValidateOrder() {
    final orderState = _getOrderState();
    if (orderState.posOrderLines.isEmpty) {
      showErrorSnackBar(context, 'Please select order items and modifiers');
      return false;
    }
    return true;
  }

  Future<void> saveInitialOrder() async {
    try {
      if (!mounted) return;

      if (widget.order == null && orderId == null) {
        if (!await _guardCustomerNameBeforeInitialCreate()) return;
        if (!mounted) return;
        debugPrint("saving initial order");
        final resolvedSaleEmp = await resolveSaleEmployeeIdForNewOrder(context);
        if (!mounted) return;
        if (salesmanPickerWasCancelled(resolvedSaleEmp)) return;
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
                note: _pendingCustomerNameAtNewOrder,
                orderType: widget.position != null ? 0 : orderTypeId,
                positionEntryId: widget.position != null
                    ? (widget.position!["positionEntry"]
                            ?["position_entry_id"] ??
                        nullId)
                    : nullId)
            .catchError((error) async {
          debugPrint('Error creating order: $error');
          await LogService()
              .log('ERROR', 'Error creating order: ${error.toString()}');
          if (mounted) {
            showError(error.toString(), context);
            Navigator.pop(context);
          }
          return null;
        });

        if (!mounted) return;

        if (orderId == null) {
          showErrorSnackBar(context, "creating_order_failed");
          Navigator.pop(context);
          return;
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
            final tablePosition = selectedTable ?? widget.position;
            if (activeTab != null && activeTab.orderId == null) {
              // Update the existing active tab with the new order info
              tabsController.updateActiveTabFromOrder(
                orderId: orderId!,
                orderNo: orderNo,
                label: tablePosition != null
                    ? _buildTableTabLabel(
                        Map<String, dynamic>.from(tablePosition),
                        orderNo: orderNo,
                      )
                    : (orderNo != null ? '#$orderNo' : 'Nueva orden'),
                positionId:
                    (tablePosition?["positionId"] ?? tablePosition?["position_id"])
                        ?.toString(),
                positionEntryId: tablePosition?["positionEntry"]
                        ?["position_entry_id"]
                    ?.toString(),
              );
            }
          } catch (e) {
            debugPrint('Error updating tab with order: $e');
          }
        }

        if (mounted) {
          orderNoKey.currentState?.setState(() {});
        }
      } else if (widget.order == null && widget.position != null) {
        if (!await _guardCustomerNameBeforeInitialCreate()) return;
        if (!mounted) return;
        debugPrint("saving initial order from else if");
        final resolvedSaleEmp = await resolveSaleEmployeeIdForNewOrder(context);
        if (!mounted) return;
        if (salesmanPickerWasCancelled(resolvedSaleEmp)) return;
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
                note: _pendingCustomerNameAtNewOrder,
                orderType: widget.position != null ? 0 : orderTypeId,
                positionEntryId: widget.position != null
                    ? (widget.position!["positionEntry"]
                            ?["position_entry_id"] ??
                        nullId)
                    : nullId)
            .catchError((error) async {
          debugPrint('Error creating order: $error');
          await LogService().log(
              'ERROR', 'Error creating order (else if): ${error.toString()}');
          if (mounted) {
            showError(error.toString(), context);
            Navigator.pop(context);
          }
          return null;
        });

        if (!mounted) return;

        if (orderId == null) {
          showErrorSnackBar(context, "creating_order_failed");
          Navigator.pop(context);
          return;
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
            final tablePosition = selectedTable ?? widget.position;
            if (activeTab != null && activeTab.orderId == null) {
              // Update the existing active tab with the new order info
              tabsController.updateActiveTabFromOrder(
                orderId: orderId!,
                orderNo: orderNo,
                label: tablePosition != null
                    ? _buildTableTabLabel(
                        Map<String, dynamic>.from(tablePosition),
                        orderNo: orderNo,
                      )
                    : (orderNo != null ? '#$orderNo' : 'Nueva orden'),
                positionId:
                    (tablePosition?["positionId"] ?? tablePosition?["position_id"])
                        ?.toString(),
                positionEntryId: tablePosition?["positionEntry"]
                        ?["position_entry_id"]
                    ?.toString(),
              );
            }
          } catch (e) {
            debugPrint('Error updating tab with order: $e');
          }
        }

        if (mounted) {
          orderNoKey.currentState?.setState(() {});
        }
      } else {
        calculateTotalAndSubTotal();
      }

      // if (mounted) {
      //   checkCustomerNameOnNewOrderParameter();
      // }
    } catch (e, stackTrace) {
      debugPrint('Error in saveInitialOrder: $e');
      await LogService().log(
          'ERROR', 'Failed to save initial order: ${e.toString()}',
          stackTrace: stackTrace.toString());
      if (mounted) {
        showErrorSnackBar(context, 'Failed to save initial order: $e');
        Navigator.pop(context);
      }
    }
  }

  Future<OrderLine?> saveOrderLine(OrderLine orderLine) async {
    try {
      if (!mounted || orderId == null) return null;

      String? orderLineId = await _orderRepository
          .saveOrderLine(orderLine)
          .catchError((err) async {
        debugPrint('Error saving order line: $err');
        await LogService().log('ERROR',
            'Error saving order line: ${err.message ?? err.toString()}');
        if (mounted) {
          showError(err.message ?? err.toString(), context);
        }
        return null;
      });

      if (orderLineId != null) {
        orderLine.orderLineId = orderLineId;
        return orderLine;
      }
      return null;
    } catch (e, stackTrace) {
      debugPrint('Error in saveOrderLine: $e');
      await LogService().log(
          'ERROR', 'Failed to save order line: ${e.toString()}',
          stackTrace: stackTrace.toString());
      if (mounted) {
        showErrorSnackBar(context, 'Failed to save order line: $e');
      }
      return null;
    }
  }

  // savePayment() async {
  //   Map<String, dynamic> pay = {
  //     "customer_id": selectedCustomer != null
  //         ? selectedCustomer!.customerId
  //         : nullId,
  //     "paymentTypeId": selectedPaymentType!["paymentTypeId"] ??
  //         nullId,
  //     "payment_Value": double.parse(txtReceived.text.trim()),
  //     "Date": DateTime.now().toString().substring(0, 10),
  //     "totalWithTaxes": totalOrder + totalTax,
  //     "totalBeforeTaxes": totalOrder,
  //     "receivedAmount": double.parse(txtTotalPayed.text.trim()),
  //     "changes":
  //         double.parse(txtChange.text.isEmpty ? "0" : txtChange.text.trim()),
  //     "paid": isPayed ? true : false,
  //     "payment_status": isPayed
  //         ? 1
  //         : isPartiallyPaid
  //             ? 2
  //             : 0,
  //     "is_confirmed": false,
  //     "status": 0,
  //     "created_company_id":
  //         defaultCompany != null ? defaultCompany!["companyName"] : "",
  //   };
  //
  // }

  bool isValidatePayment() {
    if (selectedPaymentType == null) {
      showErrorSnackBar(context, "please select a payment type");
      return false;
    }
    final orderState = _getOrderState();
    if (orderState.totalOrder >
        double.parse(txtReceived.text.isEmpty ? "0" : txtReceived.text)) {
      isPartiallyPaid = true;
    }
    // if (noRetailCustomerSale == false && selectedCustomer == null) {
    //   showErrorSnackBar(context, "please select a customer");
    //   return false;
    // }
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
    //   "order_no": 111,
    //   // "is_open": 1,
    //   "branch_id":
    //       globalDataProvider.branch["branchId"],
    //   "total_order": subTotal + totalTax,
    //   "totalwithDisocunt": totalOrder,
    //   "discount": discount,
    //   "customer_id": selectedCustomer != null
    //       ? selectedCustomer!.customerId
    //       : nullId,
    //   "tax": totalTax,
    //   "order_date": getFormattedDateAndTime(DateTime.now().toString()),
    //   "sale_employee_id": globalDataProvider
    //       .signedEmployee
    //       .employeeId,
    //   "position_entry_id": selectedTable != null
    // ? widget.position!["positionEntry"]["position_entry_id"]
    //       : nullId,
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
  // updateOrder() async {
  //   String orderId = lastOrder!["order_id"];
  //   await updateDbOrder({
  //     "order_id": orderId,
  //     "employee_id": globalDataProvider
  //         .signedEmployee
  //         .employeeId,
  //     "customer_id": selectedCustomer != null
  //         ? selectedCustomer!.customerId
  //         : nullId,
  //     "orderStatus": widget.orderStatusId??0
  //   });
  //   /// removing the orderLines:
  //   for (OrderLine ol in oldOrderLines) {
  //     for (var modifier in ol.modifiers) {
  //       await removeOrderLine(modifier["order_lines_id"], "update", context);
  //     }
  //     await removeOrderLine(ol.orderLineId, "Update", context);
  //     await removeOrderLine(ol.orderLineId, "Update", context);
  //   }
  //
  //   /// adding orderLines:
  //   for (OrderLine ol in posOrderLines) {
  //     ol.orderId = orderId;
  //     ol.orderLineId = const Uuid().v4();
  //     await addOrderLineToDb(ol);
  //     for (var modifier in ol.modifiers) {
  //       await addItemModifier(
  //           modifier["order_lines_id"], ol.orderLineId);
  //     }
  //   }
  //
  //   clearOrder();
  // }

  clearOrderFields() {
    // Clear via controller state - this is the single source of truth
    ref.read(posOrderStateNotifierProvider.notifier).clearPosOrderLines();
    ref.read(posOrderStateNotifierProvider.notifier).clearSelPaymentTypes();
    ref.read(posOrderStateNotifierProvider.notifier).clearSplitOrderLines();
    ref.read(posOrderStateNotifierProvider.notifier).clearSelectedSurcharges();
    ref.read(posOrderStateNotifierProvider.notifier).setDiscount(0.0);
    ref
        .read(posOrderStateNotifierProvider.notifier)
        .updateTotals(0.0, 0.0, 0.0);
    ref.read(posOrderStateNotifierProvider.notifier).setPaymentVisible(false);

    setState(() {
      selDate = getCurrentDate();
      txtDescription.clear();
      selectedTable = null;
      selQuantity = 1;
      orderId = null;
      selectedSurcharges.clear();
      // Sync text controllers with cleared state
      txtTotalOrder.text = '0';
      txtDue.text = '0';
      txtDiscount.text = '0';
      txtTip.text = '0';
    });
  }

  clearOrder({bool forceCancel = false}) {
    if (orderId != null) {
      // forceCancel = true when the user explicitly presses "Cancel Order"
      // (works for both new orders and existing orders opened from Current Orders).
      // Without forceCancel, only cancel new orders (widget.order == null).
      if (widget.order == null || forceCancel) {
        final idToCancel = orderId ?? widget.order?["order_id"];
        if (idToCancel != null) {
          _orderRepository.cancelOrder(idToCancel).catchError((e) {
            debugPrint('clearOrder cancelOrder error: $e');
            return null;
          });
        }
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

    setState(() {
      selDate = getCurrentDate();
      txtDescription.clear();
      // Clear Riverpod payment types provider
      // Note: selPaymentTypesProvider is from pos_payment_panel, not from order state
      // Using one from payment panel for now (legacy behavior)
      ref.read(selPaymentTypesProvider.notifier).clear();
      selectedTable = null;
      selQuantity = 1;
      selectedSurcharges.clear();
      // Sync text controllers with cleared state
      txtTotalOrder.text = '0';
      txtDue.text = '0';
      txtDiscount.text = '0';
      txtTip.text = '0';
    });
  }

  void calculateTotalAndSubTotal() {
    // Read current state from Riverpod
    final orderState = _getOrderState();

    // Use OrderCalculatorService to calculate totals
    // Note: tip is calculated separately and NOT added to totalOrder (legacy behavior)
    final calculationResult = OrderCalculatorService.calculateOrderTotalsSimple(
      orderLines: orderState.posOrderLines,
      discount: orderState.discount,
      // tipInput is not passed because tip is not added to totalOrder in original logic
    );

    // Update controller state with calculated totals
    ref.read(posOrderStateNotifierProvider.notifier).updateTotals(
          calculationResult.subTotal,
          calculationResult.totalTax,
          calculationResult.totalOrder,
        );

    // Update tip if applicable (legacy behavior - tip is calculated but not added to totalOrder)
    final currentTip = orderState.tip.toInt();
    if (currentTip != 0 && txtTip.text.trim().isNotEmpty) {
      int? newTip = _safeParseInt(txtTip.text.trim(), defaultValue: 0);
      if (newTip != null && newTip != 0) {
        final calculatedTip = (calculationResult.subTotal -
                (calculationResult.subTotal * (newTip / 100)))
            .toInt();
        ref
            .read(posOrderStateNotifierProvider.notifier)
            .setTip(calculatedTip.toDouble());
      }
    }

    // Update text controllers from calculated results
    txtTotalOrder.text = calculationResult.totalOrder.toString();
    txtDue.text = calculationResult.totalOrder.toString();

    // Update order line component state if it exists
    if (orderLineGlobalKey.currentState != null) {
      orderLineGlobalKey.currentState!.setState(() {
        // Update state here
      });
    }
  }

  @override
  void dispose() {
    _itemBottomSheetOverlay?.remove();
    _itemBottomSheetOverlay = null;
    _addOrderLineQueue.clear();
    _deferAddOrderLineQueueDrainForModifier = false;

    // Cancel timers
    _searchDebounce?.cancel();
    _barcodeRefocusTimer?.cancel();
    _addingOverlayTimer?.cancel();

    // Remove focus listener
    focusBarCode.removeListener(_handleBarcodeFocusChange);

    // Dispose TextEditingControllers
    txtSearch.dispose();
    txtCustomer.dispose();
    txtTax.dispose();
    txtDescription.dispose();
    txtCustomQtyAmount.dispose();
    txtTotalOrder.dispose();
    txtReceived.dispose();
    txtDue.dispose();
    txtChange.dispose();

    _barcodeRefocusTimer?.cancel();
    txtGuestNo.dispose();
    txtTotalPayed.dispose();
    txtTip.dispose();
    txtDiscount.dispose();
    txtBarcode.dispose();
    txtKeyboardInput.dispose();
    txtPassword.dispose();
    txtReason.dispose();
    txtPosAdminUsername.dispose();
    txtRequireQuantity.dispose();
    txtRequirePrice.dispose();
    txtCustomerName.dispose();
    txtCustomerEmail.dispose();
    txtCustomerPhone.dispose();

    // Dispose ScrollControllers
    scrollController.dispose();
    combosScrollController.dispose();
    categoryScrollController.dispose();
    orderLinesScrollController.dispose();
    dataGridController.dispose();
    matrixDataGridController.dispose();

    // Dispose FocusNodes
    focusBarCode.dispose();
    focusSearch.dispose();

    super.dispose();
  }

  void _toggleInfoMode() {
    setState(() {
      _infoModeEnabled = !_infoModeEnabled;
    });
  }

  bool screenViewValue =
      getLocalAdministrationByName(posProductMenuasGridKey)?["administrationValue"] == "true";
  var focusBarCode = FocusNode();
  bool isLoadingFastCashPayment = false;
  bool isLoadingFastCreditCardPayment = false;
  bool isLoadingFastOnAccountPayment = false;
  var orderNoKey = GlobalKey();
  var txtPassword = TextEditingController();
  var txtReason = TextEditingController();
  var txtPosAdminUsername = TextEditingController();
  var txtRequireQuantity = TextEditingController();
  var txtRequirePrice = TextEditingController();
  var selectedSurcharges = [];

  bool isAddingOrderLine = false;

  var txtCustomerName = TextEditingController();
  var txtCustomerEmail = TextEditingController();
  var txtCustomerPhone = TextEditingController();

  /// Inline product search. Filters all products (helpingItems) by name /
  /// barcode / SKU / PLU and shows the matches in the main content area instead
  /// of opening the old ProductSearchPopup. Clearing the query restores the
  /// view that was showing before the search started.
  void _performSearch(String v) {
    final q = v.trim().toLowerCase();

    if (q.isEmpty) {
      setState(() {
        if (_preSearchPosItems != null) {
          posItems = _preSearchPosItems!;
          _preSearchPosItems = null;
        }
        _isProductSearchActive = false;
      });
      return;
    }

    String haystack(dynamic value) =>
        value == null ? '' : value.toString().trim().toLowerCase();

    final List filtered = helpingItems.where((item) {
      return haystack(item["name"]).contains(q) ||
          haystack(item["barcode"]).contains(q) ||
          haystack(item["upc_sku"]).contains(q) ||
          haystack(item["plu"]).contains(q);
    }).toList();

    setState(() {
      // Snapshot the current items once, on the first keystroke of a search,
      // so an empty query can restore them later.
      _preSearchPosItems ??= List.from(posItems);
      _isProductSearchActive = true;
      posItems = filtered;
    });
  }

  void _dismissInlineModifierZone() {
    modifiersVisible = false;
    _modifierDragSessionActive = false;
  }

  void filterItems(categoryId) {
    final categoryKey = categoryId?.toString();
    posItems = helpingItems
        .where((item) {
          final menuCat = (item["menu_category_id"] ?? item["menuCategoryId"])
              ?.toString();
          return categoryKey != null &&
              categoryKey.isNotEmpty &&
              menuCat == categoryKey;
        })
        .toList();
    if (posItems.isEmpty) {
      posItems = List.from(helpingItems);
    }
    setState(() {
      // Browsing a category should always surface products, not leave the
      // center panel stuck on the inline modifier layer (or blank).
      _dismissInlineModifierZone();
      productsVisible = true;
    });
  }

  Widget _buildCategoryImage(String imageBase64, double width, double height) {
    Uint8List? imgBytes;
    try {
      final cleaned =
          imageBase64.contains(',') ? imageBase64.split(',').last : imageBase64;
      if (cleaned.isNotEmpty) {
        imgBytes = base64Decode(cleaned);
      }
    } catch (e) {
      // Invalid base64 data, return placeholder
      return _buildCategoryPlaceholder(width, height);
    }

    if (imgBytes == null || imgBytes.isEmpty) {
      return _buildCategoryPlaceholder(width, height);
    }

    return Image.memory(
      imgBytes,
      width: width,
      height: height,
      fit: BoxFit.cover,
      filterQuality: FilterQuality.low,
      gaplessPlayback: true,
      errorBuilder: (context, error, stackTrace) =>
          _buildCategoryPlaceholder(width, height),
    );
  }

  Widget _buildCategoryPlaceholder(double width, double height) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: kGreyColor.withValues(alpha: 0.2),
        borderRadius: roundedRadiusBy5,
      ),
      child: Icon(
        Icons.category,
        color: kGreyColor.withValues(alpha: 0.4),
        size: width * 0.6,
      ),
    );
  }

  Widget _buildCategoryTreeView() {
    final level = currentLevel;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isRoot = stack.isEmpty;
    final headerLabel = isRoot
        ? 'All Categories'
        : (allCategories
                .firstWhere(
                  (c) => c.categoryId == stack.last,
                  orElse: () => ItemCategory(),
                )
                .categoryName ??
            Locales.string(context, 'categories'));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          // Align the header + grid with the search bar and top toolbar, which
          // all use kPaddingMedium = 16, so the whole left column shares one
          // left edge instead of stepping in by 8px below the toolbar.
          padding: const EdgeInsets.fromLTRB(
              kPaddingMedium, kPaddingSmall, kPaddingMedium, 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                headerLabel,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
              Text(
                '${level.length} ${Locales.string(context, 'categories').toLowerCase()}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: cs.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: level.isEmpty
              ? Center(
                  child: Text(
                    Locales.string(context, 'no_categories'),
                    style: TextStyle(color: cs.onSurfaceVariant),
                  ),
                )
              : GridView.builder(
                  // Each PosCategoryCard adds its own EdgeInsets.all(4), so the
                  // grid inset is 16-4=12 to make the visible card edge align on
                  // the same 16px line as the header, search bar and toolbar.
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
                  controller: scrollController,
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 200,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    childAspectRatio: 0.9,
                  ),
                  itemCount: level.length,
                  itemBuilder: (context, index) {
                    final category = level[index];
                    return GestureDetector(
                      onTap: () {
                        final children = categoryTree[category.categoryId] ?? [];
                        if (children.isEmpty) {
                          filterItems(category.categoryId);
                        } else {
                          setState(() => stack.add(category.categoryId!));
                        }
                      },
                      child: PosCategoryCard(category: category),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget buildCategoryItems(
      {required ItemCategory category,
      Color? textColor,
      Color? backgroundColor}) {
    List<ItemCategory> children = getCategoryChildren(category);
    return ExpansionTile(
        tilePadding: EdgeInsets.zero,
        onExpansionChanged: (value) {
          if (value) {
            selectedCategory = category;
            filterItems(category.categoryId);
          }
        },
        childrenPadding: EdgeInsets.only(left: 10),
        collapsedShape: RoundedRectangleBorder(
          borderRadius: roundedRadiusBy5,
        ),
        title: category.image != null && category.image!.isNotEmpty
            ? Material(
                shape: RoundedRectangleBorder(
                  borderRadius: roundedRadiusBy5,
                ),
                elevation: 10,
                child: ClipRRect(
                  borderRadius: roundedRadiusBy5,
                  child: _buildCategoryImage(category.image!, 50, 50),
                ),
              )
            : Container(),
        subtitle: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Expanded(
              child: Text(
            textAlign: TextAlign.center,
            category.categoryName!,
            style: textNormalBlackStyle.copyWith(
              color: kTextColor,
              fontSize: getWidth(context) < 700 ? 6.w : 4.w,
            ),
          )),
        ]),
        children: children.isNotEmpty
            ? children
                .map((category) => Container(
                    child: buildCategoryItems(
                        category: category,
                        textColor: Theme.of(context).colorScheme.onSurface,
                        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest)))
                .toList()
            : List.empty(),
        // Show nested list if there are children
        trailing: children.isEmpty ? const SizedBox.shrink() : null);
  }

  List<ItemCategory> getCategoryChildren(ItemCategory parentCategory) {
    return allCategories
        .where((category) =>
            category.parentCategoryId == parentCategory.categoryId &&
            category.categoryId != parentCategory.categoryId)
        .toList();
  }

  /// Handle payment settlement with printing logic
  /// For fast payment buttons: always print (order is finished immediately)
  /// For PaymentPanel: printing is handled in the panel based on POSShowSummaryForm
  Future<void> settlePayment({bool shouldPrint = true}) async {
    final validOrderId = orderId ?? nullId;

    // Handle printing - for fast payments, call print receipt after payment saved, then clear
    // For PaymentPanel, printing is handled in the panel itself
    if (shouldPrint && validOrderId != nullId) {
      try {
        // NOTE: Temporarily disabled per request (receipt API not working).
        // Only the `printReceipt` API call is disabled; order settlement must continue normally.
        //
        // TODO: Re-enable once backend `printReceipt` is fixed.
        // final pdfResult = await printReceipt(validOrderId);
        // if (pdfResult != null && pdfResult.toString().isNotEmpty) {
        //   await printInvoiceReceipt(pdfResult, context);
        // }
      } catch (e) {
        print("Print receipt error: $e");
        // Continue with settlement even if printing fails
      }
    }

    showAlert(context, "Order payed successfully");
    orderId = null;
    clearOrder();
    await _closeActiveTabAfterPayment();

    // 1) Dine-in opened from the tables floor: always return to that existing
    //    tables screen (preserves its state and lets it refresh) instead of
    //    pushing a new one. This takes precedence over the clock-out flag below
    //    so a dine-in sale never logs the user out — they land back on the
    //    floor, ready for the next table.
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

    // 4) Return to the screen that matches the order's type.
    //    _redirectToOrderTypeScreen always redirects (Delivery, PickUp, DineIn,
    //    Restaurant → type screens; everything else → Current Orders).
    _redirectToOrderTypeScreen();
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

  void calculateTip(String value) {
    final orderState = _getOrderState();
    if (value.isNotEmpty && value != "0") {
      final val = _safeParseDouble(value);
      if (val != null) {
        if (isTipPercentage) {
          double tip = (orderState.totalOrder * val) / 100;
          totalTip = tip;
          ref.read(posOrderStateNotifierProvider.notifier).setTip(tip);
        } else {
          totalTip = val;
          ref.read(posOrderStateNotifierProvider.notifier).setTip(val);
        }
      }
    } else {
      totalTip = 0;
      ref.read(posOrderStateNotifierProvider.notifier).setTip(0.0);
    }
  }

  void calculateDiscount(String value) {
    final orderState = _getOrderState();
    if (value.isNotEmpty && value != "0") {
      final val = _safeParseDouble(value);
      if (val != null) {
        if (isDiscountPercentage) {
          double disc = (orderState.totalOrder * val) / 100;
          ref.read(posOrderStateNotifierProvider.notifier).setDiscount(disc);
        } else {
          ref.read(posOrderStateNotifierProvider.notifier).setDiscount(val);
        }
      }
    } else {
      ref.read(posOrderStateNotifierProvider.notifier).setDiscount(0.0);
    }
  }

  void onProductTapped(int index) async {
    if (_infoModeEnabled) {
      final item = Map<String, dynamic>.from(posItems[index]);
      showProductInfoDialog(
        context,
        item,
        appType: selectedAppType,
      );
      setState(() {
        _infoModeEnabled = false;
      });
    } else {
      await settleOrderLine(Product.fromJson(posItems[index]));
      selQuantity = qtyAmounts[1].toDouble();
    }
  }

  /// A row in [posItems] is a combo only when it has no real `item_id` but
  /// carries an `id` (the combo / mix-match id), or it has an explicit combo
  /// flag. Regular products carry BOTH `item_id` and `id`, so checking `id`
  /// alone wrongly routes every product through the combo flow.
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
    if (_infoModeEnabled) {
      // In info mode, combo taps should show product info instead of opening combo selection.
      showProductInfoDialog(
        context,
        Map<String, dynamic>.from(item),
        appType: selectedAppType,
      );
      setState(() {
        _infoModeEnabled = false;
      });
      return;
    }
    if (_isTapAddBlocked()) return;

    final mixMatchId = item["id"];

    // Avoid popping an empty "Combo List Groups" dialog on every tap. If the
    // combo's list groups are already loaded and there's nothing selectable
    // (no groups for this combo, or the groups reference items not in the
    // catalog), tell the user instead of showing a blank modal repeatedly.
    final loadedGroups = ref.read(comboListGroupProvider).asData?.value;
    if (loadedGroups != null) {
      final matching =
          loadedGroups.where((e) => e["mixMatchId"] == mixMatchId).toList();
      final hasSelectable =
          matching.isNotEmpty && getComboGroupListItems(matching, 0).isNotEmpty;
      if (!hasSelectable) {
        showAlert(context, "This combo has no items configured.");
        return;
      }
    }

    showComboListGroupDialog(context, mixMatchId, (selectedItems) async {
      print(selectedItems);
      for (var item in selectedItems) {
        Product newItem = Product.fromJson(item);
        newItem.isCombo = true;
        newItem.mixMatchId = item["mixMatchId"];
        await settleOrderLine(newItem);
      }
      print("is the value");
    });
  }

  /// Create a brand-new backend order and attach it to a new tab using the controller.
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
          note: _pendingCustomerNameAtNewOrder,
          orderType: orderTypeId,
          positionEntryId: widget.position != null
              ? widget.position!["positionEntry"]["position_entry_id"]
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
            Navigator.pop(context); // close loading
          }
        },
        getOrderNo: () =>
            orderNo, // orderNo is set globally in OrderRepository.createOrder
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
      // Save orderId before clearing, then restore it after
      final savedOrderId = orderId;
      clearOrderFields();
      // Restore orderId after clearing (clearOrderFields sets it to null)
      orderId = savedOrderId;

      // State is already updated in Riverpod by controller - no need to sync local variables
      // UI will automatically update via ref.watch() in build()

      // Keep text controllers in sync
      txtTotalOrder.text = '0';
      txtDue.text = '0';
      txtDiscount.text = '0';
      txtTip.text = '0';

      // The backend order was created with the current orderTypeId; store it on
      // the new tab's state so the toggle is preserved when switching back.
      ref
          .read(posOrderStateNotifierProvider.notifier)
          .setOrderTypeId(orderTypeId);
    } catch (e) {
      debugPrint('Error creating new tab: $e');
      if (mounted) {
        showErrorSnackBar(context, "creating_order_failed");
      }
      return null;
    }
    return orderId;
  }

  Future login() async {
    bool canLogin =
        await loginUser(signedUser!.username!, txtPassword.text.trim());
    return canLogin;
  }
}

class _ViewToggleSegmentedControl extends StatelessWidget {
  const _ViewToggleSegmentedControl({
    required this.isGridSelected,
    required this.onGridTap,
    required this.onListTap,
  });

  final bool isGridSelected;
  final VoidCallback onGridTap;
  final VoidCallback onListTap;

  Widget _buildSegment(
    BuildContext context,
    String label,
    IconData icon,
    bool selected,
    VoidCallback onTap,
  ) {
    final cs = Theme.of(context).colorScheme;
    final activeColor = cs.primary;
    
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: 70, // Fixed width so both are identical
        height: 38,
        decoration: BoxDecoration(
          color: selected ? activeColor : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 15,
              color: selected ? kWhiteColor : cs.onSurfaceVariant,
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: selected ? kWhiteColor : cs.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final inactiveBg = cs.surfaceContainerHighest;

    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: inactiveBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: cs.outline.withValues(alpha: 0.25),
          width: 1,
        ),
      ),
      padding: const EdgeInsets.all(2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildSegment(
            context,
            'Grid',
            Icons.grid_view_rounded,
            isGridSelected,
            onGridTap,
          ),
          _buildSegment(
            context,
            'List',
            Icons.list_rounded,
            !isGridSelected,
            onListTap,
          ),
        ],
      ),
    );
  }
}

class _ModifierDialog extends StatefulWidget {
  const _ModifierDialog({
    super.key,
    required this.item,
    required this.itemModifiers,
    required this.initialOrderLine,
    required this.onModifierTap,
    required this.onDone,
  });

  final Map<String, dynamic> item;
  final List<dynamic> itemModifiers;
  final OrderLine? initialOrderLine;
  final Future<void> Function(Map) onModifierTap;
  final VoidCallback onDone;

  @override
  State<_ModifierDialog> createState() => __ModifierDialogState();
}

class __ModifierDialogState extends State<_ModifierDialog> with TickerProviderStateMixin {
  late final TabController _tabController;
  late final List<Map<String, dynamic>> _modifierGroups;
  final Set<String> _syncingIds = {};

  @override
  void initState() {
    super.initState();
    // Get unique modifier groups
    final Map<String, Map<String, dynamic>> uniqueGroups = {};
    for (var modifier in widget.itemModifiers) {
      final groupId = modifier["modifier_group_id"]?.toString() ?? "__no_group__";
      if (!uniqueGroups.containsKey(groupId)) {
        uniqueGroups[groupId] = Map<String, dynamic>.from(modifier);
      }
    }
    _modifierGroups = uniqueGroups.values.toList();
    _tabController = TabController(length: _modifierGroups.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<dynamic> _getModifiersForGroup(String groupId) {
    return widget.itemModifiers.where((m) =>
      (m["modifier_group_id"]?.toString() ?? "__no_group__") == groupId).toList();
  }

  bool _showPrices() {
    return getLocalAdministrationByName(showModifiersWithPriceKey)?["administrationValue"] == "true";
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isMobile = getWidth(context) < 600;

    return Consumer(
      builder: (context, ref, child) {
        final orderLine = ref.watch(selectedOrderLineProvider);
        
        Set<String> getSelectedModifierIds() {
          if (orderLine == null) return {};
          final Set<String> ids = {};
          for (var m in orderLine.modifiers) {
            final id = (m["modifier_id"] ?? m["id"] ?? m["modifierId"])?.toString();
            if (id != null) ids.add(id);
          }
          return ids;
        }
        
        final selectedIds = getSelectedModifierIds();
        final maxModifiers = num.tryParse(widget.item["modifiers_number"]?.toString() ?? '0')?.toInt() ?? 0;

        return Dialog(
          insetPadding: const EdgeInsets.all(16),
          child: Container(
            width: isMobile ? double.infinity : 600,
            height: isMobile ? double.infinity : 500,
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: cs.outline.withValues(alpha: 0.3)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header with item info and close button
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerHighest,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                    border: Border(bottom: BorderSide(color: cs.outline.withValues(alpha: 0.2))),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              widget.item["name"]?.toString() ?? "",
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (maxModifiers > 0) ...[  
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 250),
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: selectedIds.length >= maxModifiers
                                          ? Colors.orange.shade600
                                          : cs.primary,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      '${selectedIds.length} / $maxModifiers selected',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  if (selectedIds.length >= maxModifiers) ...[  
                                    const SizedBox(width: 6),
                                    const Icon(Icons.check_circle_rounded, size: 16, color: Colors.orange),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Max reached',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.orange.shade700,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),
                // TabBar if there are groups with names
                if (_modifierGroups.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.only(top: 8, left: 16, right: 16),
                    color: cs.surfaceContainer,
                    child: TabBar(
                      controller: _tabController,
                      isScrollable: true,
                      labelStyle: const TextStyle(fontWeight: FontWeight.bold),
                      tabs: _modifierGroups.map((group) {
                        final groupId = group["modifier_group_id"]?.toString() ?? "__no_group__";
                        final groupName = group["name"]?.toString().trim() ??
                            Locales.string(context, "modifiers");
                        final groupModifierIds = _getModifiersForGroup(groupId)
                            .map((m) => (m["modifier_id"] ?? m["id"] ?? m["modifierId"])?.toString())
                            .whereType<String>()
                            .toSet();
                        final groupSelectedCount = selectedIds.intersection(groupModifierIds).length;
                        return Tab(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(groupName),
                              if (groupSelectedCount > 0) ...[  
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: cs.primary,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    '$groupSelectedCount',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                // TabBarView
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: _modifierGroups.map((group) {
                      final groupId = group["modifier_group_id"]?.toString() ?? "__no_group__";
                      final modifiers = _getModifiersForGroup(groupId);
                      return _buildModifierGrid(context, modifiers, selectedIds);
                    }).toList(),
                  ),
                ),
                // Done button
                Padding(
                  padding: const EdgeInsets.all(16),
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
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.check_rounded, size: 20),
                      label: const LocaleText(
                        "Done",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildModifierGrid(BuildContext context, List<dynamic> modifiers, Set<String> selectedIds) {
    final isMobile = getWidth(context) < 600;
    final showPrices = _showPrices();
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = isMobile ? 2 : 3;
        final maxCrossAxisExtent = isMobile ? 150.0 : 180.0;
        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: maxCrossAxisExtent,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.85,
          ),
          itemCount: modifiers.length,
          itemBuilder: (context, index) {
            final modifier = Map<String, dynamic>.from(modifiers[index]);
            final modifierId = (modifier["modifier_id"] ?? modifier["id"] ?? modifier["modifierId"])?.toString();
            final isSelected = selectedIds.contains(modifierId);
            final isSyncing = _syncingIds.contains(modifierId);
            final int maxModifiersParsed = num.tryParse(widget.item["modifiers_number"]?.toString() ?? '0')?.toInt() ?? 0;
            final bool isMaxReached = maxModifiersParsed > 0 && selectedIds.length >= maxModifiersParsed;
            final bool isDisabled = isMaxReached && !isSelected;
            return _buildModifierCard(
              context,
              modifier,
              isSelected,
              isSyncing,
              showPrices,
              isDisabled,
              () async {
                if (modifierId != null) {
                  setState(() => _syncingIds.add(modifierId));
                }
                try {
                  await widget.onModifierTap(modifier);
                } finally {
                  if (mounted && modifierId != null) {
                    setState(() => _syncingIds.remove(modifierId));
                  }
                }
              },
            );
          },
        );
      },
    );
  }

  Widget _buildModifierCard(
    BuildContext context,
    Map<String, dynamic> modifier,
    bool isSelected,
    bool isSyncing,
    bool showPrices,
    bool isDisabled,
    VoidCallback onTap,
  ) {
    final cs = Theme.of(context).colorScheme;
    final modifierName = modifier["modifier_name"] ?? modifier["name"] ?? "";
    final modifierPrice = getDisplayPriceForItem(modifier);
    final priceStr = showPrices && modifierPrice > 0
        ? Utils.formatPrice(modifierPrice) + "\$"
        : null;
    final String? b64 = (modifier["image"] ?? modifier["item_image"])?.toString();
    final hasImage = b64 != null && b64.isNotEmpty;
    Uint8List? imgBytes;
    if (hasImage) {
      try {
        final cleaned = b64.contains(',') ? b64.split(',').last : b64;
        imgBytes = base64Decode(cleaned);
      } catch (_) {}
    }
    return Opacity(
      opacity: isDisabled ? 0.5 : 1.0,
      child: Card(
        color: isSelected
            ? cs.primary.withValues(alpha: 0.15)
            : cs.surfaceContainerHighest,
        elevation: isSelected ? 4 : 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: isSelected ? cs.primary : cs.outline.withValues(alpha: 0.4),
            width: isSelected ? 2 : 1,
          ),
        ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: isDisabled ? () {
          showCupertinoDialog(
            context: context,
            builder: (_) => SingleButtonAlertCupertinoOkDialog(
              alertText: "Caution!",
              contentText: "Maximum Number of modifiers are selected",
              onPressed: () => Navigator.pop(context),
            ),
          );
        } : onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (imgBytes != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.memory(
                  imgBytes,
                  fit: BoxFit.cover,
                ),
              ),
            if (imgBytes == null)
              Container(
                decoration: BoxDecoration(
                  color: cs.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Icon(
                    Icons.restaurant_menu_rounded,
                    color: cs.primary.withValues(alpha: 0.6),
                    size: 40,
                  ),
                ),
              ),
            if (imgBytes != null)
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.center,
                    colors: [
                      cs.surface.withValues(alpha: 0.8),
                      cs.surface.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (priceStr != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: cs.primary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        priceStr,
                        style: TextStyle(
                          color: cs.onPrimary,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  const Spacer(),
                  Text(
                    modifierName,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: imgBytes != null ? cs.onPrimary : cs.onSurface,
                      fontSize: 14,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (isSyncing)
              const Positioned(
                top: 8,
                right: 8,
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            else if (isSelected)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: kPrimaryColor,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ),
          ],
        ),
      ),
    ));
  }
}
