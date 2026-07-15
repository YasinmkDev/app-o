import 'package:flutter/cupertino.dart';
import 'package:resturantpos/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:resturantpos/services/api_services.dart';

import '../../../constants.dart';
import '../../../global/global_functions.dart';
import '../../../global/global_vars.dart';
import '../../../pages/orders/closed_order.dart';
import '../../../pages/orders/new_order.dart';
import '../../../pages/orders/new_order_mobile.dart';
import '../../../utils.dart';
import '../inventory_themed_cards.dart';

class PurchaseOrders extends StatefulWidget {
  const PurchaseOrders({
    super.key,
    required this.itemId,
  });

  final String itemId;

  @override
  State<PurchaseOrders> createState() => _PurchaseOrdersState();
}

class _PurchaseOrdersState extends State<PurchaseOrders> {
  int offset = 0;
  final List<dynamic> purchaseOrders = [];
  final scrollController = ScrollController();
  bool isLoadingMore = false;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    scrollController.addListener(_scrollListener);
    fetchOrders(reset: true);
  }

  @override
  void dispose() {
    scrollController.removeListener(_scrollListener);
    scrollController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant PurchaseOrders oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.itemId != oldWidget.itemId) {
      fetchOrders(reset: true);
    }
  }

  void _scrollListener() {
    if (isLoadingMore || !scrollController.hasClients) return;
    if (scrollController.position.pixels >=
        scrollController.position.maxScrollExtent - 120) {
      offset += 15;
      setState(() => isLoadingMore = true);
      fetchOrders();
    }
  }

  Future<void> fetchOrders({bool reset = false}) async {
    if (reset) {
      offset = 0;
      purchaseOrders.clear();
      setState(() => isLoading = true);
    }

    try {
      final newOrders = await getPurchaseOrdersByDynamicFilter(
        widget.itemId,
        offset,
        context,
      );

      if (reset) {
        purchaseOrders
          ..clear()
          ..addAll(sortAnything(
            List.from(newOrders),
            'order_date',
            descending: true,
          ));
      } else {
        purchaseOrders.addAll(newOrders);
      }
    } catch (err) {
      if (mounted) showError(err.toString(), context);
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
          isLoadingMore = false;
        });
      }
    }
  }

  void _openOrder(Map<String, dynamic> order) {
    if (order['order_status_id'] == 3) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ClosedOrderScreen(
            order: order,
            orderStatusId: order['order_status_id'],
          ),
        ),
      );
    } else {
      final useMobile = isMobileView ||
          getLocalAdministrationByName(orderUsingCartKey)?['administrationValue'] ==
              'true';
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => useMobile
              ? NewOrderMobileScreen(
                  order: order,
                  orderStatusId: order['order_status_id'],
                )
              : NewOrderScreen(
                  order: order,
                  orderStatusId: order['order_status_id'],
                ),
        ),
      );
    }
  }

  String _orderTypeLabel(int? typeId) {
    if (typeId == null) return '';
    try {
      if (typeId >= 0 && typeId < OrderType.values.length) {
        return OrderType.values[typeId].name;
      }
    } catch (_) {}
    return typeId.toString();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading && purchaseOrders.isEmpty) {
      return const Center(child: CupertinoActivityIndicator());
    }

    if (purchaseOrders.isEmpty) {
      return Center(
        child: LocaleText(
          'no orders',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
      );
    }

    const pad = EdgeInsets.fromLTRB(10, 8, 10, 16);
    return ListView.builder(
      controller: scrollController,
      padding: pad,
      itemCount: purchaseOrders.length + (isLoadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= purchaseOrders.length) {
          return Padding(
            padding: EdgeInsets.all(kPaddingMedium),
            child: Center(child: CupertinoActivityIndicator()),
          );
        }
        final order = Map<String, dynamic>.from(purchaseOrders[index] as Map);
        return Padding(
          padding: EdgeInsets.only(bottom: 10),
          child: _orderCard(context, order),
        );
      },
    );
  }

  Widget _orderCard(
    BuildContext context,
    Map<String, dynamic> order,
  ) {
    final orderNo = order['order_no']?.toString() ?? '';
    final orderDate = order['order_date'] != null
        ? DateTime.tryParse(order['order_date'].toString())
                ?.toString()
                .substring(0, 19) ??
            order['order_date'].toString()
        : '';
    final employee = (order['employeeName'] ?? '').toString();
    final total = Utils.formatCurrency(
      'c',
      double.tryParse(order['total']?.toString() ?? '') ?? 0,
    );
    final branch = (order['branch'] ?? '').toString();
    final statusRaw = (order['orderStatusName'] ?? '').toString();
    final status = statusRaw.length > 4
        ? statusRaw.substring(0, statusRaw.length - 4)
        : statusRaw;
    final typeLabel = _orderTypeLabel(order['order_type_id'] as int?);

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                '${Locales.string(context, 'order_no')}: $orderNo',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
            ),
            FilledButton.tonal(
              onPressed: () => _openOrder(order),
              child: LocaleText('open'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        inventoryKeyValueRow(
          context,
          Locales.string(context, 'order_date'),
          orderDate,
        ),
        inventoryKeyValueRow(
          context,
          Locales.string(context, 'employee'),
          employee,
        ),
        inventoryKeyValueRow(context, Locales.string(context, 'total'), total),
        inventoryKeyValueRow(
          context,
          Locales.string(context, 'discount'),
          order['discount']?.toString() ?? '',
        ),
        inventoryKeyValueRow(
          context,
          Locales.string(context, 'tax'),
          order['tax']?.toString() ?? '',
        ),
        inventoryKeyValueRow(context, Locales.string(context, 'branch'), branch),
        inventoryKeyValueRow(context, Locales.string(context, 'status'), status),
        if (typeLabel.isNotEmpty)
          inventoryKeyValueRow(
            context,
            Locales.string(context, 'order_type'),
            typeLabel,
          ),
      ],
    );

    return InventoryThemedPanel(
      margin: EdgeInsets.zero,
      padding: EdgeInsets.all(14),
      child: content,
    );
  }
}
