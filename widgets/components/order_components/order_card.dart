import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:resturantpos/constants.dart';
import 'package:resturantpos/data/order_lines_data_source.dart';
import 'package:resturantpos/global/global_functions.dart';
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/pages/orders/closed_order.dart';
import 'package:resturantpos/pages/orders/new_order.dart';
import 'package:resturantpos/pages/orders/new_order_mobile.dart';
import 'package:resturantpos/widgets/custom_button.dart';
import 'package:resturantpos/services/api_services.dart';
import 'package:resturantpos/utils.dart';

class OrderCard extends StatefulWidget {
  const OrderCard({
    Key? key,
    required this.order,
    this.onTap,
    required this.isPhone,
    this.onOpenOrder,
    this.expandable = false,
    this.onOrderChanged,
  }) : super(key: key);

  final Map order;

  /// Tap handler used when [expandable] is false (e.g. refund selection).
  final VoidCallback? onTap;
  final bool isPhone;
  final void Function(Map<String, dynamic> order)? onOpenOrder;

  /// Called after the order screen is popped (e.g. after cancel/save), so the
  /// parent list can refresh itself.
  final VoidCallback? onOrderChanged;

  /// When true, tapping the card toggles an inline detail panel (order lines
  /// + payments) instead of invoking [onTap].
  final bool expandable;

  @override
  State<OrderCard> createState() => _OrderCardState();
}

class _OrderCardState extends State<OrderCard> {
  bool _expanded = false;
  bool _loadingDetails = false;
  bool _detailsLoaded = false;
  List _lines = [];
  List _payments = [];

  Map get order => widget.order;
  bool get isPhone => widget.isPhone;

  void _handleTap() {
    if (widget.expandable) {
      _toggleExpand();
    } else {
      widget.onTap?.call();
    }
  }

  Future<void> _toggleExpand() async {
    if (_expanded) {
      setState(() => _expanded = false);
      return;
    }
    setState(() => _expanded = true);
    if (_detailsLoaded) return;

    setState(() => _loadingDetails = true);

    // Lines are normally embedded (ShowLines=true); fall back to a fetch.
    List lines = (order["lines"] is List)
        ? List.from(order["lines"] as List)
        : <dynamic>[];
    try {
      if (lines.isEmpty) {
        lines = await getOrderLinesByOrderId(order["order_id"]);
      }
    } catch (_) {}

    List pays = <dynamic>[];
    try {
      pays = await getPaymentsByOrderId(order["order_id"]);
    } catch (_) {}

    if (!mounted) return;
    setState(() {
      _lines = lines;
      _payments = pays;
      _loadingDetails = false;
      _detailsLoaded = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cardBg = theme.cardColor;
    final primary = theme.colorScheme.primary;
    final textColor = theme.colorScheme.onSurface;
    // Backend sometimes returns "Opened = 0" / "Closed = 3" – show only the name.
    final rawStatus = (order["orderStatusName"] ?? "").toString();
    final status = rawStatus.split('=').first.trim();
    final orderNo = order["order_no"].toString();
    final orderDate = (order["order_date"] ?? "").toString();
    final employee =
        (order["employeeName"] ?? order["employee"] ?? "").toString();
    final discount = (order["discount"] ?? 0).toString();
    final tax = (order["tax"] ?? 0).toString();
    final branch = (order["branch"] ?? "").toString();
    final orderTypeId = order["order_type_id"] ?? 0;
    final orderStatusId = order["order_status_id"] ?? 0;

    // Format date
    String formattedDate = "";
    try {
      final date = DateTime.parse(orderDate);
      formattedDate =
          "${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}";
    } catch (e) {
      formattedDate = orderDate;
    }

    // Get order type name
    String orderType = "";
    try {
      orderType = OrderType.values.elementAt(orderTypeId).name;
    } catch (e) {
      orderType = "Unknown";
    }

    // Status color
    Color statusColor = kGreenColor;
    if (status.contains("Opened")) {
      statusColor = kGreenColor;
    } else if (status.contains("OnHold")) {
      statusColor = kOrangeColor;
    } else if (status.contains("Closed")) {
      statusColor = kRedColor;
    }

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _expanded
              ? primary.withValues(alpha: 0.35)
              : kBlackColor.withValues(alpha: 0.04),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: kBlackColor.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: kTransparentColor,
        child: Padding(
          padding: EdgeInsets.all(kPaddingMedium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Tappable summary (header + total + meta).
              InkWell(
                onTap: _handleTap,
                borderRadius: BorderRadius.circular(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header row with order number and status
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(kPaddingSmall),
                          decoration: BoxDecoration(
                            color: primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.receipt_long_rounded,
                            color: primary,
                            size: isPhone ? 20 : 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Order #$orderNo",
                                style: TextStyle(
                                  fontSize: isPhone ? 16 : 18,
                                  fontWeight: FontWeight.bold,
                                  color: textColor,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                formattedDate,
                                style: TextStyle(
                                  fontSize: isPhone ? 12 : 14,
                                  color: textColor.withValues(alpha: 0.7),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: statusColor.withValues(alpha: 0.3)),
                          ),
                          child: Text(
                            status
                                .replaceAll("Opened", "Open")
                                .replaceAll("OnHold", "On Hold"),
                            style: TextStyle(
                              color: statusColor,
                              fontSize: isPhone ? 11 : 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (widget.expandable) ...[
                          const SizedBox(width: 6),
                          AnimatedRotation(
                            turns: _expanded ? 0.5 : 0,
                            duration: const Duration(milliseconds: 200),
                            child: Icon(
                              Icons.expand_more_rounded,
                              color: textColor.withValues(alpha: 0.45),
                              size: 24,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 14),
                    Divider(
                        height: 1,
                        thickness: 1,
                        color: kBlackColor.withValues(alpha: 0.06)),
                    const SizedBox(height: 12),

                    // Total — the most important figure, shown prominently.
                    Row(
                      children: [
                        Text(
                          Locales.string(context, "Total"),
                          style: TextStyle(
                            fontSize: isPhone ? 13 : 14,
                            color: textColor.withValues(alpha: 0.6),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          Utils.formatCurrency("c", double.tryParse(order["total"]?.toString() ?? "") ?? 0),
                          style: TextStyle(
                            fontSize: isPhone ? 18 : 20,
                            fontWeight: FontWeight.w800,
                            color: primary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Secondary meta — only the chips that carry information.
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _InfoChip(
                          icon: Icons.person_rounded,
                          label:
                              employee.isNotEmpty ? employee : "No Employee",
                          isPhone: isPhone,
                        ),
                        _InfoChip(
                          icon: Icons.category_rounded,
                          label: orderType,
                          isPhone: isPhone,
                        ),
                        if (branch.isNotEmpty)
                          _InfoChip(
                            icon: Icons.store_rounded,
                            label: branch,
                            isPhone: isPhone,
                          ),
                        if ((double.tryParse(discount) ?? 0) != 0)
                          _InfoChip(
                            icon: Icons.percent_rounded,
                            label:
                                'Disc \$${double.tryParse(discount)?.toStringAsFixed(2) ?? discount}',
                            isPhone: isPhone,
                          ),
                        if ((double.tryParse(tax) ?? 0) != 0)
                          _InfoChip(
                            icon: Icons.receipt_long_rounded,
                            label:
                                'Tax \$${double.tryParse(tax)?.toStringAsFixed(2) ?? tax}',
                            isPhone: isPhone,
                          ),
                      ],
                    ),
                  ],
                ),
              ),

              // Inline expandable detail panel (order lines + payments).
              if (widget.expandable)
                AnimatedSize(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeInOut,
                  alignment: Alignment.topCenter,
                  child: _expanded
                      ? _buildDetails(textColor, primary)
                      : const SizedBox(width: double.infinity),
                ),

              const SizedBox(height: 16),

              // Action buttons: primary "Open" + secondary (outlined) print.
              Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      padding: 12,
                      borderRadius: 8,
                      onTap: () {
                        // Handle edit action
                        if (widget.onOpenOrder != null) {
                          widget.onOpenOrder!(
                              Map<String, dynamic>.from(order));
                          return;
                        }
                        if (orderStatusId == 3) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ClosedOrderScreen(
                                order: order,
                                orderStatusId: orderStatusId,
                              ),
                            ),
                          );
                        } else {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => isMobileView ||
                                      getLocalAdministrationByName(
                                              orderUsingCartKey)?["administrationValue"] ==
                                          "true"
                                  ? NewOrderMobileScreen(
                                      order: order,
                                      orderStatusId: orderStatusId,
                                    )
                                  : NewOrderScreen(
                                      order: order,
                                      orderStatusId: orderStatusId,
                                    ),
                            ),
                          ).then((_) {
                            widget.onOrderChanged?.call();
                          });
                        }
                      },
                      widget: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: LocaleText(
                            "Open",
                            style: textNormalWhiteStyle.copyWith(
                                fontSize: isPhone ? 13 : 14,
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _OrderCardPrintButton(
                      order: order,
                      orderStatusId: orderStatusId,
                      isPhone: isPhone,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Inline detail panel
  // ---------------------------------------------------------------------------

  Widget _buildDetails(Color textColor, Color primary) {
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Divider(
              height: 1,
              thickness: 1,
              color: kBlackColor.withValues(alpha: 0.06)),
          const SizedBox(height: 12),
          if (_loadingDetails)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: CupertinoActivityIndicator()),
            )
          else ...[
            _sectionHeader("Order Lines", _lines.length, textColor),
            const SizedBox(height: 8),
            if (_lines.isEmpty)
              _emptyRow(Icons.list_alt_rounded, "No order lines", textColor)
            else
              ..._lines.map((l) => _lineTile(l, textColor, primary)),
            if (_payments.isNotEmpty) ...[
              const SizedBox(height: 14),
              _sectionHeader("Payments", _payments.length, textColor),
              const SizedBox(height: 8),
              ..._payments.map((p) => _paymentTile(p, textColor)),
            ],
          ],
        ],
      ),
    );
  }

  Widget _sectionHeader(String text, int count, Color textColor) {
    return Row(
      children: [
        Text(
          text,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: textColor.withValues(alpha: 0.85),
          ),
        ),
        const SizedBox(width: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
          decoration: BoxDecoration(
            color: textColor.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            "$count",
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: textColor.withValues(alpha: 0.6),
            ),
          ),
        ),
      ],
    );
  }

  Widget _lineTile(dynamic line, Color textColor, Color primary) {
    final name = (line["product_name"] ?? "").toString();
    final qty = line["quantity"] ?? 0;
    final qtyStr = (qty is num && qty == qty.toInt())
        ? qty.toInt().toString()
        : qty.toString();
    final price = Utils.formatCurrency("c", double.tryParse(line["price"]?.toString() ?? "") ?? 0);
    final lineTotal = Utils.formatCurrency("c", double.tryParse(line["total"]?.toString() ?? "") ?? 0);
    final mods = OrderLinesDataSource.getIngredientsText(line);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(7),
            ),
            child: Text(
              qtyStr,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: primary,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name.isEmpty ? "—" : name,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
                if (mods.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      mods,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: textColor.withValues(alpha: 0.55),
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    "@ $price",
                    style: TextStyle(
                      fontSize: 12,
                      color: textColor.withValues(alpha: 0.6),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            lineTotal,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: textColor,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _paymentTile(dynamic payment, Color textColor) {
    final name = (payment["Name"] ?? "").toString();
    final amount = Utils.formatCurrency("c", double.tryParse(payment["Amount"]?.toString() ?? "") ?? 0);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(Icons.payments_outlined,
              size: 16, color: textColor.withValues(alpha: 0.45)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              name.isEmpty ? "—" : name,
              style: TextStyle(
                fontSize: 13,
                color: textColor.withValues(alpha: 0.85),
              ),
            ),
          ),
          Text(
            amount,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: textColor,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyRow(IconData icon, String text, Color textColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: textColor.withValues(alpha: 0.4)),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              fontSize: 12.5,
              color: textColor.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderCardPrintButton extends StatefulWidget {
  const _OrderCardPrintButton({
    required this.order,
    required this.orderStatusId,
    required this.isPhone,
  });

  final Map order;
  final int orderStatusId;
  final bool isPhone;

  @override
  State<_OrderCardPrintButton> createState() => _OrderCardPrintButtonState();
}

class _OrderCardPrintButtonState extends State<_OrderCardPrintButton> {
  bool _loading = false;

  Future<void> _onPrint() async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      final orderId = widget.order["order_id"].toString();
      if (widget.orderStatusId == 0 || widget.orderStatusId == 17) {
        final pdfResult = await printPreReceipt(orderId, "Noman");
        await printInvoiceReceipt(pdfResult, context);
      } else {
        final pdfResult = await printReceipt(orderId);
        await printInvoiceReceipt(pdfResult, context);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPreReceipt =
        widget.orderStatusId == 0 || widget.orderStatusId == 17;
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return CustomButton(
      // Secondary action: outlined so the filled "Open" button reads as primary.
      style: CustomButtonStyle.neutral,
      color: isDark ? cs.surfaceContainerLowest : cs.surface,
      borderColor: kPrimaryColor.withValues(alpha: 0.5),
      padding: 12,
      borderRadius: 8,
      onTap: _loading ? () {} : () => _onPrint(),
      widget: Center(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 150),
          child: _loading
              ? const SizedBox(
                  key: ValueKey('loading'),
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    valueColor: AlwaysStoppedAnimation<Color>(kPrimaryColor),
                  ),
                )
              : FittedBox(
                  key: const ValueKey('label'),
                  fit: BoxFit.scaleDown,
                  child: LocaleText(
                    isPreReceipt ? "print_pre_receipt" : "re_print",
                    style: textNormalStyle.copyWith(
                        fontSize: widget.isPhone ? 13 : 14,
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

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.icon,
    required this.label,
    required this.isPhone,
  });

  final IconData icon;
  final String label;
  final bool isPhone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.colorScheme.onSurface;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isPhone ? 8 : 10,
        vertical: isPhone ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: textColor.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: textColor.withValues(alpha: 0.1),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: isPhone ? 14 : 16,
            color: textColor.withValues(alpha: 0.7),
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: isPhone ? 11 : 12,
                color: textColor.withValues(alpha: 0.8),
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
