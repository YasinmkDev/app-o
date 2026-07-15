import 'package:flutter/cupertino.dart';
import 'package:resturantpos/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:resturantpos/services/api_services.dart';

import '../../../data/order_lines_data_source.dart';
import '../../../global/global_functions.dart';
import '../inventory_themed_cards.dart';

class SaleOrderLines extends StatefulWidget {
  const SaleOrderLines({
    super.key,
    required this.itemId,
  });

  final String itemId;

  @override
  State<SaleOrderLines> createState() => _SaleOrderLinesState();
}

class _SaleOrderLinesState extends State<SaleOrderLines> {
  int offset = 0;
  final List<dynamic> orderLines = [];
  final linesScrollController = ScrollController();
  bool isLoadingMore = false;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    linesScrollController.addListener(_scrollListener);
    fetchOrderLines(reset: true);
  }

  @override
  void dispose() {
    linesScrollController.removeListener(_scrollListener);
    linesScrollController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant SaleOrderLines oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.itemId != oldWidget.itemId) {
      fetchOrderLines(reset: true);
    }
  }

  void _scrollListener() {
    if (isLoadingMore || !linesScrollController.hasClients) return;
    if (linesScrollController.position.pixels >=
        linesScrollController.position.maxScrollExtent - 120) {
      offset += 15;
      setState(() => isLoadingMore = true);
      fetchOrderLines();
    }
  }

  Future<void> fetchOrderLines({bool reset = false}) async {
    if (reset) {
      offset = 0;
      orderLines.clear();
      setState(() => isLoading = true);
    }

    try {
      final newOrders = await getSaleOrderLinesDynamicFilterByItemId(
        widget.itemId,
        offset,
        context,
      );

      if (reset) {
        orderLines
          ..clear()
          ..addAll(newOrders);
      } else {
        orderLines.addAll(newOrders);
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

  @override
  Widget build(BuildContext context) {
    if (isLoading && orderLines.isEmpty) {
      return const Center(child: CupertinoActivityIndicator());
    }

    if (orderLines.isEmpty) {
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
      controller: linesScrollController,
      padding: pad,
      itemCount: orderLines.length + (isLoadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= orderLines.length) {
          return Padding(
            padding: EdgeInsets.all(kPaddingMedium),
            child: Center(child: CupertinoActivityIndicator()),
          );
        }
        final line = Map<String, dynamic>.from(orderLines[index] as Map);
        return Padding(
          padding: EdgeInsets.only(bottom: 10),
          child: _lineCard(context, line),
        );
      },
    );
  }

  Widget _lineCard(
    BuildContext context,
    Map<String, dynamic> line,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final product = (line['product_name'] ?? '').toString();
    final barcode = (line['barcode'] ?? '').toString();
    final qty = (line['quantity'] ?? 0).toString();
    final qtyN = (line['quantity'] as num?)?.toDouble();
    final cost = (line['cost'] ?? 0).toString();
    final price = (line['price'] ?? 0).toString();
    final priceTax = (line['pricewithTax'] ?? 0).toString();
    final total = (line['total'] ?? 0).toString();
    final tax = (line['tax'] ?? 0).toString();
    final discount = (line['discount'] ?? 0).toString();
    final ingredients = OrderLinesDataSource.getIngredientsText(line);

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          product.isEmpty ? '—' : product,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 8),
        inventoryKeyValueRow(
          context,
          Locales.string(context, 'barcode'),
          barcode,
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: 108,
              child: Text(
                Locales.string(context, 'quantity'),
                style: TextStyle(
                  fontSize: textSmallStyle.fontSize,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurfaceVariant,
                  letterSpacing: 0.2,
                ),
              ),
            ),
            Expanded(
              child: qtyN != null
                  ? inventoryQuantityPill(context, qtyN)
                  : Text(
                      qty,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurface,
                      ),
                    ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        inventoryKeyValueRow(
          context,
          Locales.string(context, 'cost'),
          cost,
        ),
        inventoryKeyValueRow(
          context,
          Locales.string(context, 'price'),
          price,
        ),
        inventoryKeyValueRow(
          context,
          Locales.string(context, 'price_with_tax'),
          priceTax,
        ),
        inventoryKeyValueRow(
          context,
          Locales.string(context, 'total'),
          total,
        ),
        inventoryKeyValueRow(
          context,
          Locales.string(context, 'tax'),
          tax,
        ),
        inventoryKeyValueRow(
          context,
          Locales.string(context, 'discount'),
          discount,
        ),
        if (ingredients.isNotEmpty)
          inventoryKeyValueRow(
            context,
            Locales.string(context, 'ingredients'),
            ingredients,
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
