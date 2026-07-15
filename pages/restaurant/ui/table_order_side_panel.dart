// You can put this file in: lib/pages/restaurant/ui/table_order_side_panel.dart

import 'package:expandable/expandable.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:resturantpos/pages/select_product.dart';
import 'package:uuid/uuid.dart';

import '../../../constants.dart';
import '../../../global/global_functions.dart';
import '../../../global/global_vars.dart';
import '../../../models/item.dart';
import '../../../models/order_line.dart';
import '../../../services/api_services.dart';
import '../../../utils.dart';
import '../../../widgets/components/global_components.dart';
import '../../../widgets/custom_cupertino_dialog.dart';
import '../../../widgets/single_button_alert_cupertino_ok_dialog.dart';
import '../../orders/components/matrix_component.dart';


class TableOrderSidePanel extends StatefulWidget {
  const TableOrderSidePanel({
    Key? key,
    required this.position,
    this.widthFraction = 0.33, // ≈ 1/3 of screen
    this.onAddProducts, // called when user taps the add button
    this.onClose,
  }) : super(key: key);

  final Map position;
  final double widthFraction;
  final VoidCallback? onAddProducts;
  final VoidCallback? onClose;

  @override
  State<TableOrderSidePanel> createState() => _TableOrderSidePanelState();
}

class _TableOrderSidePanelState extends State<TableOrderSidePanel> {
  final _search = TextEditingController();
  final _scroll = ScrollController();

  List<OrderLine> _allLines = [];
  List<OrderLine> _visibleLines = [];
  List _modifiers = [];
  bool _loading = true;
  String _error = "";

  var _txtRequireQuantity = TextEditingController();

  bool isAddingOrderLine = false;

  double selQuantity = 1;

  var _txtReason = TextEditingController();

  var _txtPassword = TextEditingController();

  var selectedModifiers = [];

  var _txtRequirePrice = TextEditingController();

  String _reloadKeyFor(Map position) {
    final entry = position["positionEntry"];
    final entryId = entry?["position_entry_id"];
    if (entryId != null && "$entryId".isNotEmpty && "$entryId" != "$nullId") {
      return "pe:$entryId";
    }
    final posId = position["position_id"] ?? position["positionId"];
    if (posId != null && "$posId".isNotEmpty) return "p:$posId";
    return "h:${identityHashCode(position)}";
  }

  late String _reloadKey;

  @override
  void initState() {
    super.initState();
    print("initState called");
    _reloadKey = _reloadKeyFor(widget.position);
    _loadLastOrder();
  }

  @override
  void didUpdateWidget(covariant TableOrderSidePanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextKey = _reloadKeyFor(widget.position);
    if (nextKey != _reloadKey) {
      _reloadKey = nextKey;
      _loadLastOrder();
    }
  }

  ScrollController matrixDataGridController = ScrollController();

  @override
  void dispose() {
    _search.dispose();
    _txtPassword.dispose();
    _scroll.dispose();
    _txtRequireQuantity.dispose();
    _txtReason.dispose();
    _txtRequirePrice.dispose();
    super.dispose();
  }
  saveOrderLine(OrderLine orderLine) async {
    if (orderId != null) {
      String? orderLineId = await addOrderLineToDb(orderLine).catchError((err) {
        showError(err.message, context);
        isAddingOrderLine = false;
        return null;
      });
      orderLine.orderLineId = orderLineId;
      isAddingOrderLine = false;
      return orderLine;
    }
  }

  Future<void> addOrderLine(Product newItem, {double? quantityOverride}) async {
    final effectiveQty = quantityOverride ?? selQuantity;
    if (isAddingOrderLine) return;
    isAddingOrderLine = true;
    OrderLine orderLine = _allLines.lastWhere(
            (oi) => oi.itemId == newItem.itemId,
        orElse: () => OrderLine(itemId: "", modifiers: []));
    if (orderLine.itemId!.isEmpty) {
      String orderLineId = const Uuid().v4();
      OrderLine orderLine = OrderLine(
          orderLineId: orderLineId,
          itemId: newItem.itemId,
          name: newItem.name,
          orderId: orderId!,
          price: newItem.pricewithTax! * effectiveQty,
          quantity: effectiveQty,
          modifiers: [],
          isCombo: newItem.isCombo,
          mixMatchId: newItem.mixMatchId,
          customerSplit: "guest-1");
      orderLine = await saveOrderLine(orderLine);
      _allLines.add(orderLine);
      _visibleLines.add(orderLine);
    } else {
      //exist
      if (orderLine.modifiers.isNotEmpty) {
        String? orderLineId = const Uuid().v4();
        OrderLine orderLine = OrderLine(
            orderLineId: orderLineId,
            itemId: newItem.itemId,
            orderId: orderId!,
            name: newItem.name,
            price: newItem.pricewithTax! * effectiveQty,
            quantity: effectiveQty,
            modifiers: [],
            customerSplit: "guest-1");
        orderLine = await saveOrderLine(orderLine);
        _allLines.add(orderLine);
        _visibleLines.add(orderLine);

      } else {
        orderLine.quantity = orderLine.quantity! + effectiveQty;
        orderLine.price = orderLine.price! * effectiveQty;
        _allLines[_allLines.indexOf(orderLine)] = orderLine;
        await updateOrderLineQuantity(
            orderLine.orderLineId, orderLine.quantity!.truncate()).catchError((
            error) {
          isAddingOrderLine = false;
          return -1;
        });
      }
    }
   setState(() {});
    isAddingOrderLine = false;
    scrollToEndOfList(_scroll);
    List value = matrixes
        .where((element) => element["item_id"] == newItem.itemId)
        .toList();
    if (value.length > 1) {
      showDialog(
          barrierDismissible: false,
          context: context,
          builder: (_) {
            return showMatrixDialog(context, value, newItem.toJson(),
              onCloseTapped: () {
                setState(() {});
                Navigator.pop(context);
              },
              onTap: (){
                setState(() {
                });
              },
              posOrderLines: _allLines, matrixDataGridController: matrixDataGridController,
            );
          });
    } else {
      OrderLine orderLine = _allLines.firstWhere(
              (element) => element.itemId == newItem.itemId,
          orElse: () => OrderLine(itemId: "", modifiers: []));
      orderLine.matrix = value.isNotEmpty ? value[0] : null;
    }
    // List modifiers = [];
    // selectedModifiers.clear();
    // // List value = allModifiers.where((element) => element["item_id"]==posItems[index]["item_id"]).toList();
    // getItemModifiers(newItem.itemId, context).then((value) {
    //   modifiers = value ?? [];
    //   if (modifiers.isNotEmpty) {
    //     Future.delayed(Duration(microseconds: 300), () {
    //       showDialog(
    //         context: context,
    //         builder: (context) {
    //           return showModifiersDialog(context, modifiers, newItem.toJson());
    //         },
    //       );
    //     });
    //   }
    // });
  }

  manageSellInventoryPermissions(Product newItem, {double? quantityOverride}) async {
    final effectiveQty = quantityOverride ?? selQuantity;
    int sellInventoryValue = int.parse(
        getLocalAdministrationByName(sellInventoryMethodKey)?["administrationValue"]);
    if (sellInventoryValue == 3) {
      // Sale no meter no inventory contol
      await addOrderLine(newItem, quantityOverride: quantityOverride);
    } else {
      Map? inventoryBalance = await getInventoryBalance(
          newItem.itemId!,
          signedStation != null
              ? signedStation!["sell_inventory_id"]
              : nullId,
          nullId,
          // put also code for case of matrix!!!!!
          branchId);
      if (sellInventoryValue == 0) // Strict - no sell at negative inventory
          {
        if (inventoryBalance != null &&
            inventoryBalance["quantity"] > effectiveQty) {
          await addOrderLine(newItem, quantityOverride: quantityOverride);
        } else {
          showCupertinoDialog(
              barrierDismissible: true,
              context: context,
              builder: (_) =>
                  SingleButtonAlertCupertinoOkDialog(
                    alertText: "",
                    contentText: "There is no inventory",
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  ));
        }
      } else if (sellInventoryValue ==
          4) // AskSale - Request for permission from Administrator
          {
        if (inventoryBalance != null &&
            inventoryBalance["quantity"] > effectiveQty) {
          await addOrderLine(newItem, quantityOverride: quantityOverride);
        } else {
          showCupertinoDialog(
              context: context,
              builder: (_) =>
                  CustomCupertinoDialog(
                    alertText: "Negative inventory",
                    contentText: "Do you want to proceed anyway",
                    yesPressed: () async {
                      Navigator.pop(context);
                      await addOrderLine(newItem,
                          quantityOverride: quantityOverride);
                    },
                    noPressed: () {
                      Navigator.pop(context);
                    },
                  ));
        }
      } else if (sellInventoryValue == 2) {
        if (inventoryBalance != null &&
            inventoryBalance["quantity"] > effectiveQty) {
          await addOrderLine(newItem, quantityOverride: quantityOverride);
        } else {
          showCupertinoDialog(
              context: context,
              builder: (_) =>
                  CustomCupertinoDialog(
                    alertText: "Negative inventory",
                    contentText: "Do you want to proceed anyway",
                    yesPressed: () {
                      Navigator.pop(context);
                      showSignInDialog(
                          context: context,
                          txtReason: _txtReason,
                          isLogging: false,
                          txtPassword: _txtPassword,
                          onTap: () async {
                            if (_txtPassword.text.isEmpty) {
                              showErrorSnackBar(
                                  context, "Please enter your password");
                              return;
                            } else {
                              if (await login()) {
                                Navigator.pop(context);
                                await addOrderLine(newItem,
                                    quantityOverride: quantityOverride);
                              } else {
                                showErrorSnackBar(
                                    context, "Incorrect password");
                              }
                            }
                          });
                    },
                    noPressed: () {
                      Navigator.pop(context);
                    },
                  ));
        }
      }
    }
  }

  Future login() async {
    bool canLogin =
    await loginUser(signedUser!.username!, _txtPassword.text.trim());
    return canLogin;
  }
  Future<void> settleOrderLine(Product newItem) async {
    // List<String> measures = ["Kg", "Box", "Unit"];
    if ((newItem.requiresQuantity)) {
      showRequireQuantityDialog(
        txtQuantity: _txtRequireQuantity,
        context: context,
        onTap: () {
          final qty = double.tryParse(_txtRequireQuantity.text.trim()) ?? 0;
          if (qty <= 0) {
            showErrorSnackBar(context, 'Please enter a valid quantity');
            return;
          }
          Navigator.pop(context);
          _txtRequireQuantity.clear();
          manageSellInventoryPermissions(newItem, quantityOverride: qty);
        },
        // measures: measures
      );
    } else if ((newItem.priceChangeAtSale!)) {
      showRequestPriceChangeDialog(
          quantity: selQuantity.toInt(),
          context: context,
          onTap: () {
            newItem.price = double.parse(_txtRequirePrice.text);
            Navigator.pop(context);
            _txtRequireQuantity.clear();
            _txtRequirePrice.clear();
            manageSellInventoryPermissions(newItem);
            // int status = await updateOrderLinePrice(orderLineId, reason, price, productName, quantity)
          },
          txtPrice: _txtRequirePrice,
          txtQuantity: _txtRequireQuantity,
          txtReason: _txtReason,
          item: newItem);
    } else {
      manageSellInventoryPermissions(newItem);
    }
  }


  Future<void> _loadLastOrder() async {
    setState(() {
      _loading = true;
      _error = "";
      _allLines = [];
      _visibleLines = [];
      _modifiers = [];
    });

    try {
      final lastOrder = await getLastOrderOfPosition(
        widget.position["positionEntry"]?["position_entry_id"]??nullId,
        0,
        context,
      );

      if (lastOrder != null && lastOrder["lines"] != null) {
        final seenLineIds = <String>{};
        for (final raw in (lastOrder['lines'] as List)) {
          final line = raw as Map<dynamic, dynamic>;
          if (isApiModifierOrChildOrderLineRow(line)) {
            _modifiers.add(line);
            continue;
          }
          final rowId = apiOrderLineRowId(line);
          if (rowId != null && seenLineIds.contains(rowId)) {
            continue;
          }
          if (rowId != null) seenLineIds.add(rowId);

          final matrix = matrixes.firstWhere(
                (m) => m["r_item_matrix_id"] == line["r_item_matrix_id"],
            orElse: () => null,
          );
          final ol = OrderLine.fromMap(Map<String, dynamic>.from(line));
          ol.matrix = matrix;
          _allLines.add(ol);
        }

        // attach modifiers to parents
        for (final ol in _allLines) {
          for (final m in _modifiers) {
            if (m["parent_order_line_id"] != nullId &&
                ol.orderLineId == m["parent_order_line_id"]) {
              ol.modifiers.add(m);
            }
          }
        }
      }
      _visibleLines = List<OrderLine>.from(_allLines);
    } catch (e) {
      _error = e.toString();
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _applySearch(String q) {
    final s = q.trim().toLowerCase();
    if (s.isEmpty) {
      setState(() => _visibleLines = List<OrderLine>.from(_allLines));
      return;
    }
    setState(() {
      _visibleLines = _allLines.where((l) {
        final name = (l.name ?? "").toString().toLowerCase();
        return name.contains(s);
      }).toList();
    });
  }

  double get _total => _allLines.fold<double>(
      0, (sum, line) => sum + (line.total ?? (line.price ?? 0) * (line.quantity ?? 0)));

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final w = MediaQuery.of(context).size.width * widget.widthFraction;
    final entry = widget.position["positionEntry"];
    final persons = (entry?["guest_no"] ??
            widget.position["guestNumber"] ??
            widget.position["guest_number"] ??
            0)
        .toString();
    final arrival = entry != null
        ? getFormattedDateAndTime(entry["arrival_time"])
        : "";
    return Container(
      width: w,
      color: cs.surface,
      child: Column(
        children: [
          // HEADER BAR (like screenshot)
          _HeaderBar(
            tableTitle: widget.position["number"]?.toString() ?? "",
            persons: persons,
            arrival: arrival,
            onClose: widget.onClose,
          ),

          // ADD / SEARCH SECTION
          Padding(
            padding: EdgeInsets.fromLTRB(12, 6, 12, 10),
            child: Row(
              children: [
                // search box
                Expanded(
                  child: CupertinoTextField(
                    controller: _search,
                    onChanged: _applySearch,
                    style: TextStyle(color: cs.onSurface, fontSize: 14),
                    placeholderStyle: TextStyle(
                      color: cs.onSurfaceVariant,
                      fontSize: 14,
                    ),
                    cursorColor: cs.primary,
                    placeholder: Locales.string(context, "Search"),
                    prefix: Padding(
                      padding: EdgeInsets.only(left: 8),
                      child: Icon(Icons.search, color: cs.onSurfaceVariant),
                    ),
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerHighest,
                      borderRadius: appSurfaceRadius,
                      border: Border.all(
                        color: cs.outline.withValues(alpha: 0.22),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // add button (same place as screenshot right side button)
              ],
            ),
          ),

          // LINES
          Expanded(
            child: _buildLines(),
          ),

          // TOTAL BAR + ACTION
          _TotalBar(
            total: _total,
            buttonText: Locales.string(context, "Add products"),
            onPressed: (){
              Navigator.push(context, MaterialPageRoute(builder: (_) => SelectProduct(
                selQuantity: 1,
                onSelect: (item, {fromDrag = false}) {
                  settleOrderLine(Product.fromJson(item));
                },
              )));
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLines() {
    if (_loading) {
      return const Center(
        child: CupertinoActivityIndicator(radius: 14, color: kPrimaryColor),
      );
    }
    if (_error.isNotEmpty) {
      final cs = Theme.of(context).colorScheme;
      return Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: kPaddingMedium),
          child: Text(
            _error,
            textAlign: TextAlign.center,
            style: TextStyle(color: cs.onSurfaceVariant, fontSize: 14),
          ),
        ),
      );
    }
    if (_visibleLines.isEmpty) {
      final cs = Theme.of(context).colorScheme;
      return Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: kPaddingMedium),
          child: LocaleText(
            "This table has no product yet",
            style: TextStyle(color: cs.onSurfaceVariant, fontSize: 14),
          ),
        ),
      );
    }

    return ListView.separated(
      controller: _scroll,
      padding: EdgeInsets.fromLTRB(12, 6, 12, 12),
      itemCount: _visibleLines.length,
      separatorBuilder: (_, __) => const Divider(height: 8),
      itemBuilder: (_, i) {
        final line = _visibleLines[i];
        return _OrderLineTile(line: line, index: i + 1);
      },
    );
  }
}

/// ---- UI pieces -------------------------------------------------------------

class _HeaderBar extends StatelessWidget {
  const _HeaderBar({
    required this.tableTitle,
    required this.persons,
    required this.arrival,
    this.onClose,
  });

  final String tableTitle;
  final String persons;
  final String arrival;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final onHeader = cs.onPrimary;
    return Container(
      padding: EdgeInsets.fromLTRB(12, 8, 8, 8),
      decoration: BoxDecoration(
        color: cs.primary,
        border: Border(
          bottom: BorderSide(color: cs.outline.withValues(alpha: 0.22)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // title row
          Row(
            children: [
              Expanded(
                child: Text(
                  tableTitle.isEmpty ? Locales.string(context, "Table") : tableTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: onHeader,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                onPressed: onClose,
                tooltip: Locales.string(context, "Close"),
                icon: Icon(Icons.close, size: 18, color: onHeader),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              ),
            ],
          ),
          const SizedBox(height: 2),
          // subline: persons + arrival
          Row(
            children: [
              Text(
                '${persons} ${Locales.string(context, "persons")}',
                style: TextStyle(
                  color: onHeader.withValues(alpha: 0.92),
                  fontSize: 12,
                ),
              ),
              if (arrival.isNotEmpty) ...[
                const SizedBox(width: 8),
                Text(
                  arrival,
                  style: TextStyle(
                    color: onHeader.withValues(alpha: 0.92),
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}


class _OrderLineTile extends StatelessWidget {
  const _OrderLineTile({required this.line, required this.index});

  final OrderLine line;
  final int index;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final qty = line.quantity ?? 0;
    final price = line.price ?? 0.0;
    final total = line.total ?? (qty * price);

    final controller = ExpandableController(initialExpanded: true);

    return ExpandablePanel(
      controller: controller,
      theme: ExpandableThemeData(
        iconColor: cs.onSurfaceVariant,
        iconPlacement: ExpandablePanelIconPlacement.right,
        headerAlignment: ExpandablePanelHeaderAlignment.center,
        hasIcon: true,
        tapHeaderToExpand: true,
        tapBodyToCollapse: true,
      ),
      header: Row(
        children: [
          // round index badge
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: kPrimaryColor.withValues(alpha: 0.12),
              border: Border.all(color: kPrimaryColor, width: 2),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              '$index',
              style: TextStyle(
                color: kPrimaryColor,
                fontSize: 14,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 10),
          // name + qty
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // name
                Text(
                  (line.name ?? '').toString(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                // qty
                Row(
                  children: [
                    Text(
                      '${Locales.string(context, "Quantity")}: ',
                      style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12),
                    ),
                    Text(
                      '$qty',
                      style: TextStyle(color: cs.onSurface, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // price (right aligned)
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                Utils.formatPrice(price),
                style: TextStyle(
                  color: cs.onSurfaceVariant,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                Utils.formatPrice(total),
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
            ],
          ),
        ],
      ),
      collapsed: const SizedBox.shrink(),
      expanded: (line.modifiers.isEmpty)
          ? Padding(
        padding: EdgeInsets.only(left: 8.0, top: 6, bottom: 6),
        child: Text(
          Locales.string(context, "No modifiers"),
          style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12),
        ),
      )
          : Column(
        children: line.modifiers.map((m) {
          return Padding(
            padding: EdgeInsets.only(left: 8.0, top: 6, bottom: 6),
            child: Row(
              children: [
                Icon(Icons.subdirectory_arrow_right, size: 16, color: cs.onSurfaceVariant),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    (m["product_name"] ?? "").toString(),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: cs.onSurface,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _TotalBar extends StatelessWidget {
  const _TotalBar({
    required this.total,
    required this.onPressed,
    required this.buttonText,
  });

  final double total;
  final VoidCallback? onPressed;
  final String buttonText;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      height: 64,
      padding: EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        border: Border(
          top: BorderSide(color: cs.outline.withValues(alpha: 0.28)),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '${Locales.string(context, "Total")}:  ${Utils.formatPrice(total)}',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: cs.onSurface,
              ),
            ),
          ),
          SizedBox(
            height: 40,
            child: ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: kPrimaryColor,
                foregroundColor: kWhiteColor,
                padding: EdgeInsets.symmetric(horizontal: 14),
                shape: RoundedRectangleBorder(borderRadius: appSurfaceRadius),
              ),
              child: Text(
                buttonText,
                style: const TextStyle(color: kWhiteColor, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
