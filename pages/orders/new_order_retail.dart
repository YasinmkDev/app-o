// // ignore_for_file: use_build_context_synchronously
// import 'dart:convert';
import 'package:resturantpos/constants.dart';
// import 'dart:developer';
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/rendering.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_barcode_scanner/flutter_barcode_scanner.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:flutter_locales/flutter_locales.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:font_awesome_flutter/font_awesome_flutter.dart';
// import 'package:provider/provider.dart';
// import 'package:resturantpos/global/global_vars.dart';
// import 'package:resturantpos/global/pos_order_state.dart';
// import 'package:resturantpos/models/category.dart';
// import 'package:resturantpos/models/customer.dart';
// import 'package:resturantpos/pages/management/customer%20management/select_customer.dart';
// import 'package:resturantpos/pages/restaurant/select_table.dart';
// import 'package:resturantpos/pages/select_product.dart';
// import 'package:resturantpos/services/i_c_api_services.dart';
// import 'package:resturantpos/widgets/custom_button.dart';
// import 'package:resturantpos/widgets/keyboards/number_keyboard_with_buttons.dart';
// import 'package:resturantpos/widgets/reusable_input.dart';
// import 'package:resturantpos/widgets/simple_cupertino_dialog.dart';
// import 'package:uuid/uuid.dart';
// import '../../blocs/order_blocs/internetCubit.dart';
// import '../../blocs/order_blocs/pos_order_line_counter_cubit.dart';
// import '../../constants.dart';
// import '../../global/global_data.dart';
// import '../../global/global_functions.dart';
// import '../../models/item.dart';
// import '../../models/order_line.dart';
// import '../../services/hive_services.dart';
// import '../../widgets/order_item_Card.dart';
// import '../../widgets/payment_type_card.dart';
// import '../../widgets/single_button_alert_cupertino_ok_dialog.dart';
// import '../splash_screen.dart';
// import '../users and employees/change_user.dart';
//
// class NewRetailOrderScreen extends StatefulWidget {
//   const NewRetailOrderScreen({super.key, this.position, this.order});
//
//   final Map? position;
//   final Map? order;
//
//   @override
//   _NewRetailOrderScreenState createState() => _NewRetailOrderScreenState();
// }
//
// class _NewRetailOrderScreenState extends State<NewRetailOrderScreen> {
//   int offset = 0;
//
//   // int categoryOffset = 0;
//   List posItems = [];
//   List helpingItems = [];
//
//   // List filteredItems = [];
//   int? selectedIndex;
//   double selQuantity = 1;
//
//   // bool isLoadingMore = false;
//   // bool isCategoryLoadingMore = false;
//   final scrollController = ScrollController();
//   final categoryScrollController = ScrollController();
//   final orderLinesScrollController = ScrollController();
//   final List<int> qtyAmounts = [0, 1, 2, 3, 4, 6, 7, 8, 9, 10, 11];
//
//   // late TextEditingController discountCont;
//   TextEditingController txtTax = TextEditingController(text: "0");
//   late TextEditingController remarksCont;
//   late String selDate;
//   late int discount;
//   String osText = "";
//   var txtSearch = TextEditingController();
//   var txtCustomer = TextEditingController();
//   double totalTax = 0.0;
//   var txtCustomQtyAmount = TextEditingController();
//   double totalOrder = 0.0;
//   double subTotal = 0.0;
//   bool paymentVisible = false;
//   double selectedCashCard = 0.0;
//   final txtTotalOrder = TextEditingController();
//   final txtBalance = TextEditingController();
//   final txtTotalPayed = TextEditingController();
//   final txtDue = TextEditingController();
//   final txtChange = TextEditingController();
//   final txtReceived = TextEditingController(text: "0");
//   Customer? selectedCustomer;
//   Map? lastOrder;
//   Map? selectedTable;
//   int selectedOrderLineIndex = 0;
//   bool isUpdating = false;
//
//   // List childCategories = [];
//   // List allChildCategories = [];
//   List<ItemCategory> allCategories = [];
//   var oldOrderLines = [];
//   var txtGuestNo = TextEditingController(text: numberOfGuests.toString());
//   List<ItemCategory> parentCategories = [];
//   bool checkoutAfterSale = false;
//   List<bool> toggleValues = List.generate(3, (_) => false);
//   List<bool> toggleRetailValues = List.generate(2, (_) => false);
//   List<OrderLine> posOrderLines = [];
//   OrderLine ? selectedOrderLine;
//   var txtController = TextEditingController();
//   final  orderLineState = GlobalKey();
//   bool keyboardVisible = false;
//   List posPaymentTypes = [];
//   List posCurrencyTypes = [];
//   Map? selectedPaymentType;
//   int? selectedPaymentIndex;
//   double currencyValue = 0.0;
//   bool isPayed = false;
//   bool isPartiallyPaid = false;
//   var selPaymentTypes = [];
//   var selPaymentIndexes = [];
//   bool  noRetailCustomerSale = false;
//
//   @override
//   void initState() {
//     super.initState();
//     // TODO: implement initState
//     SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
//         statusBarColor: kTransparentColor,
//         statusBarIconBrightness: Brightness.dark));
//     // scrollController.addListener(scrollListener);
//     selDate = getCurrentDate();
//     // discountCont = TextEditingController(text: '0');
//     remarksCont = TextEditingController();
//     discount = 0;
//     fetchCategories();
//     if (widget.position != null) {
//       selectedTable = widget.position;
//       getLastOrder();
//     }
//     Map? adValue = administrations.firstWhere(
//         (element) => element["name"] == "CheckoutAfterSale",
//         orElse: () => {});
//     print(adValue);
//     if (adValue != null && adValue["value"] != null) {
//       checkoutAfterSale = adValue["value"] == "true" ? true : false;
//     }
//     manageDefaultCustomer();
//     fetchPaymentTypes();
//   }
//
//   void manageDefaultCustomer(){
//     if(!noRetailCustomerSale){
//       Map ? customer ;
//      if(toggleRetailValues[1]){
//         customer = customers.firstWhere((element) => element["customer_id"]== pickUpCustomer,orElse: ()=>null);
//       }else{
//         customer = customers.firstWhere((element) => element["customer_id"]== retailCustomer,orElse: ()=>null);
//       }
//       if(customer !=null){
//         selectedCustomer = Customer.fromJson(customer as Map<String,dynamic>);
//       }
//     }
//   }
//   void fetchPaymentTypes() async {
//     List allPayments = paymentTypes;
//     List allCurrencyTypes = currencyTypes;
//     posPaymentTypes = allPayments
//         .where((element) =>
//     element["is_active"] == true && element["visible"] == true)
//         .toList();
//     posCurrencyTypes = allCurrencyTypes
//         .where((element) => element["is_active"] == true)
//         .toList();
//   }
//
//
//   void getLastOrder() async {
//     List modifiers = [];
//     lastOrder = widget.order;
//     if (lastOrder != null) {
//       isUpdating = true;
//       for (var orderLine in lastOrder!['lines'] as List) {
//         if (!(orderLine["is_modifier"])) {
//           posOrderLines.add(OrderLine.fromMap(orderLine));
//           oldOrderLines.add(OrderLine.fromMap(orderLine));
//         } else {
//           modifiers.add(orderLine);
//         }
//       }
//       for (var orderLine in posOrderLines) {
//         for (var modifier in modifiers) {
//           if (modifier["parent_order_line_id"] !=
//                   nullId &&
//               orderLine.orderLineId == modifier["parent_order_line_id"]) {
//             orderLine.modifiers.add(modifier);
//           }
//         }
//       }
//       updateTotalAndSubTotal();
//       goToEndOfOrderLinesList();
//       setState(() {});
//     }
//   }
//
//   // void scrollListener() async {
//   //   if (isLoadingMore) return;
//   //   if (scrollController.position.pixels >=
//   //       scrollController.position.maxScrollExtent * (70 / 100)) {
//   //     offset += 15;
//   //     setState(() {
//   //       isLoadingMore = true;
//   //     });
//   //     fetchItems();
//   //     setState(() {
//   //       isLoadingMore = false;
//   //     });
//   //   }
//   // }
//
//   void fetchItems() {
//     List newItems = items and modifiers;
//     posItems.addAll(newItems);
//     helpingItems.addAll(newItems);
//     setState(() {
//       // isLoading = false;
//     });
//   }
//
//   void fetchCategories() async {
//     for (var category in categories) {
//       ItemCategory itemCategory = ItemCategory.fromJson(category);
//       allCategories.add(itemCategory);
//       if (itemCategory.parentCategoryId == itemCategory.categoryId ||
//           itemCategory.parentCategoryId ==
//               nullId) {
//         parentCategories.add(itemCategory);
//       }
//     }
//     // for(var parentCategory in allCategories){
//     //   for(var category in categories){
//     //   if(parentCategory.categoryId == category["parent_category_id"]){
//     //     parentCategory.childCategories!.add(ItemCategory.fromJson(category));
//     //   }
//     // }
//     //
//     // }
//     // parentCategories.addAll(categories);
//     setState(() {});
//     fetchItems();
//   }
//
//   // Future<void> fetchCategories() async {
//   //   for(var category in categories){
//   //     if(category["parent_category_id"] == nullId){
//   //       parentCategories.add(category);
//   //     }else{
//   //       childCategories.add(category);
//   //     }
//   //   }
//   //   // parentCategories.addAll(categories);
//   //   setState(() {});
//   //     fetchItems();
//   // }
//   Future<String> _scanBarcode() async {
//     String barcodeScanRes = await FlutterBarcodeScanner.scanBarcode(
//       "#FF0000",
//       "Cancel",
//       true,
//       ScanMode.BARCODE,
//     );
//     if (barcodeScanRes != '-1') {
//       return barcodeScanRes;
//     }
//     return "";
//   }
//
//   final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
//
//   @override
//   Widget build(BuildContext context) {
//     posOrderLines = context.watch<PosOrderState>().posOrderLines;
//     // Navigator.pop(context);
//     var screenSize = MediaQuery.of(context).size.shortestSide;
//     if (screenSize < 600) {
//       osText = "Mobile";
//     } else {
//       osText = "Tablet";
//     }
//
//     return WillPopScope(
//       onWillPop: () async {
//         showDialog(
//             context: context,
//             builder: (context) => CupertinoAlertDialog(
//                   title: const LocaleText('Do you want to close the order'),
//                   actions: [
//                     TextButton(
//                         onPressed: () {
//                           Navigator.pop(context);
//                           Navigator.pop(context);
//                         },
//                         child: const LocaleText('Yes')),
//                     TextButton(
//                         onPressed: () {
//                           // print("yes pressed");
//                           clearOrder();
//                           Navigator.pop(context);
//                         },
//                         child: const LocaleText('No')),
//                   ],
//                 ));
//         return false;
//       },
//       child: Scaffold(
//         key: _scaffoldKey,
//         appBar: osText == "Mobile"
//             ? AppBar(
//                 title: LocaleText(
//                   "New order",
//                 ),
//                 elevation: 0,
//                 actions: [
//                   // Directionality(
//                   //   textDirection: Locales.lang == "he"
//                   //       ? TextDirection.rtl
//                   //       : TextDirection.ltr,
//                   //   child: Padding(
//                   //     padding: EdgeInsets.only(right: 20.0, bottom: 20),
//                   //     child: BlocBuilder<InternetCubit, bool>(
//                   //       builder: (context, state) {
//                   //         return Image.asset(
//                   //           state
//                   //               ? "assets/images/connected.png"
//                   //               : "assets/images/notConnected.png",
//                   //           width: 40,
//                   //           color: state
//                   //               ? CupertinoColors.systemGreen
//                   //               : CupertinoColors.destructiveRed,
//                   //         );
//                   //       },
//                   //     ),
//                   //   ),
//                   // )
//                 ],
//               )
//             : null,
//         body: osText == "Mobile"
//             ? SizedBox(
//                 height: getHeight(context) - kToolbarHeight,
//                 child: Column(
//                   children: [
//                     posOrderLines.isNotEmpty
//                         ? Expanded(
//                             child: ListView(
//                               controller: orderLinesScrollController,
//                               shrinkWrap: true,
//                               padding: EdgeInsets.symmetric(vertical: kPaddingSmall),
//                               children: [
//                                 ...posOrderLines.map((i) {
//                                   return Column(children: [
//                                     getItemCard(i),
//                                     Column(
//                                         children: i.modifiers.isNotEmpty
//                                             ? i.modifiers.map((e) {
//                                                 return e != null
//                                                     ? Container(
//                                                         color: kGreyColor.withValues(alpha: 0.2),
//                                                         padding: paddingBy10,
//                                                         child: Row(
//                                                           children: [
//                                                             Text(
//                                                               e["name"] ??
//                                                                   "product_name",
//                                                               style: const TextStyle(
//                                                                   fontSize: 12,
//                                                                   color: Colors
//                                                                       .black),
//                                                             ),
//                                                           ],
//                                                         ),
//                                                       )
//                                                     : Container();
//                                               }).toList()
//                                             : [])
//                                   ]);
//                                 }),
//                               ],
//                             ),
//                           )
//                         : Container(),
//                     sizedBox10,
//                     getOrderDetails(),
//                     Row(
//                       children: [
//                         selectedAppType != AppType.Waiter
//                             ? Expanded(
//                                 child: InkWell(
//                                   onTap: () {
//                                     setState(() {
//                                       paymentVisible = true;
//                                     });
//                                   },
//                                   child: Container(
//                                     margin: EdgeInsets.symmetric(
//                                         horizontal: 5, vertical: 5),
//                                     padding: EdgeInsets.symmetric(
//                                         vertical: kPaddingSmall),
//                                     decoration: BoxDecoration(
//                                         color: kPrimaryColor,
//                                         borderRadius:
//                                             appSurfaceRadius),
//                                     child: Center(
//                                         child: Row(
//                                       mainAxisAlignment:
//                                           MainAxisAlignment.center,
//                                       children: [
//                                         LocaleText(
//                                           'Pay',
//                                           style: TextStyle(
//                                               color: kTextColor,
//                                               fontWeight: FontWeight.bold),
//                                         ),
//                                         const SizedBox(
//                                           width: 5,
//                                         ),
//                                         Icon(
//                                           FontAwesomeIcons.cashRegister,
//                                           color: kTextColor,
//                                           size: 22,
//                                         ),
//                                       ],
//                                     )),
//                                   ),
//                                 ),
//                               )
//                             : const SizedBox.shrink(),
//                         sizedBoxWidth10,
//                         Expanded(
//                           child: InkWell(
//                             onTap: () {
//                               clearOrder();
//                             },
//                             child: Container(
//                               margin: EdgeInsets.symmetric(
//                                   horizontal: 5, vertical: 5),
//                               padding: EdgeInsets.symmetric(vertical: kPaddingSmall),
//                               decoration: BoxDecoration(
//                                   color: kPrimaryColor,
//                                   borderRadius: appSurfaceRadius),
//                               child: Center(
//                                   child: Row(
//                                 mainAxisAlignment: MainAxisAlignment.center,
//                                 children: [
//                                   LocaleText(
//                                     'Clear',
//                                     style: TextStyle(
//                                         color: kTextColor,
//                                         fontWeight: FontWeight.bold),
//                                   ),
//                                   const SizedBox(
//                                     width: 5,
//                                   ),
//                                   Icon(
//                                     FontAwesomeIcons.arrowsRotate,
//                                     color: kTextColor,
//                                     size: 22,
//                                   ),
//                                 ],
//                               )),
//                             ),
//                           ),
//                         ),
//                       ],
//                     )
//                   ],
//                 ),
//               )
//             : ListView(
//                 children: [
//                   Material(
//                     elevation: 10,
//                     child: Container(
//                       padding: paddingBy10,
//                       height: 70,
//                       width: getWidth(context),
//                       child: Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Row(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             crossAxisAlignment: CrossAxisAlignment.center,
//                             children: [
//                               IconButton(
//                                   onPressed: () {
//                                     showCupertinoDialog(
//                                         barrierDismissible: true,
//                                         context: context,
//                                         builder: (_) => SimpleCupertinoDialog(
//                                               alertText:
//                                                   "Do you want to cancel the order",
//                                               contentText:
//                                                   "The order items and modifiers will be lost",
//                                               yesPressed: () {
//                                                 clearOrder();
//                                                 Navigator.pop(context);
//                                                 Navigator.pop(context);
//                                               },
//                                               noPressed: () =>
//                                                   Navigator.pop(context),
//                                             ));
//                                   },
//                                   icon: const Icon(Icons.arrow_back_ios)),
//                               sizedBoxWidth10,
//                               sizedBoxWidth10,
//                               Text(
//                                 Locales.string(context, "New order")+" "+Locales.string(context, "Retail"),
//                                 style: textNormalBlackStyle.copyWith(
//                                     color: kTextColor),
//                               ),
//                               sizedBoxWidth(20),
//                               selectedTable != null
//                                   ? Row(
//                                       children: [
//                                         GestureDetector(
//                                           onTap: () {
//                                             Navigator.push(
//                                                 context,
//                                                 MaterialPageRoute(
//                                                     builder: (_) =>
//                                                         SelectTablePage(
//                                                           onSelect: (value) {
//                                                             selectedTable =
//                                                                 value;
//                                                             setState(() {});
//                                                           },
//                                                         )));
//                                           },
//                                           child: ChipTheme(
//                                             data: ChipThemeData(
//                                                 side: BorderSide.none,
//                                                 backgroundColor: kPrimaryColor
//                                                     .withValues(alpha: 0.2)),
//                                             child: Chip(
//                                               label: Row(children: [
//                                                 Text(
//                                                   "${Locales.string(context, "Table no")}: ",
//                                                   style: const TextStyle(
//                                                       color: kPrimaryColor),
//                                                 ),
//                                                 Text(
//                                                   selectedTable!["number"],
//                                                   style: textNormalBlackStyle
//                                                       .copyWith(
//                                                           color: kPrimaryColor),
//                                                 ),
//                                               ]),
//                                             ),
//                                           ),
//                                         ),
//                                         sizedBoxWidth20,
//                                         GestureDetector(
//                                           onTap: () {
//                                             showDialog<void>(
//                                               context: context,
//                                               barrierDismissible: true,
//                                               builder:
//                                                   (BuildContext dialogContext) {
//                                                 return showNumberOfGuestDialog();
//                                               },
//                                             );
//                                           },
//                                           child: ChipTheme(
//                                             data: ChipThemeData(
//                                                 backgroundColor: kPrimaryColor
//                                                     .withValues(alpha: 0.2),
//                                                 side: BorderSide.none),
//                                             child: Chip(
//                                               label: Row(
//                                                 children: [
//                                                   const LocaleText(
//                                                     "Number of guests",
//                                                     style: TextStyle(
//                                                         color: kPrimaryColor),
//                                                   ),
//                                                   const Text(
//                                                     ": ",
//                                                     style: TextStyle(
//                                                         color: kPrimaryColor),
//                                                   ),
//                                                   Text(
//                                                     numberOfGuests.toString(),
//                                                     style: const TextStyle(
//                                                         color: kPrimaryColor),
//                                                   ),
//                                                 ],
//                                               ),
//                                             ),
//                                           ),
//                                         ),
//                                       ],
//                                     )
//                                   : Container(),
//                             ],
//                           ),
//
//                           Row(
//                             children: [
//                               // Column(
//                               //   children: [
//                               //     Expanded(
//                               //       child: Material(
//                               //         shape: RoundedRectangleBorder(
//                               //           borderRadius: roundedRadiusBy15,
//                               //         ),
//                               //         elevation: 5,
//                               //         child: Container(
//                               //           decoration: BoxDecoration(
//                               //             borderRadius: roundedRadiusBy15,
//                               //           ),
//                               //           padding: EdgeInsets.symmetric(
//                               //               horizontal: kPaddingSmall),
//                               //           width: 250,
//                               //           child: Row(
//                               //             mainAxisAlignment:
//                               //                 MainAxisAlignment.center,
//                               //             children: [
//                               //               Expanded(
//                               //                 child: TextField(
//                               //                   controller: txtSearch,
//                               //                   onChanged: (String v) {
//                               //                     posItems = items and modifiers;
//                               //                     List filteredItems = posItems
//                               //                         .where((item) =>
//                               //                             item["name"]
//                               //                                 .toString()
//                               //                                 .toLowerCase()
//                               //                                 .contains(v) ||
//                               //                             item["barcode"]
//                               //                                 .toString()
//                               //                                 .toLowerCase()
//                               //                                 .contains(v))
//                               //                         .toList();
//                               //                     setState(() {
//                               //                       posItems = filteredItems;
//                               //                     });
//                               //                     if (txtSearch.text.isEmpty) {
//                               //                       posItems.clear();
//                               //                       posItems.addAll(helpingItems);
//                               //                     }
//                               //                   },
//                               //                   decoration: InputDecoration(
//                               //                       border: InputBorder.none,
//                               //                       hintStyle: const TextStyle(
//                               //                           fontSize: 12,
//                               //                           color: kGreyColor),
//                               //                       hintText: Locales.string(
//                               //                           context, selectedAppType == AppType.Waiter?
//                               //                           'Name':"Name OR Barcode")),
//                               //                 ),
//                               //               ),
//                               //               sizedBoxWidth10,
//                               //             ],
//                               //           ),
//                               //         ),
//                               //       ),
//                               //     ),
//                               //   ],
//                               // ),
//                              ToggleButtonsTheme(
//
//                                data: ToggleButtonsThemeData(
//                                   selectedColor:isDarkMode?kBlackColor:kWhiteColor ,
//                                    fillColor: kTextColor
//                                ),
//                                child: ToggleButtons(
//                                         borderRadius: roundedRadiusBy15,
//                                         children: [
//                                           Padding(
//                                             padding: EdgeInsets.all(kPaddingSmall),
//                                             child: LocaleText("In Store"),
//                                           ),
//                                           Padding(
//                                             padding: EdgeInsets.all(kPaddingSmall),
//                                             child: LocaleText("delivery"),
//                                           ),
//                                         ],
//                                         isSelected: toggleRetailValues,
//                                         onPressed: (index) {
//                                           setState(() {
//                                             for (int i = 0;
//                                                 i < toggleRetailValues.length;
//                                                 i++) {
//                                               toggleRetailValues[i] = i == index;
//                                             }
//                                           });
//                                         },
//                                       ),
//                              ),
//                               sizedBoxWidth(10),
//                               Column(
//                                 children: [
//                                   Expanded(
//                                     child: GestureDetector(
//                                       onTap: () {
//                                         Navigator.push(
//                                             context,
//                                             CupertinoPageRoute(
//                                                 builder: (_) => SelectCustomer(
//                                                       onSelect: (value) {
//                                                         selectedCustomer =
//                                                             Customer.fromJson(
//                                                                 value);
//                                                         setState(() {
//                                                           txtCustomer.text =
//                                                               selectedCustomer!
//                                                                   .firstname;
//                                                         });
//                                                       },
//                                                     )));
//                                       },
//                                       child: Material(
//                                         shape: RoundedRectangleBorder(
//                                           borderRadius: roundedRadiusBy15,
//                                         ),
//                                         elevation: 5,
//                                         child: Container(
//                                           decoration: BoxDecoration(
//                                             borderRadius: roundedRadiusBy15,
//                                           ),
//                                           padding: EdgeInsets.symmetric(
//                                               horizontal: kPaddingSmall),
//                                           width: 150,
//                                           child: Row(
//                                             mainAxisAlignment:
//                                                 MainAxisAlignment.center,
//                                             children: [
//                                               Expanded(
//                                                 child: TextField(
//                                                   controller: txtCustomer,
//                                                   enabled: false,
//                                                   decoration: InputDecoration(
//                                                       border: InputBorder.none,
//                                                       hintStyle:
//                                                           const TextStyle(
//                                                               fontSize: 12,
//                                                               color:
//                                                                   kGreyColor),
//                                                       labelStyle: TextStyle(
//                                                           color: kTextColor,
//                                                           fontSize: textSmallStyle.fontSize),
//                                                       labelText: Locales.string(
//                                                           context, 'Customer')),
//                                                 ),
//                                               ),
//                                               sizedBoxWidth10,
//                                             ],
//                                           ),
//                                         ),
//                                       ),
//                                     ),
//                                   ),
//                                 ],
//                               ),
//
//                               sizedBoxWidth20,
//                               Image.asset(
//                                 "assets/images/cizaro_logo.jpg",
//                                 fit: BoxFit.fitWidth,
//                               ),
//                               sizedBoxWidth20,
//                               InkWell(
//                                 onTap: () {
//                                   Navigator.push(
//                                       context,
//                                       CupertinoPageRoute(
//                                           builder: (_) =>
//                                               const ChangeUserScreen(
//                                                 isLogging: false,
//                                               )));
//                                 },
//                                 child: Image.asset(
//                                   "assets/images/changeUser.png",
//                                   fit: BoxFit.fitWidth,
//                                   width: 50,
//                                 ),
//                               ),
//                               sizedBoxWidth10,
//                               Directionality(
//                                 textDirection: Locales.lang == "he"
//                                     ? TextDirection.rtl
//                                     : TextDirection.ltr,
//                                 child: BlocBuilder<InternetCubit, bool>(
//                                   builder: (context, state) {
//                                     return Image.asset(
//                                       state
//                                           ? "assets/images/connected.png"
//                                           : "assets/images/notConnected.png",
//                                       width: 40,
//                                       color: state
//                                           ? CupertinoColors.activeGreen
//                                           : CupertinoColors.destructiveRed,
//                                     );
//                                   },
//                                 ),
//                               ),
//                               sizedBoxWidth(10),
//                             ],
//                           ),
//
//                           // Row(
//                           //   children: [
//                           //     const Icon(
//                           //       Icons.search,
//                           //       color: kGreyColor,
//                           //     ),
//                           //     Container(
//                           //       padding: EdgeInsets.only(left: 10),
//                           //       width: 200,
//                           //       height: 50,
//                           //       child: TextField(
//                           //         controller: txtSearch,
//                           //         decoration: InputDecoration(
//                           //             hintText:
//                           //                 Locales.string(context, "barcode")),
//                           //       ),
//                           //     ),
//                           //     sizedBoxWidth10,
//                           //     InkWell(
//                           //       child: Container(
//                           //         height: 60,
//                           //         width: 40,
//                           //         decoration: BoxDecoration(
//                           //             borderRadius: roundedRadiusBy10,
//                           //             border: Border.all(
//                           //                 width: 1, color: kGreyColor)),
//                           //         child: const Center(
//                           //             child: Icon(
//                           //           Icons.document_scanner,
//                           //           color: kGreyColor,
//                           //         )),
//                           //       ),
//                           //     ),
//                           //   ],
//                           // ),
//                         ],
//                       ),
//                     ),
//                   ),
//                   Row(
//                     children: [
//                       paymentVisible
//                           ? Expanded(
//                         flex: 3,
//                         child: SizedBox(
//                           height: getHeight(context) - 65.h,
//                           child: Material(
//                             elevation: 10,
//                             child: Padding(
//                               padding: EdgeInsets.all(kPaddingSmall),
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Row(
//                                       crossAxisAlignment:
//                                       CrossAxisAlignment.start,
//                                       children: [
//                                         selPaymentTypes.isNotEmpty
//                                             ? Expanded(
//                                             flex: 1,
//                                             child: Column(
//                                               children: [
//                                                 Row(
//                                                   children: [
//                                                     LocaleText(
//                                                       "Payments List",
//                                                       style:
//                                                       textNormalStyle,
//                                                     )
//                                                   ],
//                                                 ),
//                                                 sizedBox5,
//                                                 SizedBox(
//                                                   height: 150,
//                                                   child: ListView.builder(
//                                                       itemCount: context
//                                                           .watch<
//                                                           PosOrderState>()
//                                                           .selPaymentTypes.length,
//                                                       itemBuilder:
//                                                           (context, index) {
//                                                         return Container(
//                                                           margin: EdgeInsets
//                                                               .only(
//                                                               bottom:
//                                                               5),
//                                                           child: ChipTheme(
//                                                             data:
//                                                             ChipThemeData(
//                                                               side:
//                                                               BorderSide
//                                                                   .none,
//                                                               backgroundColor:
//                                                               kPrimaryColor
//                                                                   .withOpacity(
//                                                                   0.2),
//                                                             ),
//                                                             child: Chip(
//                                                               label: Row(
//                                                                 children: [
//                                                                   Text(
//                                                                     selPaymentTypes[index]
//                                                                     [
//                                                                     "payments_type_name"],
//                                                                     style: textNormalBlackStyle.copyWith(
//                                                                         fontWeight: FontWeight.bold,
//                                                                         color:
//                                                                         kBlackColor,
//                                                                         fontSize:
//                                                                         10),
//                                                                   ),
//                                                                   Text(
//                                                                     ": ",
//                                                                     style: TextStyle(
//                                                                       color:
//                                                                       kPrimaryColor,),
//                                                                   ),
//                                                                   Text(
//                                                                       selPaymentTypes[index]["amount"].toStringAsFixed(
//                                                                           2),
//                                                                       style: TextStyle(
//                                                                           color: kPrimaryColor,
//                                                                           fontSize: textSmallStyle.fontSize))
//                                                                 ],
//                                                               ),
//                                                               onDeleted:
//                                                                   () {
//                                                                 showCupertinoModalPopup(context: context, builder: (_){
//                                                                   return SimpleCupertinoDialog(
//                                                                     alertText: "Do you want to delete the payment",
//                                                                     contentText: "",
//                                                                     yesPressed: (){
//                                                                       deleteSelPayment(
//                                                                           index);
//                                                                       Navigator.pop(context);
//                                                                     },
//                                                                   );
//                                                                 });
//
//                                                               },
//                                                             ),
//                                                           ),
//                                                         );
//                                                       }),
//                                                 ),
//                                               ],
//                                             ))
//                                             : SizedBox.shrink(),
//                                         sizedBoxWidth(20),
//                                         Expanded(
//                                           flex: 3,
//                                           child: Column(children: [
//                                             Row(
//                                               children: [
//                                                 LocaleText(
//                                                   "Payment Types",
//                                                   style: textNormalStyle,
//                                                 )
//                                               ],
//                                             ),
//                                             SizedBox(
//                                               height: 100,
//                                               child: ListView.builder(
//                                                 padding: EdgeInsets.symmetric(
//                                                     vertical: 5),
//                                                 scrollDirection:
//                                                 Axis.horizontal,
//                                                 itemCount:
//                                                 posPaymentTypes.length,
//                                                 itemBuilder:
//                                                     (BuildContext context,
//                                                     int index) {
//                                                   return PaymentTypeCard(
//                                                       color:
//                                                       selectedPaymentIndex ==
//                                                           index
//                                                           ? kPrimaryColor
//                                                           : kWhiteColor,
//                                                       img:
//                                                       posPaymentTypes[index]
//                                                       ["photo"],
//                                                       onPressed: () {
//                                                         selectedPaymentIndex =
//                                                             index;
//                                                         selectedPaymentType =
//                                                         posPaymentTypes[
//                                                         index];
//                                                         setState(() {});
//                                                       },
//                                                       name: posPaymentTypes[
//                                                       index][
//                                                       "payments_type_name"] ??
//                                                           "");
//                                                 },
//                                               ),
//                                             ),
//                                             sizedBoxHeight(5),
//                                             selectedPaymentType != null
//                                                 ? Row(
//                                               children: [
//                                                 Text(
//                                                   selectedPaymentType !=
//                                                       null
//                                                       ? selectedPaymentType![
//                                                   "payments_type_name"]
//                                                       : "",
//                                                   style: textNormalStyle
//                                                       .copyWith(
//                                                       color: Colors
//                                                           .green),
//                                                 ),
//                                                 Text(": "),
//                                                 Text(
//                                                   txtReceived.text.isEmpty
//                                                       ? "0"
//                                                       : txtReceived.text,
//                                                   style: textNormalStyle
//                                                       .copyWith(
//                                                       color: Colors
//                                                           .green,
//                                                       fontWeight:
//                                                       FontWeight
//                                                           .w400),
//                                                 )
//                                               ],
//                                             )
//                                                 : SizedBox.shrink(),
//                                           ]),
//                                         )
//                                       ]),
//                                   sizedBoxHeight(10),
//                                   selectedPaymentIndex != null
//                                       ? Wrap(
//                                     direction: Axis.horizontal,
//                                     runSpacing: 10,
//                                     spacing: 10,
//                                     children: [
//                                       SizedBox(
//                                           width: 150,
//                                           height: 40,
//                                           child: ReusableInput(
//                                             borderRadius: 10,
//                                             labelText: "Total Order",
//                                             controller: txtTotalOrder,
//                                             enabled: false,
//                                           )),
//                                       SizedBox(
//                                           width: 200,
//                                           height: 40,
//                                           child: ReusableInput(
//                                             showDeleteIcon: true,
//                                             borderRadius: 10,
//                                             labelText: "Received",
//                                             controller: txtReceived,
//                                             // enabled: false,
//                                           )),
//                                       SizedBox(
//                                           width: 150,
//                                           height: 40,
//                                           child: ReusableInput(
//                                             borderRadius: 10,
//                                             labelText: "Due",
//                                             controller: txtDue,
//                                             enabled: false,
//                                           )),
//                                       SizedBox(
//                                           height: 40,
//                                           width: 150,
//                                           child: ReusableInput(
//                                             borderRadius: 10,
//                                             labelText: "Change",
//                                             controller: txtChange,
//                                             enabled: false,
//                                           )),
//                                       SizedBox(
//                                           width: 150,
//                                           height: 40,
//                                           child: ReusableInput(
//                                             borderRadius: 10,
//                                             labelText: "Total Payed",
//                                             controller: txtTotalPayed,
//                                             enabled: false,
//                                           )),
//                                     ],
//                                   )
//                                       : Column(
//                                     children: [
//                                       Row(
//                                         mainAxisAlignment:
//                                         MainAxisAlignment.center,
//                                         children: [
//                                           Text(
//                                             doFormat(totalOrder),
//                                             style:
//                                             textLargeStyle.copyWith(
//                                                 color: kGreenColor),
//                                           ),
//                                         ],
//                                       ),
//                                       sizedBoxHeight(10),
//                                       Row(
//                                         mainAxisAlignment:
//                                         MainAxisAlignment.center,
//                                         children: [
//                                           LocaleText(
//                                             "Please select a payment type"
//                                                 .toString(),
//                                             style: textNormalBlackStyle
//                                                 .copyWith(
//                                                 color: kTextColor),
//                                           ),
//                                         ],
//                                       ),
//                                     ],
//                                   ),
//                                   sizedBox10,
//                                   Expanded(
//                                     child: Row(
//                                       children: [
//                                         Expanded(
//                                           child: Column(
//                                             children: [
//                                               Expanded(
//                                                 child: Container(
//                                                     child:
//                                                     NumberKeyboardWithButton(
//                                                       margin: 0,
//                                                       textEditingController:
//                                                       txtReceived,
//                                                       onChanged: () {},
//                                                     )),
//                                               ),
//                                               sizedBoxHeight(10),
//                                               Row(
//                                                 mainAxisAlignment:
//                                                 MainAxisAlignment.center,
//                                                 children: [
//                                                   Expanded(
//                                                     child: SizedBox(
//                                                       height: 40,
//                                                       child: CustomButton(
//                                                           color: isDarkMode
//                                                               ? kBlackColor
//                                                               : kWhiteColor,
//                                                           borderColor:
//                                                           kGreyColor.withValues(alpha: 0.6),
//                                                           padding: 0,
//                                                           onTap: () async {
//                                                             if (isValidateSinglePay()) {
//                                                               if (!(selPaymentIndexes
//                                                                   .contains(
//                                                                   selectedPaymentIndex))) {
//                                                                 Map newPayment =
//                                                                 {
//                                                                   "payments_type_name":
//                                                                   posPaymentTypes[
//                                                                   selectedPaymentIndex!]
//                                                                   [
//                                                                   "payments_type_name"],
//                                                                   "amount": double.parse(
//                                                                       txtReceived
//                                                                           .text),
//                                                                 };
//                                                                 selPaymentIndexes
//                                                                     .add(
//                                                                     selectedPaymentIndex);
//                                                                 context
//                                                                     .read<
//                                                                     PosOrderState>()
//                                                                     .addSelPaymentType(
//                                                                     newPayment);
//                                                                 calculatePayment();
//                                                               }
//                                                             }
//                                                           },
//                                                           widget: LocaleText(
//                                                             "Pay",
//                                                             style:
//                                                             textNormalStyle,
//                                                           )),
//                                                     ),
//                                                   ),
//                                                   sizedBoxWidth(10),
//                                                   Expanded(
//                                                     child: SizedBox(
//                                                       height: 40,
//                                                       child: CustomButton(
//                                                           color: isDarkMode
//                                                               ? kBlackColor
//                                                               : kWhiteColor,
//                                                           borderColor:
//                                                           kGreyColor.withValues(alpha: 0.6),
//                                                           padding: 0,
//                                                           onTap: () async {
//                                                             setState(() {
//                                                               txtReceived.text = txtDue.text;
//                                                             });
//                                                           },
//                                                           widget: LocaleText(
//                                                             "Exact amount",
//                                                             style:
//                                                             textNormalStyle,
//                                                           )),
//                                                     ),
//                                                   ),
//                                                 ],
//                                               ),
//                                             ],
//                                           ),
//                                         ),
//                                         sizedBoxWidth(50),
//                                         posCurrencyTypes.isNotEmpty &&
//                                             selectedPaymentType != null &&
//                                             selectedPaymentType![
//                                             "payment_type"] ==
//                                                 0
//                                             ? Expanded(
//                                           child: GridView.builder(
//                                             padding: EdgeInsets.zero,
//                                             controller: scrollController,
//                                             shrinkWrap: true,
//                                             itemCount:
//                                             posCurrencyTypes.length,
//                                             gridDelegate:
//                                             SliverGridDelegateWithFixedCrossAxisCount(
//                                                 crossAxisCount:isMobileView? 3:4),
//                                             itemBuilder:
//                                                 (BuildContext context,
//                                                 int index) {
//                                               // if (index < productItems.length) {
//                                               return GestureDetector(
//                                                 onTap: () async {
//                                                   currencyValue =
//                                                   posCurrencyTypes[
//                                                   index][
//                                                   "actual_value"];
//                                                   double prevValue =
//                                                   double.parse(
//                                                       txtReceived.text
//                                                           .isEmpty
//                                                           ? "0"
//                                                           : txtReceived
//                                                           .text);
//                                                   double total =
//                                                       prevValue +
//                                                           currencyValue;
//                                                   txtReceived.text =
//                                                       total.toString();
//                                                   setState(() {});
//                                                 },
//                                                 child: Card(
//                                                   elevation: 0,
//                                                   color: kTextColor ==
//                                                       kBlackColor
//                                                       ? kWhiteColor
//                                                       : kBlackColor,
//                                                   margin: EdgeInsets
//                                                       .all(5),
//                                                   shape: RoundedRectangleBorder(
//                                                       borderRadius:
//                                                       roundedRadiusBy10),
//                                                   child: Column(
//                                                     children: [
//                                                       posCurrencyTypes[
//                                                       index]
//                                                       [
//                                                       "image"] !=
//                                                           null
//                                                           ? Expanded(
//                                                         flex: 2,
//                                                         child: ClipRRect(
//                                                             borderRadius: const BorderRadius.vertical(top: appSurfaceRadius.topLeft),
//                                                             child: Image.memory(
//                                                               base64Decode(posCurrencyTypes[index]
//                                                               [
//                                                               "image"]),
//                                                               fit: BoxFit
//                                                                   .cover,
//                                                             )),
//                                                       )
//                                                           : Container(),
//                                                       posCurrencyTypes[
//                                                       index]
//                                                       [
//                                                       "image"] !=
//                                                           null
//                                                           ? const Divider(
//                                                         height: 1,
//                                                         color: Colors
//                                                             .grey,
//                                                       )
//                                                           : const SizedBox
//                                                           .shrink(),
//                                                       Expanded(
//                                                         child: Row(
//                                                           mainAxisAlignment:
//                                                           MainAxisAlignment
//                                                               .center,
//                                                           children: [
//                                                             Expanded(
//                                                               child:
//                                                               Container(
//                                                                 padding: EdgeInsets
//                                                                     .symmetric(
//                                                                     horizontal:
//                                                                     2),
//                                                                 child:
//                                                                 Text(
//                                                                   posCurrencyTypes[index]["shortname"] ??
//                                                                       "",
//                                                                   textAlign:
//                                                                   TextAlign.center,
//                                                                   style: textSmallStyle
//                                                                       .copyWith(
//                                                                     color:
//                                                                     kTextColor,
//                                                                     fontWeight:
//                                                                     FontWeight.bold,
//                                                                     fontSize:
//                                                                     14,
//                                                                   ),
//                                                                 ),
//                                                               ),
//                                                             )
//                                                           ],
//                                                         ),
//                                                       ),
//                                                     ],
//                                                   ),
//                                                 ),
//                                               );
//                                               // }
//                                               // else {
//                                               //   return isLoadingMore
//                                               //       ? Center(
//                                               //           child: LoadingAnimationWidget
//                                               //               .fourRotatingDots(
//                                               //           color: kGreyColor,
//                                               //           size: 30,
//                                               //         ))
//                                               //       : Container();
//                                               // }
//                                             },
//                                           ),
//                                         )
//                                             : const Center(
//                                           child: Text(""),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                   sizedBox10,
//                                 ],
//                               ),
//                             ),
//                           ),
//                         ),
//                       )
//                           : Container(),
//                       !paymentVisible
//                           ? Expanded(
//                               child: SizedBox(
//                                 height: getHeight(context) - 65.h,
//                                 child: Material(
//                                   elevation: 10,
//                                   child: Padding(
//                                     padding: EdgeInsets.all(kPaddingSmall),
//                                     child: Column(
//                                       children: [
//                                         Row(
//                                           children: [
//                                             LocaleText(
//                                               "Categories",
//                                               style:
//                                                   textNormalWhiteStyle.copyWith(
//                                                       fontSize: 16,
//                                                       color: isDarkMode
//                                                           ? kWhiteColor
//                                                           : kBlackColor),
//                                             )
//                                           ],
//                                         ),
//                                         // GestureDetector(
//                                         // onTap: (){
//                                         //   posItems =
//                                         //       helpingItems;
//                                         //   selectedIndex =
//                                         //       -1;
//                                         //   setState(() {});
//                                         // },
//                                         //   child: CategoryCard(category: {"category_name":Locales.string(context, "All")})),
//                                         Expanded(
//                                             child: allCategories.isNotEmpty
//                                                 ? ListView.builder(
//                                                     controller:
//                                                         categoryScrollController,
//                                                     shrinkWrap: true,
//                                                     itemCount:
//                                                         parentCategories.length,
//                                                     itemBuilder:
//                                                         (context, index) {
//                                                       return buildCategoryItem(
//                                                           category:
//                                                               parentCategories[
//                                                                   index]);
//                                                       // return Row(
//                                                       //   children: [
//                                                       //     GestureDetector(
//                                                       //       onTap: () {
//                                                       //         posItems =
//                                                       //             helpingItems;
//                                                       //         selectedIndex =
//                                                       //             index;
//                                                       //         posItems = posItems
//                                                       //             .where((item) =>
//                                                       //         item["menu_category_id"] ==
//                                                       //             allCategories[index].categoryId).toList();
//                                                       //         // for (var item in posItems) {
//                                                       //         //   if (item["menu_category_id"] == parentCategories[index]["category_id"]) {
//                                                       //         //   }
//                                                       //         // }
//                                                       //         setState(() {});
//                                                       //       },
//                                                       //       child: CategoryCard(
//                                                       //         color: selectedIndex == index ? kBlackColor : null,
//                                                       //         category:
//                                                       //         parentCategories[index].toJson(),
//                                                       //       ),
//                                                       //     ),
//                                                       //     selectedIndex == index? Container(
//                                                       //       width:150,
//                                                       //       height: getHeight(context)/2,
//                                                       //       child: Column(
//                                                       //         children: getChildren(parentCategories[index].categoryId!).map((category) {
//                                                       //           return buildCategoryItem(category);
//                                                       //         }).toList(),
//                                                       //       ),
//                                                       //     ):Container(),
//                                                       //   ],
//                                                       // );
//                                                     })
//                                                 : Container()),
//                                       ],
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                             )
//                           : Container(),
//                       !paymentVisible
//                           ? Expanded(
//                               flex: getWidth(context) > 1000 ? 4 : 3,
//                               child: SizedBox(
//                                 height: getHeight(context) - 65.h,
//                                 child: Material(
//                                   elevation: 10,
//                                   child: Column(
//                                     children: [
//                                       Container(
//                                         width: double.infinity,
//                                         color: kGreyColor.withValues(alpha: 0.2),
//                                         child: Wrap(
//                                           direction: Axis.horizontal,
//                                           crossAxisAlignment:
//                                               WrapCrossAlignment.start,
//                                           alignment: WrapAlignment.start,
//                                           children: qtyAmounts.map((number) {
//                                             if (number == 0) {
//                                               return Container(
//                                                 padding: paddingBy20,
//                                                 width: 70,
//                                                 color: selQuantity == number
//                                                     ? kPrimaryColor
//                                                     : null,
//                                                 child: Center(
//                                                   child: Text(
//                                                     "QTY",
//                                                     style: textNormalBlackStyle
//                                                         .copyWith(
//                                                       fontSize: 12,
//                                                       fontWeight:
//                                                           FontWeight.w400,
//                                                       color: kTextColor ==
//                                                               kWhiteColor
//                                                           ? kBlackColor
//                                                           : kTextColor,
//                                                     ),
//                                                   ),
//                                                 ),
//                                               );
//                                             } else if (number == 11) {
//                                               return Container(
//                                                 margin: EdgeInsets.only(
//                                                     left: 20),
//                                                 width: 80,
//                                                 color: selQuantity == number
//                                                     ? kPrimaryColor
//                                                     : null,
//                                                 child: Center(
//                                                   child: TextField(
//                                                     style: const TextStyle(
//                                                         color: kBlackColor),
//                                                     controller:
//                                                         txtCustomQtyAmount,
//                                                     decoration: InputDecoration(
//                                                         hintStyle:
//                                                             const TextStyle(
//                                                                 fontSize: 12),
//                                                         labelStyle:
//                                                             textNormalBlackStyle
//                                                                 .copyWith(
//                                                           color: kTextColor ==
//                                                                   kWhiteColor
//                                                               ? kBlackColor
//                                                               : kTextColor,
//                                                         ),
//                                                         labelText:
//                                                             Locales.string(
//                                                                 context,
//                                                                 "Custom")),
//                                                   ),
//                                                 ),
//                                               );
//                                             }
//                                             return InkWell(
//                                               onTap: () {
//                                                 setState(() {
//                                                   selQuantity =
//                                                       number.toDouble();
//                                                 });
//                                               },
//                                               child: Container(
//                                                 width: 60,
//                                                 padding:
//                                                     EdgeInsets.all(17),
//                                                 color: selQuantity == number
//                                                     ? kPrimaryColor
//                                                     : null,
//                                                 child: Center(
//                                                   child: Text(
//                                                     "$number",
//                                                     style: TextStyle(
//                                                         fontWeight:
//                                                             FontWeight.w400,
//                                                         color: selQuantity ==
//                                                                 number
//                                                             ? kTextColor
//                                                             : kGreyColor.withValues(alpha: 0.6)),
//                                                   ),
//                                                 ),
//                                               ),
//                                             );
//                                           }).toList(),
//                                         ),
//                                       ),
//                                       sizedBox10,
//                                       posItems.isNotEmpty
//                                           ? Expanded(
//                                               child: GridView.builder(
//                                                 padding: EdgeInsets.zero,
//                                                 controller: scrollController,
//                                                 shrinkWrap: true,
//                                                 itemCount: posItems.length,
//                                                 gridDelegate:
//                                                     SliverGridDelegateWithFixedCrossAxisCount(
//                                                   crossAxisCount:
//                                                       getWidth(context) > 800
//                                                           ? 6
//                                                           : 3,
//                                                 ),
//                                                 itemBuilder:
//                                                     (BuildContext context,
//                                                         int index) {
//                                                   // if (index < productItems.length) {
//                                                   return GestureDetector(
//                                                     onTap: () async {
//                                                       log(posItems[index]
//                                                           .toString());
//                                                       showProductNoteDialog(
//                                                           posItems[index]
//                                                                   ["note"] ??
//                                                               "",
//                                                           posItems[index]
//                                                                   ["name"] ??
//                                                               "");
//                                                       addOrderLine(
//                                                           Product.fromJson(
//                                                               posItems[index]));
//                                                       selQuantity =
//                                                           qtyAmounts[1]
//                                                               .toDouble();
//
//                                                       if (posItems[index]
//                                                               ["use_matrix"] ==
//                                                           true) {
//                                                         getMatrixByItemId(
//                                                                 posItems[index]
//                                                                     ["item_id"])
//                                                             .then((value) {
//                                                           if (value.length >
//                                                               1) {
//                                                             showDialog(
//                                                                 context:
//                                                                     context,
//                                                                 builder: (_) {
//                                                                   return showMatrixDialog(
//                                                                       context,
//                                                                       value,
//                                                                       posItems[
//                                                                           index]);
//                                                                 });
//                                                           } else {
//                                                             OrderLine orderLine = posOrderLines.firstWhere(
//                                                                 (element) =>
//                                                                     element
//                                                                         .itemId ==
//                                                                     posItems[
//                                                                             index]
//                                                                         [
//                                                                         "item_id"],
//                                                                 orElse: () =>
//                                                                     OrderLine(
//                                                                         itemId:
//                                                                             "",
//                                                                         modifiers: []));
//                                                             orderLine.matrix =
//                                                                 value[0];
//                                                           }
//                                                         });
//                                                       } else {
//                                                         if (posItems[index]
//                                                             ["use_modifiers"]) {
//                                                           List modifiers = [];
//                                                           selectedModifiers
//                                                               .clear();
//                                                           getItemModifiers(
//                                                                   posItems[
//                                                                           index]
//                                                                       [
//                                                                       "item_id"],
//                                                                   context)
//                                                               .then((value) {
//                                                             modifiers =
//                                                                 value ?? [];
//                                                             if (modifiers
//                                                                 .isNotEmpty) {
//                                                               showDialog(
//                                                                 context:
//                                                                     context,
//                                                                 builder:
//                                                                     (context) {
//                                                                   return showModifiersDialog(
//                                                                       context,
//                                                                       modifiers,
//                                                                       posItems[
//                                                                           index]);
//                                                                 },
//                                                               );
//                                                             }
//                                                           });
//                                                         }
//                                                       }
//                                                     },
//                                                     onLongPress: () {
//                                                       print(items and modifiers[index]);
//                                                       showGeneralDialog(
//                                                         barrierDismissible:
//                                                             true,
//                                                         barrierLabel: "",
//                                                         context: context,
//                                                         pageBuilder:
//                                                             (ctx, a1, a2) {
//                                                           return Container();
//                                                         },
//                                                         transitionBuilder: (ctx,
//                                                             a1, a2, child) {
//                                                           var curve = Curves
//                                                               .easeInOut
//                                                               .transform(
//                                                                   a1.value);
//
//                                                           return Transform
//                                                               .scale(
//                                                             scale: curve,
//                                                             child: _dialog(
//                                                                 ctx,
//                                                                 posItems[
//                                                                     index]),
//                                                           );
//                                                         },
//                                                         transitionDuration:
//                                                             const Duration(
//                                                                 milliseconds:
//                                                                     300),
//                                                       );
//                                                     },
//                                                     child: Card(
//                                                       elevation: 0,
//                                                       color: kTextColor ==
//                                                               kBlackColor
//                                                           ? kWhiteColor
//                                                           : kBlackColor,
//                                                       margin:
//                                                           EdgeInsets.all(
//                                                               5),
//                                                       shape: RoundedRectangleBorder(
//                                                           borderRadius:
//                                                               roundedRadiusBy10),
//                                                       child: Column(
//                                                         children: [
//                                                           posItems[index][
//                                                                       "item_image"] !=
//                                                                   null
//                                                               ? Expanded(
//                                                                   flex: 2,
//                                                                   child: ClipRRect(
//                                                                       borderRadius: const BorderRadius.vertical(top: appSurfaceRadius.topLeft),
//                                                                       child: Image.memory(
//                                                                         base64Decode(posItems[index]
//                                                                             [
//                                                                             "item_image"]),
//                                                                         fit: BoxFit
//                                                                             .cover,
//                                                                       )),
//                                                                 )
//                                                               : Container(),
//                                                           posItems[index][
//                                                                       "item_image"] !=
//                                                                   null
//                                                               ? const Divider(
//                                                                   height: 1,
//                                                                   color: Colors
//                                                                       .grey,
//                                                                 )
//                                                               : const SizedBox
//                                                                   .shrink(),
//                                                           Expanded(
//                                                             child: Row(
//                                                               mainAxisAlignment:
//                                                                   MainAxisAlignment
//                                                                       .center,
//                                                               children: [
//                                                                 Expanded(
//                                                                   child:
//                                                                       Container(
//                                                                     padding: EdgeInsets
//                                                                         .symmetric(
//                                                                         vertical:
//                                                                             10,
//                                                                         horizontal:
//                                                                             2),
//                                                                     child: Text(
//                                                                       posItems[index]
//                                                                               [
//                                                                               "name"] ??
//                                                                           "",
//                                                                       textAlign:
//                                                                           TextAlign
//                                                                               .center,
//                                                                       style: textSmallStyle
//                                                                           .copyWith(
//                                                                         color:
//                                                                             kTextColor,
//                                                                         fontWeight:
//                                                                             FontWeight.bold,
//                                                                         fontSize:
//                                                                             14,
//                                                                       ),
//                                                                     ),
//                                                                   ),
//                                                                 )
//                                                               ],
//                                                             ),
//                                                           ),
//                                                         ],
//                                                       ),
//                                                     ),
//                                                   );
//                                                   // }
//                                                   // else {
//                                                   //   return isLoadingMore
//                                                   //       ? Center(
//                                                   //           child: LoadingAnimationWidget
//                                                   //               .fourRotatingDots(
//                                                   //           color: kGreyColor,
//                                                   //           size: 30,
//                                                   //         ))
//                                                   //       : Container();
//                                                   // }
//                                                 },
//                                               ),
//                                             )
//                                           : const Center(
//                                               child: Text("No item"),
//                                             ),
//                                     ],
//                                   ),
//                                 ),
//                               ),
//                             )
//                           : Container(),
//                       Expanded(
//                         flex: paymentVisible ? 1 : 2,
//                         child: StatefulBuilder(
//                             key: orderLineState,
//                             builder: (context,setOrderLineState) {
//                             return SizedBox(
//                               height: getHeight(context) - 65.h,
//                               child: Material(
//                                 elevation: 10,
//                                 child: Padding(
//                                   padding: EdgeInsets.all(kPaddingSmall),
//                                   child: Column(
//                                     children: [
//                                       Row(
//                                         mainAxisAlignment:
//                                             MainAxisAlignment.spaceBetween,
//                                         children: [
//                                           Expanded(
//                                             flex: 2,
//                                             child: LocaleText(
//                                               "Current Order",
//                                               style: textNormalBlackStyle.copyWith(
//                                                   color: kTextColor),
//                                             ),
//                                           ),
//                                          Expanded(
//                                               child: CustomButton(
//                                                   padding: 5 ,
//                                                   onTap: (){
//                                                     if(isValidateOrder()){
//                                                       holdOrder();
//                                                     }
//                                                   }, widget: Center(child:LocaleText("Hold order",
//                                                 style: textNormalWhiteStyle.copyWith(fontSize: 16) ,))))
//                                         ],
//                                       ),
//                                         Row(
//                                 children: [
//                                 Expanded(child: Divider(color: kGreyColor.withValues(alpha: 0.3),thickness: 1)),
//                               ],
//                             ),
//                                       Expanded(
//                                         child: ListView.builder(
//                                             controller: orderLinesScrollController,
//                                             itemCount: posOrderLines.length,
//                                             itemBuilder: (context, index) {
//                                               return InkWell(
//                                                 onTap: () {
//                                                   selectedOrderLineIndex = index;
//                                                   selectedOrderLine = posOrderLines[index];
//                                                   txtController.clear();
//                                                   setOrderLineState((){});
//                                                   // showItemBottomSheet(
//                                                   //     posOrderLines[index]);
//                                                 },
//                                                 onLongPress: () {
//                                                   showCupertinoModalPopup(
//                                                       context: context,
//                                                       builder: (_) =>
//                                                           SimpleCupertinoDialog(
//                                                             contentText: "",
//                                                             alertText:
//                                                             "do_you_want_to_remove_the_order_item",
//                                                             noPressed: () {
//                                                               Navigator.pop(
//                                                                   context);
//                                                             },
//                                                             yesPressed:
//                                                                 () async {
//                                                               showLoadingProgress(
//                                                                   context);
//                                                               if(isUpdating){
//                                                                 for (var modifier
//                                                                 in posOrderLines[index]
//                                                                     .modifiers) {
//                                                                   await removeOrderLine(
//                                                                       modifier[
//                                                                       "order_lines_id"],
//                                                                       "updating",
//                                                                       context);
//                                                                 }
//                                                                 await removeOrderLine(
//                                                                     posOrderLines[index]
//                                                                         .orderLineId,
//                                                                     "Updating the order",
//                                                                     context);
//                                                               }else{
//                                                                 posOrderLines.remove(posOrderLines[index]);
//                                                               }
//
//                                                               // if(orderLines.isEmpty){
//                                                               //   setState(() {
//                                                               //     isUpdating = false;
//                                                               //   });
//                                                               // }
//                                                               updateTotalAndSubTotal();
//                                                               Navigator.pop(
//                                                                   context);
//                                                               Navigator.pop(
//                                                                   context);
//                                                             },
//                                                           ));
//                                                 },
//                                                 child: Column(
//                                                   crossAxisAlignment:
//                                                   CrossAxisAlignment
//                                                       .start,
//                                                   children: [
//                                                     OrderLineCard(
//                                                       color: selectedOrderLineIndex == index ?kPrimaryColor.withValues(alpha: 0.3):null,
//                                                         orderLine: posOrderLines[index]),
//                                                     posOrderLines[index].matrix != null
//                                                         ? Container(
//                                                       color: Colors
//                                                           .grey[200],
//                                                       padding:
//                                                       paddingBy10,
//                                                       child: Row(
//                                                         children: [
//                                                           Text(
//                                                             posOrderLines[index].matrix![
//                                                             "matrix_atributes_name"] ??
//                                                                 "",
//                                                             style: const TextStyle(
//                                                                 fontSize:
//                                                                 12,
//                                                                 color: Colors
//                                                                     .black),
//                                                           ),
//                                                         ],
//                                                       ),
//                                                     )
//                                                         : Column(
//                                                         children: posOrderLines[index]
//                                                             .modifiers
//                                                             .isNotEmpty
//                                                             ? posOrderLines[index]
//                                                             .modifiers
//                                                             .map((e) {
//                                                           return e !=
//                                                               null
//                                                               ? Container(
//                                                             color: kGreyColor.withValues(alpha: 0.2),
//                                                             padding: paddingBy10,
//                                                             child: Row(
//                                                               children: [
//                                                                 Text(
//                                                                   e["name"] ?? e["product_name"],
//                                                                   style: const TextStyle(fontSize: 12, color: kBlackColor),
//                                                                 ),
//                                                               ],
//                                                             ),
//                                                           )
//                                                               : Container();
//                                                         }).toList()
//                                                             : [])
//                                                   ],
//                                                 ),
//                                               );
//
//                                             }),
//                                       ),
//                                       Row(children: [
//                                         Expanded(child: Divider(color: kGreyColor.withValues(alpha: 0.3)),)
//                                       ],),
//                                       sizedBox10,
//
//                                       Container(
//                                         decoration: BoxDecoration(
//                                         color:  kGreyColor.withValues(alpha: 0.2),
//                                           borderRadius: roundedRadiusBy10
//                                         ),
//                                         child: Row(
//                                           mainAxisAlignment: MainAxisAlignment.center,
//                                           children: [
//                                             Expanded(
//                                               child: Column(
//                                                 children: [
//                                                   LocaleText(
//                                                     "Subtotal",
//                                                     style: textNormalBlackStyle,
//                                                   ),
//                                                   Text("\$${doFormat(subTotal)}",style: textNormalBlackStyle,),
//                                                 ],
//                                               ),
//                                             ),
//                                             Expanded(
//                                               child: Column(
//
//                                                 children: [
//                                                   LocaleText(
//                                                     "total",
//                                                     style: textNormalBlackStyle,
//                                                   ),
//                                                   Text("\$${doFormat(totalOrder)}", style: textNormalBlackStyle,),
//                                                 ],
//                                               ),
//                                             ),
//                                             Expanded(
//                                               child: Column(
//                                                 children: [
//                                                   LocaleText(
//                                                     "Tax",
//                                                     style: textNormalBlackStyle
//                                                   ),
//                                                   Text("\$${doFormat(totalTax)}",style: textNormalBlackStyle,),
//                                                 ],
//                                               ),
//                                             ),
//                                           ],
//                                         ),
//                                       ),
//                                       sizedBox10,
//                                      Row(
//                                        children: [
//                                          Expanded(
//                                            child: CustomButton(
//                                              borderRadius: 5,
//                                              color: kGreyColor.withValues(alpha: 0.2),
//                                                padding: 2,
//                                                onTap: (){
//                                                orderLineState.currentState!.setState(() {
//                                                  keyboardVisible = !keyboardVisible;
//                                                });
//                                                }, widget: Center(
//                                              child: Icon(keyboardVisible?Icons.keyboard_arrow_down_rounded:Icons.keyboard_arrow_up,color: kBlackColor,),
//                                            )),
//                                          )
//                                        ],
//                                      ),
//                                      keyboardVisible &&
//                                          (defaultManualDiscountMethod!["value"]=="true"?true:false)?
//                                      Expanded(
//                                         child: Row(
//                                           crossAxisAlignment: CrossAxisAlignment.start,
//                                           children: [
//                                             Expanded(
//                                               flex: 4,
//                                               child: NumberKeyboardWithButton(
//                                                   textEditingController: txtController,
//                                                   onChanged: () {
//                                                     if(selectedOrderLine != null&& txtController.text != "0") {
//                                                       int orderLineIndex = posOrderLines.indexOf(
//                                                           selectedOrderLine!);
//                                                       if (toggleValues[0]) {
//                                                         selectedOrderLine!.quantity = double.parse(txtController.text);
//                                                         posOrderLines[orderLineIndex] = selectedOrderLine!;
//                                                         updateTotalAndSubTotal();
//                                                       }else if(toggleValues[1]){
//                                                         selectedOrderLine!.price = double.parse(txtController.text);
//                                                         posOrderLines[orderLineIndex] = selectedOrderLine!;
//                                                         updateTotalAndSubTotal();
//                                                       }
//                                                     }
//                                                   }),
//                                             ),
//                                             SizedBox(
//                                               width: 20.w,
//                                               child: LayoutBuilder(
//                                                   builder: (context,constraints) {
//                                                     return Column(
//                                                       children: [
//                                                         ToggleButtons(
//                                                           constraints: BoxConstraints.expand(width: constraints.maxWidth,height:41),
//                                                           borderRadius: roundedRadiusBy5,
//                                                           direction: Axis.vertical,
//                                                           selectedBorderColor: kBlackColor,
//                                                           borderColor: kGreyColor.withValues(alpha: 0.4),
//                                                           borderWidth: 1,
//                                                           fillColor: kBlackColor,
//                                                           selectedColor: kWhiteColor,
//                                                           children: [
//                                                             Padding(
//                                                               padding: EdgeInsets.all(kPaddingSmall),
//                                                               child: Text("QTY",),
//                                                             ),
//                                                             Padding(
//                                                               padding: EdgeInsets.all(kPaddingSmall),
//                                                               child: LocaleText("Price"),
//                                                             ),
//                                                             Padding(
//                                                               padding: EdgeInsets.all(kPaddingSmall),
//                                                               child: LocaleText("Discount"),
//                                                             ),
//                                                           ],
//                                                           isSelected: toggleValues,
//                                                           onPressed: (index) {
//                                                             orderLineState.currentState!.setState(() {
//                                                                 for (int i = 0; i < toggleValues.length; i++) {
//                                                                   toggleValues[i] = i == index;
//                                                                 }
//                                                             });
//                                                           },
//                                                         ),
//                                                         SizedBox(
//                                                           width: 20.w,
//                                                           child: Row(
//                                                             children: [
//                                                               Expanded(
//                                                                 child: CustomButton(
//                                                                     color: kTransparentColor,
//                                                                     borderRadius: 5,
//                                                                     borderColor: kGreyColor.withValues(alpha: 0.4),
//                                                                     padding:8,
//                                                                     onTap: () {
//                                                                       Map ? item =  posItems.firstWhere((element) => element["barcode"]== txtController.text.trim(),orElse: ()=>null);
//                                                                       if(item != null){
//                                                                         addOrderLine(Product.fromJson(item));
//                                                                       }else{
//                                                                         showError("Item not found", context);
//                                                                       }
//                                                                     },
//                                                                     widget: LocaleText(
//                                                                       "Enter",
//                                                                       style: textNormalWhiteStyle.copyWith(color: kTextColor,fontSize: 5.w),
//                                                                     )),
//                                                               ),
//                                                             ],
//                                                           ),
//                                                         )
//                                                       ],
//                                                     );
//                                                   }
//                                               ),
//                                             ),
//                                           ],
//                                         ),
//                                       ):SizedBox.shrink(),
//                                       Row(
//                                         children: [
//                                           Expanded(
//                                             child: CustomButton(
//                                                 color: kPrimaryColor,
//                                                 borderRadius: 5,
//                                                 borderColor: kGreyColor.withValues(alpha: 0.4),
//                                                 padding:8,
//                                                 onTap: () {
//                                                   if (posOrderLines.isNotEmpty) {
//                                                     setState(() {
//                                                       paymentVisible =
//                                                       !paymentVisible;
//                                                     });
//                                                   }
//                                                 },
//                                                 widget: LocaleText(
//                                                   !paymentVisible
//                                                       ? "Pay"
//                                                       : "Cancel",
//                                                   style: textNormalWhiteStyle.copyWith(color: kWhiteColor),
//                                                 )),
//                                           ),
//                                           Expanded(
//                                             flex:2,
//                                             child: SizedBox(
//                                               height: 40,
//                                               child: TextFormField(
//                                                   controller: txtController,
//                                                   textAlignVertical: TextAlignVertical.center,
//                                                   maxLines: null,
//                                                   onChanged: (v) {
//                                                     if(selectedOrderLine != null&& v != "0") {
//                                                       int orderLineIndex = posOrderLines.indexOf(
//                                                           selectedOrderLine!);
//                                                       print(v);
//                                                       if (toggleValues[0]) {
//                                                         selectedOrderLine!.quantity = double.parse(v);
//                                                         posOrderLines[orderLineIndex] = selectedOrderLine!;
//                                                         updateTotalAndSubTotal();
//                                                       }else if(toggleValues[1]){
//                                                         selectedOrderLine!.price = double.parse(v);
//                                                         posOrderLines[orderLineIndex] = selectedOrderLine!;
//                                                         updateTotalAndSubTotal();
//                                                       }
//                                                     }
//                                                   },
//
//                                                   style: TextStyle(fontSize: 12),
//                                                   decoration: InputDecoration(
//                                                     alignLabelWithHint: true,
//                                                     labelStyle:  TextStyle(
//                                                         color: kTextColor, fontSize: 12),
//                                                     contentPadding:
//                                                     EdgeInsets.symmetric(horizontal: kPaddingSmall,vertical: 5),
//                                                     suffix: InkWell(
//                                                         onTap: (){
//                                                           txtController.clear();
//                                                         },
//                                                         child: Icon(CupertinoIcons.clear_circled_solid,size: 20,)),
//                                                     border: outlineInputBorder,
//                                                     enabledBorder: OutlineInputBorder(
//                                                         borderSide: BorderSide(
//                                                             color: kGreyColor.withValues(alpha: 0.4)),
//                                                         borderRadius: appSurfaceRadius),
//                                                     focusedBorder: OutlineInputBorder(
//                                                         borderSide: BorderSide(
//                                                             color: kGreyColor.withValues(alpha: 0.4)),
//                                                         borderRadius: appSurfaceRadius),
//                                                   )),
//                                             ),
//
//                                           ),
//
//                                         ],
//                                       )
//                                     ],
//                                   ),
//                                 ),
//                               ),
//                             );
//                           }
//                         ),
//                       ),
//                     ],
//                   )
//                 ],
//               ),
//         persistentFooterButtons: osText == "Mobile"
//             ? [
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     FloatingActionButton(
//                       heroTag: '2',
//                       onPressed: () async {
//                         if (isValidateOrder()) {
//                           showLoadingProgress(context);
//                           if (isUpdating) {
//                             await updateOrder();
//                           } else {
//                             await saveOrder();
//                           }
//                           showAlert(context, 'Order saved successfully');
//                           Navigator.pop(context);
//                           if (checkoutAfterSale) {
//                             await HiveService().updateSignedUserId("");
//                             await HiveService().updateSignedBaseUrl("");
//                             await HiveService().updateSignedBaseUrl("");
//                             Navigator.pushAndRemoveUntil(
//                                 context,
//                                 CupertinoPageRoute(
//                                     builder: (_) => SplashScreen()),
//                                 (route) => false);
//                           } else if (selectedTable != null) {
//                             Navigator.pop(context);
//                             Navigator.pop(context);
//                           }
//                         }
//                       },
//                       child: Icon(
//                         CupertinoIcons.check_mark_circled_solid,
//                         color: kTextColor,
//                         size: 28,
//                       ),
//                     ),
//                     const SizedBox(
//                       width: 5,
//                     ),
//                     selectedAppType != AppType.Waiter
//                         ? FloatingActionButton(
//                             heroTag: '3',
//                             onPressed: () async {
//                               String code = await _scanBarcode();
//                               if (code.isNotEmpty) {
//                                 Product? item =
//                                     await getItemByBarcode(code, context);
//                                 if (item != null) {
//                                   addOrderLine(item);
//                                 } else {
//                                   showErrorSnackBar(
//                                       context, "Invalid barcode!");
//                                 }
//                               }
//                             },
//                             child: Icon(
//                               CupertinoIcons.barcode,
//                               color: kTextColor,
//                               size: 28,
//                             ),
//                           )
//                         : Container(),
//                     const SizedBox(
//                       width: 5,
//                     ),
//                     FloatingActionButton(
//                       onPressed: () async {
//                         Navigator.push(
//                             context,
//                             CupertinoPageRoute(
//                                 builder: (_) => SelectProduct(
//                                       onSelect: () {
//                                         updateTotalAndSubTotal();
//                                       },
//                                       selQuantity: selQuantity,
//                                     )));
//                       },
//                       child: Icon(
//                         Icons.add_circle,
//                         color: kTextColor,
//                         size: 28,
//                       ),
//                     ),
//                   ],
//                 )
//               ]
//             : null,
//       ),
//     );
//   }
//
//   getItemCard(OrderLine item) {
//     var height = MediaQuery.of(context).size.height;
//     return InkWell(
//       onTap: () {
//         showItemBottomSheet(item);
//       },
//       onLongPress: () {
//         setState(() {
//           posOrderLines.removeWhere((oi) => oi.itemId == item.itemId);
//         });
//       },
//       child: Container(
//         margin: EdgeInsets.symmetric(horizontal: 5, vertical: 5),
//         padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 5),
//         decoration: BoxDecoration(
//             color: kWhiteColor,
//             borderRadius: appSurfaceRadius,
//             boxShadow: const [BoxShadow(color: kGreyColor, blurRadius: 3)]),
//         height: height * 0.1,
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Row(
//               children: [
//                 SizedBox(
//                   width: getWidth(context) / 1.2,
//                   child: Text(
//                     '${item.name}',
//                     overflow: TextOverflow.ellipsis,
//                     style: const TextStyle(
//                         fontSize: 14,
//                         fontWeight: FontWeight.bold,
//                         color: kBlackColor),
//                   ),
//                 ),
//               ],
//             ),
//             Row(
//               children: [
//                 const Text(
//                   'Note: ',
//                   overflow: TextOverflow.ellipsis,
//                   style: TextStyle(
//                       fontSize: 12,
//                       fontWeight: FontWeight.w500,
//                       color: kBlackColor),
//                 ),
//                 Expanded(
//                   child: Text(
//                     item.note ?? "",
//                     overflow: TextOverflow.ellipsis,
//                     style: const TextStyle(
//                         fontSize: 14,
//                         fontWeight: FontWeight.w600,
//                         color: kBlackColor),
//                   ),
//                 ),
//               ],
//             ),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(
//                   'Quantity: ${doFormat(item.quantity!.toDouble())} *  Price: ${doFormat(item.price!)} USD',
//                   style: const TextStyle(fontSize: 12, color: kBlackColor),
//                 ),
//                 Text(
//                   '${Locales.string(context, "total price")}: ${doFormat(item.price! * item.quantity!)} USD',
//                   style: const TextStyle(
//                       color: kGreenColor,
//                       fontSize: 12,
//                       fontWeight: FontWeight.bold),
//                   textDirection: TextDirection.rtl,
//                   textAlign: TextAlign.right,
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   getOrderDetails() {
//     double total = 0;
//     for (var oi in posOrderLines) {
//       total += oi.quantity! * oi.price!;
//     }
//     return Container(
//       margin: EdgeInsets.symmetric(horizontal: 5, vertical: 5),
//       padding: EdgeInsets.all(kPaddingSmall),
//       decoration: BoxDecoration(
//           color: kWhiteColor,
//           borderRadius: appSurfaceRadius,
//           boxShadow: const [BoxShadow(color: kGreyColor, blurRadius: 1)]),
//       child: Column(
//         children: [
//           Column(
//             crossAxisAlignment: CrossAxisAlignment.end,
//             children: [
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 textDirection: TextDirection.rtl,
//                 children: [
//                   Column(
//                     crossAxisAlignment: CrossAxisAlignment.end,
//                     children: [
//                       Text(
//                         '${Locales.string(context, "total")}:  '
//                         '${doFormat(total)} USD',
//                         style: const TextStyle(
//                             fontSize: 16,
//                             fontWeight: FontWeight.bold,
//                             color: kBlackColor),
//                         textDirection: TextDirection.rtl,
//                       ),
//                       Text(
//                         '${Locales.string(context, "item_count")}: '
//                         '${posOrderLines.length}',
//                         style: const TextStyle(
//                             fontSize: 16,
//                             fontWeight: FontWeight.bold,
//                             color: kBlackColor),
//                         textDirection: TextDirection.rtl,
//                       ),
//                     ],
//                   ),
//                   InkWell(
//                     onTap: () {
//                       showDatePicker(
//                               context: context,
//                               initialDate: DateTime.now(),
//                               firstDate: DateTime(DateTime.now().year - 15),
//                               lastDate: DateTime(DateTime.now().year + 15))
//                           .then((value) => {
//                                 if (value != null)
//                                   setState(() {
//                                     selDate = value.toString().substring(0, 10);
//                                   })
//                               });
//                     },
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Row(
//                           children: [
//                             const Icon(CupertinoIcons.calendar_circle),
//                             const SizedBox(
//                               width: 5,
//                             ),
//                             Text('${Locales.string(context, "date")}',
//                                 style: const TextStyle(
//                                     fontSize: 16,
//                                     fontWeight: FontWeight.bold,
//                                     color: kBlackColor)),
//                           ],
//                         ),
//                         Text(
//                           selDate,
//                           style: textNormalWhiteStyle.copyWith(
//                               color: kBlackColor),
//                         )
//                       ],
//                     ),
//                   )
//                 ],
//               ),
//               const SizedBox(
//                 height: 10,
//               ),
//               Row(
//                 children: [
//                   Text('${doFormat(total * (discount / 100))} USD',
//                       style: const TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                           color: kBlackColor),
//                       textDirection: TextDirection.rtl),
//                   // const SizedBox(
//                   //   width: 10,
//                   // ),
//                   // Expanded(
//                   //   child: Directionality(
//                   //     textDirection: TextDirection.rtl,
//                   //     child: TextFormField(
//                   //         controller: discountCont,
//                   //         textAlignVertical: TextAlignVertical.center,
//                   //         maxLines: null,
//                   //         keyboardType: TextInputType.datetime,
//                   //         onChanged: (v) {
//                   //           setState(() {
//                   //             discount = intParser(discountCont.text);
//                   //             updateTotalAndSubTotal();
//                   //           });
//                   //         },
//                   //         decoration: InputDecoration(
//                   //           suffixText: '%',
//                   //           alignLabelWithHint: true,
//                   //           labelText: Locales.string(context, "discount"),
//                   //           labelStyle: const TextStyle(
//                   //               color: kTextColor, fontSize: 14),
//                   //           contentPadding:
//                   //               EdgeInsets.symmetric(horizontal: kPaddingMedium),
//                   //           border: outlineInputBorder,
//                   //           enabledBorder: OutlineInputBorder(
//                   //               borderSide: BorderSide(
//                   //                   color: kGreyColor.withValues(alpha: 0.2)),
//                   //               borderRadius: appSurfaceRadius),
//                   //           focusedBorder: OutlineInputBorder(
//                   //               borderSide: BorderSide(
//                   //                   color: kGreyColor.withValues(alpha: 0.2)),
//                   //               borderRadius: appSurfaceRadius),
//                   //         )),
//                   //   ),
//                   // ),
//                 ],
//               ),
//               const SizedBox(
//                 height: 10,
//               ),
//               Text(
//                 '${Locales.string(context, "grand_total")}:${doFormat(total * (1 - discount / 100))} USD',
//                 style: const TextStyle(
//                     fontSize: 14,
//                     fontWeight: FontWeight.bold,
//                     color: kBlackColor),
//                 textDirection: TextDirection.rtl,
//               ),
//             ],
//           ),
//           const SizedBox(
//             height: 10,
//           ),
//           Directionality(
//             textDirection: TextDirection.rtl,
//             child: TextFormField(
//                 textAlignVertical: TextAlignVertical.center,
//                 maxLines: null,
//                 controller: remarksCont,
//                 style: const TextStyle(color: kBlackColor, fontSize: 18),
//                 decoration: InputDecoration(
//                   alignLabelWithHint: true,
//                   labelText: Locales.string(context, 'description'),
//                   labelStyle:
//                       const TextStyle(color: kBlackColor, fontSize: 18),
//                   contentPadding: EdgeInsets.symmetric(horizontal: kPaddingMedium),
//                   border: outlineInputBorder,
//                   enabledBorder: outlineInputBorder,
//                   focusedBorder: outlineInputBorder,
//                 )),
//           )
//         ],
//       ),
//     );
//   }
//
//   updateOrderLine(OrderLine orderLine,int index){
//     posOrderLines[index] = orderLine;
//   }
//   addOrderLine(Product newItem) {
//       OrderLine orderLine = posOrderLines.lastWhere(
//           (oi) => oi.itemId == newItem.itemId,
//           orElse: () => OrderLine(itemId: "", modifiers: []));
//       if (orderLine.itemId!.isEmpty) {
//         String orderLineId = const Uuid().v4();
//         OrderLine orderLine = OrderLine(
//           orderLineId: orderLineId,
//           itemId: newItem.itemId,
//           name: newItem.name,
//           price: newItem.price! * selQuantity,
//           quantity: selQuantity,
//           modifiers: [],
//         );
//         context.read<PosOrderState>().addPosOrderLine(orderLine);
//         selectedOrderLine = orderLine;
//       } else {
//         //exist
//         if (orderLine.modifiers.isNotEmpty) {
//           String orderLineId = const Uuid().v4();
//           OrderLine orderLine = OrderLine(
//             orderLineId: orderLineId,
//             itemId: newItem.itemId,
//             name: newItem.name,
//             price: newItem.price! * selQuantity,
//             quantity: selQuantity,
//             modifiers: [],
//           );
//           context.read<PosOrderState>().addPosOrderLine(orderLine);
//           selectedOrderLine = orderLine;
//         } else {
//           orderLine.quantity = orderLine.quantity! + selQuantity.toDouble();
//           orderLine.price = orderLine.price! * selQuantity;
//           posOrderLines[posOrderLines.indexOf(orderLine)] = orderLine;
//           selectedOrderLine = orderLine;
//         }
//       }
//       selectedOrderLineIndex = posOrderLines.lastIndexOf(posOrderLines.last);
//       updateTotalAndSubTotal();
//       goToEndOfOrderLinesList();
//   }
//
//   void goToEndOfOrderLinesList() {
//     orderLinesScrollController.animateTo(
//       orderLinesScrollController.position.maxScrollExtent,
//       duration: const Duration(milliseconds: 500),
//       curve: Curves.easeInOut,
//     );
//   }
//
//   showItemBottomSheet(OrderLine item) {
//     TextEditingController txtQuantity;
//     final CounterCubit counterCubit = BlocProvider.of<CounterCubit>(context);
//     TextEditingController txtNote;
//     // txtPrice = TextEditingController(text: doFormat(item.price!));
//     txtQuantity = TextEditingController(text: doFormat(item.quantity!));
//     txtNote = TextEditingController(text: item.note);
//     showCupertinoModalPopup(
//         context: context,
//         builder: (context) => StatefulBuilder(
//             builder: (context, setModalState) => Container(
//                   height: MediaQuery.of(context).viewInsets.bottom == 0
//                       ? getHeight(context) * 0.35
//                       : getHeight(context) * 0.35 +
//                           MediaQuery.of(context).viewInsets.bottom,
//                   padding: EdgeInsets.only(
//                       bottom: MediaQuery.of(context).viewInsets.bottom),
//                   decoration:
//                       BoxDecoration(borderRadius: appSurfaceRadius),
//                   child: Material(
//                     child: Column(
//                       children: [
//                         const SizedBox(
//                           height: 20,
//                         ),
//                         Text(
//                           '${item.name}',
//                           style: const TextStyle(
//                               fontSize: 20, fontWeight: FontWeight.bold),
//                         ),
//                         const SizedBox(
//                           height: 10,
//                         ),
//                         Row(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             IconButton(
//                                 onPressed: () {
//                                   if (item.quantity! > 1) {
//                                     item.quantity = item.quantity! - 1;
//                                   }
//                                   txtQuantity.text = doFormat(item.quantity!);
//                                   counterCubit.increment();
//                                 },
//                                 icon: const Icon(FontAwesomeIcons.minus)),
//                             const SizedBox(
//                               width: 15,
//                             ),
//                             SizedBox(
//                               width: 150,
//                               height: 50,
//                               child: TextField(
//                                 textAlignVertical: TextAlignVertical.center,
//                                 textAlign: TextAlign.center,
//                                 keyboardType: TextInputType.datetime,
//                                 controller: txtQuantity,
//                                 decoration: InputDecoration(
//                                     border: OutlineInputBorder(
//                                         borderRadius:
//                                             appSurfaceRadius)),
//                               ),
//                             ),
//                             const SizedBox(
//                               width: 15,
//                             ),
//                             IconButton(
//                                 onPressed: () {
//                                   setModalState(() {
//                                     item.quantity = item.quantity! + 1;
//                                     txtQuantity.text = doFormat(item.quantity!);
//                                   });
//                                 },
//                                 icon: const Icon(FontAwesomeIcons.plus)),
//                           ],
//                         ),
//                         const SizedBox(
//                           height: 10,
//                         ),
//                         Padding(
//                           padding: EdgeInsets.symmetric(horizontal: 50),
//                           child: Row(
//                             children: [
//                               Expanded(
//                                 child: TextField(
//                                   maxLines: 3,
//                                   textAlign: TextAlign.center,
//                                   controller: txtNote,
//                                   decoration: InputDecoration(
//                                       labelText: 'Note',
//                                       border: OutlineInputBorder(
//                                           borderRadius:
//                                               appSurfaceRadius)),
//                                 ),
//                               ),
//                               sizedBoxWidth(10),
//                               Container(
//                                 width: 100,
//                                 child: CustomButton(
//                                     onTap: () {
//                                       Navigator.pop(context);
//                                     },
//                                     widget: Center(
//                                       child: LocaleText(
//                                         "Close",
//                                         style: textNormalWhiteStyle,
//                                       ),
//                                     )),
//                               )
//                             ],
//                           ),
//                         )
//                       ],
//                     ),
//                   ),
//                 ))).then((value) => {
//           setState(() {
//             item.note = txtNote.text;
//             if (txtQuantity.text.isNotEmpty) {
//               item.quantity = double.parse(txtQuantity.text);
//               updateTotalAndSubTotal();
//             } else {
//               item.quantity = 1;
//             }
//           })
//         });
//   }
//
//   isValidateOrder() {
//     if (posOrderLines.isEmpty) {
//       showErrorSnackBar(context, 'Please select order items and modifiers');
//       return false;
//     }
//     return true;
//   }
//
//   saveOrder() async {
//     String orderId = const Uuid().v4();
//     await addOrder({
//       "created_by": Provider.of<GlobalData>(context, listen: false)
//           .signedEmployee
//           .employeeId,
//       "order_id": orderId,
//       "order_status_id":0,
//       "order_no": 1,
//       // "is_open": 1,
//       "branch_id":
//           Provider.of<GlobalData>(context, listen: false).branch["branchId"],
//       "total_order": subTotal + totalTax,
//       "totalwithDisocunt": totalOrder,
//       "discount": discount,
//       "customer_id": selectedCustomer != null
//           ? selectedCustomer!.customerId
//           : nullId,
//       "tax": totalTax,
//       "order_date": DateTime.now().toString().substring(0, 10),
//       "sale_employee_id": Provider.of<GlobalData>(context, listen: false)
//           .signedEmployee
//           .employeeId,
//       "position_entry_id": selectedTable != null
//           ? selectedTable!["position_id"]
//           : nullId,
//     });
//     for (OrderLine ol in posOrderLines) {
//       ol.orderId = orderId;
//       await addOrderLineToDb(ol, orderId, context);
//       for (var modifier in ol.modifiers) {
//         await addItemModifier(modifier["modifier_id"], ol.orderLineId, context);
//       }
//     }
//     clearOrder();
//   }
//   holdOrder() async {
//     String orderId = const Uuid().v4();
//     await addOrder({
//       "created_by": Provider.of<GlobalData>(context, listen: false)
//           .signedEmployee
//           .employeeId,
//       "order_id": orderId,
//       "order_status_id":17,
//       "order_no": 1,
//       // "is_open": 1,
//       "branch_id":
//           Provider.of<GlobalData>(context, listen: false).branch["branchId"],
//       "total_order": subTotal + totalTax,
//       "totalwithDisocunt": totalOrder,
//       "discount": discount,
//       "customer_id": selectedCustomer != null
//           ? selectedCustomer!.customerId
//           : nullId,
//       "tax": totalTax,
//       "order_date": DateTime.now().toString().substring(0, 10),
//       "sale_employee_id": Provider.of<GlobalData>(context, listen: false)
//           .signedEmployee
//           .employeeId,
//       "position_entry_id": selectedTable != null
//           ? selectedTable!["position_id"]
//           : nullId,
//     });
//     for (OrderLine ol in posOrderLines) {
//       ol.orderId = orderId;
//       await addOrderLineToDb(ol, orderId, context);
//       for (var modifier in ol.modifiers) {
//         await addItemModifier(modifier["modifier_id"], ol.orderLineId, context);
//       }
//     }
//     clearOrder();
//   }
//
//   // update order
//   updateOrder() async {
//     String orderId = lastOrder!["order_id"];
//     await updateDbOrder({
//       // "updated_on":DateTime.now().toString().substring(0, 10),
//       "created_by": Provider.of<GlobalData>(context, listen: false)
//           .signedEmployee
//           .employeeId,
//       "order_id": orderId,
//       "order_no": lastOrder!["order_no"],
//       "branch_id":
//           Provider.of<GlobalData>(context, listen: false).branch["branchId"],
//       "total_order": subTotal + totalTax,
//       "totalwithDisocunt": totalOrder,
//       "discount": discount,
//       "customer_id": selectedCustomer != null
//           ? selectedCustomer!.customerId
//           : nullId,
//       "tax": totalTax,
//       "order_date": lastOrder!["order_date"],
//       "sale_employee_id": Provider.of<GlobalData>(context, listen: false)
//           .signedEmployee
//           .employeeId,
//       "position_entry_id":
//           selectedTable != null ? selectedTable!["position_id"] : "",
//     });
//
//     /// removing the orderLines:
//     for (OrderLine ol in oldOrderLines) {
//       for (var modifier in ol.modifiers) {
//         await removeOrderLine(modifier["order_lines_id"], "update", context);
//       }
//       await removeOrderLine(ol.orderLineId, "Update", context);
//     }
//
//     /// adding orderLines:
//     for (OrderLine ol in posOrderLines) {
//       ol.orderId = orderId;
//       ol.orderLineId = const Uuid().v4();
//       await addOrderLineToDb(ol, orderId, context);
//       for (var modifier in ol.modifiers) {
//         await addItemModifier(
//             modifier["purchase_product_id"], ol.orderLineId, context);
//       }
//     }
//
//     clearOrder();
//   }
//
//   bool isValidateSinglePay() {
//     if (txtReceived.text == "0" || txtReceived.text.isEmpty) {
//       showErrorSnackBar(context, "please enter a valid value");
//       return false;
//     }
//     if (selectedPaymentType == null) {
//       showErrorSnackBar(context, "please select a payment type");
//       return false;
//     }
//     return true;
//   }
//   clearOrder() {
//     setState(() {
//       posOrderLines.clear();
//       selPaymentTypes.clear();
//       selDate = getCurrentDate();
//       remarksCont.clear();
//       discount = 0;
//       // discountCont.text = "";
//       totalTax = 0;
//       totalOrder = 0;
//       subTotal = 0;
//       paymentVisible = false;
//       Provider.of<PosOrderState>(context, listen: false).clearSplitOrderLines();
//     });
//   }
//
//   bool isValidatePayment() {
//     if (selectedPaymentType == null) {
//       showErrorSnackBar(context, "please select a payment type");
//       return false;
//     }
//     if (totalOrder >
//         double.parse(txtReceived.text.isEmpty ? "0" : txtReceived.text)) {
//       isPartiallyPaid = true;
//     }
//     if (noRetailCustomerSale == false && selectedCustomer == null) {
//       showErrorSnackBar(context, "please select a customer");
//       return false;
//     }
//     return true;
//   }
//
//   void updateTotalAndSubTotal() {
//     double total = 0;
//     totalTax = 0;
//     for (OrderLine item in posOrderLines) {
//       total += item.price! * item.quantity!;
//       totalTax += double.parse(item.tax ?? "0");
//     }
//     setState(() {
//       subTotal = total;
//       if (discount != 0) {
//         this.totalOrder = (total - (total * (discount / 100))) + totalTax;
//       } else {
//         this.totalOrder = total + totalTax;
//       }
//       txtTotalOrder.text = totalOrder.toString();
//       txtDue.text = totalOrder.toString();
//     });
//   }
//   void deleteSelPayment(int index) {
//     double totalPayed =
//     double.parse(txtTotalPayed.text.isEmpty ? "0" : txtTotalPayed.text);
//     double deletedValue = selPaymentTypes[index]["amount"];
//     double total = totalPayed - deletedValue;
//     txtTotalPayed.text = total.toString();
//     txtDue.text =
//     (totalOrder - total) > 0 ? (totalOrder - total).toString() : "0";
//     double change = totalOrder - total;
//     if (change < 0) {
//       txtChange.text = change.toString();
//     } else {
//       txtChange.text = "0";
//     }
//     context.read<PosOrderState>().removeSelPaymentType(selPaymentTypes[index]);
//     selPaymentIndexes.remove(index);
//     if (selPaymentTypes.isEmpty) {
//       selectedPaymentType = null;
//       selectedPaymentIndex = null;
//       txtReceived.clear();
//       txtDue.clear();
//       txtChange.clear();
//       txtTotalPayed.clear();
//     }
//   }
//
//   void calculatePayment() async {
//     if (selectedPaymentIndex != null) {
//       double received =
//       double.parse(txtReceived.text.isEmpty ? "0" : txtReceived.text);
//       double totalPayed =
//       double.parse(txtTotalPayed.text.isEmpty ? "0" : txtTotalPayed.text);
//       double total = (received + totalPayed);
//       txtTotalPayed.text = total.toString();
//       txtDue.text =
//       (totalOrder - total) > 0 ? (totalOrder - total).toString() : "0";
//       double change = totalOrder - total;
//       if (change < 0) {
//         txtChange.text = change.toString();
//       }
//       setState(() {});
//       if (total >= totalOrder) {
//         showLoadingProgress(context);
//         if (isUpdating) {
//           // await updateOrder();
//         } else {
//           if(isValidatePayment()) {
//             await savePayment();
//             Navigator.pop(context);
//           }
//         }
//         showAlert(context, 'Payment saved successfully');
//         Navigator.pop(context);
//         if (selectedTable != null) {
//           Navigator.pop(context);
//           Navigator.pop(context);
//         }
//       }
//     }
//   }
//   savePayment() async {
//     String paymentId = const Uuid().v4();
//     Map<String, dynamic> pay = {
//       "payments_id": paymentId,
//       "customer_id": selectedCustomer!.customerId,
//       "payments_type_id": selectedPaymentType!["payment_type_id"],
//       // "cashTray",
//       "payment_Value": double.parse(txtReceived.text.trim()),
//       "Date": DateTime.now().toString().substring(0, 10),
//       // "bank_account_id",
//       // "account_number" ,
//       // "checkNumber",
//       // "credit_Card_Type",
//       // "credit_CardNO",
//       // "description",
//       "totalWithTaxes": totalOrder + totalTax,
//       "totalBeforeTaxes": totalOrder,
//       "receivedAmount": double.parse(txtTotalPayed.text.trim()),
//       "changes":
//       double.parse(txtChange.text.isEmpty ? "0" : txtChange.text.trim()),
//       "paid": isPayed ? 1 : 0,
//       "payment_status": isPayed
//           ? 1
//           : isPartiallyPaid
//           ? 2
//           : 0,
//       // "account_id",
//       // "money_type_id",
//       // "contract_no",
//       "is_confirmed": 0,
//       "status": 0,
//       "created_company_id": defaultCompany["companyId"] ?? ""
//       // "card_account_type",
//       // "deposite_date_payment",
//       // "paymentOrders"
//     };
//     await addPayment(pay, context);
//   }
//
//   @override
//   void dispose() {
//     // TODO: implement dispose
//     super.dispose();
//   }
//
//   Widget _dialog(BuildContext context, Map item) {
//     return AlertDialog(
//       shape: RoundedRectangleBorder(borderRadius: roundedRadiusBy30),
//       title: Row(
//         children: [
//           item["item_image"] != null
//               ? ClipRRect(
//                   borderRadius: roundedRadiusBy15,
//                   child: Image.memory(
//                     base64Decode(item["item_image"]),
//                     fit: BoxFit.cover,
//                     height: 120,
//                     width: 120,
//                   ),
//                 )
//               : const Text(""),
//           sizedBoxWidth(10),
//           Column(
//             children: [
//               Text(
//                 item["name"] ?? "",
//                 textAlign: TextAlign.center,
//                 style: textLargeStyle.copyWith(
//                     color: kTextColor,
//                     fontSize: 16,
//                     fontWeight: FontWeight.w600),
//               ),
//               sizedBoxHeight(10),
//               Row(
//                 children: [
//                   LocaleText(
//                     "Ingredients",
//                     style: textNormalWhiteStyle.copyWith(color: kTextColor),
//                   ),
//                   Text(
//                     ": ",
//                     style: textNormalWhiteStyle.copyWith(color: kTextColor),
//                   ),
//                   item["ingredients"] != null
//                       ? Wrap(
//                           children: item["ingredients"].map((e) {
//                           return Padding(
//                             padding:
//                                 EdgeInsets.only(right: 5, bottom: 10),
//                             child: ChipTheme(
//                               data: ChipThemeData(
//                                 backgroundColor: kPrimaryColor.withValues(alpha: 0.2),
//                               ),
//                               child: Chip(
//                                 label: Text(
//                                   e,
//                                   style: textNormalBlackStyle.copyWith(
//                                       color: kPrimaryColor, fontSize: 12),
//                                 ),
//                               ),
//                             ),
//                           );
//                         }).toList())
//                       : const SizedBox.shrink(),
//                 ],
//               )
//             ],
//           ),
//         ],
//       ),
//       content: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           sizedBox20,
//           Row(
//             children: [
//               LocaleText(
//                 'price',
//                 style: textLargeStyle.copyWith(color: kTextColor, fontSize: 16),
//               ),
//               const Text(": "),
//               Text(
//                 doFormat(item["price"]),
//                 style: textLargeStyle.copyWith(color: kTextColor, fontSize: 16),
//               ),
//             ],
//           ),
//           Divider(
//             color: kTextColor,
//           ),
//           sizedBox10,
//           Row(
//             children: [
//               LocaleText(
//                 'price with tax',
//                 style: textLargeStyle.copyWith(color: kTextColor, fontSize: 16),
//               ),
//               const Text(": "),
//               Text(
//                 (item["PricewithTax"]) ?? "",
//                 style: textLargeStyle.copyWith(color: kTextColor, fontSize: 16),
//               ),
//             ],
//           ),
//           Divider(
//             color: kTextColor,
//           ),
//           sizedBox10,
//           Row(
//             children: [
//               Text(
//                 'sku: ',
//                 style: textLargeStyle.copyWith(color: kTextColor, fontSize: 16),
//               ),
//               Text(
//                 item["upc_sku"] ?? "",
//                 style: textLargeStyle.copyWith(color: kTextColor, fontSize: 16),
//               ),
//             ],
//           ),
//           Divider(
//             color: kTextColor,
//           ),
//           sizedBox10,
//           Row(
//             children: [
//               Text(
//                 'plu: ',
//                 style: textLargeStyle.copyWith(color: kTextColor, fontSize: 16),
//               ),
//               Text(
//                 item["plu"] ?? "",
//                 style: textLargeStyle.copyWith(color: kTextColor, fontSize: 16),
//               ),
//             ],
//           ),
//           Divider(
//             color: kTextColor,
//           ),
//           sizedBox10,
//           selectedAppType != AppType.Waiter
//               ? Row(
//                   children: [
//                     LocaleText(
//                       'barcode',
//                       style: textLargeStyle.copyWith(
//                           color: kTextColor, fontSize: 16),
//                     ),
//                     const Text(": "),
//                     Text(
//                       item["barcode"] ?? "",
//                       style: textLargeStyle.copyWith(
//                           color: kTextColor, fontSize: 16),
//                     ),
//                   ],
//                 )
//               : Container(),
//           Divider(
//             color: kTextColor,
//           ),
//           sizedBox10,
//         ],
//       ),
//       actions: <Widget>[
//         Padding(
//           padding: EdgeInsets.only(left: 20.0, right: 20, bottom: 10),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Expanded(
//                 child: CustomButton(
//                   padding: 10,
//                   widget: LocaleText(
//                     'Close',
//                     style: textNormalWhiteStyle.copyWith(
//                         color: kTextColor == kBlackColor
//                             ? kWhiteColor
//                             : kTextColor),
//                   ),
//                   onTap: () async {
//                     Navigator.pop(context);
//                   },
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
//
//   // modifier dialog
//   List getUniqueModifiers(itemModifiers) {
//     Map<String, Map> uniqueModifiersMap = <String, Map>{};
//     for (var modifier in itemModifiers) {
//       uniqueModifiersMap[modifier["modifier_group_id"]] = modifier;
//     }
//     return uniqueModifiersMap.values.toList();
//   }
//
//   Widget showModifiersDialog(BuildContext context, List itemModifiers, item) {
//     final GlobalKey wrapGlobalKey = GlobalKey();
//     int selectedCardIndex = -1;
//     int selectedModifierIndex = -1;
//     List subModifiers = [];
//     subModifiers = itemModifiers;
//     List modifierGroups = getUniqueModifiers(itemModifiers);
//     selectedModifierIndex = 0;
//     subModifiers = itemModifiers
//         .where((element) =>
//             element["modifier_group_id"] ==
//             modifierGroups[0]["modifier_group_id"])
//         .toList();
//     return AlertDialog(
//       shape: RoundedRectangleBorder(borderRadius: roundedRadiusBy30),
//       title: Row(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Text(item["name"] ?? ""),
//         ],
//       ),
//       content: StatefulBuilder(
//         builder: (context, setModalState) {
//           return Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 children: [
//                   modifierGroups.isNotEmpty || modifierGroups.length != 1
//                       ? Expanded(
//                           flex: 1,
//                           child: SizedBox(
//                             width: 200,
//                             height: 300,
//                             child: ListView.builder(
//                                 padding: EdgeInsets.zero,
//                                 itemCount: modifierGroups.length,
//                                 itemBuilder: (context, index) {
//                                   return GestureDetector(
//                                     onTap: () {
//                                       setModalState(() => {
//                                             subModifiers.clear(),
//                                             selectedModifierIndex = index,
//                                             subModifiers = itemModifiers
//                                                 .where((element) =>
//                                                     element[
//                                                         "modifier_group_id"] ==
//                                                     modifierGroups[index]
//                                                         ["modifier_group_id"])
//                                                 .toList()
//                                           });
//                                     },
//                                     child: Container(
//                                       decoration: BoxDecoration(
//                                           borderRadius: roundedRadiusBy15,
//                                           color: selectedModifierIndex == index
//                                               ? kPrimaryColor
//                                               : null),
//                                       child: Padding(
//                                         padding: EdgeInsets.symmetric(
//                                             horizontal: 20.0, vertical: kPaddingSmall),
//                                         child: Text(
//                                             modifierGroups[index]
//                                                 ["modifier_group_name"],
//                                             style:
//                                                 textNormalBlackStyle.copyWith(
//                                                     fontSize: 14,
//                                                     color:
//                                                         selectedModifierIndex ==
//                                                                 index
//                                                             ? kWhiteColor
//                                                             : kTextColor)),
//                                       ),
//                                     ),
//                                   );
//                                 }),
//                           ),
//                         )
//                       : const SizedBox.shrink(),
//                   Expanded(
//                       flex: 2,
//                       child: SizedBox(
//                         width: 500,
//                         height: 300,
//                         child: GridView.builder(
//                             itemCount: subModifiers.isNotEmpty
//                                 ? subModifiers.length
//                                 : modifierGroups.length,
//                             gridDelegate:
//                                 const SliverGridDelegateWithFixedCrossAxisCount(
//                                     crossAxisCount: 5),
//                             itemBuilder: (context, index) {
//                               return modifierGroups[selectedModifierIndex]
//                                       ["modifier_group_unique_option"]
//                                   ? modifierSingleSelectionCard(
//                                       subModifiers[index],
//                                       item["item_id"],
//                                       selectedCardIndex == index
//                                           ? kBlackColor
//                                           : null, () {
//                                       selectedCardIndex = index;
//                                       setModalState(() {});
//                                       setState(() {});
//                                     })
//                                   : modifierCard(
//                                       subModifiers[index],
//                                       item["modifier_number"] ?? 0,
//                                       item["item_id"], () {
//                                       wrapGlobalKey.currentState!
//                                           .setState(() {});
//                                     });
//                             }),
//                       )),
//                 ],
//               ),
//               Container(
//                 width: getWidth(context) / 2,
//                 child: StatefulBuilder(
//                     key: wrapGlobalKey,
//                     builder: (context, setWrapState) {
//                       return Wrap(
//                           children: selectedModifiers.map((e) {
//                         return Padding(
//                           padding: EdgeInsets.only(right: 5, bottom: 10),
//                           child: ChipTheme(
//                             data: ChipThemeData(
//                                 backgroundColor:
//                                     kPrimaryColor.withValues(alpha: 0.2)),
//                             child: Chip(
//                               deleteIconColor: kPrimaryColor,
//                               onDeleted: () {
//                                 selectedModifiers.remove(e);
//                                 setWrapState(() {});
//                               },
//                               label: Text(
//                                 e["name"],
//                                 style: textNormalBlackStyle.copyWith(
//                                     color: kPrimaryColor, fontSize: 12),
//                               ),
//                             ),
//                           ),
//                         );
//                       }).toList());
//                     }),
//               )
//             ],
//           );
//         },
//       ),
//       actions: <Widget>[
//         Padding(
//           padding: EdgeInsets.only(left: 20.0, right: 20, bottom: 10),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Expanded(
//                 child: CustomButton(
//                   padding: 10,
//                   widget: LocaleText(
//                     'Close',
//                     style: textNormalWhiteStyle.copyWith(
//                         color: kTextColor == kBlackColor
//                             ? kWhiteColor
//                             : kTextColor),
//                   ),
//                   onTap: () async {
//                     Navigator.pop(context);
//                   },
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
//
//   List selectedModifiers = [];
//
//   Widget modifierCard(modifier, modifierNumber, itemId, Function onTap) {
//     OrderLine orderLine = posOrderLines.lastWhere(
//         (element) => element.itemId == itemId,
//         orElse: () => OrderLine(itemId: "", modifiers: []));
//     bool isSelected = false;
//     return StatefulBuilder(builder: (context, setModifierState) {
//       return InkWell(
//         onTap: () {
//           isSelected = !isSelected;
//           if (isSelected) {
//             orderLine.modifiers.add(modifier);
//             goToEndOfOrderLinesList();
//             if (selectedModifiers.isNotEmpty &&
//                 modifierNumber == selectedModifiers.length) {
//               showCupertinoDialog(
//                   context: context,
//                   builder: (_) => SingleButtonAlertCupertinoDialog(
//                         alertText: "Caution!",
//                         contentText: "Maximum Number of modifiers are selected",
//                         onPressed: () {
//                           Navigator.pop(context);
//                         },
//                       ));
//             } else {
//               selectedModifiers.add(modifier);
//               setModifierState(() {});
//               onTap();
//             }
//           } else {
//             orderLine.modifiers.remove(modifier);
//             selectedModifiers.remove(modifier);
//             setModifierState(() {});
//             onTap();
//           }
//           setState(() {});
//         },
//         child: SizedBox(
//           height: posButtonsHeight,
//           width: posButtonsWidth,
//           child: Card(
//             color: isSelected ? kBlackColor : kWhiteColor,
//             elevation: 10,
//             child: Padding(
//               padding: EdgeInsets.symmetric(horizontal: 5, vertical: 5),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Expanded(
//                       child: Text(
//                     modifier["name"],
//                     style: textNormalBlackStyle.copyWith(
//                       fontSize: 14,
//                       color: isSelected ? kWhiteColor : kBlackColor,
//                     ),
//                     textAlign: TextAlign.center,
//                   )),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       );
//     });
//   }
//
//   Widget modifierSingleSelectionCard(
//       modifier, itemId, Color? color, Function onTap) {
//     OrderLine orderLine = posOrderLines.lastWhere(
//         (element) => element.itemId == itemId,
//         orElse: () => OrderLine(itemId: "", modifiers: []));
//     return GestureDetector(
//       onTap: () {
//         if (!(orderLine.modifiers.contains(modifier))) {
//           orderLine.modifiers.add(modifier);
//           goToEndOfOrderLinesList();
//
//           selectedModifiers.add(modifier);
//           onTap();
//         } else {
//           showErrorSnackBar(context, "Modifier is Already in the list");
//         }
//       },
//       child: SizedBox(
//         height: posButtonsHeight,
//         width: posButtonsWidth,
//         child: Card(
//           color: color,
//           elevation: 10,
//           child: Padding(
//             padding: EdgeInsets.symmetric(horizontal: 5, vertical: 5),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Expanded(
//                     child: Text(
//                   modifier["name"],
//                   style: textNormalBlackStyle.copyWith(
//                     fontSize: 14,
//                     color: color != null ? kWhiteColor : kBlackColor,
//                   ),
//                   textAlign: TextAlign.center,
//                 )),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   // matrix dialog
//   Widget showMatrixDialog(BuildContextcontext, List matrixes, item) {
//     int selectedIndex = -1;
//     return AlertDialog(
//       shape: RoundedRectangleBorder(borderRadius: roundedRadiusBy30),
//       title: Row(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Text(item["name"] ?? ""),
//         ],
//       ),
//       content: StatefulBuilder(
//         builder: (context, setModalState) {
//           return Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Row(
//                 children: [
//                   Expanded(
//                       flex: 2,
//                       child: SizedBox(
//                         width: 500,
//                         height: 300,
//                         child: GridView.builder(
//                             itemCount: matrixes.length,
//                             gridDelegate:
//                                 const SliverGridDelegateWithFixedCrossAxisCount(
//                                     crossAxisCount: 6),
//                             itemBuilder: (context, index) {
//                               OrderLine orderLine = posOrderLines.firstWhere(
//                                   (element) =>
//                                       element.itemId == item["item_id"],
//                                   orElse: () =>
//                                       OrderLine(itemId: "", modifiers: []));
//                               return InkWell(
//                                 onTap: () {
//                                   setModalState(() {
//                                     selectedIndex = index;
//                                   });
//                                   orderLine.matrix = matrixes[index];
//                                   if (item["use_modifiers"]) {
//                                     selectedModifiers.clear();
//                                     getItemModifiers(item["item_id"], context)
//                                         .then((value) {
//                                       showDialog(
//                                           context: context,
//                                           builder: (_) => showModifiersDialog(
//                                               context, value, item));
//                                     });
//                                     setState(() {});
//                                   }
//                                 },
//                                 child: SizedBox(
//                                   height: posButtonsHeight,
//                                   width: posButtonsWidth,
//                                   child: Card(
//                                     color: selectedIndex == index
//                                         ? kBlackColor
//                                         : kWhiteColor,
//                                     elevation: 10,
//                                     child: Padding(
//                                       padding: EdgeInsets.symmetric(
//                                           horizontal: 5, vertical: 5),
//                                       child: Row(
//                                         mainAxisAlignment:
//                                             MainAxisAlignment.center,
//                                         children: [
//                                           Expanded(
//                                               child: Text(
//                                             matrixes[index]
//                                                 ["matrix_atributes_name"],
//                                             style:
//                                                 textNormalBlackStyle.copyWith(
//                                               fontSize: 14,
//                                               color: selectedIndex != index
//                                                   ? kBlackColor
//                                                   : kWhiteColor,
//                                             ),
//                                             textAlign: TextAlign.center,
//                                           )),
//                                         ],
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//                               );
//                             }),
//                       )),
//                 ],
//               )
//             ],
//           );
//         },
//       ),
//       actions: <Widget>[
//         Padding(
//           padding: EdgeInsets.only(left: 20.0, right: 20, bottom: 10),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Expanded(
//                 child: CustomButton(
//                   padding: 10,
//                   widget: LocaleText(
//                     'Close',
//                     style: textNormalWhiteStyle.copyWith(
//                         color: kTextColor == kBlackColor
//                             ? kWhiteColor
//                             : kTextColor),
//                   ),
//                   onTap: () async {
//                     Navigator.pop(context);
//                   },
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
//
//   void filterItems(categoryId) {
//     posItems = helpingItems;
//     posItems = posItems
//         .where((item) => item["menu_category_id"] == categoryId)
//         .toList();
//     if (posItems.isEmpty) {
//       setState(() {
//         posItems = helpingItems;
//       });
//     }
//     setState(() {});
//   }
//
//   Widget buildCategoryItem(
//       {required ItemCategory category,
//       Color? textColor,
//       Color? backgroundColor}) {
//     List<ItemCategory> children = getCategoryChildren(category);
//     return ExpansionTile(
//         tilePadding: EdgeInsets.zero,
//         onExpansionChanged: (value) {
//           if (value) {
//             filterItems(category.categoryId);
//           }
//         },
//         childrenPadding: EdgeInsets.only(left: 10),
//         collapsedShape: RoundedRectangleBorder(borderRadius: roundedRadiusBy10),
//         title: Row(
//           children: [
//             category.image != null
//                 ? Material(
//                     shape:
//                         RoundedRectangleBorder(borderRadius: roundedRadiusBy10),
//                     elevation: 10,
//                     child: ClipRRect(
//                       borderRadius: roundedRadiusBy10,
//                       child: Image.memory(
//                         base64Decode(category.image!),
//                         height: 50,
//                         width: 50,
//                         fit: BoxFit.cover,
//                       ),
//                     ),
//                   )
//                 : Container(),
//             sizedBoxWidth(8),
//             Expanded(
//                 child: Text(
//               category.categoryName!,
//               style: textNormalBlackStyle.copyWith(
//                 color: kTextColor,
//                 fontSize: 4.w,
//               ),
//             )),
//           ],
//         ),
//         children: children.isNotEmpty
//             ? children
//                 .map((category) => Container(
//                     child: buildCategoryItem(
//                         category: category,
//                         textColor: kPrimaryColor,
//                         backgroundColor: kBlueColor)))
//                 .toList()
//             : List.empty(),
//         // Show nested list if there are children
//         trailing: children.isEmpty ? const SizedBox.shrink() : null);
//   }
//
//   Widget showProductNoteDialog(String note, String name) {
//     return AlertDialog(
//       shape: RoundedRectangleBorder(borderRadius: roundedRadiusBy30),
//       title: Row(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Text(name),
//         ],
//       ),
//       content: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Text(
//                 note,
//                 style: textNormalWhiteStyle.copyWith(color: kTextColor),
//               )
//             ],
//           )
//         ],
//       ),
//       actions: <Widget>[
//         Padding(
//           padding: EdgeInsets.only(left: 20.0, right: 20, bottom: 10),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Expanded(
//                 child: CustomButton(
//                   padding: 10,
//                   widget: LocaleText(
//                     'Ok',
//                     style: textNormalWhiteStyle.copyWith(
//                         color: kTextColor == kBlackColor
//                             ? kWhiteColor
//                             : kTextColor),
//                   ),
//                   onTap: () async {
//                     Navigator.pop(context);
//                   },
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
//
//   List<ItemCategory> getCategoryChildren(ItemCategory parentCategory) {
//     return allCategories
//         .where((category) =>
//             category.parentCategoryId == parentCategory.categoryId &&
//             category.categoryId != parentCategory.categoryId)
//         .toList();
//   }
//
//   Widget showNumberOfGuestDialog() {
//     return AlertDialog(
//       shape: RoundedRectangleBorder(borderRadius: roundedRadiusBy15),
//       title: Row(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           LocaleText(
//             'Number of guests',
//             style: textNormalBlackStyle.copyWith(
//                 fontWeight: FontWeight.w800, fontSize: 18),
//           ),
//         ],
//       ),
//       content: StatefulBuilder(builder: (context, setModalState) {
//         return Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             IconButton(
//                 onPressed: () {
//                   if (int.parse(txtGuestNo.text) > 1) {
//                     setModalState(() {
//                       txtGuestNo.text =
//                           (int.parse(txtGuestNo.text) - 1).toString();
//                       numberOfGuests = int.parse(txtGuestNo.text);
//                     });
//                   }
//                 },
//                 icon: const Icon(FontAwesomeIcons.minus)),
//             const SizedBox(
//               width: 15,
//             ),
//             SizedBox(
//               width: 150,
//               height: 50,
//               child: TextField(
//                 textAlignVertical: TextAlignVertical.center,
//                 textAlign: TextAlign.center,
//                 keyboardType: TextInputType.datetime,
//                 controller: txtGuestNo,
//                 decoration: InputDecoration(
//                     border: OutlineInputBorder(
//                         borderRadius: appSurfaceRadius)),
//               ),
//             ),
//             const SizedBox(
//               width: 15,
//             ),
//             IconButton(
//                 onPressed: () {
//                   setModalState(() {
//                     txtGuestNo.text =
//                         (int.parse(txtGuestNo.text) + 1).toString();
//                     numberOfGuests = int.parse(txtGuestNo.text);
//                   });
//                 },
//                 icon: const Icon(FontAwesomeIcons.plus)),
//           ],
//         );
//       }),
//       actions: <Widget>[
//         Padding(
//           padding: EdgeInsets.only(left: 10.0, right: 10, bottom: 20),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               SizedBox(
//                 width: 150,
//                 child: CustomButton(
//                   padding: 10,
//                   widget: LocaleText(
//                     'Save',
//                     style: textNormalWhiteStyle,
//                   ),
//                   onTap: () async {
//                     setState(() {});
//                     Navigator.pop(context);
//                   },
//                 ),
//               ),
//               sizedBoxWidth10,
//               SizedBox(
//                 width: 150,
//                 child: CustomButton(
//                   padding: 10,
//                   widget: LocaleText(
//                     'Cancel',
//                     style: textNormalWhiteStyle,
//                   ),
//                   onTap: () async {
//                     Navigator.pop(context);
//                     Navigator.pop(context);
//                   },
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
// }
