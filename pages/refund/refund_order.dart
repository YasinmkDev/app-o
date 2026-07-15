import 'package:flutter/cupertino.dart';
import 'package:resturantpos/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:resturantpos/data/order_data_source.dart';
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/widgets/components/custom_toggle_button.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';
import '../../global/global_functions.dart';
import '../../services/api_services.dart';
import '../../repositories/refund/refund_order_repository.dart';
import '../../utils.dart';
import '../../widgets/components/header_back_button.dart';

/// Semantic colours for the refund flow (Material's ColorScheme has no
/// success token). Centralised so danger/success read consistently.
const Color _kRefundSuccess = Color(0xFF16A34A);
const Color _kRefundDanger = Color(0xFFDC2626);
const Color _kRefundCash = Color(0xFFC2410C); // orange — cash refund
const Color _kRefundCredit = Color(0xFF0F766E); // teal — credit note

// Column flex weights for the desktop refund accordion. A deliberately reduced
// set (vs the old 10-column grid) so rows stay readable — extra fields live in
// the expanded detail panel.
const int _rcNo = 14, _rcDate = 20, _rcType = 16, _rcStatus = 14, _rcTotal = 16;
const double _rcChevW = 28;

class RefundOrderPage extends StatefulWidget {
  const RefundOrderPage({
    Key? key,
  }) : super(key: key);

  @override
  State<RefundOrderPage> createState() => _RefundOrderPageState();
}

class _RefundOrderPageState extends State<RefundOrderPage> {
  int offset = 0;
  List refundOrders = [];
  final scrollController = ScrollController();
  final horizontalScrollController = DataGridController();
  final linesScrollController = ScrollController();
  final linesDatagridScrollController = DataGridController();
  final txtSearch = TextEditingController();
  final txtReason = TextEditingController();
  final txtQuantity = TextEditingController();
  bool isLoadingMore = false;
  bool isLoading = true;
  int sortColumnIndex = 0;
  bool sortAscending = true;

  List allRefundOrders = [];

  var refundLines = [];

  Map? selectedRefundOrder;
  List selectedRefundLines = [];

  bool isLoadingPayments = false;

  var orderPayments = [];
  final paymentsScrollController = ScrollController();
  final paymentsDataGridScrollController = DataGridController();

  final selectedLinesScrollController = ScrollController();
  final selectedLinesDataGridScrollController = DataGridController();
  var selectedOrderLine;

  bool isPartialRefund = false;

  bool isLoadingRefund = false;

  var selectedPartialOrderLine;

  Map? selectedPayment;

  /// order_id of the currently expanded row (desktop accordion) or card
  /// (mobile); null = none. Only one is open at a time, which maps onto
  /// [selectedRefundOrder].
  dynamic _expandedOrderId;

  final RefundOrderRepository _refundRepository = RefundOrderRepository();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    scrollController.addListener(scrollListener);
    fetchOrders();
    // scrollController.addListener(scrollListener);
  }

  void scrollListener() async {
    if (isLoadingMore) return;
    if (scrollController.position.pixels ==
        scrollController.position.maxScrollExtent) {
      offset += 15;
      setState(() {
        isLoadingMore = true;
      });
      await fetchOrders();
      setState(() {
        isLoadingMore = false;
      });
    }
  }

  void sort(int columnIndex, bool ascending) {
    setState(() {
      sortColumnIndex = columnIndex;
      if (sortAscending) {
        sortAscending = false;
        refundOrders.sort((a, b) {
          final aValue = a.values.toList()[columnIndex];
          final bValue = b.values.toList()[columnIndex];
          return bValue.compareTo(aValue);
        });
      } else {
        sortAscending = true;
        refundOrders.sort((a, b) {
          final aValue = a.values.toList()[columnIndex];
          final bValue = b.values.toList()[columnIndex];
          return aValue.compareTo(bValue);
        });
      }
    });
  }

  Future<void> fetchOrders() async {
    try {
      List newOrders = await getSaleOrdersByDynamic(
              "3", // Fetch only Closed orders
              offset)
          .catchError((err) {
        showError(err.toString(), context);
        return <dynamic>[];
      });

      if (newOrders.isNotEmpty) {
        allRefundOrders.addAll(newOrders);
        refundOrders.addAll(newOrders);
      }
    } catch (e) {
      showError("Failed to fetch orders: ${e.toString()}", context);
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    // Tablet uses same design as phone: compact header, order cards list, draggable order lines panel
    final isCompactLayout = size.width < 1000;
    final isTablet = size.width >= 600 && size.width < 1000;

    OrderDataSource dataSource =
        OrderDataSource(orders: refundOrders, context: context);
    return Scaffold(
        body: Column(
      children: [
        Container(
          padding: EdgeInsets.only(
              right: isCompactLayout ? 12 : 20,
              left: isCompactLayout ? 12 : 20,
              bottom: isCompactLayout ? 8 : 10,
              top: isCompactLayout ? 8 : 5),
          decoration: BoxDecoration(
              // color: kPrimaryColor, // Removed to let scaffold background show
              borderRadius: BorderRadius.vertical(bottom: appSurfaceRadius.bottomLeft)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  HeaderBackButton(isPhone: isCompactLayout),
                  const SizedBox(width: 8),
                  LocaleText(
                    "Refund",
                    style: textLargeStyle.copyWith(
                        color: kTextColor,
                        fontWeight: FontWeight.bold,
                        fontSize: isCompactLayout ? 18 : 22),
                  ),
                  if (!isCompactLayout) ...[
                    const SizedBox(width: 24),
                    SizedBox(
                      width: 250,
                      height: 40,
                      child: CupertinoTextField(
                        onChanged: (String v) {
                          refundOrders = allRefundOrders;
                          List filteredOrders = allRefundOrders
                              .where((order) =>
                                  order["order_no"].toString().contains(v))
                              .toList();
                          setState(() {
                            refundOrders = filteredOrders;
                          });
                          if (refundOrders.isEmpty) {
                            showToast(Locales.string(context, "No item"));
                          }
                          if (txtSearch.text.isEmpty) {
                            refundOrders.addAll(allRefundOrders);
                            setState(() {});
                          }
                        },
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        prefix: const Padding(
                          padding: EdgeInsets.only(left: 12.0),
                          child: Icon(
                            Icons.search,
                            color: kGreyColor,
                            size: 20,
                          ),
                        ),
                        decoration: BoxDecoration(
                            borderRadius: roundedRadiusBy30,
                            border: Border.all(color: kGreyColor.withValues(alpha: 0.3)),
                            color: kWhiteColor),
                        style: const TextStyle(color: kBlackColor),
                        placeholderStyle:
                            const TextStyle(fontSize: 14, color: kGreyColor),
                        placeholder: Locales.string(context, 'order NO'),
                        controller: txtSearch,
                      ),
                    ),
                    const Spacer(),
                    SizedBox(
                      width: 220,
                      height: 40,
                      child: CustomToggleButtons(onChanged: (value) {
                        setState(() {
                          isPartialRefund = value;
                        });
                      }),
                    ),
                  ]
                ],
              ),
              if (isCompactLayout) ...[
                const SizedBox(height: 6),
                // Search field: taller on tablet; hint always vertically centered
                SizedBox(
                  height: isTablet ? 46 : 36,
                  child: CupertinoTextField(
                    onChanged: (String v) {
                      refundOrders = allRefundOrders;
                      List filteredOrders = allRefundOrders
                          .where(
                              (order) => order["order_no"].toString().contains(v))
                          .toList();
                      setState(() {
                        refundOrders = filteredOrders;
                      });
                      if (refundOrders.isEmpty) {
                        showToast(Locales.string(context, "No item"));
                      }
                      if (txtSearch.text.isEmpty) {
                        refundOrders.addAll(allRefundOrders);
                        setState(() {});
                      }
                    },
                    padding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: isTablet ? 12 : 8),
                    prefix: const Padding(
                      padding: EdgeInsets.only(left: 8.0),
                      child: Icon(
                        Icons.search,
                        color: kGreyColor,
                        size: 20,
                      ),
                    ),
                    decoration: BoxDecoration(
                        borderRadius: roundedRadiusBy30,
                        border: Border.all(color: kGreyColor.withValues(alpha: 0.3)),
                        color: kWhiteColor),
                    style: const TextStyle(color: kBlackColor),
                    placeholderStyle: TextStyle(
                        fontSize: isTablet ? 14 : 13,
                        color: kGreyColor),
                    placeholder: Locales.string(context, 'order NO'),
                    controller: txtSearch,
                  ),
                ),
                const SizedBox(height: 6),
                // Toggle: taller on tablet
                SizedBox(
                  width: double.infinity,
                  child: CustomToggleButtons(
                    height: isTablet ? 42 : 32,
                    onChanged: (value) {
                    setState(() {
                      isPartialRefund = value;
                    });
                  }),
                )
              ]
            ],
          ),
        ),
        Expanded(
          child: isCompactLayout
              ? (refundOrders.isNotEmpty
                  ? ListView.builder(
                      controller: scrollController,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 12),
                      itemCount: refundOrders.length,
                      itemBuilder: (context, index) => _buildRefundMobileCard(
                          context, refundOrders[index] as Map, index),
                    )
                  : (isLoading
                      ? const Center(
                          child: CupertinoActivityIndicator(
                              radius: 15, color: kPrimaryColor))
                      : _buildOrdersEmptyState(context)))
              : _buildDesktopMasterDetail(context, dataSource),
        ),
        _buildBottomBarRow(context),
      ],
    ));
  }

  Widget _buildBottomBarRow(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    // Refund actions live directly in the order detail panel
    // (_buildRefundActions) and the mobile order sheet, so this footer only
    // hosts the "load more" pager.
    final showLoadMore = refundOrders.length < 20;
    if (!showLoadMore) return const SizedBox.shrink();

    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(
            top: BorderSide(color: theme.dividerColor.withValues(alpha: 0.25))),
        boxShadow: [
          BoxShadow(
            color: kBlackColor.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: kPaddingSmall),
          child: Row(
            children: [
              OutlinedButton.icon(
                onPressed: () {
                  if (isLoading) return;
                  offset += 15;
                  setState(() => isLoading = true);
                  fetchOrders();
                },
                icon: isLoading
                    ? const SizedBox(
                        width: 15,
                        height: 15,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.expand_more_rounded, size: 18),
                label: LocaleText("load_more"),
                style: OutlinedButton.styleFrom(
                  foregroundColor: cs.primary,
                  side: BorderSide(color: cs.primary.withValues(alpha: 0.4)),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  padding: EdgeInsets.symmetric(
                      horizontal: kPaddingMedium, vertical: 13),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ───────────────────── Mobile / small-screen refund card ──────────────────
  // Same visual language as the shared OrderCard (Orders / Current Orders) —
  // icon, order #, status badge, prominent total, info chips, expand chevron —
  // but expanding reveals the refund detail (lines, payments, refund actions)
  // inline, mirroring the desktop accordion. Replaces the old tap→bottom-sheet
  // flow so phone and desktop behave the same way.
  Widget _buildRefundMobileCard(BuildContext context, Map order, int index) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final primary = cs.primary;
    final textColor = cs.onSurface;
    final expanded = _expandedOrderId == order["order_id"];

    final orderNo = order["order_no"]?.toString() ?? '';
    String formattedDate = (order["order_date"] ?? '').toString();
    try {
      formattedDate = Utils.formatDate(DateTime.parse(formattedDate));
    } catch (_) {}
    final total = Utils.formatCurrency(
        'c',
        double.tryParse(
                (order["total"] ?? order["totalAmount"] ?? 0).toString()) ??
            0);
    final status =
        (order["orderStatusName"] ?? '').toString().split('=').first.trim();
    final employee =
        (order["employeeName"] ?? order["employee"] ?? '').toString();
    final branch = (order["branch"] ?? '').toString();
    final orderTypeId = order["order_type_id"] ?? 0;
    String orderType;
    try {
      orderType = OrderType.values.elementAt(orderTypeId).name;
    } catch (_) {
      orderType = 'Unknown';
    }
    Color statusColor = kGreenColor;
    if (status.contains("OnHold")) {
      statusColor = kOrangeColor;
    } else if (status.contains("Closed")) {
      statusColor = kRedColor;
    } else if (status.contains("Deleted")) {
      statusColor = _kRefundDanger;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: expanded
              ? primary.withValues(alpha: 0.35)
              : kBlackColor.withValues(alpha: 0.04),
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
              InkWell(
                onTap: () => _toggleAccordionRow(order),
                borderRadius: BorderRadius.circular(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(kPaddingSmall),
                          decoration: BoxDecoration(
                            color: primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(Icons.receipt_long_rounded,
                              color: primary, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Order #$orderNo",
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: textColor)),
                              const SizedBox(height: 4),
                              Text(formattedDate,
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: textColor.withValues(alpha: 0.7))),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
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
                                fontSize: 11,
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                        const SizedBox(width: 6),
                        AnimatedRotation(
                          turns: expanded ? 0.5 : 0,
                          duration: const Duration(milliseconds: 200),
                          child: Icon(Icons.expand_more_rounded,
                              color: textColor.withValues(alpha: 0.45),
                              size: 24),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Divider(
                        height: 1,
                        thickness: 1,
                        color: kBlackColor.withValues(alpha: 0.06)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Text(Locales.string(context, "Total"),
                            style: TextStyle(
                                fontSize: 13,
                                color: textColor.withValues(alpha: 0.6),
                                fontWeight: FontWeight.w500)),
                        const Spacer(),
                        Text(total,
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: primary,
                                fontFeatures: const [
                                  FontFeature.tabularFigures()
                                ])),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _refundInfoChip(Icons.person_rounded,
                            employee.isNotEmpty ? employee : "No Employee"),
                        _refundInfoChip(Icons.category_rounded, orderType),
                        if (branch.isNotEmpty)
                          _refundInfoChip(Icons.store_rounded, branch),
                      ],
                    ),
                  ],
                ),
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                alignment: Alignment.topCenter,
                child: expanded
                    ? _buildMobileRefundDetail(theme)
                    : const SizedBox(width: double.infinity),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _refundInfoChip(IconData icon, String label) {
    final textColor = Theme.of(context).colorScheme.onSurface;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: textColor.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: textColor.withValues(alpha: 0.1)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: textColor.withValues(alpha: 0.7)),
          const SizedBox(width: 4),
          Text(label,
              style: TextStyle(
                  fontSize: 11,
                  color: textColor.withValues(alpha: 0.8),
                  fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  /// Inline refund detail revealed when a mobile card is expanded — the same
  /// content the old bottom sheet used (lines, payments, refund actions).
  Widget _buildMobileRefundDetail(ThemeData theme) {
    final cs = theme.colorScheme;
    final showActions = !isLoadingPayments &&
        (!isPartialRefund || selectedRefundLines.isNotEmpty);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Divider(height: 1, color: theme.dividerColor.withValues(alpha: 0.3)),
          const SizedBox(height: 6),
          if (isPartialRefund) ...[
            _mobileSectionHeader(
                "Selected Lines", selectedRefundLines.length, _kRefundDanger),
            DragTarget<Map>(
              onWillAcceptWithDetails: (d) =>
                  !selectedRefundLines.contains(d.data),
              onAcceptWithDetails: (d) => _moveLineToSelected(d.data),
              builder: (context, candidate, rejected) {
                final hovering = candidate.isNotEmpty;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 140),
                  decoration: hovering
                      ? BoxDecoration(
                          color: _kRefundDanger.withValues(alpha: 0.06),
                          borderRadius: appSurfaceRadius,
                          border: Border.all(
                              color: _kRefundDanger.withValues(alpha: 0.4),
                              width: 1.5),
                        )
                      : null,
                  child: selectedRefundLines.isEmpty
                      ? _mobileHint(
                          Locales.string(context, "tap_a_line_to_add_to_refund"))
                      : Column(
                          children: selectedRefundLines.map((l) {
                            final line = l as Map;
                            final card = _buildLineCard(line,
                                inSelectedList: true,
                                theme: theme,
                                interactive: true);
                            return Draggable<Map>(
                              data: line,
                              feedback: Material(
                                color: kTransparentColor,
                                child: SizedBox(
                                  width: 320,
                                  child: _buildLineCard(line,
                                      inSelectedList: true,
                                      theme: theme,
                                      dragging: true),
                                ),
                              ),
                              childWhenDragging:
                                  Opacity(opacity: 0.35, child: card),
                              child: card,
                            );
                          }).toList(),
                        ),
                );
              },
            ),
            if (selectedRefundLines.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
                child: Row(
                  children: [
                    LocaleText("refund_total",
                        style: TextStyle(
                            color: cs.onSurfaceVariant,
                            fontSize: 13,
                            fontWeight: FontWeight.w600)),
                    const Spacer(),
                    Text(Utils.formatCurrency("c", _selectedLinesTotal),
                        style: const TextStyle(
                            color: _kRefundDanger,
                            fontSize: 15,
                            fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
            Divider(
                height: 1, color: theme.dividerColor.withValues(alpha: 0.3)),
          ],
          _mobileSectionHeader(
              "Order Lines", refundLines.length, kPrimaryColor),
          DragTarget<Map>(
            onWillAcceptWithDetails: (d) => !refundLines.contains(d.data),
            onAcceptWithDetails: (d) => _moveLineToOrder(d.data),
            builder: (context, candidate, rejected) {
              final hovering = candidate.isNotEmpty;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 140),
                decoration: hovering
                    ? BoxDecoration(
                        color: kPrimaryColor.withValues(alpha: 0.06),
                        borderRadius: appSurfaceRadius,
                        border: Border.all(
                            color: kPrimaryColor.withValues(alpha: 0.4),
                            width: 1.5),
                      )
                    : null,
                child: refundLines.isEmpty
                    ? _mobileHint(Locales.string(context, "No order lines"))
                    : Column(
                        children: refundLines.map((l) {
                          final line = l as Map;
                          final card = _buildLineCard(line,
                              inSelectedList: false,
                              theme: theme,
                              interactive: isPartialRefund);
                          if (!isPartialRefund) return card;
                          return Draggable<Map>(
                            data: line,
                            feedback: Material(
                              color: kTransparentColor,
                              child: SizedBox(
                                width: 320,
                                child: _buildLineCard(line,
                                    inSelectedList: false,
                                    theme: theme,
                                    dragging: true),
                              ),
                            ),
                            childWhenDragging:
                                Opacity(opacity: 0.35, child: card),
                            child: card,
                          );
                        }).toList(),
                      ),
              );
            },
          ),
          Divider(height: 1, color: theme.dividerColor.withValues(alpha: 0.3)),
          _mobileSectionHeader("Payments", orderPayments.length, kPrimaryColor),
          if (isLoadingPayments)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CupertinoActivityIndicator()),
            )
          else if (orderPayments.isEmpty)
            _mobileHint(Locales.string(context, "no_payments"))
          else
            ...orderPayments.map((p) => _buildPaymentRow(p as Map)),
          if (showActions) ...[
            const SizedBox(height: 10),
            _buildRefundActions(context),
          ],
        ],
      ),
    );
  }

  void refundOrderFunction({
    required int selectedPaymentType,
    bool useSamePayment = false,
    bool isCashRefund = false,
  }) async {
    if (isLoadingRefund) return;

    if (selectedRefundOrder == null) {
      _showRefundError(Locales.string(context, "please_select_an_order_first"));
      return;
    }

    // Error prevention: a partial refund needs at least one selected line.
    if (isPartialRefund && selectedRefundLines.isEmpty) {
      _showRefundError(
          Locales.string(context, "add_at_least_one_line_to_refund"));
      return;
    }

    final refundAmount = isPartialRefund
        ? _selectedLinesTotal
        : (double.tryParse((selectedRefundOrder?["total"] ??
                    selectedRefundOrder?["totalAmount"] ??
                    0)
                .toString()) ??
            0);

    // Confirmation: refunds move money and cannot be undone.
    final confirmed = await _confirmRefund(refundAmount);
    if (confirmed != true) return;

    setState(() {
      isLoadingRefund = true;
    });

    try {
      // Get useResolution administration parameter
      Map? useResolutionAdmin = getLocalAdministrationByName(useResolutionKey);
      bool useResolution = useResolutionAdmin?["administrationValue"]
                  ?.toString()
                  .toLowerCase() ==
              "true" ||
          false;

      // Build base request body
      Map<String, dynamic> body = {
        "orderId": selectedRefundOrder?["order_id"],
        "employeeId": signedUser?.employeeId ?? nullId,
        "stationId": stationId,
        "cashtrayId": cashTrayId,
        "returnInventoryId": selectedInventory?["inventoryListId"] ?? nullId,
        "isCashRefund": isCashRefund,
        "electronicResolution": true,
        "throwOutProducts": true,
        "addChildItemsWhenSellPackageProduct": true,
        "updateInventory": true,
        "useSamePayment": useSamePayment,
        "useResolution": useResolution,
        "exportOrderAsJson": true,
        "printReport": false,
        "saveInServer": true,
        "returnReport": true,
        "printInServer": false,
        "compressReport": true,
        "convertImagesToJpeg": true,
        "reportFormat": 0,
        "pdfJpegImageQuality": 25
      };

      Map<String, dynamic>? result;

      if (isPartialRefund) {
        // Partial refund - add orderLineIds
        body["orderLineIds"] = selectedRefundLines
            .map((line) => line["order_lines_id"].toString())
            .toList();

        if (useSamePayment) {
          // Refund the selected lines back to the original payment method(s).
          result = await _refundRepository.refundPartialOrderSamePayment(body);
        } else if (isCashRefund) {
          result = await _refundRepository.refundPartialOrderAsCash(body);
        } else {
          result = await _refundRepository.refundPartialOrderAsCreditNote(body);
        }
      } else {
        // Entire order refund
        if (useSamePayment) {
          // Refund the whole order back to the original payment method(s).
          // body["useSamePayment"] is already true from the base body above.
          result = await _refundRepository.refundEntireOrderSamePayment(body);
        } else if (isCashRefund) {
          // Refund as cash order
          body["useSamePayment"] = false;
          result = await _refundRepository.refundEntireOrderAsCashOrder(body);
        } else {
          // Refund as credit note
          body["useSamePayment"] = false;
          result = await _refundRepository.refundEntireOrderAsCreditNote(body);
        }
      }

      if (result["isSuccessful"] ?? false) {
        if (isPartialRefund) {
          // Update the order by removing selected lines
          int orderIndex = refundOrders.indexOf(selectedRefundOrder);
          if (orderIndex != -1) {
            for (var line in selectedRefundLines) {
              if (selectedRefundOrder?["lines"] != null) {
                selectedRefundOrder?["lines"].remove(line);
              }
            }
            refundOrders[orderIndex] = selectedRefundOrder;
          }
        } else {
          // Remove entire order
          refundOrders.remove(selectedRefundOrder);
          selectedRefundOrder = null;
          _expandedOrderId = null; // collapse the (now removed) accordion row
          orderPayments.clear();
          refundLines.clear();
          selectedRefundLines.clear();
        }

        setState(() {
          isLoadingRefund = false;
        });
        _showRefundSuccess(refundAmount);
      } else {
        _showRefundError(result["message"]?.toString() ??
            Locales.string(context, "could_not_process_refund"));
        setState(() {
          isLoadingRefund = false;
        });
      }
    } catch (error) {
      _showRefundError(
          Locales.string(context, "could_not_process_refund_network"));
      setState(() {
        isLoadingRefund = false;
      });
    }
  }

  /// Confirmation dialog before an irreversible refund (money operation).
  Future<bool?> _confirmRefund(double amount) {
    final cs = Theme.of(context).colorScheme;
    final amountStr = Utils.formatCurrency('c', amount);
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: cs.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        icon: const Icon(Icons.assignment_return_rounded,
            color: kPrimaryColor, size: 30),
        title: Text(Locales.string(context, "confirm_refund"),
            style: TextStyle(
                color: cs.onSurface,
                fontWeight: FontWeight.w800,
                fontSize: 18)),
        content: Text(
          "${Locales.string(context, "you_are_about_to_refund")} $amountStr "
          "${isPartialRefund ? Locales.string(context, "refund_for_selected_lines") : Locales.string(context, "refund_for_entire_order")}. "
          "${Locales.string(context, "this_cant_be_undone")}",
          textAlign: TextAlign.center,
          style: TextStyle(color: cs.onSurfaceVariant, fontSize: 14),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(Locales.string(context, "cancel"),
                style: TextStyle(color: cs.onSurfaceVariant)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: kPrimaryColor,
              foregroundColor: kWhiteColor,
              elevation: 0,
              padding:
                  EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            ),
            child: Text("${Locales.string(context, "refund")} $amountStr",
                style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  /// Green confirmation snackbar — NOT gated by the global error-suppression
  /// flag, so a money operation always confirms its outcome.
  void _showRefundSuccess(double amount) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Row(children: [
          const Icon(Icons.check_circle, color: kWhiteColor, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
                "${Locales.string(context, "refund_processed")} · ${Utils.formatCurrency('c', amount)}",
                style: const TextStyle(
                    color: kWhiteColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 15)),
          ),
        ]),
        backgroundColor: _kRefundSuccess,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
        showCloseIcon: true,
      ));
  }

  /// Red failure snackbar — also bypasses error suppression.
  void _showRefundError(String message) {
    if (!mounted) return;
    var msg = message.split('\n').first.trim();
    if (msg.isEmpty) {
      msg = "We couldn't process this refund. Please try again.";
    }
    if (msg.length > 160) msg = '${msg.substring(0, 160).trim()}…';
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Row(children: [
          const Icon(Icons.error_outline, color: kWhiteColor, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(msg,
                style: const TextStyle(
                    color: kWhiteColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 15)),
          ),
        ]),
        backgroundColor: _kRefundDanger,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
        showCloseIcon: true,
      ));
  }

  void addRefundLine() async {
    if (selectedOrderLine == null) {
      showError("Please select an order line first", context);
      return;
    }

    if (selectedRefundLines.contains(selectedOrderLine)) {
      showError("Line already added!", context);
      return;
    }

    if (mounted) {
      setState(() {
        refundLines.remove(selectedOrderLine);
        selectedRefundLines.add(selectedOrderLine);
      });
    }
  }

  // ───────────────── Drag & drop between Order Lines / Selected Lines ─────────

  /// Move a line into the "Selected Lines" (to-be-refunded) list.
  void _moveLineToSelected(Map line) {
    if (selectedRefundLines.contains(line)) return;
    setState(() {
      refundLines.remove(line);
      selectedRefundLines.add(line);
      if (selectedOrderLine == line) selectedOrderLine = null;
    });
  }

  /// Move a line back into the "Order Lines" list.
  void _moveLineToOrder(Map line) {
    if (refundLines.contains(line)) return;
    setState(() {
      selectedRefundLines.remove(line);
      refundLines.add(line);
    });
  }

  double get _selectedLinesTotal {
    var total = 0.0;
    for (final l in selectedRefundLines) {
      total += double.tryParse((l["total"] ?? 0).toString()) ?? 0;
    }
    return total;
  }

  /// Visual card for a single order line (reused for the list item, the drag
  /// feedback, and the "while dragging" placeholder).
  Widget _buildLineCard(Map line,
      {required bool inSelectedList,
      required ThemeData theme,
      bool dragging = false,
      bool interactive = true}) {
    final cs = theme.colorScheme;
    final onSurf = cs.onSurface;
    final onSurfVariant = cs.onSurfaceVariant;
    final accent = inSelectedList ? _kRefundDanger : cs.primary;
    final name = (line["product_name"] ?? "").toString();
    final qty = (line["quantity"] ?? "").toString();
    final price = (line["price"] ?? "").toString();
    final total = (line["total"] ?? "").toString();

    return Container(
      margin: EdgeInsets.fromLTRB(10, 4, 10, 4),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: dragging ? accent : theme.dividerColor.withValues(alpha: 0.4),
          width: dragging ? 1.5 : 1,
        ),
        boxShadow: dragging
            ? [
                BoxShadow(
                  color: kBlackColor.withValues(alpha: 0.18),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: kPaddingSmall),
        child: Row(
          children: [
            if (interactive) ...[
              Icon(Icons.drag_indicator, size: 20, color: onSurfVariant),
              const SizedBox(width: 4),
            ],
            Container(
              constraints: const BoxConstraints(minWidth: 32),
              padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 4),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text('×$qty',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: accent,
                      fontWeight: FontWeight.w800,
                      fontSize: 13)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          color: onSurf,
                          fontWeight: FontWeight.w700,
                          fontSize: 14)),
                  const SizedBox(height: 2),
                  Text(
                      '${Utils.formatCurrency("c", double.tryParse(price) ?? 0)} ${Locales.string(context, "each")}',
                      style: TextStyle(color: onSurfVariant, fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(Utils.formatCurrency("c", double.tryParse(total) ?? 0),
                style: TextStyle(
                    color: onSurf, fontWeight: FontWeight.w800, fontSize: 14)),
            if (interactive) ...[
              const SizedBox(width: 2),
              Tooltip(
                message: inSelectedList
                    ? 'Remove from refund'
                    : 'Add to refund',
                child: InkResponse(
                  radius: 24,
                  onTap: () => inSelectedList
                      ? _moveLineToOrder(line)
                      : _moveLineToSelected(line),
                  // 44×44 hit area for accessible touch targets (WCAG 2.5.5).
                  child: SizedBox(
                    width: 44,
                    height: 44,
                    child: Center(
                      child: Container(
                        width: 30,
                        height: 30,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                            inSelectedList
                                ? Icons.close_rounded
                                : Icons.arrow_forward_rounded,
                            size: 18,
                            color: accent),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// A draggable list of lines that also accepts drops (drag a line in/out).
  Widget _buildLinesPanel({
    required String titleKey,
    required List lines,
    required bool isSelectedList,
    required ThemeData theme,
    bool interactive = true,
  }) {
    final cs = theme.colorScheme;
    final accent = isSelectedList ? _kRefundDanger : cs.primary;

    return DragTarget<Map>(
      onWillAcceptWithDetails: (d) => interactive &&
          (isSelectedList
              ? !selectedRefundLines.contains(d.data)
              : !refundLines.contains(d.data)),
      onAcceptWithDetails: (d) => isSelectedList
          ? _moveLineToSelected(d.data)
          : _moveLineToOrder(d.data),
      builder: (context, candidate, rejected) {
        final hovering = candidate.isNotEmpty;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          margin: EdgeInsets.all(6),
          decoration: BoxDecoration(
            color:
                hovering ? accent.withValues(alpha: 0.06) : cs.surfaceContainerHigh,
            borderRadius: appSurfaceRadius,
            border: Border.all(
              color: hovering ? accent : theme.dividerColor.withValues(alpha: 0.3),
              width: hovering ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(12, 10, 12, 8),
                child: Row(
                  children: [
                    Icon(
                        isSelectedList
                            ? Icons.assignment_return_outlined
                            : Icons.receipt_long_outlined,
                        size: 18,
                        color: accent),
                    const SizedBox(width: 8),
                    LocaleText(titleKey,
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: cs.onSurface)),
                    const Spacer(),
                    Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 9, vertical: 3),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Text('${lines.length}',
                          style: TextStyle(
                              color: accent,
                              fontWeight: FontWeight.w800,
                              fontSize: 12)),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: theme.dividerColor.withValues(alpha: 0.3)),
              Expanded(
                child: lines.isEmpty
                    ? _buildEmptyLinesHint(
                        isSelectedList, hovering, accent, theme)
                    : ListView.builder(
                        controller: isSelectedList
                            ? selectedLinesScrollController
                            : linesScrollController,
                        padding: EdgeInsets.symmetric(vertical: 6),
                        itemCount: lines.length,
                        itemBuilder: (context, index) {
                          final line = lines[index] as Map;
                          final card = _buildLineCard(line,
                              inSelectedList: isSelectedList,
                              theme: theme,
                              interactive: interactive);
                          if (!interactive) return card;
                          return Draggable<Map>(
                            data: line,
                            feedback: Material(
                              color: kTransparentColor,
                              child: SizedBox(
                                width: 320,
                                child: _buildLineCard(line,
                                    inSelectedList: isSelectedList,
                                    theme: theme,
                                    dragging: true),
                              ),
                            ),
                            childWhenDragging:
                                Opacity(opacity: 0.35, child: card),
                            child: card,
                          );
                        },
                      ),
              ),
              if (isSelectedList && selectedRefundLines.isNotEmpty)
                Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    border: Border(
                        top: BorderSide(
                            color: theme.dividerColor.withValues(alpha: 0.3))),
                  ),
                  child: Row(
                    children: [
                      LocaleText("refund_total",
                          style: TextStyle(
                              color: cs.onSurfaceVariant,
                              fontSize: 13,
                              fontWeight: FontWeight.w600)),
                      const Spacer(),
                      Text(Utils.formatCurrency("c", _selectedLinesTotal),
                          style: TextStyle(
                              color: accent,
                              fontSize: 16,
                              fontWeight: FontWeight.w800)),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyLinesHint(
      bool isSelectedList, bool hovering, Color accent, ThemeData theme) {
    final cs = theme.colorScheme;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
                isSelectedList
                    ? Icons.move_to_inbox_outlined
                    : Icons.inbox_outlined,
                size: 42,
                color: hovering ? accent : cs.onSurfaceVariant),
            const SizedBox(height: 10),
            Text(
              isSelectedList
                  ? Locales.string(context, "drag_lines_here_to_refund")
                  : Locales.string(context, "No order lines"),
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: cs.onSurfaceVariant,
                  fontSize: 13,
                  fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  // ───────────────────────── Premium desktop master–detail ─────────────────

  /// Shared order-selection logic (used by accordion row taps).
  ///
  /// The selection itself (setting [selectedRefundOrder]) happens in
  /// [_toggleAccordionRow] synchronously; this method only loads the
  /// authoritative lines + payments. It must never bail before the row has a
  /// backing order, otherwise a refund would wrongly report "select an order
  /// first" even though the row looks selected.
  Future<void> _selectRefundOrder(Map order) async {
    final orderId = order["order_id"];
    // Optimistically use any lines already attached to the list row.
    final inlineLines = (order["lines"] is List) ? order["lines"] as List : [];
    if (!mounted) return;
    setState(() {
      selectedRefundOrder = order;
      refundLines = List.from(inlineLines);
      selectedRefundLines = [];
      selectedOrderLine = null;
      isLoadingPayments = true;
    });

    // Fetch the authoritative lines + payments for the order. The list endpoint
    // doesn't always include lines, which left "Order Lines" empty.
    final results = await Future.wait([
      getOrderLinesByOrderId(orderId).catchError((_) => <dynamic>[]),
      getPaymentsByOrderId(orderId).catchError((_) => <dynamic>[]),
    ]);
    final fetchedLines = results[0];
    final fetchedPayments = results[1];

    // Ignore results for a row the user has since collapsed or switched away
    // from — a slow fetch must not overwrite the now-current selection.
    if (!mounted || _expandedOrderId != orderId) return;
    setState(() {
      if (fetchedLines.isNotEmpty) {
        refundLines = fetchedLines;
        // keep the order's own lines in sync (used by partial-refund removal).
        order["lines"] = fetchedLines;
      }
      orderPayments = fetchedPayments;
      isLoadingPayments = false;
    });
  }

  BoxDecoration _panelDecoration(BuildContext context) {
    final theme = Theme.of(context);
    return BoxDecoration(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: theme.dividerColor.withValues(alpha: 0.25)),
      boxShadow: [
        BoxShadow(
          color: kBlackColor.withValues(alpha: 0.04),
          blurRadius: 14,
          offset: const Offset(0, 6),
        ),
      ],
    );
  }

  /// Desktop body. Now an expand/collapse accordion (consistent with the
  /// Orders / Current Orders screens) instead of a master–detail split.
  Widget _buildDesktopMasterDetail(
      BuildContext context, OrderDataSource dataSource) {
    return _buildRefundAccordion(context);
  }

  // ───────────────────────── Desktop refund accordion ──────────────────────
  // One full-width list. Tapping a row expands it in place to reveal that
  // order's lines, payments and refund actions — reusing the same panels the
  // old detail pane used, so the refund flow is unchanged.

  /// Expand a row (selecting its order + loading lines/payments) or collapse it.
  void _toggleAccordionRow(Map order) {
    final id = order["order_id"];
    if (_expandedOrderId == id) {
      setState(() {
        _expandedOrderId = null;
        selectedRefundOrder = null;
        selectedRefundLines = [];
        isLoadingPayments = false;
      });
      return;
    }
    // Select synchronously so the expanded row always has a backing order, even
    // if the lines/payments fetch below is still in flight.
    setState(() {
      _expandedOrderId = id;
      selectedRefundOrder = order;
      selectedRefundLines = [];
    });
    _selectRefundOrder(order); // loads lines + payments into shared state
  }

  Widget _buildRefundAccordion(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
      child: Container(
        decoration: _panelDecoration(context),
        clipBehavior: Clip.antiAlias,
        child: refundOrders.isEmpty
            ? (isLoading
                ? const Center(
                    child: CupertinoActivityIndicator(
                        radius: 15, color: kPrimaryColor))
                : _buildOrdersEmptyState(context))
            : Column(
                children: [
                  _buildRefundTableHeader(context),
                  Expanded(
                    child: ListView.builder(
                      controller: scrollController,
                      padding: const EdgeInsets.only(bottom: 8),
                      itemCount: refundOrders.length,
                      itemBuilder: (context, index) => _buildRefundAccordionRow(
                          context, refundOrders[index] as Map, index),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildRefundTableHeader(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    Widget h(String key, int flex, {bool numeric = false}) => Expanded(
          flex: flex,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: LocaleText(
              key,
              textAlign: numeric ? TextAlign.right : TextAlign.left,
              style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface),
            ),
          ),
        );
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.4),
        border: Border(
            bottom:
                BorderSide(color: theme.dividerColor.withValues(alpha: 0.4))),
      ),
      child: Row(
        children: [
          const SizedBox(width: _rcChevW),
          h('order no', _rcNo),
          h('order date', _rcDate),
          h('order Type', _rcType),
          h('status', _rcStatus),
          h('total', _rcTotal, numeric: true),
        ],
      ),
    );
  }

  Widget _accCell(BuildContext context, String value, int flex,
      {bool bold = false, bool numeric = false}) {
    final cs = Theme.of(context).colorScheme;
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
          style: TextStyle(
            fontSize: 13,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
            color: empty ? kGreyColor : cs.onSurface,
          ),
        ),
      ),
    );
  }

  Widget _buildRefundAccordionRow(BuildContext context, Map order, int index) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final expanded = _expandedOrderId == order["order_id"];

    final orderNo = order["order_no"]?.toString() ?? '';
    String dateStr = order["order_date"]?.toString() ?? '';
    try {
      dateStr = Utils.formatDate(DateTime.parse(dateStr));
    } catch (_) {}
    final total = Utils.formatCurrency(
        'c',
        double.tryParse(
                (order["total"] ?? order["totalAmount"] ?? 0).toString()) ??
            0);
    final statusName =
        (order["orderStatusName"] ?? '').toString().split('=').first.trim();
    final orderTypeId = order["order_type_id"] ?? 0;
    String orderTypeName;
    try {
      orderTypeName = OrderType.values.elementAt(orderTypeId).name;
    } catch (_) {
      orderTypeName = 'Unknown';
    }

    return Container(
      color: expanded
          ? kPrimaryColor.withValues(alpha: 0.05)
          : (index.isOdd
              ? cs.surfaceContainerHighest.withValues(alpha: 0.25)
              : kTransparentColor),
      child: Column(
        children: [
          InkWell(
            onTap: () => _toggleAccordionRow(order),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 46),
                child: Row(
                  children: [
                    SizedBox(
                      width: _rcChevW,
                      child: AnimatedRotation(
                        turns: expanded ? 0.25 : 0,
                        duration: const Duration(milliseconds: 200),
                        child: Icon(Icons.chevron_right_rounded,
                            size: 20, color: kGreyColor),
                      ),
                    ),
                    _accCell(context, '#$orderNo', _rcNo, bold: true),
                    _accCell(context, dateStr, _rcDate),
                    Expanded(
                      flex: _rcType,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: cs.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(100),
                            ),
                            child: LocaleText(orderTypeName,
                                style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: cs.onSurface)),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: _rcStatus,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 9, vertical: 4),
                            decoration: BoxDecoration(
                              color: kPrimaryColor.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(statusName.toUpperCase(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.4,
                                    color: kPrimaryColor)),
                          ),
                        ),
                      ),
                    ),
                    _accCell(context, total, _rcTotal,
                        numeric: true, bold: true),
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
                ? _buildAccordionExpandedDetail(context)
                : const SizedBox(width: double.infinity),
          ),
          Divider(
              height: 1,
              thickness: 0.7,
              color: theme.dividerColor.withValues(alpha: 0.4)),
        ],
      ),
    );
  }

  /// The inline detail revealed under an expanded row: order lines (selectable
  /// in partial mode), payments and the refund action buttons. Reuses the exact
  /// panels the old right-hand detail pane used.
  Widget _buildAccordionExpandedDetail(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.fromLTRB(_rcChevW + 12, 2, 16, 16),
      height: 380,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: _buildLinesPanel(
                    titleKey: "Order Lines",
                    lines: refundLines,
                    isSelectedList: false,
                    interactive: isPartialRefund,
                    theme: theme,
                  ),
                ),
                if (isPartialRefund)
                  Expanded(
                    child: _buildLinesPanel(
                      titleKey: "Selected Lines",
                      lines: selectedRefundLines,
                      isSelectedList: true,
                      interactive: true,
                      theme: theme,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(width: 300, child: _buildPaymentsAndActions(context)),
        ],
      ),
    );
  }

  Widget _buildOrdersEmptyState(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.receipt_long_outlined,
                size: 56, color: cs.onSurfaceVariant),
            const SizedBox(height: 14),
            Text(Locales.string(context, "no_refundable_orders"),
                style: TextStyle(
                    color: cs.onSurface,
                    fontSize: 16,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(Locales.string(context, "refundable_orders_hint"),
                textAlign: TextAlign.center,
                style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13)),
          ],
        ),
      ),
    );
  }

  // ───────────────────────── Mobile / tablet order sheet ───────────────────

  Widget _mobileSectionHeader(String titleKey, int count, Color accent) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(14, 12, 14, 6),
      child: Row(
        children: [
          LocaleText(titleKey,
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: cs.onSurface)),
          const SizedBox(width: 8),
          Container(
            padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 2),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(100),
            ),
            child: Text('$count',
                style: TextStyle(
                    color: accent, fontWeight: FontWeight.w800, fontSize: textSmallStyle.fontSize)),
          ),
        ],
      ),
    );
  }

  Widget _mobileHint(String text) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Center(
        child: Text(text,
            textAlign: TextAlign.center,
            style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13)),
      ),
    );
  }

  Widget _buildPaymentRow(Map payment) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final name = _getPaymentDisplayName(payment);
    final received = _getPaymentReceivedAmount(payment);
    final pt = (payment["payment_type"] ?? 0) as int;
    final pc = _getPaymentColor(pt);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: pc.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(_getPaymentIcon(pt), size: 15, color: pc),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 13, color: cs.onSurface)),
          ),
          Text(Utils.formatCurrency("c", received),
              style: TextStyle(
                  fontSize: 13,
                  color: cs.onSurface,
                  fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  Widget _buildPaymentsAndActions(BuildContext context) {
    return Column(
      children: [
        Expanded(child: _buildPaymentsPanel(context)),
        const SizedBox(height: 8),
        _buildRefundActions(context),
      ],
    );
  }

  Widget _buildPaymentsPanel(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final onSurf = cs.onSurface;
    final onSurfVariant = cs.onSurfaceVariant;
    return Container(
      decoration: BoxDecoration(
        color: cs.surfaceContainerHigh,
        borderRadius: appSurfaceRadius,
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(12, 10, 12, 8),
            child: Row(
              children: [
                Icon(Icons.account_balance_wallet_outlined,
                    size: 18, color: kPrimaryColor),
                const SizedBox(width: 8),
                LocaleText("Payments",
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: onSurf)),
                const Spacer(),
                if (orderPayments.isNotEmpty)
                  Container(
                    padding: EdgeInsets.symmetric(
                        horizontal: 9, vertical: 3),
                    decoration: BoxDecoration(
                      color: kPrimaryColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Text('${orderPayments.length}',
                        style: TextStyle(
                            color: kPrimaryColor,
                            fontWeight: FontWeight.w800,
                            fontSize: 12)),
                  ),
              ],
            ),
          ),
          Divider(height: 1, color: theme.dividerColor.withValues(alpha: 0.3)),
          Expanded(
            child: isLoadingPayments
                ? const Center(child: CupertinoActivityIndicator())
                : orderPayments.isEmpty
                    ? Center(
                        child: Text(Locales.string(context, "no_payments"),
                            style: TextStyle(
                                color: onSurfVariant, fontSize: 13)))
                    : ListView.builder(
                        controller: paymentsScrollController,
                        padding: EdgeInsets.symmetric(vertical: 4),
                        itemCount: orderPayments.length,
                        itemBuilder: (context, index) {
                          final payment = orderPayments[index] as Map;
                          final name = _getPaymentDisplayName(payment);
                          final received =
                              _getPaymentReceivedAmount(payment);
                          final pt = (payment["payment_type"] ?? 0) as int;
                          final pc = _getPaymentColor(pt);
                          return Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: kPaddingSmall, vertical: 6),
                            child: Row(
                              children: [
                                Container(
                                  width: 28,
                                  height: 28,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: pc.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(_getPaymentIcon(pt),
                                      size: 15, color: pc),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                          fontSize: 13, color: onSurf)),
                                ),
                                Text(Utils.formatCurrency("c", received),
                                    style: TextStyle(
                                        fontSize: 13,
                                        color: onSurf,
                                        fontWeight: FontWeight.w700)),
                              ],
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildRefundActions(BuildContext context) {
    if (isLoadingRefund) {
      return Padding(
        padding: EdgeInsets.all(kPaddingSmall),
        child: Center(child: CupertinoActivityIndicator()),
      );
    }
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    // Dominant, filled primary action (refund to the original payment method).
    Widget primaryBtn(String labelKey, IconData icon, VoidCallback onTap) {
      return SizedBox(
        height: 50,
        child: Material(
          color: kPrimaryColor,
          borderRadius: BorderRadius.circular(12),
          elevation: 1.5,
          shadowColor: kPrimaryColor.withValues(alpha: 0.4),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: kWhiteColor, size: 19),
                  const SizedBox(width: 10),
                  Flexible(
                    child: LocaleText(labelKey,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        style: textSmallWhiteStyle.copyWith(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                            height: 1.1)),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    // Subdued, tonal alternative actions — present but not competing.
    Widget tonalBtn(
        String labelKey, Color color, IconData icon, VoidCallback onTap) {
      return SizedBox(
        height: 46,
        child: Material(
          color: color.withValues(alpha: isDark ? 0.22 : 0.12),
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: color, size: 17),
                  const SizedBox(width: 8),
                  Flexible(
                    child: LocaleText(labelKey,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: color,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            height: 1.1)),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 2, bottom: 8),
          child: Text(
            Locales.string(context, "refund").toUpperCase(),
            style: TextStyle(
                color: cs.onSurfaceVariant,
                fontSize: textSmallStyle.fontSize,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8),
          ),
        ),
        // Primary action: refund back to the order's original payment method(s).
        // Shown alongside cash / credit note; the backend validates whether
        // same-payment applies to this order.
        primaryBtn("Refund As Same Payment", Icons.replay_rounded, () {
          refundOrderFunction(
              selectedPaymentType: 0,
              useSamePayment: true,
              isCashRefund: false);
        }),
        const SizedBox(height: 8),
        tonalBtn("Refund As Cash", _kRefundCash, Icons.payments_outlined, () {
          refundOrderFunction(
              selectedPaymentType: 0,
              useSamePayment: false,
              isCashRefund: true);
        }),
        const SizedBox(height: 8),
        tonalBtn("Refund As Credit Note", _kRefundCredit,
            Icons.note_alt_outlined, () {
          refundOrderFunction(
              selectedPaymentType: 10,
              useSamePayment: false,
              isCashRefund: false);
        }),
      ],
    );
  }

  IconData _getPaymentIcon(int paymentType) {
    switch (paymentType) {
      case 0: // Cash
        return Icons.money;
      case 1: // CreditCard
        return Icons.credit_card;
      case 2: // Check
        return Icons.receipt_long;
      case 3: // Account
        return Icons.account_balance;
      case 4: // DebitCard
        return Icons.credit_card;
      case 5: // Receipt
        return Icons.receipt;
      case 6: // GiftCards
        return Icons.card_giftcard;
      case 7: // FoodStamp
        return Icons.local_dining;
      case 8: // Coupons
        return Icons.local_offer;
      case 9: // Refunded
        return Icons.refresh;
      case 10: // CreditNote
        return Icons.note;
      case 11: // LoyalityPoints
        return Icons.stars;
      case 12: // ConfirmRequest
        return Icons.check_circle;
      case 13: // CashonDelivery
        return Icons.delivery_dining;
      case 14: // OnlinePayment
        return Icons.smartphone;
      case 15: // NONE
        return Icons.block;
      default:
        return Icons.payment;
    }
  }

  Color _getPaymentColor(int paymentType) {
    switch (paymentType) {
      case 0: // Cash
        return kGreenColor;
      case 1: // CreditCard
        return kBlueColor;
      case 2: // Check
        return kOrangeColor;
      case 3: // Account
        return kPrimaryColor;
      case 4: // DebitCard
        return kPrimaryColor;
      case 5: // Receipt
        return kGreyColor;
      case 6: // GiftCards
        return kPrimaryColor;
      case 7: // FoodStamp
        return kOrangeColor;
      case 8: // Coupons
        return kRedColor;
      case 9: // Refunded
        return kBlueAccentColor;
      case 10: // CreditNote
        return kBlueAccentColor;
      case 11: // LoyalityPoints
        return kOrangeColor;
      case 12: // ConfirmRequest
        return kGreenColor;
      case 13: // CashonDelivery
        return kBlueColor;
      case 14: // OnlinePayment
        return kBlueAccentColor;
      case 15: // NONE
        return kGreyColor;
      default:
        return kGreyColor;
    }
  }

  String _getPaymentTypeName(int paymentType) {
    switch (paymentType) {
      case 0:
        return "Cash";
      case 1:
        return "Credit Card";
      case 2:
        return "Check";
      case 3:
        return "Account";
      case 4:
        return "Debit Card";
      case 5:
        return "Receipt";
      case 6:
        return "Gift Cards";
      case 7:
        return "Food Stamp";
      case 8:
        return "Coupons";
      case 9:
        return "Refunded";
      case 10:
        return "Credit Note";
      case 11:
        return "Loyalty Points";
      case 12:
        return "Confirm Request";
      case 13:
        return "Cash on Delivery";
      case 14:
        return "Online Payment";
      case 15:
        return "NONE";
      default:
        return "Unknown";
    }
  }

  /// Display name for a payment from getPaymentsByOrderId (tries API keys then paymentTypes lookup).
  String _getPaymentDisplayName(Map payment) {
    final direct = (payment["Name"] ?? payment["name"] ?? payment["paymentTypeName"] ?? payment["payment_type_name"] ?? "").toString();
    if (direct.isNotEmpty) return direct;
    if (paymentTypes.isEmpty) return _getPaymentTypeName((payment["payment_type"] ?? 0) as int);
    try {
      final pt = paymentTypes.firstWhere(
        (e) => e["payments_type_id"] == payment["payments_type_id"],
        orElse: () => {},
      );
      return (pt["name"] ?? pt["payments_type_name"] ?? _getPaymentTypeName((pt["payment_type"] ?? 0) as int)).toString();
    } catch (_) {}
    return _getPaymentTypeName((payment["payment_type"] ?? 0) as int);
  }

  /// Received amount for a payment (e.g. receivedAmount / received_amount from API).
  double _getPaymentReceivedAmount(Map payment) {
    final v = payment["receivedAmount"] ?? payment["received_amount"] ?? 0;
    return (v is num) ? v.toDouble() : (double.tryParse(v.toString()) ?? 0.0);
  }

  Future<void> showPaymentSelectionDialog() async {
    if (orderPayments.isEmpty && paymentTypes.isEmpty) {
      showError("No payment methods available", context);
      return;
    }

    // Combine orderPayments and paymentTypes for selection
    List<Map> availablePayments = [];

    // Add order payments first
    for (var payment in orderPayments) {
      // Find corresponding payment type to get payment_type value
      Map? paymentType;
      if (paymentTypes.isNotEmpty) {
        try {
          paymentType = paymentTypes.firstWhere(
            (pt) => pt["payments_type_id"] == payment["payments_type_id"],
            orElse: () => {},
          );
        } catch (e) {
          paymentType = {};
        }
      } else {
        paymentType = {};
      }

      final ptValue = (paymentType != null && paymentType.isNotEmpty)
          ? (paymentType["payment_type"] ?? 0)
          : 0;

      availablePayments.add({
        "Name": payment["Name"] ?? "",
        "Amount": payment["Amount"] ?? 0,
        "payments_type_id": payment["payments_type_id"],
        "payment_type": ptValue,
        "payment_type_name": _getPaymentTypeName(ptValue),
        "isFromOrder": true,
      });
    }

    // Add payment types that are not already in orderPayments
    for (var paymentType in paymentTypes) {
      bool exists = orderPayments
          .any((p) => p["payments_type_id"] == paymentType["payments_type_id"]);
      if (!exists) {
        final ptValue = paymentType["payment_type"] ?? 0;
        availablePayments.add({
          "Name":
              paymentType["payments_type_name"] ?? paymentType["name"] ?? "",
          "Amount": 0,
          "payments_type_id": paymentType["payments_type_id"],
          "payment_type": ptValue,
          "payment_type_name": _getPaymentTypeName(ptValue),
          "isFromOrder": false,
        });
      }
    }

    if (availablePayments.isEmpty) {
      showError("No payment methods available", context);
      return;
    }

    final selected = await showDialog<Map>(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: appSurfaceRadius,
          ),
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.7,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Container(
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: kPrimaryColor,
                    borderRadius: BorderRadius.only(
                      topLeft: appSurfaceRadius.topLeft,
                      topRight: appSurfaceRadius.topLeft,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.payment,
                        color: kWhiteColor,
                        size: 28,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: LocaleText(
                          "Select Payment Method",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: kWhiteColor,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close, color: kWhiteColor),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),
                // Payment List
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    padding: EdgeInsets.all(12),
                    itemCount: availablePayments.length,
                    itemBuilder: (context, index) {
                      final payment = availablePayments[index];
                      final paymentType = payment["payment_type"] ?? 0;
                      final isSelected = selectedPayment != null &&
                          selectedPayment!["payments_type_id"] ==
                              payment["payments_type_id"];
                      final icon = _getPaymentIcon(paymentType);
                      final color = _getPaymentColor(paymentType);
                      final typeName = _getPaymentTypeName(paymentType);

                      return Card(
                        margin: EdgeInsets.symmetric(
                            horizontal: 4, vertical: 6),
                        elevation: isSelected ? 4 : 1,
                        shape: RoundedRectangleBorder(
                          borderRadius: appSurfaceRadius,
                          side: BorderSide(
                            color:
                                isSelected ? kPrimaryColor : kTransparentColor,
                            width: 2,
                          ),
                        ),
                        child: InkWell(
                          onTap: () {
                            Navigator.pop(context, payment);
                          },
                          borderRadius: appSurfaceRadius,
                          child: Padding(
                            padding: EdgeInsets.all(kPaddingMedium),
                            child: Row(
                              children: [
                                // Icon Container
                                Container(
                                  padding: EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: color.withValues(alpha: 0.1),
                                    borderRadius: appSurfaceRadius,
                                  ),
                                  child: Icon(
                                    icon,
                                    color: color,
                                    size: 28,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                // Payment Info
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        payment["Name"] ?? "",
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: kTextColor,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Container(
                                            padding: EdgeInsets.symmetric(
                                                horizontal: kPaddingSmall, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: color.withValues(alpha: 0.1),
                                              borderRadius:
                                                  appSurfaceRadius,
                                            ),
                                            child: Text(
                                              typeName,
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: color,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                          if (payment["isFromOrder"] &&
                                              (payment["Amount"] ?? 0) > 0) ...[
                                            const SizedBox(width: 8),
                                            Text(
                                              "\$${(payment["Amount"] is num ? (payment["Amount"] as num).toDouble() : 0.0).toStringAsFixed(2)}",
                                              style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                                color: kGreenColor,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                // Check Icon
                                if (isSelected)
                                  Icon(
                                    Icons.check_circle,
                                    color: kPrimaryColor,
                                    size: 28,
                                  )
                                else
                                  Icon(
                                    Icons.radio_button_unchecked,
                                    color: kGreyColor.withValues(alpha: 0.4),
                                    size: 24,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                // Footer
                Container(
                  padding: EdgeInsets.all(kPaddingMedium),
                  decoration: BoxDecoration(
                    color: kGreyColor.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.only(
                      bottomLeft: appSurfaceRadius.topLeft,
                      bottomRight: appSurfaceRadius.topLeft,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: LocaleText(
                          "Cancel",
                          style: TextStyle(color: kGreyColor.withValues(alpha: 0.7)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (selected != null) {
      setState(() {
        selectedPayment = selected;
      });
    }
  }
}
