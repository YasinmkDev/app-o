// history tabs/orders_history.dart
import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:provider/provider.dart';

import '../../../constants.dart';
import '../../../global/global_data.dart';
import '../../../global/global_functions.dart';
import '../../../services/api_services.dart';
import '../../../widgets/components/order_components/order_card.dart';
import '../../../widgets/components/order_components/orders_accordion_table.dart';

class OrderHistoryPageShared extends StatefulWidget {
  const OrderHistoryPageShared({
    Key? key,
    required this.searchVN,
    required this.statusVN,
    this.pickOrderMode = false,
    this.onPickOrder,
  }) : super(key: key);

  final ValueNotifier<String> searchVN;
  final ValueNotifier<List<String>> statusVN;

  final bool pickOrderMode;
  final void Function(Map<String, dynamic> order)? onPickOrder;

  @override
  State<OrderHistoryPageShared> createState() => _OrderHistoryPageSharedState();
}

class _OrderHistoryPageSharedState extends State<OrderHistoryPageShared>
    with AutomaticKeepAliveClientMixin {
  int offset = 0;
  final scroll = ScrollController();

  List allOrders = [];
  List visibleOrders = [];
  bool isLoading = true;
  bool isLoadingMore = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    scroll.addListener(_onScroll);
    _fetchMore(); // first page

    // React to shared filters
    widget.searchVN.addListener(_applyFilters);
    widget.statusVN.addListener(_applyFilters);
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
    final branchMap = Provider.of<GlobalData>(context, listen: false).branch;
    final branch = branchMap["branchId"] ?? branchMap["branch_id"] ?? branchMap["id"];
    final batch =
        await getOrdersByBranch(branch, offset, context).catchError((e) {
              showError(e.toString(), context);
              return <dynamic>[];
            }) ??
            <dynamic>[];

    offset += 15;
    allOrders.addAll(batch);
    _applyFilters(initial: true);
    isLoading = false;
    setState(() {});
  }

  void _applyFilters({bool initial = false}) {
    final q = widget.searchVN.value.toLowerCase();
    final statuses = widget.statusVN.value;
    List result = List.from(allOrders);

    if (!statuses.contains('All')) {
      result = result.where((o) {
        final id = (o["order_status_id"] ?? -1) as int;
        bool keep = false;
        if (statuses.contains('Open') && id == 0) keep = true;
        if ((statuses.contains('On hold') || statuses.contains('On Hold')) && id == 17) keep = true;
        if (statuses.contains('Close') && id == 3) keep = true;
        if (statuses.contains('Today')) {
          final d = DateTime.tryParse(o["order_date"] ?? '') ?? DateTime(1970);
          final now = DateTime.now();
          if (d.year == now.year && d.month == now.month && d.day == now.day) keep = true;
        }
        return keep;
      }).toList();
    }

    if (q.isNotEmpty) {
      result = result
          .where(
              (o) => (o["order_no"] ?? '').toString().toLowerCase().contains(q))
          .toList();
    }

    visibleOrders = result;
    if (!initial) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final size = MediaQuery.of(context).size;
    final isPhone = size.width < 900;

    return Column(
      children: [
        Expanded(
          flex: 2,
          child: visibleOrders.isNotEmpty
              ? isPhone
                  ? ListView.builder(
                      controller: scroll,
                      padding: EdgeInsets.symmetric(
                          horizontal: 12, vertical: 12),
                      itemCount: visibleOrders.length + ((!isLoading && visibleOrders.length % 15 == 0) ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == visibleOrders.length) return _buildLoadMore();
                        final order = visibleOrders[index] as Map;
                        return OrderCard(
                          order: order,
                          expandable: true,
                          isPhone: isPhone,
                          onOpenOrder: widget.pickOrderMode
                              ? (o) => widget.onPickOrder?.call(o)
                              : null,
                        );
                      },
                    )
                  : OrdersAccordionTable(
                      orders: visibleOrders,
                      scrollController: scroll,
                      pickOrderMode: widget.pickOrderMode,
                      onPickOrder: widget.onPickOrder,
                      footer: (!isLoading && visibleOrders.length % 15 == 0)
                          ? _buildLoadMore()
                          : null,
                    )
              : isLoading
                  ? const Center(
                      child: CupertinoActivityIndicator(
                          radius: 15, color: kPrimaryColor))
                  : Center(
                      child: LocaleText("Empty", style: textNormalBlackStyle)),
        ),
      ],
    );
  }

  Widget _buildLoadMore() {
    return SizedBox(
      height: 46,
      child: TextButton(
        onPressed: isLoadingMore ? null : _fetchMore,
        child: Center(
          child: isLoadingMore
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CupertinoActivityIndicator(),
                )
              : LocaleText("Load More"),
        ),
      ),
    );
  }
}
