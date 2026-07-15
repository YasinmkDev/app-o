// import 'dart:developer';
import 'package:resturantpos/constants.dart';
//
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_locales/flutter_locales.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:provider/provider.dart';
//
// import '../../../constants.dart';
// import '../../../global/global_functions.dart';
// import '../../../global/global_vars.dart';
// import '../../../global/pos_order_state.dart';
// import '../../../models/item.dart';
// import '../../../models/order_line.dart';
// import '../../../services/i_c_api_services.dart';
// import '../../../services/hive_services.dart';
// import '../../../widgets/components/split_order.dart';
// import '../../../widgets/custom_button.dart';
// import '../../../widgets/order_item_Card.dart';
// import '../../../widgets/simple_cupertino_dialog.dart';
// import '../../users and employees/change_user.dart';
// import '../new_order.dart';
// final GlobalKey orderLineGlobalKey = GlobalKey<_OrderLineComponentState>();
//
// class OrderLineComponent extends StatefulWidget {
//   const OrderLineComponent({super.key});
//
//   @override
//   State<OrderLineComponent> createState() => _OrderLineComponentState();
// }
//
// class _OrderLineComponentState extends State<OrderLineComponent> {
//   @override
//   void initState() {
//     // TODO: implement initState
//     super.initState();
//
//   }
//   @override
//   Widget build(BuildContext context) {
//     return SizedBox(
//       height: getHeight(context) - 65.h,
//       child: Stack(
//         children: [
//           Material(
//             elevation: 10,
//             child: Padding(
//               padding: EdgeInsets.all(kPaddingSmall),
//               child: Column(
//                 children: [
//                   Row(
//                     mainAxisAlignment:
//                     MainAxisAlignment.spaceBetween,
//                     children: [
//                       Expanded(
//                         flex: 2,
//                         child: LocaleText(
//                           "Current Order",
//                           style: textNormalBlackStyle
//                               .copyWith(color: kTextColor),
//                         ),
//                       ),
//                       sizedBoxWidth(5),
//                       selectedAppType == AppType.Boutique &&
//                           selectedAppType ==
//                               AppType.BeautySaloon
//                           ? Expanded(
//                           child: CustomButton(
//                               padding: 5,
//                               onTap: () {
//                                 if (newOrderGlobalKey.currentState!.isValidateOrder()) {
//                                   newOrderGlobalKey.currentState!.holdOrder();
//                                 }
//                               },
//                               widget: Center(
//                                   child: LocaleText(
//                                     "Hold order",
//                                     style:
//                                     textNormalWhiteStyle
//                                         .copyWith(
//                                         fontSize:
//                                         16),
//                                   ))))
//                           : SizedBox.shrink(),
//                       sizedBoxWidth(5),
//                       Expanded(
//                           child: CustomButton(
//                               padding: 5,
//                               borderRadius: 10,
//                               color: kPrimaryColor
//                                   .withValues(alpha: 0.2),
//                               onTap: () {
//                                 if (newOrderGlobalKey.currentState!.posOrderLines.length >
//                                     0) {
//                                   Navigator.push(
//                                       context,
//                                       MaterialPageRoute(
//                                           builder: (_) =>
//                                               SplitOrdersPage()));
//                                 } else {
//                                   showError(
//                                       "Please select at least 2 items and modifiers",
//                                       context);
//                                 }
//                               },
//                               widget: Center(
//                                   child: LocaleText(
//                                       "Split order",
//                                       style:
//                                       textNormalBlackStyle
//                                           .copyWith(
//                                           color:
//                                           kPrimaryColor,
//                                           fontSize:
//                                           12)))))
//                     ],
//                   ),
//                   Row(
//                     children: [
//                       Expanded(
//                           child: Divider(
//                               color: kGreyColor.withValues(alpha: 0.3),
//                               thickness: 1)),
//                     ],
//                   ),
//                   newOrderGlobalKey.currentState!.posOrderLines.isNotEmpty
//                       ? Row(
//                     children: [
//                       Expanded(
//                         child: Container(
//                           padding: paddingBy5,
//                           decoration: BoxDecoration(
//                             color: kPrimaryColor,
//                           ),
//                           child: Row(
//                             children: [
//                               Expanded(
//                                 flex: 2,
//                                 child: LocaleText(
//                                   "product",
//                                   style:
//                                   textNormalWhiteStyle
//                                       .copyWith(
//                                       fontSize:
//                                       12),
//                                 ),
//                               ),
//                               Expanded(
//                                 child: LocaleText(
//                                     "Quantity",
//                                     style: textNormalWhiteStyle
//                                         .copyWith(
//                                         fontSize:
//                                         12)),
//                               ),
//                               Expanded(
//                                 child: LocaleText(
//                                     "Price",
//                                     style: textNormalWhiteStyle
//                                         .copyWith(
//                                         fontSize:
//                                         12)),
//                               ),
//                               Expanded(
//                                 child: LocaleText(
//                                     "Total",
//                                     style: textNormalWhiteStyle
//                                         .copyWith(
//                                         fontSize:
//                                         12)),
//                               )
//                             ],
//                           ),
//                         ),
//                       )
//                     ],
//                   )
//                       : SizedBox.shrink(),
//
//                   ///This must be replaced with backup if needed
//                   ///
//                   /// onAccept: (Map item) => addOrderLine(
//                   //                                             Product.fromJson(item)),
//                   Expanded(
//                     /// drag and drop product
//                     child: ListView.builder(
//                         controller:
//                         newOrderGlobalKey.currentState!. orderLinesScrollController,
//                         itemCount: newOrderGlobalKey.currentState!.splitLists.length,
//                         itemBuilder: (context, index) {
//                           /// drag and drop orderLines
//                           /// Single Group
//                           return DragTarget(
//                               key: UniqueKey(),
//                               onWillAccept: (data) {
//                                 print('drag requested');
//                                 return true;
//                               },
//                               onLeave: (data) {
//                                 log('Left');
//                               },
//                               onAccept: (data) {
//                                 log('Drag Received');
//                                 //Swap
//                                 return Provider.of<
//                                     PosOrderState>(
//                                     context,
//                                     listen: false)
//                                     .handleSwapOrderLine(
//                                     OrderLine.fromMap(
//                                         data as Map<
//                                             String,
//                                             dynamic>),
//                                     newOrderGlobalKey.currentState!.selectedGuestIndex,
//                                     index);
//                               },
//                               builder:
//                                   (BuildContext context,
//                                   List<
//                                       Map<dynamic,
//                                           dynamic>?>
//                                   candidateData,
//                                   List<dynamic>
//                                   rejectedData) {
//                                 return Column(
//                                   key: UniqueKey(),
//                                   crossAxisAlignment:
//                                   CrossAxisAlignment
//                                       .start,
//                                   children: [
//                                     newOrderGlobalKey.currentState!.splitLists.length > 1 &&
//                                         newOrderGlobalKey.currentState!.posOrderLines
//                                             .isNotEmpty
//                                         ? SizedBox(
//                                       width: 80,
//                                       child:
//                                       ChipTheme(
//                                         data:
//                                         ChipThemeData(
//                                           side: BorderSide
//                                               .none,
//                                           backgroundColor: newOrderGlobalKey.currentState!.selectedGuestIndex ==
//                                               index
//                                               ? kPrimaryColor
//                                               : kPrimaryColor
//                                               .withValues(alpha: 0.2),
//                                         ),
//                                         child:
//                                         InkWell(
//                                           onTap: () {
//                                             newOrderGlobalKey.currentState!.selectedGuestIndex =
//                                                 index;
//                                             setState(
//                                                     () {});
//                                           },
//                                           child: Chip(
//                                             label:
//                                             Row(
//                                               mainAxisAlignment:
//                                               MainAxisAlignment.center,
//                                               children: [
//                                                 LocaleText(
//                                                   "Guest",
//                                                   style:
//                                                   textNormalBlackStyle.copyWith(color: newOrderGlobalKey.currentState!.selectedGuestIndex == index ? kWhiteColor : kPrimaryColor, fontSize: 12),
//                                                 ),
//                                                 Text(
//                                                     " "),
//                                                 Text(
//                                                     (index + 1).toString(),
//                                                     style: TextStyle(
//                                                       color: newOrderGlobalKey.currentState!.selectedGuestIndex == index ? kWhiteColor : kPrimaryColor,
//                                                     ))
//                                               ],
//                                             ),
//                                           ),
//                                         ),
//                                       ),
//                                     )
//                                         : SizedBox.shrink(),
//                                     Column(
//                                         children: newOrderGlobalKey.currentState!.splitLists[
//                                         index]
//                                             .map(
//                                                 (orderLine) {
//                                               ///Single Item
//                                               return Draggable(
//                                                 data: orderLine
//                                                     .toMap(),
//                                                 onDragEnd:
//                                                     (details) {
//                                                   log('Drag completed in single item');
//                                                 },
//                                                 onDragStarted: () {
//                                                   log("Drag Started in single Item");
//                                                   newOrderGlobalKey.currentState!.selectedGuestIndex =
//                                                       index;
//                                                   setState(
//                                                           () {});
//                                                 },
//                                                 feedback: Material(
//                                                     child: SizedBox(
//                                                       height: 60,
//                                                       width: 200,
//                                                       child:
//                                                       OrderLineCard(
//                                                         orderLine:
//                                                         orderLine,
//                                                       ),
//                                                     )),
//                                                 child:
//                                                 GestureDetector(
//                                                   onTap: () {
//                                                     newOrderGlobalKey.currentState!.showItemBottomSheet(
//                                                         orderLine);
//                                                   },
//                                                   onLongPress: () {
//                                                     showCupertinoModalPopup(
//                                                         context:
//                                                         context,
//                                                         builder: (_) =>
//                                                             SimpleCupertinoDialog(
//                                                               contentText:
//                                                               "",
//                                                               alertText:
//                                                               "do_you_want_to_remove_the_order_item",
//                                                               noPressed:
//                                                                   () {
//                                                                 Navigator.pop(context);
//                                                               },
//                                                               yesPressed:
//                                                                   () async {
//                                                                 if (newOrderGlobalKey.currentState!.isUpdating) {
//                                                                   showLoadingProgress(context);
//                                                                   for (var modifier in orderLine.modifiers) {
//                                                                     await removeOrderLine(modifier["order_lines_id"], "updating", context);
//                                                                   }
//                                                                   await removeOrderLine(orderLine.orderLineId, "Updating the order", context);
//                                                                   newOrderGlobalKey.currentState!.splitLists[index].remove(orderLine);
//                                                                   newOrderGlobalKey.currentState!.posOrderLines.remove(orderLine);
//                                                                   // if(orderLines.isEmpty){
//                                                                   //   setState(() {
//                                                                   //     isUpdating = false;
//                                                                   //   });
//                                                                   // }
//                                                                   newOrderGlobalKey.currentState!.updateTotalAndSubTotal();
//                                                                   newOrderGlobalKey.currentState!.calculatePayment();
//                                                                   Navigator.pop(context);
//                                                                   Navigator.pop(context);
//                                                                 } else {
//                                                                   newOrderGlobalKey.currentState!.splitLists[index].remove(orderLine);
//                                                                   newOrderGlobalKey.currentState!.posOrderLines.remove(orderLine);
//                                                                   newOrderGlobalKey.currentState!.updateTotalAndSubTotal();
//                                                                   newOrderGlobalKey.currentState!.calculatePayment();
//                                                                   Navigator.pop(context);
//                                                                 }
//                                                               },
//                                                             ));
//                                                   },
//                                                   child: Column(
//                                                     crossAxisAlignment:
//                                                     CrossAxisAlignment
//                                                         .start,
//                                                     children: [
//                                                       OrderLineCard(
//                                                           orderLine:
//                                                           orderLine),
//                                                       orderLine.matrix !=
//                                                           null
//                                                           ? Container(
//                                                         color:
//                                                         kGreyColor.withValues(alpha: 0.2),
//                                                         padding:
//                                                         paddingBy10,
//                                                         child:
//                                                         Row(
//                                                           children: [
//                                                             Text(
//                                                               orderLine.matrix["matrix_atributes_name"] ?? "",
//                                                               style: TextStyle(fontSize: textSmallStyle.fontSize, color: kPrimaryColor),
//                                                             ),
//                                                           ],
//                                                         ),
//                                                       )
//                                                           : Column(
//                                                           children: orderLine.modifiers.isNotEmpty
//                                                               ? orderLine.modifiers.map<Widget>((e) {
//                                                             return e != null
//                                                                 ? Container(
//                                                               color: kGreyColor.withValues(alpha: 0.2),
//                                                               padding: paddingBy10,
//                                                               child: Row(
//                                                                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                                                 children: [
//                                                                   Text(
//                                                                     e["name"] ?? e["product_name"],
//                                                                     style: TextStyle(fontSize: textSmallStyle.fontSize, color: kPrimaryColor),
//                                                                   ),
//                                                                   InkWell(
//                                                                       onTap: () {
//                                                                         orderLine.modifiers.remove(e);
//                                                                         setState(() {});
//                                                                       },
//                                                                       child: Icon(
//                                                                         Icons.remove_circle,
//                                                                         color: kRedColor,
//                                                                       ))
//                                                                 ],
//                                                               ),
//                                                             )
//                                                                 : Container();
//                                                           }).toList()
//                                                               : [])
//                                                     ],
//                                                   ),
//                                                 ),
//                                               );
//                                             }).toList()),
//                                   ],
//                                 );
//                               });
//                         }),
//                   ),
//                   Row(
//                     children: [
//                       Expanded(
//                           child: Divider(
//                               color: kGreyColor.withValues(alpha: 0.3),
//                               thickness: 1)),
//                     ],
//                   ),
//                   sizedBox10,
//                   Container(
//                     decoration: BoxDecoration(
//                         color: isDarkMode
//                             ? kGreyColor.withValues(alpha: 0.8)
//                             : kGreyColor.withValues(alpha: 0.2),
//                         borderRadius: roundedRadiusBy10),
//                     child: Row(
//                       mainAxisAlignment:
//                       MainAxisAlignment.center,
//                       children: [
//                         Expanded(
//                           child: Column(
//                             children: [
//                               LocaleText(
//                                 "Subtotal",
//                                 style: textNormalBlackStyle
//                                     .copyWith(
//                                     color: kTextColor),
//                               ),
//                               Text(
//                                   "\$${doFormat(newOrderGlobalKey.currentState!.subTotal)}"),
//                             ],
//                           ),
//                         ),
//                         Expanded(
//                           child: Column(
//                             children: [
//                               LocaleText(
//                                 "total",
//                                 style: textNormalBlackStyle
//                                     .copyWith(
//                                     color: kTextColor),
//                               ),
//                               Text(
//                                   "\$${doFormat(newOrderGlobalKey.currentState!.totalOrder)}"),
//                             ],
//                           ),
//                         ),
//                         Expanded(
//                           child: Column(
//                             children: [
//                               LocaleText(
//                                 "Tax",
//                                 style: textNormalBlackStyle
//                                     .copyWith(
//                                     color: kTextColor),
//                               ),
//                               Text(
//                                   "\$${doFormat(newOrderGlobalKey.currentState!.totalTax)}"),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   sizedBox20,
//                   Row(
//                     children: [
//                       Expanded(
//                         child: CustomButton(
//                             color: kTransparentColor,
//                             borderColor: kGreyColor.withValues(alpha: 0.6),
//                             padding: 10,
//                             onTap: () async {
//                               if (newOrderGlobalKey.currentState!.isValidateOrder()) {
//                                 double totalPayed  = double.parse(newOrderGlobalKey.currentState!.txtTotalPayed.text);
//                                 if(totalPayed<newOrderGlobalKey.currentState!.totalOrder){
//                                   newOrderGlobalKey.currentState!.isPartiallyPaid = true;
//                                 }
//                                 showLoadingProgress(context);
//                                 if (newOrderGlobalKey.currentState!.isUpdating) {
//                                   await newOrderGlobalKey.currentState!.updateOrder();
//                                 } else {
//                                   if(totalPayed >0){
//                                     await newOrderGlobalKey.currentState!.savePayment();
//                                   }
//                                   String ? orderId = await newOrderGlobalKey.currentState!.saveOrder();
//                                   if(orderId !=null){
//                                     showAlert(context,
//                                         "Order saved and printed successfully");
//                                   }
//                                 }
//                                 if (checkOutAfterSale![
//                                 "administrationValue"] ==
//                                     "true"
//                                     ? true
//                                     : false) {
//                                   await HiveService()
//                                       .updateSignedUserId(
//                                       "");                                                      Navigator.pushAndRemoveUntil(
//
//                                       context,
//                                       CupertinoPageRoute(
//                                           builder: (_) =>
//                                               ChangeUserScreen(isLogging: true)),
//                                           (route) => false);
//                                 } else if (newOrderGlobalKey.currentState!.selectedTable != null) {
//                                   Navigator.pop(context);
//                                 }
//                               }
//                             },
//                             widget: LocaleText(
//                               selectedAppType == AppType.Jobber?
//                               "Quote"
//                                   :  newOrderGlobalKey.currentState!.isUpdating
//                                   ? "Update"
//                                   : "Save",
//                               style: textNormalStyle,
//                             )),
//                       ),
//                       sizedBoxWidth20,
//                       selectedAppType != AppType.Waiter
//                           ? Expanded(
//                         child: CustomButton(
//                             color: kGreenColor,
//                             borderColor: kGreenColor,
//                             padding: 10,
//                             onTap: () {
//                               if (newOrderGlobalKey.currentState!.posOrderLines
//                                   .isNotEmpty) {
//                                 setState(() {
//                                   newOrderGlobalKey.currentState!.paymentVisible =
//                                   !newOrderGlobalKey.currentState!.paymentVisible;
//                                 });
//                               }
//                             },
//                             widget: LocaleText(
//                               !newOrderGlobalKey.currentState!.paymentVisible
//                                   ? "Pay"
//                                   : "Cancel",
//                               style: textNormalWhiteStyle
//                                   .copyWith(
//                                   color:
//                                   kTextWhiteColor),
//                             )),
//                       )
//                           : const SizedBox.shrink(),
//                     ],
//                   )
//                 ],
//               ),
//             ),
//           ),
//           newOrderGlobalKey.currentState!.isProductDragging
//               ? Column(
//             children: [
//               DragTarget(
//                 key: UniqueKey(),
//                 onWillAccept: (data) {
//                   print('drag requested');
//                   return true;
//                 },
//                 onLeave: (data) {
//                   log('Left');
//                 },
//                 onAccept: (data) {
//                   log('Drag Received');
//                   //Swap
//                   //Insert
//                   newOrderGlobalKey.currentState!.addOrderLine(
//                       Product.fromJson(data as Map));
//                 },
//                 builder: (BuildContext context,
//                     List<Object?> candidateData,
//                     List<dynamic> rejectedData) {
//                   return Container(
//                     height: getHeight(context) -
//                         kToolbarHeight -
//                         65,
//                     width: 400,
//                   );
//                 },
//               )
//             ],
//           )
//               : SizedBox.shrink()
//         ],
//       ),
//     );
//   }
// }
