// ignore_for_file: use_build_context_synchronously
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_locales/flutter_locales.dart';
import '../../../models/order_line.dart';
import '../../../models/item.dart';
import '../../../models/customer.dart';
import '../../../repositories/orders/order_repository.dart';
import '../../../services/log_service.dart';
import '../../../global/global_functions.dart';
import '../../../global/global_vars.dart';
import '../../../constants.dart';
import '../../../controllers/order/pos_order_state_notifier.dart';
import '../../../controllers/order/orderline_ui_providers.dart';
import '../../../controllers/promotions/promotions_provider.dart';
import '../../../pages/orders/orders.dart';
import '../../../pages/orders/split_order.dart';
import '../../../utils/print_to_kitchen_helpers.dart';
import 'reusable_order_line_component.dart';

/// Factory class that creates ReusableOrderLineComponent with all callbacks configured.
///
/// This eliminates duplicate callback wiring between desktop and mobile screens.
/// All business logic remains in the parent screen, this just wires it up.
class OrderLineCallbacksFactory {
  /// Creates a ReusableOrderLineComponent with all callbacks wired up for desktop
  static Widget createDesktop({
    required BuildContext context,
    required WidgetRef ref,
    required VoidCallback setState,
    required bool mounted,
    required Map<String, List<OrderLine>> typedSplitLists,
    required List<OrderLine> posOrderLines,
    required double totalOrder,
    required double subTotal,
    required double totalTax,
    required bool paymentVisible,
    required bool isOnlyOrderlineMode,
    required ScrollController orderLinesScrollController,
    required GlobalKey orderLineGlobalKey,
    required double Function(BuildContext)? getHeight,
    required bool showModifiersWithPrice,
    required TextEditingController? txtKeyboardInput,
    required TextEditingController txtBarcode,
    required List selectedSurcharges,
    required dynamic selectedAppType,
    required bool isDarkMode,
    required String? currentCurrencyKey,
    required FocusNode focusBarCode,
    required List<bool> toggleValues,
    required double selQuantity,
    // Business logic callbacks
    required Future<void> Function(OrderLine, String) handleRemoveOrderLine,
    required void Function(OrderLine) showItemBottomSheet,
    required void Function() calculateTotalAndSubTotal,
    required Future<void> Function(Product, {bool fromDrag}) settleOrderLine,
    required OrderRepository orderRepository,
    required int? orderId,
    required int selectedGuestIndex,
    required List posItems,
    required String tipPercentage,
    required int? cashTrayId,
    required TextEditingController txtReason,
    required TextEditingController txtPassword,
    required TextEditingController txtPosAdminUsername,
    required bool isLoadingFastCashPayment,
    required bool isLoadingFastCreditCardPayment,
    required bool isLoadingFastOnAccountPayment,
    required ValueChanged<bool> setLoadingFastCashPayment,
    required ValueChanged<bool> setLoadingFastCreditCardPayment,
    required ValueChanged<bool> setLoadingFastOnAccountPayment,
    required Future<void> Function(
      Future<dynamic> Function() paymentFunction,
      VoidCallback setLoadingState,
      VoidCallback clearLoadingState,
    ) handleFastPayment,
    required Future<dynamic> Function(int?, String, int?) addFullPaymentCash,
    required Future<dynamic> Function(int?, String, int?)
        addFullPaymentCreditCard,
    required Future<dynamic> Function(int?, String, int?)
        addFullPaymentOnCustomerAccount,
    required Future<dynamic> Function(dynamic, String) printPreReceipt,
    required Future<void> Function(dynamic, BuildContext) printInvoiceReceipt,
    required Future<int> Function(int?) printToKitchen,
    required Future<int> Function(int, int, BuildContext) updateOrderStatus,
    required Future<dynamic> Function(int) printToQuot,
    required Future<bool> Function() login,
    required Future<List?> Function() getAllSurchargesByBranch,
    required void Function(String, BuildContext) showError,
    required void Function(BuildContext, String) showErrorSnackBar,
    required void Function(BuildContext, String) showAlert,
    required void Function(
            {required BuildContext context,
            required List surcharges,
            required void Function(Map<String, dynamic>) onItemTap,
            required List selectedSurcharges})
        showSelectSurchargeDialog,
    required void Function(
            {BuildContext? context,
            required VoidCallback onTap,
            TextEditingController? txtPassword,
            bool? isLogging,
            TextEditingController? txtReason})
        showSignInDialog,
    required void Function(BuildContext, Map<String, dynamic>,
            {required dynamic appType})
        showProductInfoDialog,
    required void Function(BuildContext,
            {required VoidCallback onOk,
            required Future<void> Function(Map) onPromotionTapped})
        showPromotionsDialog,
    // Desktop-specific: customer selection before payment
    Map<String, dynamic>? selectedCustomerForNewOrder,
    Customer? selectedCustomer,
    Future<bool> Function()? shouldShowCustomerSelectionBeforePayment,
    Future<Map<String, dynamic>?> Function()? showCustomerSelectionDialog,
    TextEditingController? txtCustomer,
    // Callbacks for state updates that need to happen in parent
    void Function(Map<String, dynamic>, Customer)? onCustomerSelected,
    void Function()? onTogglePaymentVisible,
    // Optional: modifier drag & drop (when drag_and_drop_product is enabled)
    Future<void> Function(OrderLine orderLine, Map<String, dynamic> modifier)?
        onAddModifier,
  }) {
    return ReusableOrderLineComponent(
      splitLists: typedSplitLists,
      posOrderLines: posOrderLines,
      totalOrder: totalOrder,
      subTotal: subTotal,
      totalTax: totalTax,
      paymentVisible: paymentVisible,
      isOnlyOrderlineMode: isOnlyOrderlineMode,
      orderLinesScrollController: orderLinesScrollController,
      orderLineGlobalKey: orderLineGlobalKey,
      isMobile: false,
      getHeight: getHeight,
      showModifiersWithPrice: showModifiersWithPrice,
      txtKeyboardInput: txtKeyboardInput,
      txtBarcode: txtBarcode,
      selectedSurcharges: selectedSurcharges,
      selectedAppType: selectedAppType,
      isDarkMode: isDarkMode,
      currentCurrencyKey: currentCurrencyKey,
      // Callbacks
      onRemoveOrderLine: (orderLine, reason) =>
          handleRemoveOrderLine(orderLine, reason),
      onShowItemBottomSheet: (orderLine) => showItemBottomSheet(orderLine),
      onCalculateTotals: () => calculateTotalAndSubTotal(),
      onRecallOrder: () {
        Future.delayed(Duration.zero, () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => OrdersPage()),
          );
        });
      },
      onSplitOrder: () {
        if (posOrderLines.isNotEmpty) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => SplitOrdersPage()),
          ).then((value) {
            setState();
          });
        } else {
          showError(
            "Please select at least 2 items and modifiers",
            context,
          );
        }
      },
      onVoidOrderLine: (orderLine) async {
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
      },
      onAddNote: (orderLine) => showItemBottomSheet(orderLine),
      onHoldOrder: () async {
        final result =
            await orderRepository.updateOrderStatus(orderId ?? 0, 17);
        if (result['isSuccessful'] == true) {
          final message = result['message'] ?? 'Order held successfully';
          showAlert(context, message);
        } else {
          final errorMsg =
              result['message'] ?? 'Something went wrong, please try again';
          showErrorSnackBar(context, errorMsg);
        }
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
              bool? isSuccessful = await orderRepository.addSurcharge(
                orderId: orderId,
                surchargeId: value["surchargeId"],
                surchargeAmount: value["amount"],
                customerSplit: "Guest $selectedGuestIndex",
              );
              if (isSuccessful == true) {
                selectedSurcharges.add(value);
                setState();
              } else {
                showError("Failed to add surcharge", context);
              }
            },
            selectedSurcharges: selectedSurcharges,
          );
        }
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
        Map? item = posItems.firstWhere(
          (element) => element["barcode"] == barcode?.trim(),
          orElse: () => null,
        );
        if (item != null) {
          showProductInfoDialog(
            context,
            Map<String, dynamic>.from(item),
            appType: selectedAppType,
          );
        } else {
          showErrorSnackBar(
              context, 'Item not found. Please scan or enter a valid barcode.');
        }
      },
      // Pay/Print buttons
      onPay: () async {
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

          // Check if we need to show customer selection before payment (desktop-specific)
          if (!paymentVisible &&
              shouldShowCustomerSelectionBeforePayment != null &&
              await shouldShowCustomerSelectionBeforePayment()) {
            final selectedCustomerData = showCustomerSelectionDialog != null
                ? await showCustomerSelectionDialog()
                : null;
            if (selectedCustomerData != null) {
              // Update customer state via callback
              final customer = Customer.fromJson(
                  Map<String, dynamic>.from(selectedCustomerData));
              if (onCustomerSelected != null) {
                onCustomerSelected!(selectedCustomerData, customer);
              }
              if (mounted && txtCustomer != null) {
                setState();
                focusBarCode.requestFocus();
              }
            } else {
              // User cancelled, don't show payment panel
              return;
            }
          }

          // Toggle payment visibility
          if (onTogglePaymentVisible != null) {
            onTogglePaymentVisible!();
          } else {
            setState();
          }
        }
      },
      onPrintPreReceipt: () async {
        try {
          final validOrderId = orderId ?? nullId;
          if (validOrderId == nullId) {
            showError(
                Locales.string(
                        context, "invalid_order_id_for_printing_receipt") ??
                    "Invalid order ID for printing receipt",
                context);
            return;
          }

          final pdfResult = await printPreReceipt(
              validOrderId is int
                  ? validOrderId
                  : int.tryParse(validOrderId.toString()) ?? 0,
              "pre receipt");
          if (pdfResult != null && pdfResult.toString().isNotEmpty) {
            await printInvoiceReceipt(pdfResult, context);
          } else {
            showError(
                Locales.string(context, "failed_to_generate_receipt_data") ??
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
            setState();
          }
        }
      },
      onQuote: () async {
        int status = await updateOrderStatus(orderId ?? 0, 14, context);
        if (status == 200) {
          try {
            final validOrderId = orderId;
            if (validOrderId != null) {
              final pdfResult = await printToQuot(validOrderId);
              if (pdfResult != null && pdfResult.toString().isNotEmpty) {
                await printInvoiceReceipt(pdfResult, context);
                showAlert(context, "Done!");
              } else {
                showAlert(context, "Done!");
                showErrorSnackBar(context, "Failed to generate quote data");
              }
            } else {
              showAlert(context, "Done!");
            }
          } catch (e) {
            showAlert(context, "Done!");
            showErrorSnackBar(context, 'Error printing quote: ${e.toString()}');
            debugPrint("Print quote error: $e");
          }
        } else {
          showErrorSnackBar(context, "something_went_wrong_please_try_again");
        }
      },
      // Select Product dependencies
      selQuantity: selQuantity,
      onSelectProduct: (item, {fromDrag = false}) {
        settleOrderLine(Product.fromJson(item), fromDrag: fromDrag);
      },
      // Backend commit callbacks
      onUpdateQuantity: (orderLine, newQty) async {
        int status = await orderRepository.updateOrderLineQuantity(
            orderLine.orderLineId, newQty.truncate());
        if (status == 200) {
          showAlert(context, "Successfully updated");
        } else {
          showErrorSnackBar(context, "something_went_wrong_please_try_again");
        }
      },
      onUpdatePrice: (orderLine, newPrice) async {
        int status = await orderRepository.updateOrderLinePrice(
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
        await orderRepository.removeModifier(modifierId, orderLineId);
      },
      onAddModifier: onAddModifier,
      // Fast payment buttons
      isLoadingFastCashPayment: isLoadingFastCashPayment,
      isLoadingFastCreditCardPayment: isLoadingFastCreditCardPayment,
      isLoadingFastOnAccountPayment: isLoadingFastOnAccountPayment,
      onFastCashPayment: () async {
        if (!isLoadingFastCashPayment) {
          await handleFastPayment(
            () => addFullPaymentCash(orderId, tipPercentage, cashTrayId),
            () => setLoadingFastCashPayment(true),
            () => setLoadingFastCashPayment(false),
          );
        }
      },
      onFastCreditCardPayment: () async {
        if (!isLoadingFastCreditCardPayment) {
          await handleFastPayment(
            () => addFullPaymentCreditCard(orderId, tipPercentage, cashTrayId),
            () => setLoadingFastCreditCardPayment(true),
            () => setLoadingFastCreditCardPayment(false),
          );
        }
      },
      onFastOnAccountPayment: () async {
        if (!isLoadingFastOnAccountPayment) {
          await handleFastPayment(
            () => addFullPaymentOnCustomerAccount(
                orderId, tipPercentage, cashTrayId),
            () => setLoadingFastOnAccountPayment(true),
            () => setLoadingFastOnAccountPayment(false),
          );
        }
      },
    );
  }

  /// Creates a ReusableOrderLineComponent with all callbacks wired up for mobile
  static Widget createMobile({
    required BuildContext context,
    required WidgetRef ref,
    required VoidCallback setState,
    required bool mounted,
    required Map<String, List<OrderLine>> typedSplitLists,
    required List<OrderLine> posOrderLines,
    required double totalOrder,
    required double subTotal,
    required double totalTax,
    required bool paymentVisible,
    required bool isOnlyOrderlineMode,
    required ScrollController orderLinesScrollController,
    required GlobalKey orderLineGlobalKey,
    required double Function(BuildContext)? getHeight,
    required bool showModifiersWithPrice,
    required TextEditingController? txtKeyboardInput,
    required TextEditingController txtBarcode,
    required List selectedSurcharges,
    required dynamic selectedAppType,
    required bool isDarkMode,
    required String? currentCurrencyKey,
    required FocusNode focusBarCode,
    required List<bool> toggleValues,
    required double selQuantity,
    // Business logic callbacks
    required Future<void> Function(OrderLine, String) handleRemoveOrderLine,
    required void Function(OrderLine) showItemBottomSheet,
    required void Function() calculateTotalAndSubTotal,
    required Future<void> Function(Product, {bool fromDrag}) settleOrderLine,
    required OrderRepository orderRepository,
    required int? orderId,
    required int selectedGuestIndex,
    required List posItems,
    required String tipPercentage,
    required int? cashTrayId,
    required TextEditingController txtReason,
    required TextEditingController txtPassword,
    required TextEditingController txtPosAdminUsername,
    required bool isLoadingFastCashPayment,
    required bool isLoadingFastCreditCardPayment,
    required bool isLoadingFastOnAccountPayment,
    required ValueChanged<bool> setLoadingFastCashPayment,
    required ValueChanged<bool> setLoadingFastCreditCardPayment,
    required ValueChanged<bool> setLoadingFastOnAccountPayment,
    required Future<void> Function(
      Future<dynamic> Function() paymentFunction,
      VoidCallback setLoadingState,
      VoidCallback clearLoadingState,
    ) handleFastPayment,
    required Future<dynamic> Function(int?, String, int?) addFullPaymentCash,
    required Future<dynamic> Function(int?, String, int?)
        addFullPaymentCreditCard,
    required Future<dynamic> Function(int?, String, int?)
        addFullPaymentOnCustomerAccount,
    required Future<dynamic> Function(dynamic, String) printPreReceipt,
    required Future<void> Function(dynamic, BuildContext) printInvoiceReceipt,
    required Future<int> Function(int?) printToKitchen,
    required Future<int> Function(int, int, BuildContext) updateOrderStatus,
    required Future<dynamic> Function(int) printToQuot,
    required Future<bool> Function() login,
    required Future<List?> Function() getAllSurchargesByBranch,
    required void Function(String, BuildContext) showError,
    required void Function(BuildContext, String) showErrorSnackBar,
    required void Function(BuildContext, String) showAlert,
    required void Function(
            {required BuildContext context,
            required List surcharges,
            required void Function(Map<String, dynamic>) onItemTap,
            required List selectedSurcharges})
        showSelectSurchargeDialog,
    required void Function(
            {BuildContext? context,
            required VoidCallback onTap,
            TextEditingController? txtPassword,
            bool? isLogging,
            TextEditingController? txtReason})
        showSignInDialog,
    required void Function(BuildContext, Map<String, dynamic>,
            {required dynamic appType})
        showProductInfoDialog,
    required void Function(BuildContext,
            {required VoidCallback onOk,
            required Future<void> Function(Map) onPromotionTapped})
        showPromotionsDialog,
    // Optional: modifier drag & drop (when drag_and_drop_product is enabled)
    Future<void> Function(OrderLine orderLine, Map<String, dynamic> modifier)?
        onAddModifier,
  }) {
    return ReusableOrderLineComponent(
      splitLists: typedSplitLists,
      posOrderLines: posOrderLines,
      totalOrder: totalOrder,
      subTotal: subTotal,
      totalTax: totalTax,
      paymentVisible: paymentVisible,
      isOnlyOrderlineMode: isOnlyOrderlineMode,
      orderLinesScrollController: orderLinesScrollController,
      orderLineGlobalKey: orderLineGlobalKey,
      isMobile: true,
      getHeight: getHeight,
      showModifiersWithPrice: showModifiersWithPrice,
      txtKeyboardInput: txtKeyboardInput,
      txtBarcode: txtBarcode,
      selectedSurcharges: selectedSurcharges,
      selectedAppType: selectedAppType,
      isDarkMode: isDarkMode,
      currentCurrencyKey: currentCurrencyKey,
      // Callbacks
      onRemoveOrderLine: (orderLine, reason) =>
          handleRemoveOrderLine(orderLine, reason),
      onShowItemBottomSheet: (orderLine) => showItemBottomSheet(orderLine),
      onCalculateTotals: () => calculateTotalAndSubTotal(),
      onRecallOrder: () {
        Future.delayed(Duration.zero, () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => OrdersPage()),
          );
        });
      },
      onSplitOrder: () {
        if (posOrderLines.isNotEmpty) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => SplitOrdersPage()),
          ).then((value) {
            setState();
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
      onHoldOrder: () async {
        final result = await orderRepository.updateOrderStatus(orderId, 17);
        if (result['isSuccessful'] == true) {
          final message = result['message'] ?? 'Order held successfully';
          showAlert(context, message);
        } else {
          final errorMsg =
              result['message'] ?? 'Something went wrong, please try again';
          showErrorSnackBar(context, errorMsg);
        }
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
              bool? isSuccessful = await orderRepository.addSurcharge(
                orderId: orderId,
                surchargeId: value["surchargeId"],
                surchargeAmount: value["amount"],
                customerSplit: "Guest $selectedGuestIndex",
              );
              if (isSuccessful == true) {
                selectedSurcharges.add(value);
                setState();
              } else {
                showError("Failed to add surcharge", context);
              }
            },
            selectedSurcharges: selectedSurcharges,
          );
        }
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
        Map? item = posItems.firstWhere(
          (element) => element["barcode"] == barcode?.trim(),
          orElse: () => null,
        );
        if (item != null) {
          showProductInfoDialog(
            context,
            Map<String, dynamic>.from(item),
            appType: selectedAppType,
          );
        } else {
          showErrorSnackBar(
              context, 'Item not found. Please scan or enter a valid barcode.');
        }
      },
      // Pay/Print buttons (mobile doesn't have customer selection before payment)
      onPay: () async {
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

          setState();
        }
      },
      onPrintPreReceipt: () async {
        try {
          final validOrderId = orderId ?? nullId;
          if (validOrderId == nullId) {
            showError(
                Locales.string(
                        context, "invalid_order_id_for_printing_receipt") ??
                    "Invalid order ID for printing receipt",
                context);
            return;
          }

          final pdfResult = await printPreReceipt(validOrderId, "pre receipt");
          if (pdfResult != null && pdfResult.toString().isNotEmpty) {
            await printInvoiceReceipt(pdfResult, context);
          } else {
            showError(
                Locales.string(context, "failed_to_generate_receipt_data") ??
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
            setState();
          }
        }
      },
      onQuote: () async {
        int status = await updateOrderStatus(orderId ?? 0, 14, context);
        if (status == 200) {
          try {
            final validOrderId = orderId;
            if (validOrderId != null) {
              final pdfResult = await printToQuot(validOrderId);
              if (pdfResult != null && pdfResult.toString().isNotEmpty) {
                await printInvoiceReceipt(pdfResult, context);
                showAlert(context, "Done!");
              } else {
                showAlert(context, "Done!");
                showErrorSnackBar(context, "Failed to generate quote data");
              }
            } else {
              showAlert(context, "Done!");
            }
          } catch (e) {
            showAlert(context, "Done!");
            showErrorSnackBar(context, 'Error printing quote: ${e.toString()}');
            debugPrint("Print quote error: $e");
          }
        } else {
          showErrorSnackBar(context, "something_went_wrong_please_try_again");
        }
      },
      // Select Product dependencies
      selQuantity: selQuantity,
      onSelectProduct: (item, {fromDrag = false}) {
        settleOrderLine(Product.fromJson(item), fromDrag: fromDrag);
      },
      // Backend commit callbacks
      onUpdateQuantity: (orderLine, newQty) async {
        int status = await orderRepository.updateOrderLineQuantity(
            orderLine.orderLineId, newQty.truncate());
        if (status == 200) {
          showAlert(context, "Successfully updated");
        } else {
          showErrorSnackBar(context, "something_went_wrong_please_try_again");
        }
      },
      onUpdatePrice: (orderLine, newPrice) async {
        int status = await orderRepository.updateOrderLinePrice(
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
        await orderRepository.removeModifier(modifierId, orderLineId);
      },
      onAddModifier: onAddModifier,
      // Fast payment buttons
      isLoadingFastCashPayment: isLoadingFastCashPayment,
      isLoadingFastCreditCardPayment: isLoadingFastCreditCardPayment,
      isLoadingFastOnAccountPayment: isLoadingFastOnAccountPayment,
      onFastCashPayment: () async {
        if (!isLoadingFastCashPayment) {
          await handleFastPayment(
            () => addFullPaymentCash(orderId, tipPercentage, cashTrayId),
            () => setLoadingFastCashPayment(true),
            () => setLoadingFastCashPayment(false),
          );
        }
      },
      onFastCreditCardPayment: () async {
        if (!isLoadingFastCreditCardPayment) {
          await handleFastPayment(
            () => addFullPaymentCreditCard(orderId, tipPercentage, cashTrayId),
            () => setLoadingFastCreditCardPayment(true),
            () => setLoadingFastCreditCardPayment(false),
          );
        }
      },
      onFastOnAccountPayment: () async {
        if (!isLoadingFastOnAccountPayment) {
          await handleFastPayment(
            () => addFullPaymentOnCustomerAccount(
                orderId, tipPercentage, cashTrayId),
            () => setLoadingFastOnAccountPayment(true),
            () => setLoadingFastOnAccountPayment(false),
          );
        }
      },
    );
  }
}
