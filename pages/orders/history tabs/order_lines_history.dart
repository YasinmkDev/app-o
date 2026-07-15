// history tabs/order_lines_history.dart
import 'dart:async';
import 'package:resturantpos/constants.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';

import '../../../constants.dart';
import '../../../global/global_data.dart';
import '../../../global/global_vars.dart';
import '../../../global/global_functions.dart';
import '../../../services/api_services.dart';
import '../../../widgets/components/data_grid_component.dart';
import '../../../data/order_lines_data_source.dart';

class OrderLinesHistoryPageShared extends StatefulWidget {
  const OrderLinesHistoryPageShared({
    Key? key,
    required this.searchVN,
    required this.statusVN,
  }) : super(key: key);

  final ValueNotifier<String> searchVN;
  final ValueNotifier<List<String>> statusVN;

  @override
  State<OrderLinesHistoryPageShared> createState() =>
      _OrderLinesHistoryPageSharedState();
}

class _OrderLinesHistoryPageSharedState
    extends State<OrderLinesHistoryPageShared>
    with AutomaticKeepAliveClientMixin {
  int offset = 0;
  final scroll = ScrollController();
  final gridCtrl = DataGridController();

  List allLines = [];
  List visibleLines = [];
  bool isLoading = true;
  bool isLoadingMore = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    scroll.addListener(_onScroll);
    _fetchMore(); // first page

    widget.searchVN.addListener(_applyFilters);
    widget.statusVN.addListener(_applyFilters);
    // For symmetry; you may ignore status here
  }

  @override
  void dispose() {
    scroll.removeListener(_onScroll);
    widget.searchVN.removeListener(_applyFilters);
    widget.statusVN.removeListener(_applyFilters);
    super.dispose();
  }

  void _onScroll() async {
    if (isLoadingMore) return;
    if (scroll.position.pixels >= scroll.position.maxScrollExtent - 40) {
      isLoadingMore = true;
      setState(() {});
      await _fetchMore();
      isLoadingMore = false;
      setState(() {});
    }
  }

  Future<void> _fetchMore() async {
    final branch =
        Provider.of<GlobalData>(context, listen: false).branch["branchId"] ??
            branchId;
    final batch =
        await getAllSaleOrderLinesByBranchId(branch, offset, context)
            .catchError((e) {
      showError(e.toString(), context);
      return <dynamic>[];
    });

    offset += 15;
    allLines.addAll(batch);
    _applyFilters(initial: true);
    isLoading = false;
    setState(() {});
  }

  void _applyFilters({bool initial = false}) {
    final q = widget.searchVN.value.toLowerCase();
    List res = List.from(allLines);
    if (q.isNotEmpty) {
      res = res.where((l) {
        final name = (l['product_name'] ?? '').toString().toLowerCase();
        final code = (l['barcode'] ?? '').toString().toLowerCase();
        return name.contains(q) || code.contains(q);
      }).toList();
    }
    visibleLines = res;
    if (!initial) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final size = MediaQuery.of(context).size;
    final isPhone = size.width < 600;

    final ds = OrderLinesDataSource(orderLines: visibleLines, context: context);

    return Column(
      children: [
        Expanded(
          child: visibleLines.isNotEmpty
              ? isPhone
                  ? ListView.builder(
                      controller: scroll,
                      padding: EdgeInsets.symmetric(
                          horizontal: 12, vertical: 12),
                      itemCount: visibleLines.length,
                      itemBuilder: (context, index) {
                        final line = visibleLines[index] as Map;
                        return Card(
                          margin: EdgeInsets.only(bottom: 12),
                          child: Padding(
                            padding: EdgeInsets.all(kPaddingMedium),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: EdgeInsets.all(kPaddingSmall),
                                      decoration: BoxDecoration(
                                        color: kTextColor.withValues(alpha: 0.08),
                                        borderRadius: appSurfaceRadius,
                                      ),
                                      child: Icon(
                                        Icons.inventory_2_rounded,
                                        color: kTextColor.withValues(alpha: 0.6),
                                        size: 20,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            line["product_name"] ??
                                                "Unknown Product",
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: kTextColor,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            "Barcode: ${line["barcode"] ?? "N/A"}",
                                            style: TextStyle(
                                              fontSize: 12,
                                              color:
                                                  kTextColor.withValues(alpha: 0.7),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    _InfoChip(
                                      icon: Icons.shopping_cart_rounded,
                                      label: "Qty: ${line["quantity"] ?? 0}",
                                      isPhone: isPhone,
                                    ),
                                    _InfoChip(
                                      icon: Icons.attach_money_rounded,
                                      label:
                                          "Cost: \$${double.tryParse(line["cost"]?.toString() ?? "0")?.toStringAsFixed(2) ?? "0.00"}",
                                      isPhone: isPhone,
                                    ),
                                    _InfoChip(
                                      icon: Icons.sell_rounded,
                                      label:
                                          "Price: \$${double.tryParse(line["price"]?.toString() ?? "0")?.toStringAsFixed(2) ?? "0.00"}",
                                      isPhone: isPhone,
                                    ),
                                    _InfoChip(
                                      icon: Icons.receipt_long_rounded,
                                      label:
                                          "Total: \$${double.tryParse(line["total"]?.toString() ?? "0")?.toStringAsFixed(2) ?? "0.00"}",
                                      isPhone: isPhone,
                                    ),
                                    if (line["tax"] != null && line["tax"] != 0)
                                      _InfoChip(
                                        icon: Icons.percent_rounded,
                                        label:
                                            "Tax: \$${double.tryParse(line["tax"]?.toString() ?? "0")?.toStringAsFixed(2) ?? "0.00"}",
                                        isPhone: isPhone,
                                      ),
                                    if (line["discount"] != null && line["discount"] != 0)
                                      _InfoChip(
                                        icon: Icons.discount_rounded,
                                        label:
                                            "Discount: \$${double.tryParse(line["discount"]?.toString() ?? "0")?.toStringAsFixed(2) ?? "0.00"}",
                                        isPhone: isPhone,
                                      ),
                                    if (OrderLinesDataSource.getIngredientsText(line).isNotEmpty)
                                      _InfoChip(
                                        icon: Icons.restaurant_menu_rounded,
                                        label:
                                            "Ingredients: ${OrderLinesDataSource.getIngredientsText(line)}",
                                        isPhone: isPhone,
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    )
                  : ReusableDataGrid(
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
                      allowFiltering: true,
                      controller: gridCtrl,
                      verticalScrollController: scroll,
                      dataSource: ds,
                    )
              : isLoading
                  ? const Center(
                      child: CupertinoActivityIndicator(
                          radius: 15, color: kPrimaryColor))
                  : Center(
                      child: LocaleText(
                        "Empty",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      )),
        ),
        if (!isLoading && visibleLines.length % 15 == 0)
          SizedBox(
            height: 46,
            child: TextButton(
              onPressed: _fetchMore,
              child: Center(child: LocaleText("Load More")),
            ),
          ),
      ],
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
        borderRadius: appSurfaceRadius,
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
