// Logic: check-in/out, navigation, printing, etc.

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';

import '../../../constants.dart';
import '../../../global/global_functions.dart';
import '../../../global/global_vars.dart';
import '../../../pages/orders/new_order.dart';
import '../../../pages/orders/new_order_mobile.dart';
import '../../../repositories/tables_repository.dart';
import '../../../services/api_services.dart';
import '../../orders/split_order.dart';

/// Open mobile/cart or desktop screen based on flags, with optional [order].
void openOrderPage(BuildContext context, Map tablePosition,
    {Map? order, bool payFromDineIn = false}) {
  final isCartMode =
      getLocalAdministrationByName(orderUsingCartKey)?['administrationValue'] ==
          'true';
  final isMobileOrCart = isMobileView || isCartMode;

  final route = CupertinoPageRoute(
    builder: (_) => isMobileOrCart
        ? NewOrderMobileScreen(
            position: tablePosition, order: order, payFromDineIn: payFromDineIn)
        : NewOrderScreen(
            position: tablePosition,
            order: order,
            payFromDineIn: payFromDineIn),
  );

  Navigator.push(context, route).then((_) {});
}

/// Check out a table (make it available again) using the legacy 3-step flow.
///
/// [popContext] — set to `true` (default) when called while a dialog is open
/// so it gets dismissed. Pass `false` when called from a `.then()` callback
/// after a Navigator.push returns.
Future<void> makeTableAvailableFunction(
  BuildContext context,
  Map tablePosition,
  List tablePositions,
  List allPositions, {
  bool popContext = true,
}) async {
  if (popContext) Navigator.pop(context);
  final tableId = tablePosition['positionId'] ?? tablePosition['position_id'];
  final empId = signedUser != null ? signedUser!.employeeId : nullId;

  await payTable(tableId, branchId, empId).catchError((e) {
    debugPrint('payTable error: $e');
    return null;
  });

  final result = await checkOutTable(tableId, branchId, empId).catchError((e) {
    debugPrint('checkOutTable error: $e');
    return null;
  });

  final checkOutSucceeded = result?['isSuccessful'] ?? false;

  if (checkOutSucceeded) {
    await setTableAvailable(tableId, context).catchError((e) {
      debugPrint('setTableAvailable error: $e');
      return null;
    });
  } else {
    final msg = result?['message']?.toString() ?? '';
    if (msg.isNotEmpty) debugPrint('checkOutTable: $msg');
  }

  final newItem = tablePositions.firstWhere(
    (e) =>
        (e['positionId'] ?? e['position_id']) ==
        (tablePosition['positionId'] ?? tablePosition['position_id']),
    orElse: () => null,
  );
  if (newItem != null) {
    final tableIdx = tablePositions.indexOf(newItem);
    final allIdx = allPositions.indexOf(newItem);
    final posIdx = positions.indexOf(newItem);
    if (tableIdx != -1) tablePositions[tableIdx]['positionEntry'] = null;
    if (allIdx != -1) allPositions[allIdx]['positionEntry'] = null;
    if (posIdx != -1) positions[posIdx]['positionEntry'] = null;
    tablePosition['positionEntry'] = null;
  }
}

/// Mark a table as Paid after a dine-in payment — without checking it out.
Future<void> markTablePaidFunction(
  BuildContext context,
  Map tablePosition,
  List tablePositions,
  List allPositions,
) async {
  final tableId = tablePosition['positionId'] ?? tablePosition['position_id'];
  final empId = signedUser != null ? signedUser!.employeeId : nullId;

  await payTable(tableId, branchId, empId).catchError((e) {
    debugPrint('payTable error: $e');
    return null;
  });

  void setPaid(Map? item) {
    final entry = item?['positionEntry'];
    if (entry is Map) {
      entry['reservation_status'] = ReservationStatus.Payed.value;
    }
  }

  final newItem = tablePositions.firstWhere(
    (e) =>
        (e['positionId'] ?? e['position_id']) ==
        (tablePosition['positionId'] ?? tablePosition['position_id']),
    orElse: () => null,
  );
  if (newItem != null) {
    final tableIdx = tablePositions.indexOf(newItem);
    final allIdx = allPositions.indexOf(newItem);
    final posIdx = positions.indexOf(newItem);
    if (tableIdx != -1) setPaid(tablePositions[tableIdx]);
    if (allIdx != -1) setPaid(allPositions[allIdx]);
    if (posIdx != -1) setPaid(positions[posIdx]);
  }
  setPaid(tablePosition);
}

/// Check in a table (mark it busy). Returns `true` on success, `false` on failure.
Future<bool> makeTableBusyFunction(
  BuildContext context,
  Map tablePosition,
  List tablePositions,
  List allPositions,
) async {
  final tableId = tablePosition['positionId'] ?? tablePosition['position_id'];
  final result = await checkInTable(
    tableId,
    branchId,
    signedUser != null ? signedUser!.employeeId : nullId,
  ).catchError((e) {
    showError(e.toString(), context);
    return null;
  });

  if (result?['isSuccessful'] ?? false) {
    final guests = numberOfGuests > 0 ? numberOfGuests : 1;
    await setTableBusy(tableId, guests, context).catchError((e) {
      debugPrint('setTableBusy error: $e');
      return null;
    });

    final newItem = tablePositions.firstWhere(
      (e) =>
          (e['positionId'] ?? e['position_id']) ==
          (tablePosition['positionId'] ?? tablePosition['position_id']),
      orElse: () => null,
    );
    if (newItem != null) {
      final tableIdx = tablePositions.indexOf(newItem);
      final allIdx = allPositions.indexOf(newItem);
      final posIdx = positions.indexOf(newItem);
      final positionEntry = result?['data'];
      if (tableIdx != -1) tablePositions[tableIdx]['positionEntry'] = positionEntry;
      if (allIdx != -1) allPositions[allIdx]['positionEntry'] = positionEntry;
      if (posIdx != -1) positions[posIdx]['positionEntry'] = positionEntry;
    }
    return true;
  } else {
    showError(result?['message'] ?? '', context);
    return false;
  }
}

/// Original "straight" flow: check in then open order screen.
Future<void> checkInTableStrait(
  BuildContext context,
  Map tablePosition,
  List tablePositions,
  List allPositions, {
  VoidCallback? onStateChanged,
}) async {
  showLoadingProgress(context);
  final tableId = tablePosition['positionId'] ?? tablePosition['position_id'];

  final result = await checkInTable(
    tableId,
    branchId,
    signedUser != null ? signedUser!.employeeId : nullId,
  ).catchError((e) {
    showError(e.toString(), context);
    return null;
  });

  final success = result?['isSuccessful'] ?? false;

  if (success) {
    final guests = numberOfGuests > 0 ? numberOfGuests : 1;
    await setTableBusy(tableId, guests, context).catchError((e) {
      debugPrint('setTableBusy error: $e');
      return null;
    });

    final newItem = tablePositions.firstWhere(
      (e) =>
          (e['positionId'] ?? e['position_id']) ==
          (tablePosition['positionId'] ?? tablePosition['position_id']),
      orElse: () => null,
    );
    if (newItem != null) {
      final tableIdx = tablePositions.indexOf(newItem);
      final allIdx = allPositions.indexOf(newItem);
      final posIdx = positions.indexOf(newItem);
      final positionEntry = result?['data'];
      if (tableIdx != -1) tablePositions[tableIdx]['positionEntry'] = positionEntry;
      if (allIdx != -1) allPositions[allIdx]['positionEntry'] = positionEntry;
      if (posIdx != -1) positions[posIdx]['positionEntry'] = positionEntry;
    }
  } else {
    showError(result?['message'] ?? '', context);
  }

  Navigator.pop(context);
  if (!success) return;

  onStateChanged?.call();

  Navigator.push(context, MaterialPageRoute(builder: (_) {
    final isCart =
        getLocalAdministrationByName(orderUsingCartKey)?['administrationValue'] ==
            'true';
    if (isMobileView || isCart) {
      return NewOrderMobileScreen(position: tablePosition);
    } else {
      return NewOrderScreen(position: tablePosition);
    }
  })).then((value) async {
    if (value == true) {
      await makeTableAvailableFunction(
          context, tablePosition, tablePositions, allPositions,
          popContext: false);
    }
    onStateChanged?.call();
  });
}

/// Free a table using the new unified FreeTable endpoint.
///
/// Correctly handles normal tables, merged master tables, and merged source
/// tables in a single API call. Falls back to the legacy 3-step flow on error.
Future<void> freeTableNew(
  BuildContext context,
  Map tablePosition,
  List tablePositions,
  List allPositions, {
  bool popContext = true,
}) async {
  if (popContext) Navigator.pop(context);

  final positionId =
      (tablePosition['positionId'] ?? tablePosition['position_id'] ?? '')
          .toString();
  final empId = signedUser?.employeeId ?? nullId;

  final result = await TablesRepository()
      .freeTable(positionId: positionId, employeeId: empId)
      .catchError((e) {
    debugPrint('freeTable error: $e');
    return TableOperationResult.failure(e.toString());
  });

  if (!result.isSuccessful) {
    // 409 = already free — treat as success (idempotent).
    if (result.statusCode == 409) {
      debugPrint('freeTable: table already free (409), treating as success');
    } else {
      debugPrint('freeTable failed: ${result.message}');
      // Fall back to legacy flow so the table is still freed locally.
      await makeTableAvailableFunction(
        context,
        tablePosition,
        tablePositions,
        allPositions,
        popContext: false,
      );
      return;
    }
  }

  // Clear all affected positions locally (master + merged sources).
  final affectedIds = result.affectedPositionIds.isNotEmpty
      ? result.affectedPositionIds
      : [positionId];

  void clearEntry(List list, String id) {
    for (final p in list) {
      if (p is! Map) continue;
      final pid = (p['positionId'] ?? p['position_id'] ?? '').toString();
      if (pid == id) p['positionEntry'] = null;
    }
  }

  for (final id in affectedIds) {
    clearEntry(tablePositions, id);
    clearEntry(allPositions, id);
    clearEntry(positions, id);
  }
  tablePosition['positionEntry'] = null;
}

Future<void> getLastOrderAndNavigate({
  required BuildContext context,
  required Map tablePosition,
  required List tablePositions,
  required List allPositions,
  bool? splitOrder,
  bool? isPrintToKitchen,
  bool? isPrintPreReceipt,
  VoidCallback? onStateChanged,
}) async {
  showLoadingProgress(context);
  final lastOrder = await getLastOrderOfPosition(
    tablePosition['positionEntry']?['position_entry_id'] ?? nullId,
    0,
    context,
  ).catchError((_) => null);
  Navigator.pop(context);

  if (splitOrder == true) {
    Navigator.push(
      context,
      CupertinoPageRoute(builder: (_) => SplitOrdersPage(order: lastOrder)),
    );
    return;
  }

  if (isPrintToKitchen == true) {
    final orderId = lastOrder?['order_id'];
    if (orderId != null) {
      final status = await printToKitchen(orderId).catchError((e) {
        showError(e?.message ?? e.toString(), context);
        return 0;
      });
      if (status == 200) {
        showAlert(context, 'Order Printed Successfully');
        onStateChanged?.call();
      }
    }
    return;
  }

  if (isPrintPreReceipt == true) {
    final orderId = lastOrder?['order_id'];
    if (orderId != null) {
      try {
        final validOrderId = orderId.toString();
        if (validOrderId.isEmpty || validOrderId == nullId) {
          showError(
              Locales.string(context, 'invalid_order_id_for_printing_receipt'),
              context);
          return;
        }
        final pdfResult = await printPreReceipt(validOrderId, 'pre receipt');
        if (pdfResult != null && pdfResult.toString().isNotEmpty) {
          await printInvoiceReceipt(pdfResult, context);
        } else {
          showError(
              Locales.string(context, 'failed_to_generate_receipt_data'),
              context);
        }
      } catch (e) {
        showError(
            '${Locales.string(context, 'error_printing_receipt')}: $e',
            context);
        debugPrint('Print pre-receipt error: $e');
      }
    } else {
      showError('Order not available', context);
    }
    return;
  }

  final isCart =
      getLocalAdministrationByName(orderUsingCartKey)?['administrationValue'] ==
          'true';
  final route = CupertinoPageRoute(
    builder: (_) => (isMobileView || isCart)
        ? NewOrderMobileScreen(position: tablePosition, order: lastOrder)
        : NewOrderScreen(position: tablePosition, order: lastOrder),
  );

  Navigator.push(context, route).then((value) async {
    if (value == true) {
      await makeTableAvailableFunction(
          context, tablePosition, tablePositions, allPositions,
          popContext: false);
    }
    onStateChanged?.call();
  });
}
