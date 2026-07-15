// ignore_for_file: use_build_context_synchronously
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:dio/dio.dart';
import '../../models/order_line.dart';
import '../../models/item.dart';
import '../../repositories/orders/order_repository.dart';
import '../../services/log_service.dart';
import '../../services/order/order_calculator_service.dart';
import '../../services/order/quantity_update_manager.dart';
import '../../global/global_functions.dart';
import '../../constants.dart';
import '../../utils/print_to_kitchen_helpers.dart';
import '../../widgets/components/product_info_dialog.dart';
import '../../pages/orders/orders.dart';
import '../../pages/orders/split_order.dart';
import 'pos_order_state_notifier.dart';
import 'orderline_ui_providers.dart';

/// Controller that combines order state management + business logic
///
/// This replaces the need for ~20 callbacks by providing a single controller
/// that handles both state updates and business operations.
///
/// Architecture:
/// - Uses PosOrderStateNotifier for state management (delegates state operations)
/// - Contains all business logic methods (payments, printing, order operations)
/// - UI providers (orderline_ui_providers.dart) remain separate for component-scoped UI state
///
/// Note: This is a service class, not a StateNotifier. It uses PosOrderStateNotifier for state.
class OrderLineController {
  final OrderRepository _orderRepository;
  final Ref _ref;
  final QuantityUpdateManager _quantityManager = QuantityUpdateManager();

  OrderLineController(this._orderRepository, this._ref);

  // ============================================
  // State Management Methods (delegate to notifier)
  // ============================================

  /// Get the state notifier for direct state operations
  PosOrderStateNotifier get _stateNotifier {
    return _ref.read(posOrderStateNotifierProvider.notifier);
  }

  /// Get current state
  PosOrderStateData get _currentState {
    return _ref.read(posOrderStateNotifierProvider);
  }

  // ============================================
  // Order Line Operations
  // ============================================

  /// Remove an order line from the order
  /// For pending lines (orderLineId starting with 'pending-'), only removes from state (no API).
  /// Prompts user for deletion confirmation and optionally prints deletion report.
  Future<void> removeOrderLine({
    required BuildContext context,
    required OrderLine orderLine,
    required String reason,
  }) async {
    final isPending =
        orderLine.orderLineId == null ||
        orderLine.orderLineId!.isEmpty ||
        orderLine.orderLineId!.startsWith('pending-');

    if (isPending) {
      _stateNotifier.removeOrderLineFromAll(orderLine);
      await _recalculateTotals(context);
      final selectedOrderLine = _ref.read(selectedOrderLineProvider);
      if (selectedOrderLine?.orderLineId == orderLine.orderLineId) {
        _ref.read(selectedOrderLineProvider.notifier).state = null;
      }
      return;
    }

    // Show deletion confirmation dialog with print report option
    if (!context.mounted) return;
    
    final confirmResult = await showDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext ctx) {
        return AlertDialog(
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
                StatefulBuilder(
                  builder: (ctx, setState) {
                    bool printReport = false;
                    return CheckboxListTile(
                      title: const Text('Print Deletion Report'),
                      subtitle: const Text('Generate audit report for deletion'),
                      value: printReport,
                      onChanged: (value) {
                        setState(() {
                          printReport = value ?? false;
                        });
                      },
                      contentPadding: EdgeInsets.zero,
                    );
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, {'confirmed': false, 'printReport': false}),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                // Re-read for print state
                final printReportCheckbox = context.findAncestorStateOfType<State>();
                Navigator.pop(ctx, {'confirmed': true, 'printReport': false});
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    ) ?? {'confirmed': false, 'printReport': false};

    if (confirmResult['confirmed'] != true) {
      return;
    }

    final printReport = confirmResult['printReport'] ?? false;

    try {
      final result = await _orderRepository.removeOrderLineWithReport(
        orderLineId: orderLine.orderLineId,
        reason: reason,
        printDeletionReport: printReport,
      );

      if (result['isSuccessful'] == true) {
        _stateNotifier.removeOrderLineFromAll(orderLine);
        await _recalculateTotals(context);
        final selectedOrderLine = _ref.read(selectedOrderLineProvider);
        if (selectedOrderLine?.orderLineId == orderLine.orderLineId) {
          _ref.read(selectedOrderLineProvider.notifier).state = null;
        }
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                Locales.string(context, 'order_line_removed_successfully'),
              ),
              backgroundColor: kGreenColor,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      } else {
        final errorMsg = result['message'] ?? 'Failed to remove order line';
        // "Order Line not found" means the line no longer exists on the
        // server (already removed, or never persisted). Reconcile the local
        // state by dropping it instead of leaving a phantom line in the UI.
        if (errorMsg.toString().toLowerCase().contains('not found')) {
          _stateNotifier.removeOrderLineFromAll(orderLine);
          await _recalculateTotals(context);
          final selectedOrderLine = _ref.read(selectedOrderLineProvider);
          if (selectedOrderLine?.orderLineId == orderLine.orderLineId) {
            _ref.read(selectedOrderLineProvider.notifier).state = null;
          }
          await LogService().log(
              'WARN', 'Order line already gone server-side, removed locally',
              stackTrace: 'OrderLineId: ${orderLine.orderLineId}');
          return;
        }
        await LogService().log('ERROR', 'Remove order line failed: $errorMsg',
            stackTrace:
                'OrderLineId: ${orderLine.orderLineId}, Reason: $reason');
        if (context.mounted) {
          showErrorSnackBar(context, errorMsg);
        }
      }
    } catch (e, stackTrace) {
      await LogService().log(
          'ERROR', 'Error removing order line: ${e.toString()}',
          stackTrace: stackTrace.toString());
      if (context.mounted) {
        showErrorSnackBar(
            context, 'Error removing order line: ${e.toString()}');
      }
    }
  }

  /// Update order line quantity with optimistic UI and debouncing
  ///
  /// This method immediately updates the UI (optimistic update) and then
  /// debounces the API call to prevent excessive requests.
  Future<void> updateOrderLineQuantity({
    required BuildContext context,
    required OrderLine orderLine,
    required double newQuantity,
    bool optimisticUpdate = true,
  }) async {
    // Store original quantity for rollback on error
    final originalQuantity = orderLine.quantity;

    // Optimistic UI update (immediate feedback)
    if (optimisticUpdate) {
      orderLine.quantity = newQuantity;
      _stateNotifier.updateOrderLineInAll(orderLine);
      await _recalculateTotals(context);
    }

    try {
      // Validate orderLineId
      if (orderLine.orderLineId == null || orderLine.orderLineId!.isEmpty) {
        if (context.mounted) {
          showErrorSnackBar(context, "Invalid order line ID");
        }
        return;
      }

      // Use quantity manager for debouncing and cancellation
      _quantityManager.updateQuantity(
        orderLineId: orderLine.orderLineId!,
        newQuantity: newQuantity,
        onUpdate: (quantity, cancelToken) async {
          final status = await _orderRepository.updateOrderLineQuantity(
            orderLine.orderLineId!,
            quantity.truncate(),
            cancelToken: cancelToken,
          );

          if (status == 200) {
            // Confirm the update (already done optimistically)
            if (context.mounted) {
              // Silent success - no alert to avoid spam
            }
            return status;
          } else {
            // Rollback on error
            if (optimisticUpdate) {
              orderLine.quantity = originalQuantity;
              _stateNotifier.updateOrderLineInAll(orderLine);
              await _recalculateTotals(context);
            }
            if (context.mounted) {
              showErrorSnackBar(
                  context, "something_went_wrong_please_try_again");
            }
            return status;
          }
        },
      );
    } catch (e) {
      // Handle cancellation gracefully (don't show error for cancelled requests)
      if (e is DioException && e.type == DioExceptionType.cancel) {
        return;
      }

      // Rollback on error
      if (optimisticUpdate) {
        orderLine.quantity = originalQuantity;
        _stateNotifier.updateOrderLineInAll(orderLine);
        await _recalculateTotals(context);
      }

      await LogService()
          .log('ERROR', 'Error updating quantity: ${e.toString()}');
      if (context.mounted) {
        showErrorSnackBar(context, "something_went_wrong_please_try_again");
      }
    }
  }

  /// Cancel any pending quantity update for an order line
  void cancelQuantityUpdate(String orderLineId) {
    _quantityManager.cancelUpdate(orderLineId);
  }

  /// Dispose the quantity manager (call when controller is disposed)
  void dispose() {
    _quantityManager.dispose();
  }

  /// Update order line price
  Future<void> updateOrderLinePrice({
    required BuildContext context,
    required OrderLine orderLine,
    required double newPrice,
  }) async {
    try {
      final status = await _orderRepository.updateOrderLinePrice(
        orderLineId: orderLine.orderLineId,
        reason: "Update price",
        price: newPrice,
        productName: orderLine.name!,
        quantity: orderLine.quantity!,
      );

      if (status == 200) {
        // Update the order line price directly (OrderLine is mutable)
        orderLine.price = newPrice;

        // Update state via notifier's helper method
        _stateNotifier.updateOrderLineInAll(orderLine);

        // Recalculate totals
        await _recalculateTotals(context);

        if (context.mounted) {
          showAlert(context, "Successfully updated");
        }
      } else {
        if (context.mounted) {
          showErrorSnackBar(context, "something_went_wrong_please_try_again");
        }
      }
    } catch (e) {
      await LogService().log('ERROR', 'Error updating price: ${e.toString()}');
      if (context.mounted) {
        showErrorSnackBar(context, "something_went_wrong_please_try_again");
      }
    }
  }

  /// Remove a modifier from an order line
  Future<void> removeModifier({
    required BuildContext context,
    required String modifierId,
    required String orderLineId,
  }) async {
    try {
      await _orderRepository.removeModifier(modifierId, orderLineId);

      // Recalculate totals after modifier removal
      await _recalculateTotals(context);
    } catch (e) {
      await LogService()
          .log('ERROR', 'Error removing modifier: ${e.toString()}');
      if (context.mounted) {
        showErrorSnackBar(context, "Failed to remove modifier");
      }
    }
  }

  // ============================================
  // Payment Operations
  // ============================================

  /// Handle fast cash payment
  Future<void> handleFastCashPayment({
    required BuildContext context,
    required int? orderId,
    required String tipPercentage,
    required int? cashTrayId,
    required Future<dynamic> Function(int?, String, int?) addFullPaymentCash,
    required Future<void> Function({bool shouldPrint}) settlePayment,
  }) async {
    _stateNotifier.setLoadingFastCashPayment(true);

    try {
      final body = await addFullPaymentCash(orderId, tipPercentage, cashTrayId)
          .catchError((err) async {
        await LogService().log('ERROR',
            'Fast cash payment error: ${err.message ?? err.toString()}');
        _stateNotifier.setLoadingFastCashPayment(false);
        if (context.mounted) {
          showError(err?.message ?? err.toString(), context);
        }
        return null;
      });

      _stateNotifier.setLoadingFastCashPayment(false);

      if (body == null) return;

      // Check if payment was successful
      final isSuccessful = body is Map
          ? (body["isSuccessful"] == true ||
              body["isSuccessful"] == "true" ||
              body["isSuccessful"] == 1)
          : body is int && (body == 200 || (body >= 200 && body < 300));

      if (isSuccessful) {
        // Settle payment with printing
        await settlePayment(shouldPrint: true);
      } else {
        final message = body is Map
            ? (body["message"]?.toString() ?? "Payment failed")
            : "Payment failed";
        if (context.mounted) {
          showError(message, context);
        }
      }
    } catch (e, stackTrace) {
      await LogService().log(
          'ERROR', 'Error in fast cash payment: ${e.toString()}',
          stackTrace: stackTrace.toString());
      _stateNotifier.setLoadingFastCashPayment(false);
      if (context.mounted) {
        showError(e.toString(), context);
      }
    }
  }

  /// Handle fast credit card payment
  Future<void> handleFastCreditCardPayment({
    required BuildContext context,
    required int? orderId,
    required String tipPercentage,
    required int? cashTrayId,
    required Future<dynamic> Function(int?, String, int?)
        addFullPaymentCreditCard,
    required Future<void> Function({bool shouldPrint}) settlePayment,
  }) async {
    _stateNotifier.setLoadingFastCreditCardPayment(true);

    try {
      final body =
          await addFullPaymentCreditCard(orderId, tipPercentage, cashTrayId)
              .catchError((err) async {
        await LogService().log('ERROR',
            'Fast credit card payment error: ${err.message ?? err.toString()}');
        _stateNotifier.setLoadingFastCreditCardPayment(false);
        if (context.mounted) {
          showError(err?.message ?? err.toString(), context);
        }
        return null;
      });

      _stateNotifier.setLoadingFastCreditCardPayment(false);

      if (body == null) return;

      final isSuccessful = body is Map
          ? (body["isSuccessful"] == true ||
              body["isSuccessful"] == "true" ||
              body["isSuccessful"] == 1)
          : body is int && (body == 200 || (body >= 200 && body < 300));

      if (isSuccessful) {
        await settlePayment(shouldPrint: true);
      } else {
        final message = body is Map
            ? (body["message"]?.toString() ?? "Payment failed")
            : "Payment failed";
        if (context.mounted) {
          showError(message, context);
        }
      }
    } catch (e, stackTrace) {
      await LogService().log(
          'ERROR', 'Error in fast credit card payment: ${e.toString()}',
          stackTrace: stackTrace.toString());
      _stateNotifier.setLoadingFastCreditCardPayment(false);
      if (context.mounted) {
        showError(e.toString(), context);
      }
    }
  }

  /// Handle fast on-account payment
  Future<void> handleFastOnAccountPayment({
    required BuildContext context,
    required int? orderId,
    required String tipPercentage,
    required int? cashTrayId,
    required Future<dynamic> Function(int?, String, int?)
        addFullPaymentOnCustomerAccount,
    required Future<void> Function({bool shouldPrint}) settlePayment,
  }) async {
    _stateNotifier.setLoadingFastOnAccountPayment(true);

    try {
      final body = await addFullPaymentOnCustomerAccount(
              orderId, tipPercentage, cashTrayId)
          .catchError((err) async {
        await LogService().log('ERROR',
            'Fast on-account payment error: ${err.message ?? err.toString()}');
        _stateNotifier.setLoadingFastOnAccountPayment(false);
        if (context.mounted) {
          showError(err?.message ?? err.toString(), context);
        }
        return null;
      });

      _stateNotifier.setLoadingFastOnAccountPayment(false);

      if (body == null) return;

      final isSuccessful = body is Map
          ? (body["isSuccessful"] == true ||
              body["isSuccessful"] == "true" ||
              body["isSuccessful"] == 1)
          : body is int && (body == 200 || (body >= 200 && body < 300));

      if (isSuccessful) {
        await settlePayment(shouldPrint: true);
      } else {
        final message = body is Map
            ? (body["message"]?.toString() ?? "Payment failed")
            : "Payment failed";
        if (context.mounted) {
          showError(message, context);
        }
      }
    } catch (e, stackTrace) {
      await LogService().log(
          'ERROR', 'Error in fast on-account payment: ${e.toString()}',
          stackTrace: stackTrace.toString());
      _stateNotifier.setLoadingFastOnAccountPayment(false);
      if (context.mounted) {
        showError(e.toString(), context);
      }
    }
  }

  /// Toggle payment panel visibility
  void togglePaymentVisible() {
    final currentState = _currentState;
    _stateNotifier.setPaymentVisible(!currentState.paymentVisible);
  }

  // ============================================
  // Print Operations
  // ============================================

  /// Print pre-receipt
  Future<void> printPreReceipt({
    required BuildContext context,
    required int? orderId,
    required Future<dynamic> Function(int, String) printPreReceiptFunc,
    required Future<void> Function(dynamic, BuildContext) printInvoiceReceipt,
  }) async {
    try {
      final validOrderId = orderId ?? nullId;
      if (validOrderId == nullId) {
        showError(
            Locales.string(context, "invalid_order_id_for_printing_receipt") ??
                "Invalid order ID for printing receipt",
            context);
        return;
      }

      final pdfResult = await printPreReceiptFunc(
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
  }

  /// Print to kitchen
  Future<void> printToKitchen({
    required BuildContext context,
    required int? orderId,
    required Future<int> Function(int?) printToKitchenFunc,
  }) async {
    if (orderId != null) {
      if (!await ensureProceedWithPrintToKitchen(
            context,
            () => _ref.read(posOrderStateNotifierProvider),
          ))
        return;
      int status = await printToKitchenFunc(orderId).catchError((err) async {
        await LogService().log('ERROR',
            'Failed to print to kitchen: ${err.message ?? err.toString()}');
        if (context.mounted) {
          showError(err?.message ?? err.toString(), context);
        }
        return 0;
      });

      if (status == 200) {
        // Mark all order lines as printed via notifier's helper method
        _stateNotifier.markAllOrderLinesPrintedToKitchen();
      }
    }
  }

  /// Create quote
  Future<void> createQuote({
    required BuildContext context,
    required int? orderId,
    required Future<int> Function(int, int, BuildContext) updateOrderStatus,
    required Future<dynamic> Function(int) printToQuot,
    required Future<void> Function(dynamic, BuildContext) printInvoiceReceipt,
  }) async {
    int status = await updateOrderStatus(orderId ?? 0, 14, context);
    if (status == 200) {
      try {
        final validOrderId = orderId ?? nullId;
        if (validOrderId != nullId) {
          final pdfResult = await printToQuot(validOrderId is int
              ? validOrderId
              : int.tryParse(validOrderId.toString()) ?? 0);
          if (pdfResult != null && pdfResult.toString().isNotEmpty) {
            await printInvoiceReceipt(pdfResult, context);
            if (context.mounted) {
              showAlert(context, "Done!");
            }
          } else {
            if (context.mounted) {
              showAlert(context, "Done!");
              showErrorSnackBar(context, "Failed to generate quote data");
            }
          }
        } else {
          if (context.mounted) {
            showAlert(context, "Done!");
          }
        }
      } catch (e) {
        if (context.mounted) {
          showAlert(context, "Done!");
          showErrorSnackBar(context, 'Error printing quote: ${e.toString()}');
        }
        debugPrint("Print quote error: $e");
      }
    } else {
      if (context.mounted) {
        showErrorSnackBar(context, "something_went_wrong_please_try_again");
      }
    }
  }

  // ============================================
  // Surcharge Operations
  // ============================================

  /// Add a surcharge to the order
  Future<void> addSurcharge({
    required BuildContext context,
    required int? orderId,
    required int selectedGuestIndex,
    required Future<List?> Function() getAllSurchargesByBranch,
    required void Function(
            {required BuildContext context,
            required List surcharges,
            required void Function(Map<String, dynamic>) onItemTap,
            required List selectedSurcharges})
        showSelectSurchargeDialog,
    required void Function(String, BuildContext) showError,
  }) async {
    List? surcharges =
        await getAllSurchargesByBranch().catchError((error) async {
      await LogService().log('ERROR',
          'Failed to get surcharges: ${error.message ?? error.toString()}');
      if (context.mounted) {
        showError(error.message, context);
      }
      return null;
    });

    if (surcharges != null && context.mounted) {
      final currentState = _currentState;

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
            _stateNotifier.addSurcharge(value);
            // Recalculate totals
            await _recalculateTotals(context);
          } else {
            if (context.mounted) {
              showError("Failed to add surcharge", context);
            }
          }
        },
        selectedSurcharges: currentState.selectedSurcharges,
      );
    }
  }

  // ============================================
  // Navigation Operations
  // ============================================

  /// Navigate to recall order screen
  void recallOrder(BuildContext context) {
    Future.delayed(Duration.zero, () {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => OrdersPage()),
      );
    });
  }

  /// Navigate to split order screen
  void splitOrder(BuildContext context) {
    final currentState = _currentState;

    if (currentState.posOrderLines.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => SplitOrdersPage()),
      );
    } else {
      showError(
        "Please select at least 2 items and modifiers",
        context,
      );
    }
  }

  /// Hold the order
  Future<void> holdOrder({
    required BuildContext context,
    required int? orderId,
  }) async {
    final result = await _orderRepository.updateOrderStatus(orderId ?? 0, 17);
    if (result['isSuccessful'] == true) {
      if (context.mounted) {
        final message = result['message'] ?? 'Order held successfully';
        showAlert(context, message);
      }
    } else {
      if (context.mounted) {
        final errorMsg =
            result['message'] ?? 'Something went wrong, please try again';
        showErrorSnackBar(context, errorMsg);
      }
    }
  }

  // ============================================
  // Barcode Operations
  // ============================================

  /// Handle barcode scan
  Future<void> handleBarcodeScan({
    required BuildContext context,
    required String barcode,
    required List posItems,
    required Future<void> Function(Product) settleOrderLine,
    required void Function(String, BuildContext) showError,
  }) async {
    if (barcode.isEmpty) return;

    Map? item = posItems.firstWhere(
      (element) => element["barcode"] == barcode.trim(),
      orElse: () => null,
    );

    if (item != null) {
      await settleOrderLine(Product.fromJson(item));
    } else {
      if (context.mounted) {
        showError("Item not found", context);
      }
    }
  }

  /// Show product info for barcode
  Future<void> showBarcodeInfo({
    required BuildContext context,
    required String barcode,
    required List posItems,
    required dynamic selectedAppType,
  }) async {
    Map? item = posItems.firstWhere(
      (element) => element["barcode"] == barcode.trim(),
      orElse: () => null,
    );

    if (item != null && context.mounted) {
      showProductInfoDialog(
        context,
        Map<String, dynamic>.from(item),
        appType: selectedAppType,
      );
    } else {
      if (context.mounted) {
        showErrorSnackBar(
            context, 'Item not found. Please scan or enter a valid barcode.');
      }
    }
  }

  // ============================================
  // Helper Methods
  // ============================================

  /// Recalculate order totals
  Future<void> _recalculateTotals(BuildContext context) async {
    final currentState = _currentState;

    // Get discount from state
    final discount = currentState.discount;

    // Calculate totals using OrderCalculatorService
    final calculationResult = OrderCalculatorService.calculateOrderTotalsSimple(
      orderLines: currentState.posOrderLines,
      discount: discount,
    );

    // Update state with calculated totals
    _stateNotifier.updateTotals(
      calculationResult.subTotal,
      calculationResult.totalTax,
      calculationResult.totalOrder,
    );
  }

  /// Calculate and update totals (public method)
  Future<void> calculateTotals(BuildContext context) async {
    await _recalculateTotals(context);
  }
}

/// Provider for OrderLineController (service, not state)
final orderLineControllerProvider = Provider<OrderLineController>((ref) {
  return OrderLineController(OrderRepository(), ref);
});
