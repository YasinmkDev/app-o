// widgets/components/order_components/order_row_widgets.dart
//
// Shared building blocks for order rows so the Syncfusion grid
// (OrderDataSource) and the desktop accordion list render an identical status
// badge, type chip, open action and print button.
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:resturantpos/constants.dart';
import 'package:resturantpos/global/global_functions.dart';
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/pages/orders/closed_order.dart';
import 'package:resturantpos/pages/orders/new_order.dart';
import 'package:resturantpos/pages/orders/new_order_mobile.dart';
import 'package:resturantpos/services/api_services.dart';
import 'package:resturantpos/widgets/custom_button.dart';

/// Resolves the brand colour for an order status name (e.g. "Opened").
Color orderStatusColor(String status) {
  final s = status.toLowerCase();
  if (s.contains('open')) return kGreenColor;
  if (s.contains('hold')) return kOrangeColor;
  if (s.contains('close') ||
      s.contains('cancel') ||
      s.contains('delet') ||
      s.contains('return')) {
    return kRedColor;
  }
  return kGreyColor;
}

/// Human-readable order type for an order_type_id index.
String orderTypeNameFromId(dynamic idx) {
  if (idx is int && idx >= 0 && idx < OrderType.values.length) {
    return OrderType.values[idx].name;
  }
  return "Unknown";
}

/// Opens an order for edit/view (or returns it in pick mode).
/// [onOrderChanged] is called after the order screen pops, so callers can refresh.
void openOrderAction(
  BuildContext context,
  Map order, {
  void Function(Map<String, dynamic> order)? onOpenOrder,
  VoidCallback? onOrderChanged,
}) {
  if (onOpenOrder != null) {
    onOpenOrder(Map<String, dynamic>.from(order));
    return;
  }
  if (order["order_status_id"] == 3) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ClosedOrderScreen(
          order: order,
          orderStatusId: order["order_status_id"],
        ),
      ),
    ).then((_) => onOrderChanged?.call());
  } else {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => isMobileView ||
                getLocalAdministrationByName(orderUsingCartKey)?[
                        "administrationValue"] ==
                    "true"
            ? NewOrderMobileScreen(
                order: order, orderStatusId: order["order_status_id"])
            : NewOrderScreen(
                order: order, orderStatusId: order["order_status_id"]),
      ),
    ).then((_) => onOrderChanged?.call());
  }
}

/// Coloured status pill (green = open, amber = on hold, red = closed/cancelled).
class OrderStatusBadge extends StatelessWidget {
  const OrderStatusBadge({Key? key, required this.status}) : super(key: key);

  final String status;

  @override
  Widget build(BuildContext context) {
    final c = orderStatusColor(status);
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
class OrderTypeChip extends StatelessWidget {
  const OrderTypeChip({Key? key, required this.label}) : super(key: key);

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

/// Secondary "Print Bill / Reprint Receipt" button with a soft gradient fade
/// and an inline loading state.
class OrderPrintButton extends StatefulWidget {
  const OrderPrintButton({Key? key, required this.order}) : super(key: key);

  final Map order;

  @override
  State<OrderPrintButton> createState() => _OrderPrintButtonState();
}

class _OrderPrintButtonState extends State<OrderPrintButton> {
  bool _loading = false;

  Future<void> _onPrint() async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      final o = widget.order;
      if (o["order_status_id"] == 0 || o["order_status_id"] == 17) {
        final pdfResult =
            await printPreReceipt(o["order_id"].toString(), "Noman");
        await printInvoiceReceipt(pdfResult, context);
      } else {
        final pdfResult = await printReceipt(o["order_id"].toString());
        await printInvoiceReceipt(pdfResult, context);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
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
                  child: LocaleText(
                    isPreReceipt ? "print_pre_receipt" : "re_print",
                    style: textNormalStyle.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: kPrimaryColor),
                    textAlign: TextAlign.center,
                  ),
                ),
        ),
      ),
    );
  }
}
