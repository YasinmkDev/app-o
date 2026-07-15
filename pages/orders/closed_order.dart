// ignore_for_file: use_build_context_synchronously
import 'dart:convert';
import 'package:resturantpos/constants.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart' as myProvider;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/data/matrix_data_source.dart';
import 'package:resturantpos/global/global_vars.dart';
import '../../controllers/order/pos_order_state_notifier.dart';
import 'package:resturantpos/models/category.dart';
import 'package:resturantpos/models/customer.dart';
import 'package:resturantpos/services/api_services.dart';
import 'package:resturantpos/utils.dart';
import 'package:resturantpos/widgets/custom_button.dart';
import 'package:sunmi_printer_plus/column_maker.dart';
import 'package:sunmi_printer_plus/enums.dart';
import 'package:sunmi_printer_plus/sunmi_printer_plus.dart';
import 'package:sunmi_printer_plus/sunmi_style.dart';
import 'package:syncfusion_flutter_core/theme.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';
import '../../constants.dart';
import '../../data/product_data_source.dart';
import '../../global/global_data.dart';
import '../../global/global_functions.dart';
import '../../models/invoice.dart';
import '../../models/order_line.dart';
import '../../models/user.dart';
import '../../widgets/single_button_alert_cupertino_ok_dialog.dart';
import '../printing page/pdf_api.dart';
import '../printing page/pdf_invoice_api.dart';

// final  newOrderGlobalKey = GlobalKey<_NewOrderScreenState>();

class ClosedOrderScreen extends ConsumerStatefulWidget {
  const ClosedOrderScreen(
      {this.position, this.order, this.payFromDineIn, this.orderStatusId});

  final Map? position;
  final Map? order;
  final bool? payFromDineIn;
  final int? orderStatusId;

  @override
  ConsumerState<ClosedOrderScreen> createState() => _ClosedOrderScreenState();
}

class _ClosedOrderScreenState extends ConsumerState<ClosedOrderScreen> {
  int offset = 0;
  List posItems = [];
  List helpingItems = [];
  int? selectedIndex;
  double selQuantity = 1;
  final scrollController = ScrollController();
  final categoryScrollController = ScrollController();
  final orderLinesScrollController = ScrollController();
  final List<int> qtyAmounts = [0, 1, 2, 3, 4, 6, 7, 8, 9, 10, 11];
  TextEditingController txtTax = TextEditingController(text: "0");
  late TextEditingController txtDescription;
  late String selDate;
  double discount = 0.0;
  int tip = 0;
  var txtSearch = TextEditingController();
  var txtCustomer = TextEditingController();
  double totalTax = 0.0;
  var txtCustomQtyAmount = TextEditingController();
  double totalOrder = 0.0;
  double subTotal = 0.0;
  bool paymentVisible = false;
  double selectedCashCard = 0.0;
  final txtTotalOrder = TextEditingController();

  // final txtBalance = TextEditingController();
  final txtReceived = TextEditingController(text: "0");
  final txtDue = TextEditingController();
  final txtChange = TextEditingController(text: "0");

  Customer? selectedCustomer;
  Map? lastOrder;
  Map? selectedTable;

  // List childCategories = [];
  // List allChildCategories = [];
  List<ItemCategory> allCategories = [];
  var oldOrderLines = [];
  var txtGuestNo = TextEditingController(text: numberOfGuests.toString());
  List<ItemCategory> parentCategories = [];
  List<bool> toggleValues = List.generate(3, (_) => false);
  List<OrderLine> posOrderLines = [];
  List posPaymentTypes = [];
  List posCurrencyTypes = [];
  Map? selectedPaymentType;
  int? selectedPaymentIndex;
  double currencyValue = 0.0;
  bool isPayed = false;
  bool isPartiallyPaid = false;
  var selPaymentTypes = [];
  var selPaymentIndexes = [];
  var txtTotalPayed = TextEditingController(text: "0");
  bool noRetailCustomerSale = false;

  String tipPercentage = "";
  var txtTip = TextEditingController(text: "0");
  var txtDiscount = TextEditingController(text: "0");

  int numGuests = 0;
  int selectedGuestIndex = 0;
  var isProductDragging = false;
  var isTipPercentage = false;
  var isDiscountPercentage = false;
  double totalTip = 0;
  bool productsVisible = false;
  List<ItemCategory> helpingCategories = [];
  bool isPrintedToKitchen = false;
  String printedToKitchenDate = '';

  ItemCategory? selectedCategory;

  ScrollController dataGridController = ScrollController();
  ScrollController matrixDataGridController = ScrollController();
  DataGridController sfController = DataGridController();
  bool showKeyboard = false;
  var txtController = TextEditingController();
  OrderLine? selectedOrderLine;
  int selectedOrderLineIndex = 0;
  String? orderId;
  bool isPrintLoading = false;
  User? signedUser;
  int orderTypeId = selectedAppType == AppType.Retail
      ? OrderType.Retail.index
      : selectedAppType == AppType.Restaurant
          ? OrderType.Restaurant.index
          : 0;
  late GlobalData globalDataProvider;
  // orderStateProvider is no longer needed - using Riverpod state notifier instead
  // late PosOrderState orderStateProvider;
  List selectedModifiers = [];
  bool screenViewValue = getLocalAdministrationByName(
              posProductMenuasGridKey)?["administrationValue"] ==
          "true"
      ? true
      : false;
  @override
  void initState() {
    super.initState();
    // TODO: implement initState
    Map<String, dynamic>? customer = customers.firstWhere(
        (element) => element["customer_id"] == widget.order!["customer_id"],
        orElse: () => null);
    if (customer != null) {
      selectedCustomer = Customer.fromJson(customer);
    }
    globalDataProvider =
        myProvider.Provider.of<GlobalData>(context, listen: false);
    // orderStateProvider is no longer needed - using Riverpod state notifier instead
    signedUser = globalDataProvider.signedUser;
    if (widget.position != null) {
      orderTypeId = 0;
      for (int i = 1; i < numberOfGuests; i++) {
        ref.read(posOrderStateNotifierProvider.notifier).addSplit();
      }
    }
    ;
    selDate = getCurrentDate();
    txtDescription = TextEditingController();
    fetchCategories();
    if (widget.position != null) {
      selectedTable = widget.position;
      paymentVisible = widget.payFromDineIn ?? false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        getLastOrder();
        setState(() {});
      });
    }
    if (widget.order != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        getLastOrder();
      });
    }
    if (getLocalAdministrationByName(defaultTipPercentageKey) != null) {
      tipPercentage = getLocalAdministrationByName(
          defaultTipPercentageKey)!["administrationValue"];
      txtTip.text = tipPercentage;
    }
    fetchPaymentTypes();
    Map? noRetailCustomer = administrations.firstWhere(
        (element) => element["administrationName"] == "NoRetailCustomerSale",
        orElse: () => null);
    noRetailCustomerSale = noRetailCustomer != null
        ? noRetailCustomer["administrationValue"] == "true"
            ? true
            : false
        : false;
    screenViewValue = selectedAppType == AppType.Pharmacy ||
        selectedAppType == AppType.WholeSale ||
        selectedAppType == AppType.Retail;
    print("screen viwe value");
    print(screenViewValue);
  }

  printInvoiceTest() async {
    final date = DateTime.now();
    final dueDate = date.add(Duration(days: 7));
    final invoice = Invoice(
        info: InvoiceInfo(
          date: date,
          dueDate: dueDate,
          description: 'My description...',
          number: '${DateTime.now().year}-9999',
        ),
        items: posOrderLines.map((orderLine) {
          return InvoiceItem(
            name: orderLine.name ?? "",
            quantity: orderLine.quantity!.toInt(),
            unitPrice: orderLine.price!,
          );
        }).toList());

    final pdfFile = await PdfInvoiceApi.generate(invoice);
    PdfApi.openFile(pdfFile);
  }

  printInvoice() async {
    await SunmiPrinter.printText('Cizaro',
        style: SunmiStyle(
            fontSize: SunmiFontSize.XL,
            bold: true,
            align: SunmiPrintAlign.CENTER));
    // await SunmiPrinter.printText('Transfer',style: SunmiStyle(fontSize: SunmiFontSize.LG,bold: true,align: SunmiPrintAlign.CENTER));
    await SunmiPrinter.printText(
        '${Locales.string(context, "branch")}: ${globalDataProvider.branch["name"]}',
        style: SunmiStyle(bold: true));
    // await SunmiPrinter.printText('Receiver: ${branchReceiver.name}',style: SunmiStyle(bold: true));
    // await SunmiPrinter.printText("Bill No #:${widget.order.id}",style: SunmiStyle(bold: true));
    await SunmiPrinter.printText(
        "${Locales.string(context, "Date")}: ${getCurrentDate()}",
        style: SunmiStyle(bold: true));

    // await SunmiPrinter.(ch: '-');
    await SunmiPrinter.printText(Locales.string(context, "Items"),
        style: SunmiStyle(bold: true, align: SunmiPrintAlign.RIGHT));

    double total = 0;
    for (var oi in posOrderLines) {
      total += oi.quantity! * oi.price!;
      await SunmiPrinter.printText('${oi.name}',
          style: SunmiStyle(bold: true, align: SunmiPrintAlign.RIGHT));
      await SunmiPrinter.printText(
          '${doFormat(oi.quantity!)} * ${doFormat(oi.price!)} = ${doFormat(oi.quantity! * oi.price!)}${getLocalAdministrationByName((currentCurrencyKey)) != null ? getLocalAdministrationByName(currentCurrencyKey)!['value'] : ""}',
          style: SunmiStyle(align: SunmiPrintAlign.LEFT));
    }
    // await SunmiPrinter.(ch: '-');
    await SunmiPrinter.printRow(cols: [
      ColumnMaker(text: Locales.string(context, "TOTAL"), width: 6),
      ColumnMaker(
          text:
              "${doFormat(totalOrder)} ${getLocalAdministrationByName(currentCurrencyKey) != null ? getLocalAdministrationByName(currentCurrencyKey)!['value'] : ""}",
          width: 6,
          align: SunmiPrintAlign.RIGHT),
    ]);
    // await SunmiPrinter.text(
    //   'Hello, World!',
    //   styles: PosStyles(align: PosAlign.center),
    // );
    await SunmiPrinter.printRow(cols: [
      ColumnMaker(text: Locales.string(context, "Discount"), width: 6),
      ColumnMaker(
          text: "${discount}% (${doFormat(total * (discount / 100))})",
          width: 6,
          align: SunmiPrintAlign.RIGHT),
    ]);
    await SunmiPrinter.printRow(cols: [
      ColumnMaker(text: Locales.string(context, "Grand Total"), width: 6),
      ColumnMaker(
          text:
              "${doFormat(totalOrder * (1 - (discount / 100)))} ${getLocalAdministrationByName(currentCurrencyKey) != null ? getLocalAdministrationByName(currentCurrencyKey)!['value'] : ""}",
          width: 6,
          align: SunmiPrintAlign.RIGHT),
    ]);
    // await SunmiPrinter.hr(ch: '-',);
    // await SunmiPrinter.printText("ملاحظات",style: SunmiStyle(bold: true,align: SunmiPrintAlign.RIGHT),linesAfter: 1);
    // await SunmiPrinter.printText(widget.order.remarks,style: SunmiStyle(align: SunmiPrintAlign.RIGHT),linesAfter: 1);
    // await SunmiPrinter.hr(ch: '-',linesAfter: 2);
  }

  void fetchPaymentTypes() async {
    List allPayments = paymentTypes;
    List allCurrencyTypes = currencyTypes;
    posPaymentTypes = allPayments
        .where((element) =>
            element["is_active"] == true && element["visible"] == true)
        .toList();
    posCurrencyTypes = allCurrencyTypes
        .where((element) => element["is_active"] == true)
        .toList();
    sortCurrencyTypesByDenomination(posCurrencyTypes);
    if (getLocalAdministrationByName(defaultPaymentTypeKey) != null) {
      selectedPaymentType = paymentTypes.firstWhere(
          (element) =>
              element["payments_type_id"] ==
              getLocalAdministrationByName(
                  defaultPaymentTypeKey)?["administrationValue"],
          orElse: () => null);
      if (selectedPaymentType != null) {
        selectedPaymentIndex = paymentTypes.indexOf(selectedPaymentType);
      }
    }
  }

  void getLastOrder() async {
    List modifiers = [];
    lastOrder = widget.order;
    if (lastOrder != null) {
      orderId = lastOrder!["order_id"];
      if (lastOrder!["lines"] != null) {
        for (var orderLine in lastOrder!['lines'] as List) {
          if (!(orderLine["is_modifier"])) {
            ref.read(posOrderStateNotifierProvider.notifier).addSplitOrderLines(
                OrderLine.fromMap(orderLine), orderLine["customer_split"]);
            ref
                .read(posOrderStateNotifierProvider.notifier)
                .addPosOrderLine(OrderLine.fromMap(orderLine));
          } else {
            modifiers.add(orderLine);
          }
        }
        for (var orderLine in posOrderLines) {
          for (var modifier in modifiers) {
            if (modifier["parent_order_line_id"] != nullId &&
                orderLine.orderLineId == modifier["parent_order_line_id"]) {
              orderLine.modifiers.add(modifier);
            }
          }
          // if (orderLine.matrix!=null) {
          //   await addItemMatrix(orderLine.matrix!["r_item_matrix_id"], orderLine.orderLineId, context)
          //       .catchError((error) {
          //     print(error);
          //     showError(error.toString(), context);
          //   });
          // }
        }
        updateTotalAndSubTotal();
        goToEndOfOrderLinesList();
        setState(() {});
      }
    }
  }
  // void scrollListener() async {
  //   if (isLoadingMore) return;
  //   if (scrollController.position.pixels >=
  //       scrollController.position.maxScrollExtent * (70 / 100)) {
  //     offset += 15;
  //     setState(() {
  //       isLoadingMore = true;
  //     });
  //     fetchItems();
  //     setState(() {
  //       isLoadingMore = false;
  //     });
  //   }
  // }

  void fetchItems() {
    List newItems = items;
    posItems.addAll(newItems);
    helpingItems.addAll(newItems);
    setState(() {
      // isLoading = false;
    });
  }

  void fetchCategories() async {
    for (var category in categories) {
      ItemCategory itemCategory = ItemCategory.fromJson(category);
      allCategories.add(itemCategory);
      helpingCategories.add(itemCategory);
      if (itemCategory.parentCategoryId == itemCategory.categoryId ||
          itemCategory.parentCategoryId == nullId) {
        parentCategories.add(itemCategory);
      }
    }
    setState(() {});
    fetchItems();
  }

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final GlobalKey orderLineGlobalKey = GlobalKey();
  Map<String, List> splitLists = {};

  void manageDefaultCustomer() {
    if (!noRetailCustomerSale) {
      Map? customer;
      if (toggleValues[0]) {
        customer = customers.firstWhere(
            (element) => element["customer_id"] == dineInCustomer,
            orElse: () => null);
      } else if (toggleValues[1]) {
        customer = customers.firstWhere(
            (element) => element["customer_id"] == pickUpCustomer,
            orElse: () => null);
      } else {
        customer = customers.firstWhere(
            (element) => element["customer_id"] == deliveryCustomer,
            orElse: () => null);
      }
      if (customer != null) {
        selectedCustomer = Customer.fromJson(customer as Map<String, dynamic>);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Navigator.pop(context);
    // Read from controller state instead of old PosOrderState
    final orderState = ref.watch(posOrderStateNotifierProvider);
    posOrderLines = orderState.posOrderLines;
    selPaymentTypes = orderState.selPaymentTypes;
    // Cast splitLists to proper type
    splitLists = orderState.splitLists.map(
      (key, value) => MapEntry(key, value as List),
    );
    numGuests = orderState.numGuests;
    ProductDataSource dataSource = ProductDataSource(products: posItems);
    print(widget.order);
    // Navigator.pop(context);
    return Scaffold(
      key: _scaffoldKey,
      body: ListView(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  height: getHeight(context),
                  padding: EdgeInsets.all(18),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF12151A), Color(0xFF1E232B)],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top bar
                      Row(
                        children: [
                          CupertinoNavigationBarBackButton(onPressed: () {
                            clearOrder();
                            Navigator.pop(context);
                          }),
                          const SizedBox(width: 8),
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: kWhiteColor.withValues(alpha: .06),
                              borderRadius: appSurfaceRadius,
                              border: Border.all(
                                  color: kWhiteColor.withValues(alpha: .12)),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.lock,
                                    size: 16,
                                    color: kWhiteColor.withValues(alpha: .9)),
                                const SizedBox(width: 6),
                                Text(
                                  widget.orderStatusId == null
                                      ? "New Order"
                                      : OrderStatuses
                                          .values[widget.orderStatusId!].name
                                          .toString(),
                                  style: const TextStyle(
                                      color: kWhiteColor,
                                      fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      _infoTile(
                        icon: Icons.person_outline,
                        label: Locales.string(context, "Customer"),
                        value: selectedCustomer != null
                            ? "${selectedCustomer!.firstname} ${selectedCustomer!.surname}"
                            : "-",
                      ),
                      const SizedBox(height: 10),
                      _infoTile(
                        icon: Icons.request_quote_outlined,
                        label: Locales.string(context, "Total"),
                        value: Utils.formatPrice(totalOrder),
                      ),
                      const SizedBox(height: 10),
                      _infoTile(
                        icon: Icons.apartment_outlined,
                        label: Locales.string(context, "Company"),
                        value: defaultCompany != null
                            ? defaultCompany!["companyName"]
                            : "-",
                      ),

                      const Spacer(),
                      // Totals pill
                      Container(
                        decoration: BoxDecoration(
                          color: kWhiteColor.withValues(alpha: .05),
                          borderRadius: appSurfaceRadius,
                          border:
                              Border.all(color: kWhiteColor.withValues(alpha: .08)),
                        ),
                        padding: EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        child: Row(
                          children: [
                            Expanded(
                                child: _totalCell(
                                    Locales.string(context, "Subtotal"),
                                    "\$${doFormat(subTotal)}")),
                            Container(
                                width: 1,
                                height: 24,
                                color: kWhiteColor.withValues(alpha: .08)),
                            Expanded(
                                child: _totalCell(
                                    Locales.string(context, "total"),
                                    "\$${doFormat(totalOrder)}")),
                            Container(
                                width: 1,
                                height: 24,
                                color: kWhiteColor.withValues(alpha: .08)),
                            Expanded(
                                child: _totalCell(
                                    Locales.string(context, "Tax"),
                                    "\$${doFormat(totalTax)}")),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: orderLineComponent(),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget orderLineComponent() {
    return Container(
      padding: EdgeInsets.all(24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0E1116), Color(0xFF12161D)],
        ),
      ),
      child: StatefulBuilder(
        key: orderLineGlobalKey,
        builder: (context, setOrderLinesState) {
          return SizedBox(
            height: getHeight(context),
            child: Column(
              children: [
                // List header
                Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: kWhiteColor.withValues(alpha: .06),
                    borderRadius: appSurfaceRadius,
                    border: Border.all(color: kWhiteColor.withValues(alpha: .08)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                          flex: 2,
                          child: Text(Locales.string(context, "product"),
                              style: const TextStyle(
                                  color: kWhiteColor,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600))),
                      Expanded(
                          child: Text(Locales.string(context, "Quantity"),
                              style: TextStyle(color: kWhiteColor.withValues(alpha: 0.70)))),
                      Expanded(
                          child: Text(Locales.string(context, "Price"),
                              style: TextStyle(color: kWhiteColor.withValues(alpha: 0.70)))),
                      Expanded(
                          child: Text(Locales.string(context, "Total"),
                              style: TextStyle(color: kWhiteColor.withValues(alpha: 0.70)))),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // Items
                Expanded(
                  child: ListView.builder(
                    controller: orderLinesScrollController,
                    itemCount: splitLists.entries.length,
                    itemBuilder: (context, index) {
                      String guestKey = splitLists.keys.elementAt(index);
                      final rows = splitLists[guestKey]!;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (splitLists.length > 1 && posOrderLines.isNotEmpty)
                            Padding(
                              padding: EdgeInsets.only(
                                  left: 4, top: 12, bottom: 6),
                              child: Chip(
                                backgroundColor: kPrimaryColor.withValues(alpha: .15),
                                label: Text(
                                  "${guestKey}  ${index + 1}",
                                  style: TextStyle(
                                      color: kPrimaryColor,
                                      fontWeight: FontWeight.w600),
                                ),
                                shape: RoundedRectangleBorder(
                                  side: BorderSide(
                                      color: kPrimaryColor.withValues(alpha: .4)),
                                  borderRadius: appSurfaceRadius,
                                ),
                              ),
                            ),
                          ...rows.asMap().entries.map((e) {
                            final orderLine = e.value;
                            final zebra = e.key.isEven
                                ? kWhiteColor.withValues(alpha: .03)
                                : kWhiteColor.withValues(alpha: .06);
                            final total = doFormat(
                                orderLine.price! * orderLine.quantity!);

                            return Container(
                              margin: EdgeInsets.only(bottom: 6),
                              padding: EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 12),
                              decoration: BoxDecoration(
                                color: zebra,
                                borderRadius: appSurfaceRadius,
                                border: Border.all(
                                    color: kWhiteColor.withValues(alpha: .05)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        flex: 2,
                                        child: Text(orderLine.name ?? "",
                                            style: const TextStyle(
                                                color: kWhiteColor,
                                                fontSize: 15,
                                                fontWeight: FontWeight.w600),
                                            overflow: TextOverflow.ellipsis),
                                      ),
                                      Expanded(
                                          child: Text(
                                              doFormat(orderLine.quantity!
                                                  .toDouble()),
                                              style: const TextStyle(
                                                  color: kWhiteColor))),
                                      Expanded(
                                          child: Text(
                                              doFormat(orderLine.price!),
                                              style: const TextStyle(
                                                  color: kWhiteColor))),
                                      Expanded(
                                          child: Text(total,
                                              style: const TextStyle(
                                                  color: kGreenColor,
                                                  fontWeight:
                                                      FontWeight.w700))),
                                    ],
                                  ),
                                  if (orderLine.matrix != null)
                                    Padding(
                                      padding: EdgeInsets.only(top: 8.0),
                                      child: Text(
                                        orderLine.matrix[
                                                "matrix_atributes_name"] ??
                                            "",
                                        style: TextStyle(
                                            color: kPrimaryColor, fontSize: 12),
                                      ),
                                    ),
                                  if (orderLine.modifiers.isNotEmpty)
                                    Padding(
                                      padding: EdgeInsets.only(top: 8.0),
                                      child: Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: orderLine.modifiers
                                            .map<Widget>((m) {
                                          return Container(
                                            padding: EdgeInsets.symmetric(
                                                horizontal: kPaddingSmall, vertical: 6),
                                            decoration: BoxDecoration(
                                              color: kPrimaryColor
                                                  .withValues(alpha: .18),
                                              borderRadius:
                                                  appSurfaceRadius,
                                              border: Border.all(
                                                  color: kPrimaryColor
                                                      .withValues(alpha: .4)),
                                            ),
                                            child: Text(
                                              m["name"] ??
                                                  m["product_name"] ??
                                                  "",
                                              style: TextStyle(
                                                  color: kPrimaryColor,
                                                  fontSize: textSmallStyle.fontSize,
                                                  fontWeight: FontWeight.w600),
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    ),
                                ],
                              ),
                            );
                          }).toList(),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _infoTile(
      {required IconData icon, required String label, required String value}) {
    return Container(
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kWhiteColor.withValues(alpha: .05),
        borderRadius: appSurfaceRadius,
        border: Border.all(color: kWhiteColor.withValues(alpha: .08)),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: kPrimaryColor.withValues(alpha: .2),
              borderRadius: appSurfaceRadius,
            ),
            child: Icon(icon, color: kPrimaryColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style:
                        TextStyle(color: kWhiteColor.withValues(alpha: 0.70), fontSize: 12)),
                const SizedBox(height: 2),
                Text(value,
                    style: const TextStyle(
                        color: kWhiteColor, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _totalCell(String title, String value) {
    return Column(
      children: [
        Text(title,
            style: TextStyle(color: kWhiteColor.withValues(alpha: 0.70), fontSize: 12)),
        const SizedBox(height: 4),
        Text(value,
            style: const TextStyle(
                color: kWhiteColor, fontWeight: FontWeight.w700)),
      ],
    );
  }

  getItemCard(OrderLine item) {
    var height = MediaQuery.of(context).size.height;
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: () {},
      onLongPress: () {
        setState(() {
          posOrderLines.removeWhere((oi) => oi.itemId == item.itemId);
        });
      },
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 5, vertical: 5),
        padding: EdgeInsets.only(left: 10, right: 10, top: 5, bottom: 12),
        decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: appSurfaceRadius,
            boxShadow: const [BoxShadow(color: kGreyColor, blurRadius: 3)]),
        height: height * 0.1,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                SizedBox(
                  width: getWidth(context) / 1.2,
                  child: Text(
                    '${item.name}',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: kBlackColor),
                  ),
                ),
              ],
            ),
            Row(
              children: [
                const Text(
                  'Note: ',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: kBlackColor),
                ),
                Expanded(
                  child: Text(
                    item.displayNote,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: kBlackColor),
                  ),
                ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Quantity: ${doFormat(item.quantity!.toDouble())} *  Price: ${doFormat(item.price!)} ${getLocalAdministrationByName(currentCurrencyKey) != null ? getLocalAdministrationByName(currentCurrencyKey)!['value'] : ""}',
                  style: const TextStyle(fontSize: 12, color: kBlackColor),
                ),
                Text(
                  '${Locales.string(context, "total price")}: ${doFormat(item.price! * item.quantity!)} ${getLocalAdministrationByName(currentCurrencyKey) != null ? getLocalAdministrationByName(currentCurrencyKey)!['value'] : ""}',
                  style: const TextStyle(
                      color: kGreenColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold),
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  getOrderDetails() {
    double total = 0;
    for (var oi in posOrderLines) {
      total += oi.quantity! * oi.price!;
    }
    final cs = Theme.of(context).colorScheme;
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 5, vertical: 5),
      padding: EdgeInsets.all(kPaddingSmall),
      decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: appSurfaceRadius,
          boxShadow: const [BoxShadow(color: kGreyColor, blurRadius: 1)]),
      child: Column(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                textDirection: TextDirection.rtl,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${Locales.string(context, "total")}:  '
                        '${doFormat(total)} ${getLocalAdministrationByName(currentCurrencyKey) != null ? getLocalAdministrationByName(currentCurrencyKey)!['value'] : ""}',
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: kBlackColor),
                        textDirection: TextDirection.rtl,
                      ),
                      Text(
                        '${Locales.string(context, "item_count")}: '
                        '${posOrderLines.length}',
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: kBlackColor),
                        textDirection: TextDirection.rtl,
                      ),
                    ],
                  ),
                  InkWell(
                    onTap: () {
                      showDatePicker(
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime(DateTime.now().year - 15),
                              lastDate: DateTime(DateTime.now().year + 15))
                          .then((value) => {
                                if (value != null)
                                  setState(() {
                                    selDate = value.toString().substring(0, 10);
                                  })
                              });
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(CupertinoIcons.calendar_circle),
                            const SizedBox(
                              width: 5,
                            ),
                            Text('${Locales.string(context, "date")}',
                                style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: kBlackColor)),
                          ],
                        ),
                        Text(
                          selDate,
                          style: textNormalWhiteStyle.copyWith(
                              color: kBlackColor),
                        )
                      ],
                    ),
                  )
                ],
              ),
              const SizedBox(
                height: 10,
              ),
              Row(
                children: [
                  Text(
                      '${doFormat(total * (discount / 100))} ${getLocalAdministrationByName(currentCurrencyKey) != null ? getLocalAdministrationByName(currentCurrencyKey)!['value'] : ""}',
                      style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: kBlackColor),
                      textDirection: TextDirection.rtl),
                  // const SizedBox(
                  //   width: 10,
                  // ),
                  // Expanded(
                  //   child: Directionality(
                  //     textDirection: TextDirection.rtl,
                  //     child: TextFormField(
                  //         controller: discountCont,
                  //         textAlignVertical: TextAlignVertical.center,
                  //         maxLines: null,
                  //         keyboardType: TextInputType.datetime,
                  //         onChanged: (v) {
                  //           setState(() {
                  //             discount = intParser(discountCont.text);
                  //             updateTotalAndSubTotal();
                  //           });
                  //         },
                  //         decoration: InputDecoration(
                  //           suffixText: '%',
                  //           alignLabelWithHint: true,
                  //           labelText: Locales.string(context, "discount"),
                  //           labelStyle: const TextStyle(
                  //               color: kTextColor, fontSize: 14),
                  //           contentPadding:
                  //               EdgeInsets.symmetric(horizontal: kPaddingMedium),
                  //           border: outlineInputBorder,
                  //           enabledBorder: OutlineInputBorder(
                  //               borderSide: BorderSide(
                  //                   color: kGreyColor.withValues(alpha: 0.2)),
                  //               borderRadius: appSurfaceRadius),
                  //           focusedBorder: OutlineInputBorder(
                  //               borderSide: BorderSide(
                  //                   color: kGreyColor.withValues(alpha: 0.2)),
                  //               borderRadius: appSurfaceRadius),
                  //         )),
                  //   ),
                  // ),
                ],
              ),
              const SizedBox(
                height: 10,
              ),
              Text(
                '${Locales.string(context, "grand_total")}:${doFormat(total * (1 - discount / 100))} ${getLocalAdministrationByName(currentCurrencyKey) != null ? getLocalAdministrationByName(currentCurrencyKey)!['value'] : ""}',
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: kBlackColor),
                textDirection: TextDirection.rtl,
              ),
            ],
          ),
          const SizedBox(
            height: 10,
          ),
          Directionality(
            textDirection: TextDirection.rtl,
            child: TextFormField(
                textAlignVertical: TextAlignVertical.center,
                maxLines: null,
                controller: txtDescription,
                style: const TextStyle(color: kBlackColor, fontSize: 18),
                decoration: InputDecoration(
                  alignLabelWithHint: true,
                  labelText: Locales.string(context, 'description'),
                  labelStyle:
                      const TextStyle(color: kBlackColor, fontSize: 18),
                  contentPadding: EdgeInsets.symmetric(horizontal: kPaddingMedium),
                  border: outlineInputBorder,
                  enabledBorder: outlineInputBorder,
                  focusedBorder: outlineInputBorder,
                )),
          )
        ],
      ),
    );
  }

  void goToEndOfOrderLinesList() {
    orderLinesScrollController.animateTo(
      orderLinesScrollController.position.maxScrollExtent,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  isValidateOrder() {
    if (posOrderLines.isEmpty) {
      showErrorSnackBar(context, 'Please select order items and modifiers');
      return false;
    }
    return true;
  }

  // update order

  clearOrder() {
    if (orderId != null) {
      if (widget.order == null) {
        cancelOrder(orderId);
      }
    }
    // Clear via notifier only — state lists may be unmodifiable (e.g. const []).
    final notifier = ref.read(posOrderStateNotifierProvider.notifier);
    notifier.clearPosOrderLines();
    notifier.clearSelPaymentTypes();
    notifier.clearSplitOrderLines();
    notifier.setDiscount(0.0);
    notifier.updateTotals(0.0, 0.0, 0.0);
    notifier.setPaymentVisible(false);
    setState(() {
      selDate = getCurrentDate();
      txtDescription.clear();
      discount = 0;
      totalTax = 0;
      totalOrder = 0;
      subTotal = 0;
      paymentVisible = false;
    });
  }

  void updateTotalAndSubTotal({bool refreshUI = true}) {
    double total = 0.0;
    double taxTotal = 0.0;

    for (final OrderLine item in posOrderLines) {
      final double price = (item.price ?? 0).toDouble();
      final double qty = (item.quantity ?? 0).toDouble();
      final double line = price * qty;
      total += line;

      // item.tax can be an amount or a percent string.
      // If you store percent, set item.isTaxPercent == true on your OrderLine (or adapt).
      final double taxVal = double.tryParse(item.tax ?? '0') ?? 0.0;
      if ((item as dynamic).isTaxPercent == true) {
        taxTotal += line * (taxVal / 100.0);
      } else {
        taxTotal += taxVal;
      }
    }

    subTotal = total;

    // Handle discount as % or absolute (uses your existing flag).
    final bool discIsPct = isDiscountPercentage;
    final double discountValue =
        discIsPct ? (total * (discount / 100.0)) : discount;

    // Handle tip as % or absolute (uses your existing flag + txtTip).
    final double tipInput = double.tryParse(txtTip.text.trim()) ?? 0.0;
    final bool tipIsPct = isTipPercentage;
    final double tipValue = tipIsPct ? (total * (tipInput / 100.0)) : tipInput;

    // Grand total
    totalOrder = (total - discountValue) + taxTotal + tipValue;

    totalTax = taxTotal;
    txtTotalOrder.text = totalOrder.toStringAsFixed(2);
    txtDue.text = totalOrder.toStringAsFixed(2);

    // Rebuild BOTH sides:
    if (mounted && refreshUI) setState(() {}); // parent (left panel)
    if (orderLineGlobalKey.currentState != null) {
      orderLineGlobalKey.currentState!
          .setState(() {}); // right panel (StatefulBuilder)
    }
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
  }

  Widget _dialog(BuildContext context, Map item) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: roundedRadiusBy30),
      title: Row(
        children: [
          item["item_image"] != null
              ? ClipRRect(
                  borderRadius: roundedRadiusBy15,
                  child: Image.memory(
                    base64Decode(item["item_image"]),
                    fit: BoxFit.cover,
                    height: 120,
                    width: 120,
                  ),
                )
              : const Text(""),
          sizedBoxWidth(10),
          Column(
            children: [
              Text(
                item["name"] ?? "",
                textAlign: TextAlign.center,
                style: textLargeStyle.copyWith(
                    color: kTextColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w600),
              ),
              sizedBoxHeight(10),
              Row(
                children: [
                  LocaleText(
                    "Ingredients",
                    style: textNormalWhiteStyle.copyWith(color: kTextColor),
                  ),
                  Text(
                    ": ",
                    style: textNormalWhiteStyle.copyWith(color: kTextColor),
                  ),
                  item["ingredients"] != null
                      ? Wrap(
                          children: item["ingredients"].map((e) {
                          return Padding(
                            padding:
                                EdgeInsets.only(right: 5, bottom: 10),
                            child: ChipTheme(
                              data: ChipThemeData(
                                backgroundColor: kPrimaryColor.withValues(alpha: 0.2),
                              ),
                              child: Chip(
                                label: Text(
                                  e,
                                  style: textNormalBlackStyle.copyWith(
                                      color: kPrimaryColor, fontSize: 12),
                                ),
                              ),
                            ),
                          );
                        }).toList())
                      : const SizedBox.shrink(),
                ],
              )
            ],
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          sizedBox20,
          Row(
            children: [
              LocaleText(
                'price',
                style: textLargeStyle.copyWith(color: kTextColor, fontSize: 16),
              ),
              const Text(": "),
              Text(
                doFormat(item["price"]),
                style: textLargeStyle.copyWith(color: kTextColor, fontSize: 16),
              ),
            ],
          ),
          Divider(
            color: kTextColor,
          ),
          sizedBox10,
          Row(
            children: [
              LocaleText(
                'price with tax',
                style: textLargeStyle.copyWith(color: kTextColor, fontSize: 16),
              ),
              const Text(": "),
              Text(
                (item["PricewithTax"]) ?? "",
                style: textLargeStyle.copyWith(color: kTextColor, fontSize: 16),
              ),
            ],
          ),
          Divider(
            color: kTextColor,
          ),
          sizedBox10,
          Row(
            children: [
              Text(
                'sku: ',
                style: textLargeStyle.copyWith(color: kTextColor, fontSize: 16),
              ),
              Text(
                item["upc_sku"] ?? "",
                style: textLargeStyle.copyWith(color: kTextColor, fontSize: 16),
              ),
            ],
          ),
          Divider(
            color: kTextColor,
          ),
          sizedBox10,
          Row(
            children: [
              Text(
                'plu: ',
                style: textLargeStyle.copyWith(color: kTextColor, fontSize: 16),
              ),
              Text(
                item["plu"] ?? "",
                style: textLargeStyle.copyWith(color: kTextColor, fontSize: 16),
              ),
            ],
          ),
          Divider(
            color: kTextColor,
          ),
          sizedBox10,
          selectedAppType != AppType.Waiter
              ? Row(
                  children: [
                    LocaleText(
                      'barcode',
                      style: textLargeStyle.copyWith(
                          color: kTextColor, fontSize: 16),
                    ),
                    const Text(": "),
                    Text(
                      item["barcode"] ?? "",
                      style: textLargeStyle.copyWith(
                          color: kTextColor, fontSize: 16),
                    ),
                  ],
                )
              : Container(),
          Divider(
            color: kTextColor,
          ),
          sizedBox10,
        ],
      ),
      actions: <Widget>[
        Padding(
          padding: EdgeInsets.only(left: 20.0, right: 20, bottom: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: CustomButton(
                  padding: 10,
                  widget: LocaleText(
                    'Close',
                    style: textNormalWhiteStyle.copyWith(
                        color: kTextColor == kBlackColor
                            ? kWhiteColor
                            : kTextColor),
                  ),
                  onTap: () async {
                    Navigator.pop(context);
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // modifier dialog
  List getUniqueModifiers(itemModifiers) {
    Map<String, Map> uniqueModifiersMap = <String, Map>{};
    for (var modifier in itemModifiers) {
      uniqueModifiersMap[modifier["modifier_group_id"]] = modifier;
    }
    return uniqueModifiersMap.values.toList();
  }

  Widget showModifiersDialog(BuildContext context, List itemModifiers, item) {
    final GlobalKey wrapGlobalKey = GlobalKey();
    int selectedCardIndex = -1;
    int selectedModifierIndex = -1;
    List subModifiers = [];
    subModifiers = itemModifiers;
    List modifierGroups = getUniqueModifiers(itemModifiers);
    selectedModifierIndex = 0;
    subModifiers = itemModifiers
        .where((element) =>
            element["modifier_group_id"] ==
            modifierGroups[0]["modifier_group_id"])
        .toList();
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: roundedRadiusBy30),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(""),
          Text(item["name"] ?? ""),
          SizedBox(
            width: 50,
            child: CustomButton(
                padding: 7,
                color: kRedColor,
                borderRadius: 10,
                onTap: () {
                  OrderLine orderLine = posOrderLines.lastWhere(
                      (element) => element.itemId == item["item_id"],
                      orElse: () => OrderLine(itemId: "", modifiers: []));
                  orderLine.modifiers.clear();
                  setState(() {});
                  Navigator.pop(context);
                },
                widget: Center(
                  child: LocaleText(
                    "Cancel",
                    style: TextStyle(color: kWhiteColor, fontSize: 12),
                  ),
                )),
          )
        ],
      ),
      content: StatefulBuilder(
        builder: (context, setModalState) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  modifierGroups.isNotEmpty || modifierGroups.length != 1
                      ? Expanded(
                          flex: 1,
                          child: SizedBox(
                            width: 200,
                            height: 300,
                            child: ListView.builder(
                                padding: EdgeInsets.zero,
                                itemCount: modifierGroups.length,
                                itemBuilder: (context, index) {
                                  return GestureDetector(
                                    onTap: () {
                                      setModalState(() {
                                        subModifiers.clear();
                                        selectedModifierIndex = index;
                                        subModifiers = itemModifiers
                                            .where((element) =>
                                                element["modifier_group_id"] ==
                                                modifierGroups[index]
                                                    ["modifier_group_id"])
                                            .toList();
                                      });
                                    },
                                    child: Container(
                                      decoration: BoxDecoration(
                                          borderRadius: roundedRadiusBy15,
                                          color: selectedModifierIndex == index
                                              ? kPrimaryColor
                                              : null),
                                      child: Padding(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 20.0, vertical: kPaddingSmall),
                                        child: Text(
                                            modifierGroups[index]
                                                ["modifier_group_name"],
                                            style:
                                                textNormalBlackStyle.copyWith(
                                                    fontSize: 14,
                                                    color:
                                                        selectedModifierIndex ==
                                                                index
                                                            ? kWhiteColor
                                                            : kTextColor)),
                                      ),
                                    ),
                                  );
                                }),
                          ),
                        )
                      : const SizedBox.shrink(),
                  Expanded(
                      flex: 2,
                      child: SizedBox(
                        width: 500,
                        height: 300,
                        child: GridView.builder(
                            itemCount: subModifiers.isNotEmpty
                                ? subModifiers.length
                                : modifierGroups.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 5),
                            itemBuilder: (context, index) {
                              return modifierGroups[selectedModifierIndex]
                                      ["modifier_group_unique_option"]
                                  ? modifierSingleSelectionCard(
                                      subModifiers[index],
                                      item["item_id"],
                                      selectedCardIndex == index
                                          ? kBlackColor
                                          : null, () {
                                      selectedCardIndex = index;
                                      setModalState(() {});
                                      setState(() {});
                                    })
                                  : modifierCard(
                                      subModifiers[index],
                                      item["modifier_number"] ?? 0,
                                      item["item_id"], () {
                                      wrapGlobalKey.currentState!
                                          .setState(() {});
                                    });
                            }),
                      )),
                ],
              ),
              Container(
                width: getWidth(context) / 2,
                child: StatefulBuilder(
                    key: wrapGlobalKey,
                    builder: (context, setWrapState) {
                      return Wrap(
                          children: selectedModifiers.map((e) {
                        return Padding(
                          padding: EdgeInsets.only(right: 5, bottom: 10),
                          child: ChipTheme(
                            data: ChipThemeData(
                                backgroundColor:
                                    kPrimaryColor.withValues(alpha: 0.2)),
                            child: Chip(
                              deleteIconColor: kPrimaryColor,
                              onDeleted: () {
                                selectedModifiers.remove(e);
                                OrderLine orderLine = posOrderLines.lastWhere(
                                    (element) =>
                                        element.itemId == item["item_id"],
                                    orElse: () =>
                                        OrderLine(itemId: "", modifiers: []));
                                orderLine.modifiers.remove(e);
                                setWrapState(() {});
                                setState(() {});
                              },
                              label: Text(
                                e["name"],
                                style: textNormalBlackStyle.copyWith(
                                    color: kPrimaryColor, fontSize: 12),
                              ),
                            ),
                          ),
                        );
                      }).toList());
                    }),
              )
            ],
          );
        },
      ),
      actions: <Widget>[
        Padding(
          padding: EdgeInsets.only(left: 20.0, right: 20, bottom: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: CustomButton(
                  padding: 10,
                  widget: LocaleText(
                    'Ok',
                    style: textNormalWhiteStyle.copyWith(
                        color: kTextColor == kBlackColor
                            ? kWhiteColor
                            : kTextColor),
                  ),
                  onTap: () async {
                    Navigator.pop(context);
                    OrderLine orderLine = posOrderLines.lastWhere(
                        (element) => element.itemId == item["item_id"],
                        orElse: () => OrderLine(itemId: "", modifiers: []));
                    print(selectedModifiers);
                    for (var modifier in orderLine.modifiers) {
                      await addItemModifier(
                          modifier["modifier_id"], orderLine.orderLineId);
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget modifierCard(modifier, modifierNumber, itemId, Function onTap) {
    OrderLine orderLine = posOrderLines.lastWhere(
        (element) => element.itemId == itemId,
        orElse: () => OrderLine(itemId: "", modifiers: []));
    bool isSelected = false;
    return StatefulBuilder(builder: (context, setModifierState) {
      // Get modifier image
      String? imageBase64 = modifier["image"];
      bool hasImage = imageBase64 != null && imageBase64.toString().isNotEmpty;

      return InkWell(
        onTap: () {
          isSelected = !isSelected;
          if (isSelected) {
            orderLine.modifiers.add(modifier);
            goToEndOfOrderLinesList();
            if (selectedModifiers.isNotEmpty &&
                modifierNumber == selectedModifiers.length) {
              showCupertinoDialog(
                  context: context,
                  builder: (_) => SingleButtonAlertCupertinoOkDialog(
                        alertText: "Caution!",
                        contentText: "Maximum Number of modifiers are selected",
                        onPressed: () {
                          Navigator.pop(context);
                        },
                      ));
            } else {
              selectedModifiers.add(modifier);
              setModifierState(() {});
              onTap();
            }
          } else {
            orderLine.modifiers.remove(modifier);
            selectedModifiers.remove(modifier);
            setModifierState(() {});
            onTap();
          }
          setState(() {});
        },
        child: Card(
          color: isSelected ? kBlackColor : kWhiteColor,
          elevation: 10,
          shape: RoundedRectangleBorder(
            borderRadius: appSurfaceRadius,
          ),
          child: Padding(
            padding: EdgeInsets.all(kPaddingSmall),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Image with fixed size (only show if image exists)
                if (hasImage) ...[
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      borderRadius: appSurfaceRadius,
                      color: isSelected ? kGreyColor.withValues(alpha: 0.8) : kGreyColor.withValues(alpha: 0.1),
                    ),
                    child: ClipRRect(
                      borderRadius: appSurfaceRadius,
                      child: Image.memory(
                        base64Decode(imageBase64),
                        width: 60,
                        height: 60,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Icon(
                          Icons.image_not_supported,
                          size: 30,
                          color: isSelected ? kWhiteColor.withValues(alpha: 0.70) : kGreyColor.withValues(alpha: 0.4),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                ],
                // Name with fixed size
                SizedBox(
                  height: hasImage ? 32 : null,
                  child: Text(
                    modifier["name"] ?? "",
                    style: textNormalBlackStyle.copyWith(
                      fontSize: 12,
                      color: isSelected ? kWhiteColor : kBlackColor,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget modifierSingleSelectionCard(
      modifier, itemId, Color? color, Function onTap) {
    OrderLine orderLine = posOrderLines.lastWhere(
        (element) => element.itemId == itemId,
        orElse: () => OrderLine(itemId: "", modifiers: []));

    // Get modifier image
    String? imageBase64 = modifier["image"];
    bool hasImage = imageBase64 != null && imageBase64.toString().isNotEmpty;
    bool isSelected = color != null;

    return GestureDetector(
      onTap: () {
        if (!(orderLine.modifiers.contains(modifier))) {
          orderLine.modifiers.add(modifier);
          goToEndOfOrderLinesList();

          selectedModifiers.add(modifier);
          onTap();
        } else {
          showErrorSnackBar(context, "Modifier is Already in the list");
        }
      },
      child: Card(
        color: color,
        elevation: 10,
        shape: RoundedRectangleBorder(
          borderRadius: appSurfaceRadius,
        ),
        child: Padding(
          padding: EdgeInsets.all(kPaddingSmall),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Image with fixed size (only show if image exists)
              if (hasImage && imageBase64 != null) ...[
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    borderRadius: appSurfaceRadius,
                    color: isSelected ? kGreyColor.withValues(alpha: 0.8) : kGreyColor.withValues(alpha: 0.1),
                  ),
                  child: ClipRRect(
                    borderRadius: appSurfaceRadius,
                    child: Image.memory(
                      base64Decode(imageBase64),
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Icon(
                        Icons.image_not_supported,
                        size: 30,
                        color: isSelected ? kWhiteColor.withValues(alpha: 0.70) : kGreyColor.withValues(alpha: 0.4),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
              ],
              // Name with fixed size
              SizedBox(
                height: hasImage ? 32 : null,
                child: Text(
                  modifier["name"] ?? "",
                  style: textNormalBlackStyle.copyWith(
                    fontSize: 12,
                    color: isSelected ? kWhiteColor : kBlackColor,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // matrix dialog
  Widget showMatrixDialog(BuildContext context, List matrixesList, item) {
    List allMatrixes = matrixesList;
    List allMatrixAttributes = [];
    List allHelpingMatrixAttributes = [];
    List attributeIds = [];
    List maTypesList = [];
    List maIdsList = [];
    String maNames = "";
    double maTotalPrice = 0.0;
    for (var matrix in matrixesList) {
      List splits = matrix["matrix_atributes"].toString().split(",");
      for (var split in splits) {
        if (!(attributeIds.contains(split))) {
          attributeIds.add(split);
        }
      }
    }
    for (var attribute in attributeIds) {
      for (var ma in matrixAttributes) {
        if (ma["matrix_atributes_id"] == attribute) {
          allMatrixAttributes.add(ma);
          allHelpingMatrixAttributes.add(ma);
          maIdsList.add(ma["matrix_atributes_id"]);
          if (!(maTypesList.contains(ma["matrix_atributes_type"]))) {
            maTypesList.add(ma["matrix_atributes_type"]);
          }
        }
      }
    }
    int selectedIndex = -1;
    int selectedMaIndex = 0;
    allMatrixAttributes = sortAnything(
        allMatrixAttributes.where((element) {
          return element["matrix_atributes_type"] ==
              maTypesList[selectedMaIndex];
        }).toList(),
        "matrix_atributes_name");
    print(allMatrixAttributes.length);
    MatrixDataSource matrixDataSource =
        MatrixDataSource(matrixes: allMatrixAttributes);

    /// order line
    OrderLine orderLine = posOrderLines.firstWhere(
        (element) => element.itemId == item["item_id"],
        orElse: () => OrderLine(itemId: "", matrix: {}));
    String matrixAttributeId = "";
    return StatefulBuilder(builder: (context, setMatrixState) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: roundedRadiusBy30),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(item["name"] ?? ""),
          ],
        ),
        content: Row(
          children: [
            Expanded(
              child: SizedBox(
                width: 150,
                height: 400,
                child: ListView.builder(
                    itemCount: maTypesList.length,
                    itemBuilder: (context, index) {
                      return GestureDetector(
                        onTap: () {
                          selectedMaIndex = index;
                          matrixAttributeId = "";
                          maNames = "";
                          maTotalPrice = 0;
                          selectedIndex = -1;
                          allMatrixAttributes = sortAnything(
                              allHelpingMatrixAttributes.where((element) {
                                return element["matrix_atributes_type"] ==
                                    maTypesList[selectedMaIndex];
                              }).toList(),
                              "matrix_atributes_name");
                          matrixDataSource =
                              MatrixDataSource(matrixes: allMatrixAttributes);
                          setMatrixState(() => {});
                        },
                        child: Container(
                          padding: paddingBy20,
                          decoration: BoxDecoration(
                            color:
                                selectedMaIndex == index ? kPrimaryColor : null,
                            borderRadius: roundedRadiusBy15,
                          ),
                          child: Center(
                            child: Text(
                              maTypesList[index],
                              style: textNormalWhiteStyle.copyWith(
                                  color: selectedMaIndex == index
                                      ? kWhiteColor
                                      : kTextColor),
                            ),
                          ),
                        ),
                      );
                    }),
              ),
            ),
            sizedBoxWidth(20),
            Expanded(
                flex: 3,
                child: SizedBox(
                  width: getWidth(context) / 3,
                  height: 400,
                  child: (getLocalAdministrationByName(showMatrixAsGridKey)?[
                                  "administrationValue"] ==
                              "true"
                          ? true
                          : false)
                      ? SfDataGridTheme(
                          data: SfDataGridThemeData(
                              headerColor: kBlackColor,
                              sortIconColor: kWhiteColor),
                          child: SfDataGrid(
                            verticalScrollController: matrixDataGridController,
                            highlightRowOnHover: true,
                            allowColumnsResizing: true,
                            allowSorting: true,
                            allowFiltering: true,
                            showSortNumbers: true,
                            source: matrixDataSource,
                            onCellTap: (CellDetail) {
                              if (CellDetail.rowColumnIndex.rowIndex > 0) {
                                int index =
                                    CellDetail.rowColumnIndex.rowIndex - 1;
                                setMatrixState(() {
                                  selectedIndex = index;
                                });
                              }
                            },
                            columns: <GridColumn>[
                              GridColumn(
                                  columnName: 'Name',
                                  label: Container(
                                      alignment: Alignment.center,
                                      child: LocaleText(
                                        'Name',
                                        style: textNormalWhiteStyle.copyWith(
                                            fontSize: 12),
                                      ))),
                            ],
                          ),
                        )
                      : GridView.builder(
                          itemCount: allMatrixAttributes.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 5),
                          itemBuilder: (context, index) {
                            OrderLine orderLine = posOrderLines.firstWhere(
                                (element) => element.itemId == item["item_id"],
                                orElse: () =>
                                    OrderLine(itemId: "", modifiers: []));
                            return InkWell(
                              onTap: () {
                                List split = maNames.split(",");
                                if (split.length - 1 != maTypesList.length) {
                                  setMatrixState(() {
                                    selectedIndex = index;
                                    matrixAttributeId =
                                        "$matrixAttributeId,${allMatrixAttributes[index]["matrix_atributes_id"]}";
                                    maNames =
                                        "$maNames,${allMatrixAttributes[index]["matrix_atributes_name"]}";
                                    maTotalPrice +=
                                        allMatrixAttributes[index]["price"];
                                    if (selectedMaIndex !=
                                        maTypesList.length - 1) {
                                      selectedMaIndex += 1;
                                      allMatrixAttributes = filterMatrixByMaId(
                                          allMatrixes,
                                          allMatrixAttributes[index]
                                              ["matrix_atributes_id"],
                                          maTypesList[selectedMaIndex]);
                                      print(allMatrixAttributes.length);

                                      selectedIndex = -1;
                                    }
                                  });
                                }
                                // orderLine.matrix = matrixesList[index];
                              },
                              child: Card(
                                color: selectedIndex == index
                                    ? kBlackColor
                                    : kWhiteColor,
                                elevation: 10,
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 5, vertical: 5),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Expanded(
                                              child: Text(
                                            allMatrixAttributes[index]
                                                ["matrix_atributes_name"],
                                            style:
                                                textNormalBlackStyle.copyWith(
                                              fontSize: 12,
                                              color: selectedIndex != index
                                                  ? kBlackColor
                                                  : kWhiteColor,
                                            ),
                                            textAlign: TextAlign.center,
                                          )),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),
                )),
          ],
        ),
        actions: <Widget>[
          Padding(
            padding: EdgeInsets.only(left: 20.0, right: 20, bottom: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: getWidth(context) / 6,
                  child: CustomButton(
                    padding: 10,
                    widget: LocaleText(
                      'Clear Selection',
                      style: TextStyle(
                          fontSize: isMobileView ? 6.5.spMax : 5.spMax,
                          color: kWhiteColor),
                    ),
                    onTap: () async {
                      maNames = "";
                      maTotalPrice = 0.0;
                      selectedIndex = -1;
                      selectedMaIndex = 0;
                      allMatrixAttributes = allHelpingMatrixAttributes;
                      allMatrixAttributes = sortAnything(
                          allMatrixAttributes.where((element) {
                            return element["matrix_atributes_type"] ==
                                maTypesList[selectedMaIndex];
                          }).toList(),
                          "matrix_atributes_name");
                      setMatrixState(() {});
                    },
                  ),
                ),
                sizedBoxWidth(10),
                SizedBox(
                  width: getWidth(context) / 6,
                  child: CustomButton(
                    color: kRedColor,
                    padding: 10,
                    widget: LocaleText(
                      'Close',
                      style:
                          TextStyle(fontSize: isMobileView ? 7.spMax : 5.spMax),
                    ),
                    onTap: () async {
                      orderLineGlobalKey.currentState!.setState(() {});
                      Navigator.pop(context);
                    },
                  ),
                ),
                sizedBoxWidth(10),
                SizedBox(
                  width: getWidth(context) / 6,
                  child: CustomButton(
                    padding: 10,
                    color: kGreyColor,
                    widget: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            LocaleText(
                              "available matrixes",
                              style: TextStyle(
                                  color: kWhiteColor,
                                  fontSize: getWidth(context) < 1000
                                      ? 6.spMax
                                      : 4.spMax),
                            ),
                            Text("(${allMatrixAttributes.length})",
                                style: TextStyle(
                                    fontSize: getWidth(context) < 1000
                                        ? 6.spMax
                                        : 4.spMax,
                                    color: kWhiteColor,
                                    fontWeight: FontWeight.w600))
                          ],
                        ),
                        Text(
                          "${maNames.isNotEmpty ? maNames.substring(1, maNames.length) : maNames} (${Utils.formatPrice(maTotalPrice)})",
                          style: textNormalWhiteStyle.copyWith(
                              fontSize:
                                  getWidth(context) < 1000 ? 6.spMax : 4.spMax,
                              color: kTextColor == kBlackColor
                                  ? kWhiteColor
                                  : kTextColor),
                        ),
                      ],
                    ),
                    onTap: () async {
                      if (maNames.isNotEmpty &&
                          (maNames.split(",").length - 1 ==
                              maTypesList.length)) {
                        orderLineGlobalKey.currentState!.setState(() {
                          Map? selectedMatrix = allMatrixes.firstWhere(
                              (element) =>
                                  element["matrix_atributes"] ==
                                  matrixAttributeId.substring(
                                      1, matrixAttributeId.length),
                              orElse: () => null);
                          if (selectedMatrix != null) {
                            orderLine.matrix = selectedMatrix;
                            addItemMatrix(
                                selectedMatrix, orderLine.orderLineId);
                          } else {
                            print("matrix not found");
                          }
                        });
                        Navigator.pop(context);
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    });
  }

  List filterMatrixByMaId(List matrixes, String maId, String maType) {
    List allMatrixes = [];
    List allMatrixAttributes = [];
    List allHelpingMatrixAttributes = [];
    List attributeIds = [];
    List maTypesList = [];
    List maIdsList = [];
    for (var matrix in matrixes) {
      List matrixSplit = matrix["matrix_atributes"].toString().split(",");
      if (matrixSplit.contains(maId)) {
        if (!(allMatrixes.contains(matrix))) {
          allMatrixes.add(matrix);
        }
      }
    }
    for (var matrix in allMatrixes) {
      List splits = matrix["matrix_atributes"].toString().split(",");
      for (var split in splits) {
        if (!(attributeIds.contains(split))) {
          attributeIds.add(split);
        }
      }
    }
    for (var attribute in attributeIds) {
      for (var ma in matrixAttributes) {
        if (ma["matrix_atributes_id"] == attribute) {
          allMatrixAttributes.add(ma);
          allHelpingMatrixAttributes.add(ma);
          maIdsList.add(ma["matrix_atributes_id"]);
          if (!(maTypesList.contains(ma["matrix_atributes_type"]))) {
            maTypesList.add(ma["matrix_atributes_type"]);
          }
        }
      }
    }
    allMatrixAttributes = allHelpingMatrixAttributes.where((element) {
      return element["matrix_atributes_type"] == maType;
    }).toList();
    return allMatrixAttributes;
  }

  void filterItems(categoryId) {
    posItems = helpingItems;
    posItems = posItems
        .where((item) => item["menu_category_id"] == categoryId)
        .toList();
    if (posItems.isEmpty) {
      setState(() {
        posItems = helpingItems;
      });
    }
    setState(() {});
  }

  Widget buildCategoryItem(
      {required ItemCategory category,
      Color? textColor,
      Color? backgroundColor}) {
    List<ItemCategory> children = getCategoryChildren(category);
    return ExpansionTile(
        tilePadding: EdgeInsets.zero,
        onExpansionChanged: (value) {
          if (value) {
            selectedCategory = category;
            filterItems(category.categoryId);
          }
        },
        childrenPadding: EdgeInsets.only(left: 10),
        collapsedShape: RoundedRectangleBorder(borderRadius: roundedRadiusBy10),
        title: Row(
          children: [
            category.image != null
                ? Material(
                    shape:
                        RoundedRectangleBorder(borderRadius: roundedRadiusBy10),
                    elevation: 10,
                    child: ClipRRect(
                      borderRadius: roundedRadiusBy10,
                      child: Image.memory(
                        base64Decode(category.image!),
                        height: 50,
                        width: 50,
                        fit: BoxFit.cover,
                      ),
                    ),
                  )
                : Container(),
            sizedBoxWidth(8),
            Expanded(
                child: Text(
              category.categoryName!,
              style: textNormalBlackStyle.copyWith(
                color: kTextColor,
                fontSize: 3.3.w,
              ),
            )),
          ],
        ),
        children: children.isNotEmpty
            ? children
                .map((category) => Container(
                    child: buildCategoryItem(
                        category: category,
                        textColor: kPrimaryColor,
                        backgroundColor: kBlueColor)))
                .toList()
            : List.empty(),
        // Show nested list if there are children
        trailing: children.isEmpty ? const SizedBox.shrink() : null);
  }

  // Widget showProductNoteDialog(String note, String name) {
  //   return AlertDialog(
  //     shape: RoundedRectangleBorder(borderRadius: roundedRadiusBy30),
  //     title: Row(
  //       mainAxisAlignment: MainAxisAlignment.center,
  //       children: [
  //         Text(name),
  //       ],
  //     ),
  //     content: Column(
  //       mainAxisAlignment: MainAxisAlignment.center,
  //       children: [
  //         Row(
  //           mainAxisAlignment: MainAxisAlignment.center,
  //           children: [
  //             Text(
  //               note,
  //               style: textNormalWhiteStyle.copyWith(color: kTextColor),
  //             )
  //           ],
  //         )
  //       ],
  //     ),
  //     actions: <Widget>[
  //       Padding(
  //         padding: EdgeInsets.only(left: 20.0, right: 20, bottom: 10),
  //         child: Row(
  //           mainAxisAlignment: MainAxisAlignment.center,
  //           children: [
  //             Expanded(
  //               child: CustomButton(
  //                 padding: 10,
  //                 widget: LocaleText(
  //                   'Ok',
  //                   style: textNormalWhiteStyle.copyWith(
  //                       color: kTextColor == kBlackColor
  //                           ? kWhiteColor
  //                           : kTextColor),
  //                 ),
  //                 onTap: () async {
  //                   Navigator.pop(context);
  //                 },
  //               ),
  //             ),
  //           ],
  //         ),
  //       ),
  //     ],
  //   );
  // }

  List<ItemCategory> getCategoryChildren(ItemCategory parentCategory) {
    return allCategories
        .where((category) =>
            category.parentCategoryId == parentCategory.categoryId &&
            category.categoryId != parentCategory.categoryId)
        .toList();
  }

  Widget showNumberOfGuestDialog() {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: roundedRadiusBy15),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          LocaleText(
            'Number of guests',
            style: textNormalBlackStyle.copyWith(
                fontWeight: FontWeight.w800, fontSize: 18),
          ),
        ],
      ),
      content: StatefulBuilder(builder: (context, setModalState) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
                onPressed: () {
                  if (int.parse(txtGuestNo.text) > 1) {
                    setModalState(() {
                      txtGuestNo.text =
                          (int.parse(txtGuestNo.text) - 1).toString();
                      numberOfGuests = int.parse(txtGuestNo.text);
                    });
                  }
                },
                icon: const FaIcon(FontAwesomeIcons.minus)),
            const SizedBox(
              width: 15,
            ),
            SizedBox(
              width: 150,
              height: 50,
              child: TextField(
                textAlignVertical: TextAlignVertical.center,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.datetime,
                controller: txtGuestNo,
                decoration: InputDecoration(
                    border: OutlineInputBorder(
                        borderRadius: appSurfaceRadius)),
              ),
            ),
            const SizedBox(
              width: 15,
            ),
            IconButton(
                onPressed: () {
                  setModalState(() {
                    txtGuestNo.text =
                        (int.parse(txtGuestNo.text) + 1).toString();
                    numberOfGuests = int.parse(txtGuestNo.text);
                  });
                },
                icon: const FaIcon(FontAwesomeIcons.plus)),
          ],
        );
      }),
      actions: <Widget>[
        Padding(
          padding: EdgeInsets.only(left: 10.0, right: 10, bottom: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 150,
                child: CustomButton(
                  padding: 10,
                  widget: LocaleText(
                    'Save',
                    style: textNormalWhiteStyle,
                  ),
                  onTap: () async {
                    setState(() {});
                    Navigator.pop(context);
                  },
                ),
              ),
              sizedBoxWidth10,
              SizedBox(
                width: 150,
                child: CustomButton(
                  padding: 10,
                  widget: LocaleText(
                    'Cancel',
                    style: textNormalWhiteStyle,
                  ),
                  onTap: () async {
                    Navigator.pop(context);
                    Navigator.pop(context);
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void deleteSelPayment(int index) {
    double totalPayed =
        double.parse(txtTotalPayed.text.isEmpty ? "0" : txtTotalPayed.text);
    double deletedValue = selPaymentTypes[index]["amount"];
    double total = totalPayed - deletedValue;
    txtTotalPayed.text = total.toString();
    txtDue.text =
        (totalOrder - total) > 0 ? (totalOrder - total).toString() : "0";
    double change = totalOrder - total;
    if (change < 0) {
      txtChange.text = change.toString();
    } else {
      txtChange.text = "0";
    }
    ref
        .read(posOrderStateNotifierProvider.notifier)
        .removeSelPaymentType(selPaymentTypes[index]);
    selPaymentIndexes.remove(index);
    if (selPaymentTypes.isEmpty) {
      selectedPaymentType = null;
      selectedPaymentIndex = null;
      txtReceived.clear();
      txtDue.clear();
      txtChange.clear();
      txtTotalPayed.clear();
    }
  }

  void calculateTip(String value) {
    if (value.isNotEmpty && value != 0) {
      if (isTipPercentage) {
        double val = double.parse(value);
        double tip = (totalOrder * val) / 100;
        totalTip = tip;
        setState(() {});
      } else {
        double val = double.parse(value);
        totalTip = val;
        setState(() {});
      }
    } else {
      setState(() {
        totalTip = 0;
      });
    }
  }

  void calculateDiscount(String value) {
    if (value.isNotEmpty && value != 0) {
      if (isDiscountPercentage) {
        double val = double.parse(value);
        double disc = (totalOrder * val) / 100;
        discount = disc;
        setState(() {});
      } else {
        double val = double.parse(value);
        discount = val;
        setState(() {});
      }
    } else {
      setState(() {
        discount = 0;
      });
    }
  }
}
