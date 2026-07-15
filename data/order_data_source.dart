
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:resturantpos/constants.dart';
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/pages/orders/closed_order.dart';
import 'package:resturantpos/pages/orders/new_order.dart';
import 'package:resturantpos/pages/orders/new_order_mobile.dart';
import 'package:resturantpos/services/api_services.dart';
import 'package:resturantpos/utils.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';
import '../global/global_functions.dart';
import '../widgets/custom_button.dart';

class OrderDataSource extends DataGridSource {
  /// Creates the employee data source class with required details.
  final BuildContext context;
  OrderDataSource({
    required List orders,
    required this.context,
    this.onOpenOrder,
  }) {
    orders = sortAnything(orders, "order_date",descending: true);
    _orderData = orders.map<DataGridRow>((order) {
      return DataGridRow(cells: [
        DataGridCell<String>(columnName: 'order no', value: order["order_no"].toString()),
        DataGridCell<String>(columnName: 'order date', value: DateTime.parse(order["order_date"]).toString().substring(0, 19)),
        DataGridCell<String>(columnName: 'employee', value: order["employeeName"] ?? "",
        ),
        DataGridCell<String>(
            columnName: 'total', value: Utils.formatCurrency("c", double.tryParse(order["total"]?.toString() ?? "") ?? 0)),
        DataGridCell<String>(
            columnName: 'discount', value: doFormat(order["discount"] ?? 0.0)),
        DataGridCell<String>(columnName: 'tax', value: order["tax"] ?? ""),
        DataGridCell<String>(
            columnName: 'branch', value: order["branch"] ?? ""),
        DataGridCell<String>(
            columnName: 'status',
            value:
                (order["orderStatusName"] ?? "").toString().split('=').first.trim()),
        DataGridCell<int>(
            columnName: 'orderType',
            value:  order["order_type_id"],),
        DataGridCell<Map>(
            columnName: 'edit',
            value: order),
      ]);
    }).toList();
  }

  /// Optional override for the Open action (e.g., pick-mode).
  final void Function(Map<String, dynamic> order)? onOpenOrder;
  List<DataGridRow> _orderData = [];
  @override
  List<DataGridRow> get rows => _orderData;

  @override
  DataGridRowAdapter buildRow(DataGridRow row) {
    // Subtle zebra striping so rows stay easy to track across sparse columns.
    final int rowIndex = _orderData.indexOf(row);
    final Color rowColor =
        rowIndex.isOdd ? kPrimaryColor.withValues(alpha: 0.03) : kWhiteColor;

    return DataGridRowAdapter(
      color: rowColor,
      cells: row.getCells().map<Widget>((e) {
        // Edit column: primary "Open" + secondary (outlined) "Print".
        if (e.columnName == "edit") {
          return Padding(
            padding:
                EdgeInsets.symmetric(vertical: 8, horizontal: kPaddingSmall),
            child: Row(
              children: [
                Expanded(
                  child: CustomButton(
                    padding: 8,
                    borderRadius: 8,
                    onTap: () {
                      // Handle edit action
                      if (onOpenOrder != null) {
                        onOpenOrder!(Map<String, dynamic>.from(e.value));
                        return;
                      }
                      if (e.value["order_status_id"] == 3) {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => ClosedOrderScreen(
                                      order: e.value,
                                      orderStatusId: e.value["order_status_id"],
                                    )));
                      } else {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => isMobileView ||
                                        getLocalAdministrationByName(
                                                orderUsingCartKey)?[
                                            "administrationValue"] ==
                                            "true"
                                    ? NewOrderMobileScreen(
                                        order: e.value,
                                        orderStatusId:
                                            e.value["order_status_id"])
                                    : NewOrderScreen(
                                        order: e.value,
                                        orderStatusId:
                                            e.value["order_status_id"],
                                      )));
                      }
                    },
                    widget: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: LocaleText(
                          "open",
                          style: textNormalStyle.copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: kWhiteColor),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _OrderDataSourcePrintButton(
                    order: Map<String, dynamic>.from(e.value as Map),
                    hostContext: context,
                  ),
                ),
              ],
            ),
          );
        }

        // Status column: coloured badge instead of plain text.
        if (e.columnName == "status") {
          return Container(
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: kPaddingSmall),
            child: _StatusBadge(status: e.value.toString()),
          );
        }

        // Order type: subtle neutral chip.
        if (e.columnName == "orderType") {
          String orderType = "";
          final idx = e.value;
          if (idx is int && idx >= 0 && idx < OrderType.values.length) {
            orderType = OrderType.values[idx].name;
          }
          return Container(
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: kPaddingSmall),
            child: _TypeChip(label: orderType.isNotEmpty ? orderType : "Unknown"),
          );
        }

        // Data columns: right-align currency/numeric, "—" for empties.
        final lname = e.columnName.toLowerCase();
        final isNumeric =
            lname == 'total' || lname == 'discount' || lname == 'tax';
        final raw = e.value?.toString().trim() ?? "";
        final display = raw.isEmpty ? "—" : raw;
        return Container(
          alignment: isNumeric ? Alignment.centerRight : Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: kPaddingSmall),
          child: Text(
            display,
            textAlign: isNumeric ? TextAlign.right : TextAlign.left,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              color: raw.isEmpty ? kGreyColor : kTextColor,
              fontFeatures:
                  isNumeric ? const [FontFeature.tabularFigures()] : null,
            ),
          ),
        );
      }).toList(),
    );
  }


}

/// Print / re-print for order grid: same async behavior as before, with loading
/// indicator and label style aligned to the adjacent Open button.
class _OrderDataSourcePrintButton extends StatefulWidget {
  const _OrderDataSourcePrintButton({
    required this.order,
    required this.hostContext,
  });

  final Map<String, dynamic> order;
  final BuildContext hostContext;

  @override
  State<_OrderDataSourcePrintButton> createState() =>
      _OrderDataSourcePrintButtonState();
}

class _OrderDataSourcePrintButtonState extends State<_OrderDataSourcePrintButton> {
  bool _loading = false;

  Future<void> _onPrint() async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      final o = widget.order;
      if (o["order_status_id"] == 0 || o["order_status_id"] == 17) {
        var pdfResult =
            await printPreReceipt(o["order_id"].toString(), "Noman");
        await printInvoiceReceipt(pdfResult, widget.hostContext);
      } else {
        var pdfResult = await printReceipt(o["order_id"].toString());
        await printInvoiceReceipt(pdfResult, widget.hostContext);
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPreReceipt = widget.order["order_status_id"] == 0 ||
        widget.order["order_status_id"] == 17;

    return CustomButton(
      // Secondary action: outlined so the filled "Open" button reads as primary.
      style: CustomButtonStyle.neutral,
      color: kWhiteColor,
      borderColor: kPrimaryColor.withValues(alpha: 0.5),
      padding: 8,
      borderRadius: 8,
      onTap: _loading ? () {} : () => _onPrint(),
      widget: Center(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: _loading
              ? const SizedBox(
                  key: ValueKey('loading'),
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: kPrimaryColor,
                  ),
                )
              : FittedBox(
                  key: const ValueKey('label'),
                  fit: BoxFit.scaleDown,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                    child: LocaleText(
                      isPreReceipt ? "print_pre_receipt" : "re_print",
                      style: textNormalStyle.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: kPrimaryColor),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

/// Coloured status pill (green = open, amber = on hold, red = closed/cancelled).
class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final s = status.toLowerCase();
    Color c;
    if (s.contains('open')) {
      c = kGreenColor;
    } else if (s.contains('hold')) {
      c = kOrangeColor;
    } else if (s.contains('close') ||
        s.contains('cancel') ||
        s.contains('delet') ||
        s.contains('return')) {
      c = kRedColor;
    } else {
      c = kGreyColor;
    }

    final label = status
        .replaceAll('Opened', 'Open')
        .replaceAll('OnHold', 'On Hold')
        .trim();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.withValues(alpha: 0.35)),
      ),
      child: Text(
        label.isEmpty ? '—' : label,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: c,
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Subtle neutral chip for the order type column.
class _TypeChip extends StatelessWidget {
  const _TypeChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: kTextColor.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: kTextColor.withValues(alpha: 0.12)),
      ),
      child: Text(
        label,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 11.5,
          color: kTextColor.withValues(alpha: 0.85),
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
