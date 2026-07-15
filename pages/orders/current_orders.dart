import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:resturantpos/widgets/components/order_components/order_card.dart';
import 'package:resturantpos/widgets/components/order_components/order_grid_tile.dart';
import 'package:resturantpos/widgets/components/order_components/orders_accordion_table.dart';
import 'package:resturantpos/widgets/components/header_back_button.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../constants.dart';
import '../../global/global_functions.dart';
import '../../global/global_vars.dart';
import '../../services/api_services.dart';
import 'closed_order.dart';
import 'new_order.dart';
import 'new_order_mobile.dart';

class CurrentOrders extends StatefulWidget {
  CurrentOrders({
    Key? key,
    this.orderType,
    this.pickOrderMode = false,
  }) : super(key: key);
  final OrderType? orderType;
  final bool pickOrderMode;

  @override
  State<CurrentOrders> createState() => _CurrentOrdersState();
}

class _CurrentOrdersState extends State<CurrentOrders> {
  int offset = 0;
  List currentOrders = [];
  final scrollController = ScrollController();
  final horizontalScrollController = ScrollController();
  final txtSearch = TextEditingController();
  bool isLoadingMore = false;
  bool isLoading = true;
  int sortColumnIndex = 0;
  bool sortAscending = true;
  List<String> dropDownStatuses = ["All", "Open", "On hold", "Today"];
  late String selectedStatus;

  // Order type filter shown in the header. "All" plus every OrderType.
  late List<String> orderTypeOptions;
  late String selectedOrderType;

  List allOrders = [];

  // View mode: 'list' (cards/accordion) or 'grid' (dense order-wall tiles).
  static const String _viewModeKey = 'current_orders_view_mode';
  static String _viewMode = 'list';

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    selectedStatus = dropDownStatuses[0];
    orderTypeOptions = ["All", ...OrderType.values.map((e) => e.name)];
    selectedOrderType = orderTypeOptions[0];
    scrollController.addListener(scrollListener);
    _loadViewMode();
    fetchOrders();
  }

  Future<void> _loadViewMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final v = prefs.getString(_viewModeKey);
      if ((v == 'grid' || v == 'list') && mounted) {
        setState(() => _viewMode = v!);
      }
    } catch (_) {}
  }

  void _setViewMode(String mode) {
    if (_viewMode == mode) return;
    setState(() => _viewMode = mode);
    SharedPreferences.getInstance()
        .then((p) => p.setString(_viewModeKey, mode))
        .catchError((_) => false);
  }

  /// Opens an order directly (grid tiles tap straight through). Mirrors the
  /// routing used by [OrderCard]'s Open button, plus the refund/pick flow.
  void _openOrder(Map order) {
    if (widget.pickOrderMode) {
      Navigator.of(context).pop(Map<String, dynamic>.from(order));
      return;
    }
    final orderStatusId = order["order_status_id"] ?? 0;
    if (orderStatusId == 3) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ClosedOrderScreen(
            order: order,
            orderStatusId: orderStatusId,
          ),
        ),
      ).then((_) => _refreshOrders());
      return;
    }
    final useCart = isMobileView ||
        getLocalAdministrationByName(orderUsingCartKey)?["administrationValue"] ==
            "true";
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => useCart
            ? NewOrderMobileScreen(order: order, orderStatusId: orderStatusId)
            : NewOrderScreen(order: order, orderStatusId: orderStatusId),
      ),
    ).then((_) => _refreshOrders());
  }

  /// Recomputes [currentOrders] from [allOrders] by applying the active
  /// status, order type and search filters together.
  void _applyFilters() {
    Iterable filtered = allOrders;

    // Order type
    if (selectedOrderType != "All") {
      final typeIndex =
          OrderType.values.indexWhere((t) => t.name == selectedOrderType);
      if (typeIndex != -1) {
        filtered = filtered.where((e) => e["order_type_id"] == typeIndex);
      }
    }

    // Status
    if (selectedStatus == "Open") {
      filtered = filtered.where((e) =>
          e["orderStatusName"].toString().contains("Opened"));
    } else if (selectedStatus == "On hold") {
      filtered = filtered.where((e) =>
          e["orderStatusName"].toString().contains("OnHold"));
    } else if (selectedStatus == "Today") {
      filtered = filtered.where((e) {
        final date = DateTime.tryParse(e["order_date"]?.toString() ?? "");
        return date != null && date.day == DateTime.now().day;
      });
    }

    // Search by order no
    final query = txtSearch.text;
    if (query.isNotEmpty) {
      filtered =
          filtered.where((e) => e["order_no"].toString().contains(query));
    }

    setState(() {
      currentOrders = filtered.toList();
    });

    if (currentOrders.isEmpty) {
      showToast(Locales.string(context, "No item"));
    }
  }

  void _goToNewOrderByType({bool customerNameStepCompleted = false}) {
    if (isMobileView) {
      Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => widget.orderType == OrderType.Delivery
                  ? NewOrderMobileScreen(
                      isDelivery: true,
                      customerNameStepCompleted: customerNameStepCompleted,
                    )
                  : widget.orderType == OrderType.PickUp
                      ? NewOrderMobileScreen(
                          isPickUp: true,
                          customerNameStepCompleted: customerNameStepCompleted,
                        )
                      : NewOrderMobileScreen(
                          customerNameStepCompleted: customerNameStepCompleted,
                        ))).then((value) {
        setState(() {
          isLoading = true;
        });
        offset = 0;
        currentOrders.clear();
        allOrders.clear();
        fetchOrders();
      });
    } else if ((getLocalAdministrationByName(orderUsingCartKey)?["administrationValue"] ==
        "true")) {
      Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => widget.orderType == OrderType.Delivery
                  ? const NewOrderMobileScreen(
                      isDelivery: true,
                    )
                  : widget.orderType == OrderType.PickUp
                      ? const NewOrderMobileScreen(
                          isPickUp: true,
                        )
                      : const NewOrderMobileScreen())).then((value) {
        setState(() {
          isLoading = true;
        });
        offset = 0;
        currentOrders.clear();
        allOrders.clear();
        fetchOrders();
      });
    } else {
      Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => widget.orderType == OrderType.Delivery
                  ? const NewOrderScreen(
                      isDelivery: true,
                    )
                  : widget.orderType == OrderType.PickUp
                      ? const NewOrderScreen(
                          isPickUp: true,
                        )
                      : const NewOrderScreen())).then((value) {
        setState(() {
          isLoading = true;
        });
        offset = 0;
        currentOrders.clear();
        allOrders.clear();
        fetchOrders();
      });
    }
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

  /// Refreshes the order list from scratch (called after an order is changed).
  void _refreshOrders() {
    if (!mounted) return;
    setState(() {
      isLoading = true;
      offset = 0;
      currentOrders.clear();
      allOrders.clear();
    });
    fetchOrders();
  }

  int attempts = 0;

  Future<void> fetchOrders() async {
    final int? orderTypeIndex = widget.orderType != null
        ? OrderType.values.indexOf(widget.orderType!)
        : null;

    List<dynamic> newOrders;

    if (orderTypeIndex == null) {
      // General screen: fetch all types AND delivery explicitly in parallel,
      // because delivery orders may not be returned by the broad query alone.
      final deliveryIndex = OrderType.values.indexOf(OrderType.Delivery);
      final results = await Future.wait([
        getSaleOrdersByDynamic("0", offset, orderTypeId: null)
            .catchError((err) {
          debugPrint(err.toString());
          return <dynamic>[];
        }),
        getSaleOrdersByDynamic("0", offset, orderTypeId: deliveryIndex)
            .catchError((err) {
          debugPrint(err.toString());
          return <dynamic>[];
        }),
      ]);
      // Merge and deduplicate by order_id.
      final seen = <dynamic>{};
      newOrders = [];
      for (final batch in results) {
        for (final order in batch) {
          final id = order["order_id"];
          if (seen.add(id)) {
            newOrders.add(order);
          }
        }
      }
    } else {
      newOrders = await getSaleOrdersByDynamic(
              "0",
              offset,
              orderTypeId: orderTypeIndex)
          .catchError((err) {
        debugPrint(err.toString());
        showError(err.toString(), context);
        return <dynamic>[];
      });
    }

    if (newOrders.isEmpty) {
      attempts++;
      if (attempts < 3) {
        offset += 15;
        await fetchOrders();
      }
    } else {
      attempts = 0;
    }
    allOrders.addAll(newOrders);
    
    // We must apply filters so the newly added orders are correctly filtered into currentOrders
    _applyFilters();
    
    setState(() {
      isLoading = false;
    });

    // Check if we need to load more because the screen isn't full yet (no scrollable area)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && scrollController.hasClients) {
        if (scrollController.position.maxScrollExtent <= 0 && newOrders.length >= 15 && !isLoadingMore) {
          offset += 15;
          setState(() {
            isLoadingMore = true;
          });
          fetchOrders().then((_) {
            if (mounted) {
              setState(() {
                isLoadingMore = false;
              });
            }
          });
        }
      }
    });
  }

  /// Segmented List/Grid switch shown in the header.
  Widget _viewModeToggle({bool compact = false, double? height}) {
    Widget seg(String mode, IconData icon, String labelKey) {
      final selected = _viewMode == mode;
      return InkWell(
        borderRadius: roundedRadiusBy30,
        onTap: () => _setViewMode(mode),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          height: height == null ? null : height - 6,
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(
              horizontal: compact ? 12 : 14,
              vertical: height == null ? 6 : 0),
          decoration: BoxDecoration(
            color: selected ? kPrimaryColor : kTransparentColor,
            borderRadius: roundedRadiusBy30,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon,
                  size: 16,
                  color: selected
                      ? kWhiteColor
                      : kBlackColor.withValues(alpha: 0.7)),
              if (!compact) ...[
                const SizedBox(width: 6),
                LocaleText(
                  labelKey,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: selected
                        ? kWhiteColor
                        : kBlackColor.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }

    return Container(
      height: height,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: kBlackColor.withValues(alpha: 0.04),
        borderRadius: roundedRadiusBy30,
        border: Border.all(color: kBlackColor.withValues(alpha: 0.06)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          seg('list', Icons.view_agenda_outlined, 'list_view'),
          const SizedBox(width: 2),
          seg('grid', Icons.grid_view_rounded, 'grid_view'),
        ],
      ),
    );
  }

  // --- Header controls, all built to one consistent [height] so they line up.

  Widget _searchBar(double height) {
    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: kBlackColor.withValues(alpha: 0.04),
        borderRadius: roundedRadiusBy30,
        border: Border.all(color: kBlackColor.withValues(alpha: 0.06)),
      ),
      child: Row(
        children: [
          const Icon(Icons.search, color: kGreyColor, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: CupertinoTextField(
              controller: txtSearch,
              onChanged: (_) => _applyFilters(),
              padding: EdgeInsets.zero,
              decoration: const BoxDecoration(color: kTransparentColor),
              style: const TextStyle(fontSize: 14),
              placeholderStyle:
                  const TextStyle(fontSize: 14, color: kGreyColor),
              placeholder: Locales.string(context, 'order NO'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _orderTypeDropdown(double height) {
    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: kBlackColor.withValues(alpha: 0.04),
        borderRadius: roundedRadiusBy30,
        border: Border.all(color: kBlackColor.withValues(alpha: 0.06)),
      ),
      child: Row(
        children: [
          Icon(Icons.receipt_long_outlined,
              color: kBlackColor.withValues(alpha: 0.87), size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: DropdownButton<String>(
              dropdownColor: kWhiteColor,
              borderRadius: appSurfaceRadius,
              isExpanded: true,
              underline: const SizedBox(),
              value: selectedOrderType,
              items: orderTypeOptions.map((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: LocaleText(value,
                      style: const TextStyle(color: kBlackColor)),
                );
              }).toList(),
              onChanged: (String? value) {
                selectedOrderType = value!;
                _applyFilters();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusDropdown(double height) {
    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: kBlackColor.withValues(alpha: 0.04),
        borderRadius: roundedRadiusBy30,
        border: Border.all(color: kBlackColor.withValues(alpha: 0.06)),
      ),
      child: Row(
        children: [
          Icon(Icons.filter_list_outlined,
              color: kBlackColor.withValues(alpha: 0.87), size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: dropDownStatuses.isNotEmpty
                ? DropdownButton<String>(
                    dropdownColor: kWhiteColor,
                    borderRadius: appSurfaceRadius,
                    isExpanded: true,
                    underline: const SizedBox(),
                    value: selectedStatus,
                    items: dropDownStatuses.map((String? value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: LocaleText(value!,
                            style: const TextStyle(color: kBlackColor)),
                      );
                    }).toList(),
                    onChanged: (String? value) {
                      selectedStatus = value!;
                      _applyFilters();
                    })
                : const CupertinoActivityIndicator(),
          ),
        ],
      ),
    );
  }

  Widget _newOrderButton(double height, {double width = 140}) {
    return SizedBox(
      height: height,
      width: width,
      child: Material(
        color: kPrimaryColor,
        borderRadius: roundedRadiusBy30,
        child: InkWell(
          borderRadius: roundedRadiusBy30,
          onTap: () {
            // Mirror the home screen's "Start New Order" gate: allow starting
            // an order when the day is open, or when "AllowDayNoCloseStarting"
            // is enabled. Use getLocalAdministrationByName (not a raw index into
            // cashTrayAdministrations, which may be empty/short before the
            // admin data has loaded and would throw, silently breaking the
            // button).
            if (isDayOpen ||
                getLocalAdministrationByName(
                        allowDayNoCloseStartingKey)?["administrationValue"] ==
                    "true") {
              _goToNewOrderByType();
            } else {
              showInfoSnackBar(
                  context, Locales.string(context, "please_open_the_day"));
            }
          },
          child: Center(
            child: LocaleText(
              "New Order",
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textNormalWhiteStyle.copyWith(
                  fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ),
    );
  }

  Widget _titleBlock(double headerFont, {required bool center}) {
    final cross =
        center ? CrossAxisAlignment.center : CrossAxisAlignment.start;
    final align = center ? TextAlign.center : TextAlign.start;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: cross,
      children: [
        LocaleText(
          "Current Orders",
          textAlign: align,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textLargeStyle.copyWith(
              color: kTextColor,
              fontSize: headerFont,
              fontWeight: FontWeight.w700),
        ),
        if (widget.orderType != null)
          LocaleText(
            widget.orderType!.name,
            textAlign: align,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textLargeStyle.copyWith(
                color: kTextColor.withValues(alpha: .7),
                fontSize: headerFont - 2),
          ),
      ],
    );
  }

  /// Dense "order wall" — compact tiles that open the order on tap.
  Widget _buildOrdersGrid(bool isPhone) {
    final orders =
        sortAnything(currentOrders, "order_date", descending: true);
    return GridView.builder(
      controller: scrollController,
      padding: EdgeInsets.all(isPhone ? 12 : 16),
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: isPhone ? 210 : 280,
        mainAxisExtent: 218,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
      ),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final o = orders[index] as Map;
        return OrderGridTile(
          order: o,
          onOpen: () => _openOrder(o),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isPhone = size.width < 900;
    // Single consolidated header bar only when there's room for everything in
    // one line; below this we fall back to a tidy two-row header.
    final useSingleRow = size.width >= 1300;
    final headerFont = isPhone ? 18.0 : 22.0;
    const double barH = 46;
    // Search width scales with the screen but stays in a sensible band so it
    // never balloons on ultrawide displays.
    final searchW = (size.width * 0.26).clamp(220.0, 480.0);
    // Data grid removed in favor of responsive cards
    return Scaffold(
        body: Column(
      children: [
        Container(
          padding: EdgeInsets.only(
              right: isPhone ? 12 : 20,
              left: isPhone ? 12 : 20,
              bottom: isPhone ? 12 : 16,
              top: isPhone ? 10 : 14),
          // let content define its own height to avoid overflow on small screens
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            boxShadow: [
              BoxShadow(
                  color: kBlackColor.withValues(alpha: 0.1), blurRadius: 4, offset: Offset(0, 2))
            ],
          ),
          child: SafeArea(
            bottom: false,
            child: useSingleRow
                // Wide screens: one consolidated bar — back, title, search,
                // filters, view toggle and New Order all on a single line.
                ? Row(
                    children: [
                      HeaderBackButton(isPhone: false),
                      const SizedBox(width: 14),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 240),
                        child: _titleBlock(headerFont, center: false),
                      ),
                      const SizedBox(width: 20),
                      SizedBox(width: searchW, child: _searchBar(barH)),
                      const SizedBox(width: 12),
                      SizedBox(width: 168, child: _orderTypeDropdown(barH)),
                      const SizedBox(width: 12),
                      SizedBox(width: 158, child: _statusDropdown(barH)),
                      // Flexible gap → view toggle + New Order pinned right.
                      const Spacer(),
                      _viewModeToggle(height: barH),
                      const SizedBox(width: 12),
                      _newOrderButton(barH),
                    ],
                  )
                // Narrow screens: title row + a filters row, same control sizes.
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          HeaderBackButton(isPhone: isPhone),
                          Expanded(
                              child: _titleBlock(headerFont, center: true)),
                          _viewModeToggle(compact: isPhone, height: barH),
                          SizedBox(width: isPhone ? 8 : 12),
                          _newOrderButton(barH, width: isPhone ? 116 : 140),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (isPhone)
                        Column(
                          children: [
                            _searchBar(barH),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(child: _orderTypeDropdown(barH)),
                                const SizedBox(width: 8),
                                Expanded(child: _statusDropdown(barH)),
                              ],
                            ),
                          ],
                        )
                      else
                        Row(
                          children: [
                            Expanded(flex: 2, child: _searchBar(barH)),
                            const SizedBox(width: 10),
                            Expanded(child: _orderTypeDropdown(barH)),
                            const SizedBox(width: 10),
                            Expanded(child: _statusDropdown(barH)),
                          ],
                        ),
                    ],
                  ),
          ),
        ),
        Expanded(
          child: currentOrders.isNotEmpty
              ? RefreshIndicator(
                  onRefresh: () async {
                    setState(() {
                      isLoading = true;
                      offset = 0;
                      attempts = 0;
                      currentOrders.clear();
                      allOrders.clear();
                    });
                    await fetchOrders();
                  },
                  child: _viewMode == 'grid'
                      ? _buildOrdersGrid(isPhone)
                      : isPhone
                          ? ListView.builder(
                              controller: scrollController,
                              padding: EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 12),
                              itemCount: currentOrders.length,
                              itemBuilder: (context, index) {
                                final o = currentOrders[index] as Map;
                                return OrderCard(
                                  order: o,
                                  expandable: true,
                                  isPhone: isPhone,
                                  onOpenOrder: widget.pickOrderMode
                                      ? (order) =>
                                          Navigator.of(context).pop(order)
                                      : null,
                                  onOrderChanged: _refreshOrders,
                                );
                              },
                            )
                          : OrdersAccordionTable(
                              orders: sortAnything(currentOrders, "order_date",
                                  descending: true),
                              scrollController: scrollController,
                              pickOrderMode: widget.pickOrderMode,
                              onPickOrder: (order) =>
                                  Navigator.of(context).pop(order),
                              onOrderChanged: _refreshOrders,
                            ),
                )
              : isLoading
                  ? const Center(child: CupertinoActivityIndicator())
                  : Center(
                      child: LocaleText(
                        "no orders",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ),
        ),
        // Auto-loading handles pagination seamlessly now, no manual button needed.
        const SizedBox.shrink()
      ],
    ));
  }
}
