// widgets/components/order_components/orders_accordion_table.dart
//
// Shared desktop "orders table": a sticky column header + expandable rows that
// reveal an inline detail panel (order lines + payments). Used by both the
// Orders history screen and the Current Orders screen so they look identical.
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';

import 'package:resturantpos/constants.dart';
import 'package:resturantpos/utils.dart';
import 'package:resturantpos/global/global_functions.dart';
import 'package:resturantpos/services/api_services.dart';
import 'package:resturantpos/widgets/custom_button.dart';
import 'package:resturantpos/widgets/components/data_grid_component.dart';
import 'package:resturantpos/data/order_lines_data_source.dart';
import 'package:resturantpos/data/payments_data_source.dart';
import 'package:resturantpos/widgets/components/order_components/order_row_widgets.dart';

// Shared column flex weights so the table header and rows stay aligned.
const int _fNo = 12,
    _fDate = 18,
    _fEmp = 12,
    _fTotal = 12,
    _fDisc = 10,
    _fTax = 9,
    _fBranch = 12,
    _fStatus = 13,
    _fType = 12,
    _fActions = 26;
const double _kChevW = 28;

/// Reusable desktop orders table with expandable detail rows.
///
/// The parent owns the [orders] list, the [scrollController] (so it can drive
/// pagination) and an optional [footer] (e.g. a "Load more" button) appended
/// after the last row. Expand state and payment loading are handled internally.
class OrdersAccordionTable extends StatefulWidget {
  const OrdersAccordionTable({
    Key? key,
    required this.orders,
    required this.scrollController,
    this.pickOrderMode = false,
    this.onPickOrder,
    this.footer,
    this.onOrderChanged,
  }) : super(key: key);

  final List orders;
  final ScrollController scrollController;
  final bool pickOrderMode;
  final void Function(Map<String, dynamic> order)? onPickOrder;
  final Widget? footer;

  /// Called after any order screen is popped so the parent can refresh.
  final VoidCallback? onOrderChanged;

  @override
  State<OrdersAccordionTable> createState() => _OrdersAccordionTableState();
}

class _OrdersAccordionTableState extends State<OrdersAccordionTable> {
  final DataGridController _linesCtrl = DataGridController();
  final DataGridController _payCtrl = DataGridController();

  /// order_id of the currently expanded row; null = none.
  dynamic _expandedOrderId;
  List _orderLines = [];
  List _payments = [];
  bool _isLoadingPayments = false;

  Future<void> _toggleExpand(Map order) async {
    final id = order["order_id"];
    if (_expandedOrderId == id) {
      setState(() => _expandedOrderId = null);
      return;
    }
    setState(() {
      _expandedOrderId = id;
      _orderLines = order["lines"] ?? [];
      _payments = [];
      _isLoadingPayments = true;
    });
    final p = await getPaymentsByOrderId(order["order_id"])
        .catchError((e) => <dynamic>[]);
    if (!mounted) return;
    setState(() {
      _payments = p;
      _isLoadingPayments = false;
    });
  }

  void _openOrder(Map order) {
    openOrderAction(
      context,
      order,
      onOpenOrder:
          widget.pickOrderMode ? (o) => widget.onPickOrder?.call(o) : null,
      onOrderChanged: widget.onOrderChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    final linesDS =
        OrderLinesDataSource(orderLines: _orderLines, context: context);
    final payDS = PaymentsDataSource(payments: _payments, context: context);
    final hasFooter = widget.footer != null;

    return Column(
      children: [
        const _OrdersTableHeader(),
        Expanded(
          child: ListView.builder(
            controller: widget.scrollController,
            padding: const EdgeInsets.only(bottom: 12),
            itemCount: widget.orders.length + (hasFooter ? 1 : 0),
            itemBuilder: (context, index) {
              if (hasFooter && index == widget.orders.length) {
                return widget.footer!;
              }
              final order = widget.orders[index] as Map;
              final expanded = _expandedOrderId == order["order_id"];
              return _orderRow(order, index, expanded, linesDS, payDS);
            },
          ),
        ),
      ],
    );
  }

  Widget _orderRow(Map order, int index, bool expanded,
      OrderLinesDataSource linesDS, PaymentsDataSource payDS) {
    final orderNo = order["order_no"]?.toString() ?? "";
    String dateStr;
    try {
      dateStr = DateTime.parse(order["order_date"]).toString().substring(0, 19);
    } catch (_) {
      dateStr = (order["order_date"] ?? "").toString();
    }
    final emp = (order["employeeName"] ?? "").toString();
    final total = Utils.formatCurrency("c", double.tryParse(order["total"]?.toString() ?? "") ?? 0);
    final disc = doFormat(order["discount"] ?? 0.0);
    final tax = (order["tax"] ?? "").toString();
    final branch = (order["branch"] ?? "").toString();
    final statusStr =
        (order["orderStatusName"] ?? "").toString().split('=').first.trim();

    final cs = Theme.of(context).colorScheme;
    return Container(
      color: index.isOdd ? kPrimaryColor.withValues(alpha: 0.03) : cs.surface,
      child: Column(
        children: [
          InkWell(
            onTap: () => _toggleExpand(order),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Row(
                  children: [
                    SizedBox(
                      width: _kChevW,
                      child: AnimatedRotation(
                        turns: expanded ? 0.25 : 0,
                        duration: const Duration(milliseconds: 200),
                        child: Icon(Icons.chevron_right_rounded,
                            size: 20, color: kGreyColor),
                      ),
                    ),
                    _txt(orderNo, _fNo),
                    _txt(dateStr, _fDate),
                    _txt(emp, _fEmp),
                    _txt(total, _fTotal, numeric: true),
                    _txt(disc, _fDisc, numeric: true),
                    _txt(tax, _fTax, numeric: true),
                    _txt(branch, _fBranch),
                    Expanded(
                      flex: _fStatus,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: OrderStatusBadge(status: statusStr),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: _fType,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: OrderTypeChip(
                              label:
                                  orderTypeNameFromId(order["order_type_id"])),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: _fActions,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Row(
                          children: [
                            Expanded(
                              child: CustomButton(
                                padding: 6,
                                borderRadius: 8,
                                onTap: () => _openOrder(order),
                                widget: Center(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: LocaleText(
                                      "open",
                                      style: textNormalStyle.copyWith(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: kWhiteColor),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: OrderPrintButton(
                                  order: Map<String, dynamic>.from(order)),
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
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            alignment: Alignment.topCenter,
            child: expanded
                ? _orderDetail(linesDS, payDS, isOdd: index.isOdd)
                : const SizedBox(width: double.infinity),
          ),
          Divider(
              height: 1,
              thickness: 0.7,
              color: kBlackColor.withValues(alpha: 0.06)),
        ],
      ),
    );
  }

  Widget _txt(String value, int flex, {bool numeric = false}) {
    final empty = value.trim().isEmpty;
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Text(
          empty ? '—' : value,
          textAlign: numeric ? TextAlign.right : TextAlign.left,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textSmallStyle.copyWith(
            color: empty ? kGreyColor : kTextColor,
            fontFeatures:
                numeric ? const [FontFeature.tabularFigures()] : null,
          ),
        ),
      ),
    );
  }

  Widget _orderDetail(OrderLinesDataSource linesDS, PaymentsDataSource payDS,
      {bool isOdd = false}) {
    const double rowH = 48, headerH = 42;

    return Container(
      // Indent under the chevron so the panel reads as a child of the row.
      margin: const EdgeInsets.fromLTRB(_kChevW + 12, 2, 16, 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kBlackColor.withValues(alpha: 0.08)),
        boxShadow: [
          BoxShadow(
            color: kBlackColor.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _detailSectionHeader(
              Icons.receipt_long_rounded, "Order Details", _orderLines.length),
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 320),
            child: ReusableDataGrid(
              columnNames: const [
                'product name',
                'barcode',
                'quantity',
                'cost',
                'price',
                'Price with tax',
                'discount',
                'ingredients',
                'total',
                'tax'
              ],
              allowFiltering: false,
              selectionMode: SelectionMode.none,
              fillHeight: false,
              rowHeight: rowH,
              headerRowHeight: headerH,
              gridPadding: EdgeInsets.zero,
              borderRadius: 12,
              controller: _linesCtrl,
              verticalScrollController: ScrollController(),
              dataSource: linesDS,
            ),
          ),
          const SizedBox(height: 20),
          _detailSectionHeader(
              Icons.payments_rounded, "Payments", _payments.length),
          const SizedBox(height: 12),
          if (_isLoadingPayments)
            const SizedBox(
                height: 70,
                child: Center(child: CupertinoActivityIndicator()))
          else if (_payments.isEmpty)
            _emptyPayments()
          else
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 220),
              child: ReusableDataGrid(
                columnNames: const ['Name', 'Amount'],
                allowFiltering: false,
                selectionMode: SelectionMode.none,
                fillHeight: false,
                rowHeight: rowH,
                headerRowHeight: headerH,
                gridPadding: EdgeInsets.zero,
                borderRadius: 12,
                controller: _payCtrl,
                verticalScrollController: ScrollController(),
                dataSource: payDS,
              ),
            ),
        ],
      ),
    );
  }

  /// Section heading used inside the expanded detail card: a primary-tinted
  /// icon, a title and a count pill.
  Widget _detailSectionHeader(IconData icon, String title, int count) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: kPrimaryColor.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, size: 16, color: kPrimaryColor),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: textMediumStyle.copyWith(
            fontWeight: FontWeight.w700,
            color: kTextColor,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: kPrimaryColor.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            "$count",
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: kPrimaryColor,
            ),
          ),
        ),
      ],
    );
  }

  Widget _emptyPayments() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 22),
      decoration: BoxDecoration(
        color: kBlackColor.withValues(alpha: 0.02),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kBlackColor.withValues(alpha: 0.06)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.payments_outlined, size: 26, color: kGreyColor),
          const SizedBox(height: 6),
          Text("No payments",
              style: textSmallStyle.copyWith(color: kGreyColor)),
        ],
      ),
    );
  }
}

/// Sticky column-header strip for the desktop orders accordion.
class _OrdersTableHeader extends StatelessWidget {
  const _OrdersTableHeader({Key? key}) : super(key: key);

  Widget _h(String key, int flex, {bool numeric = false}) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: LocaleText(
          key,
          textAlign: numeric ? TextAlign.right : TextAlign.left,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: kTextColor,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: Border(
          bottom: BorderSide(color: kBlackColor.withValues(alpha: 0.10)),
        ),
      ),
      child: Row(
        children: [
          const SizedBox(width: _kChevW),
          _h('order no', _fNo),
          _h('order date', _fDate),
          _h('employee', _fEmp),
          _h('total', _fTotal, numeric: true),
          _h('discount', _fDisc, numeric: true),
          _h('tax', _fTax, numeric: true),
          _h('branch', _fBranch),
          _h('status', _fStatus),
          _h('order Type', _fType),
          _h('edit', _fActions),
        ],
      ),
    );
  }
}
