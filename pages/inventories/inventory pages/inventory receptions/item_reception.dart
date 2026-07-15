import 'package:resturantpos/constants.dart';
//
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_locales/flutter_locales.dart';
// import 'package:signature/signature.dart';
// import 'package:uuid/uuid.dart';
//
// import '../../../../constants.dart';
// import '../../../../global/global_functions.dart';
// import '../../../../global/global_vars.dart';
// import '../../../../widgets/custom_button.dart';
// import '../../../../widgets/reusable_input.dart';
//
// class ItemReceptionPage extends StatefulWidget {
//   final Map inventoryReception;
//
//   const ItemReceptionPage({
//     Key? key,
//     required this.inventoryReception,
//   }) : super(key: key);
//
//   @override
//   State<ItemReceptionPage> createState() => _ItemReceptionPageState();
// }
//
// class _ItemReceptionPageState extends State<ItemReceptionPage> {
//   int offset = 0;
//   final txtSearch = TextEditingController();
//   bool isLoadingMore = false;
//   bool isLoading = true;
//   String _barcodeScanRes = "";
//   Map? item;
//   Map? itemMatrix;
//   var txtLotNumber = TextEditingController();
//   var txtReason = TextEditingController();
//   bool visible = false;
//   List<InventoryReceivingLine> selectedItems = [];
//   var txtQuantity = TextEditingController();
//   SignatureController signatureController = SignatureController(
//       penStrokeWidth: 3,
//       penColor: kRedColor,
//       exportBackgroundColor: kYellowColor);
//   bool isBulk = false;
//
//   bool isLoadingBarcode = false;
//   var focusBarCode = FocusNode();
//   @override
//   void initState() {
//     // TODO: implement initState
//     super.initState();
//   }
//
//
//   void updateItem(InventoryReceivingLine item) {
//     int itemIndex = selectedItems.indexOf(item);
//     selectedItems[itemIndex] = item;
//   }
//
//   addItem(InventoryReceivingLine newItem) {
//     InventoryReceivingLine item = selectedItems.firstWhere((i) => i.itemId == newItem.itemId,
//         orElse: () => InventoryReceivingLine(itemId: ""));
//     if(item.itemId!.isEmpty){
//       if(isBulk == false){
//         selectedItems.clear();
//       }
//       selectedItems.add(newItem);
//       txtQuantity.text = newItem.quantity.toString();
//       setState(() {
//       });
//     }else{
//       item.quantity = item.quantity!+1;
//       setState(() {
//         txtQuantity.text = item.quantity.toString();
//       });
//     }
//   }
//   @override
//   Widget build(BuildContext context) {
//     // Navigator.pop(context);
//     print(widget.inventoryReception);
//     return Scaffold(
//       body: Column(
//         children: [
//           Container(
//             padding: EdgeInsets.only(right: 20, left: 20, bottom: 20, top: 25),
//             decoration: BoxDecoration(
//                 color: kPrimaryColor,
//                 borderRadius: BorderRadius.vertical(bottom: appSurfaceRadius.topLeft)),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.center,
//               children: [
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     CupertinoNavigationBarBackButton(
//                       color: kWhiteColor,
//                     ),
//                     Padding(
//                       padding: EdgeInsets.only(left: getWidth(context) / 8),
//                       child: LocaleText(
//                         "Receiving order",
//                         style: textLargeStyle.copyWith(
//                             color: kWhiteColor, fontSize:getWidth(context)<600?16: 22),
//                       ),
//                     ),
//                     IconButton(
//                       onPressed: () {
//                         // Navigator.push(
//                         //     context,
//                         //     MaterialPageRoute(
//                         //         builder: (_) => Histories(
//                         //           page: 'movement',
//                         //         )));
//                       },
//                       icon: Icon(Icons.history),
//                       color: kWhiteColor,
//                       iconSize: 35,
//                     )
//                   ],
//                 ),
//                 SizedBox(
//                   height: 15,
//                 ),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Expanded(
//                       child: CupertinoTextField(
//                         decoration: BoxDecoration(
//                           color: kWhiteColor.withValues(alpha: 0.1),
//                           borderRadius: roundedRadiusBy15,
//                           border: Border.all(width: 2, color: kWhiteColor),
//                         ),
//                         controller: txtSearch,
//                         focusNode: focusBarCode,
//                         autofocus: true,
//                         keyboardType: TextInputType.none,
//                         onSubmitted: (val) async {
//                           _barcodeScanRes = val;
//                           Map<String, dynamic>? item = await items and modifiers.firstWhere(
//                                   (element) => element["barcode"] == txtSearch.text,
//                               orElse: () => null);
//                           // itemInventory = await getItemInventory(item!["item_id"]);
//                           setState(() {});
//                           itemMatrix = matrixes.firstWhere(
//                                   (element) => element["item_id"] == item!["item_id"],
//                               orElse: () => null);
//                           addItem(
//                               InventoryReceivingLine(
//                                 name: item!["name"],
//                                 itemId: item["item_id"],
//                                 barcode: item["barcode"],
//                                 quantity: 1,
//                                 price: item["price"]
//                                     .toString(),
//                                 priceWTax: item[
//                                 "PricewithTax"] ==
//                                     null
//                                     ? "0"
//                                     : item["PricewithTax"]
//                                     .toString(),
//                                 matrixCode:
//                                 itemMatrix != null
//                                     ? itemMatrix![
//                                 "codeMatrix"]
//                                     : "",
//                                 rItemMatrixId: itemMatrix !=
//                                     null
//                                     ? itemMatrix![
//                                 "r_item_matrix_id"]
//                                     : Uuid.NAMESPACE_NIL,
//                                 matrixCodeName: itemMatrix !=
//                                     null
//                                     ? itemMatrix![
//                                 "matrix_atributes_name"]
//                                     : "",
//                                 sku:
//                                 item["upc_sku"] == null
//                                     ? ""
//                                     : item["upc_sku"],
//                                 receivingOrderId: widget.inventoryReception[
//                                 "receivingOrderId"],
//                                 orderStatusId: "0",
//                                 tax: item["tax"] == null
//                                     ? "0"
//                                     : item["tax"]
//                                     .toString(),
//                               ));
//                         },
//                         placeholder: Locales.string(context, "Enter a barcode"),
//                         style: const TextStyle(color: kBlackColor),
//                         placeholderStyle: const TextStyle(
//                           color: kGreyColor,
//                         ),
//                         padding: EdgeInsets.symmetric(
//                             horizontal: kPaddingSmall, vertical: 5),
//                       ),
//                     ),
//                     sizedBoxWidth10,
//                     Expanded(
//                       child: isLoadingBarcode
//                           ? const Center(
//                         child: CupertinoActivityIndicator(),
//                       )
//                           : CustomButton(
//                         borderColor: kWhiteColor,
//                         padding: 10,
//                         onTap: () async {
//                           if (txtSearch.text.isNotEmpty) {
//                             setState(() {
//                               isLoadingBarcode = true;
//                             });
//                             _barcodeScanRes =
//                                 txtSearch.text.toUpperCase().trim();
//                             _barcodeScanRes = txtSearch.text.trim();
//                             Map<String, dynamic>? item = await items and modifiers.firstWhere(
//                                     (element) => element["barcode"] == txtSearch.text,
//                                 orElse: () => null);
//                             // itemInventory = await getItemInventory(item!["item_id"]);
//                             if (item == null) {
//                               showErrorSnackBar(
//                                   context, "No item with this barcode");
//                               txtSearch.clear();
//                               focusBarCode.requestFocus();
//                               setState(() {
//                                 isLoadingBarcode = false;
//                               });
//                               return;
//                             }
//                             itemMatrix = matrixes.firstWhere(
//                                     (element) => element["item_id"] == item["item_id"],
//                                 orElse: () => null);
//                             addItem(
//                                 InventoryReceivingLine(
//                                   name: item["name"]??"",
//                                   itemId: item["item_id"],
//                                   barcode: item["barcode"],
//                                   quantity: 1,
//                                   price: item["price"]
//                                       .toString(),
//                                   priceWTax: item[
//                                   "pricewithTax"] ==
//                                       null
//                                       ? "0"
//                                       : item["pricewithTax"]
//                                       .toString(),
//                                   matrixCode:
//                                   itemMatrix != null
//                                       ? itemMatrix![
//                                   "codeMatrix"]
//                                       : "",
//                                   rItemMatrixId: itemMatrix !=
//                                       null
//                                       ? itemMatrix![
//                                   "r_item_matrix_id"]
//                                       : Uuid.NAMESPACE_NIL,
//                                   matrixCodeName: itemMatrix !=
//                                       null
//                                       ? itemMatrix![
//                                   "matrix_atributes_name"]
//                                       : "",
//                                   sku:
//                                   item["upc_sku"] == null
//                                       ? ""
//                                       : item["upc_sku"],
//                                   receivingOrderId: widget
//                                       .inventoryReception[
//                                   "receivingOrderId"],
//                                   orderStatusId: "0",
//                                   tax: item["tax"] == null
//                                       ? "0"
//                                       : item["tax"]
//                                       .toString(),
//                                 ));
//                             focusBarCode.requestFocus();
//                           } else {
//                             showErrorSnackBar(
//                                 context, "Please Enter a search key");
//                             focusBarCode.requestFocus();
//                           }
//                           txtSearch.text = "";
//                           setState(() {
//                             isLoadingBarcode = false;
//                           });
//                         },
//                         widget: Center(
//                           child: LocaleText(
//                             "Search",
//                             style:
//                             textNormalWhiteStyle.copyWith(fontSize: 12),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//                 SizedBox(
//                   height: 15,
//                 ),
//                 Padding(
//                   padding: EdgeInsets.symmetric(horizontal: kPaddingSmall),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Expanded(
//                           child: CustomButton(
//                               onTap:
//                               // isMobileView
//                               //     ? _scanBarcode
//                               //     :
//                                   () {
//                                 Navigator.push(
//                                     context,
//                                     MaterialPageRoute(
//                                         builder: (_) => ChooseProducts(
//                                             onSelect: (product) async {
//                                               itemMatrix =
//                                                   matrixes.firstWhere(
//                                                           (element) =>
//                                                       element[
//                                                       "item_id"] ==
//                                                           product[
//                                                           "item_id"],
//                                                       orElse: () => null);
//                                               item = product;
//                                               addItem(
//                                                   InventoryReceivingLine(
//                                                     name: item!["name"],
//                                                     itemId: item!["item_id"],
//                                                     barcode: item!["barcode"],
//                                                     quantity: 1,
//                                                     price: item!["price"]
//                                                         .toString(),
//                                                     priceWTax: item![
//                                                     "PricewithTax"] ==
//                                                         null
//                                                         ? "0"
//                                                         : item!["PricewithTax"]
//                                                         .toString(),
//                                                     matrixCode:
//                                                     itemMatrix != null
//                                                         ? itemMatrix![
//                                                     "codeMatrix"]
//                                                         : "",
//                                                     rItemMatrixId: itemMatrix !=
//                                                         null
//                                                         ? itemMatrix![
//                                                     "r_item_matrix_id"]
//                                                         : Uuid.NAMESPACE_NIL,
//                                                     matrixCodeName: itemMatrix !=
//                                                         null
//                                                         ? itemMatrix![
//                                                     "matrix_atributes_name"]
//                                                         : "",
//                                                     sku:
//                                                     item!["upc_sku"] == null
//                                                         ? ""
//                                                         : item!["upc_sku"],
//                                                     receivingOrderId: widget
//                                                         .inventoryReception[
//                                                     "receivingOrderId"],
//                                                     orderStatusId: "0",
//                                                     tax: item!["tax"] == null
//                                                         ? "0"
//                                                         : item!["tax"]
//                                                         .toString(),
//                                                   ));
//                                             })));
//                               },
//                               padding: 6,
//                               color: kBlackColor,
//                               borderRadius: 30,
//                               borderColor: kBlackColor,
//                               widget: Center(
//                                 child: Row(
//                                   mainAxisAlignment: MainAxisAlignment.center,
//                                   children: [
//                                     Icon(
//                                       isMobileView
//                                           ? Icons.barcode_reader
//                                           : Icons.add,
//                                       size: 32,
//                                       color: kWhiteColor,
//                                     ),
//                                     sizedBoxWidth10,
//                                     LocaleText(
//                                       "products",
//                                       style: textNormalWhiteStyle,
//                                     ),
//                                   ],
//                                 ),
//                               ))),
//                     ],
//                   ),
//                 )
//               ],
//             ),
//           ),
//           Expanded(
//               child: ListView(
//                 padding: EdgeInsets.all(kPaddingSmall),
//                 children: [
//                   Row(
//                     children: [
//                       Switch.adaptive(
//                           value: isBulk,
//                           onChanged: (value) {
//                             isBulk = value;
//                             setState(() {});
//                           }),
//                       LocaleText(
//                         "Bulk",
//                         style: TextStyle(color: kBlackColor, fontSize: 12),
//                       ),
//                     ],
//                   ),
//                   selectedItems.isNotEmpty
//                       ? isBulk
//                       ? Padding(
//                     padding: EdgeInsets.symmetric(vertical: 5),
//                     child: Column(
//                       children: [
//                         if (selectedItems.isNotEmpty)
//                           ListView.builder(
//                               physics: NeverScrollableScrollPhysics(),
//                               shrinkWrap: true,
//                               itemCount: selectedItems.length,
//                               itemBuilder: (context, index) {
//                                 return CustomItem(
//                                   item: selectedItems[index],
//                                   onCount:  (item) => updateItem(item),
//                                   onDelete: (){
//                                     selectedItems.remove(selectedItems[index]);
//                                     setState(() {});
//                                   },
//                                 );
//                               })
//                         else
//                           Container(),
//                       ],
//                     ),
//                   )
//                       :
//                   Padding(
//                     padding: EdgeInsets.all(kPaddingSmall),
//                     child: Column(
//                       children: [
//                         Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Expanded(
//                                 child: buildRow(
//                                     title: "Item",
//                                     description:
//                                     selectedItems.last.name??"")),
//                           ],
//                         ),
//                         sizedBox10,
//                         Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Expanded(
//                                 child: buildRow(
//                                     title: "Barcode",
//                                     description: selectedItems.last.barcode ??
//                                         "")),
//                             sizedBoxWidth5,
//
//                           ],
//                         ),
//                         sizedBox10,
//                         Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                           children: [
//                             Expanded(
//                                 child: buildRow(
//                                     title: "Matrix Code",
//                                     description:
//                                     selectedItems.last.matrixCode??"")),
//                             sizedBoxWidth5,
//                             Expanded(
//                                 child: buildRow(
//                                     title: "Matrix Name",
//                                     description:
//                                     selectedItems.last.matrixCodeName??"")),
//                           ],
//                         ),
//                         sizedBox10,
//                         Divider(),
//                         Container(
//                           padding: EdgeInsets.symmetric(
//                               horizontal: 20, vertical: kPaddingSmall),
//                           decoration: BoxDecoration(
//                             borderRadius: BorderRadius.vertical(
//                                 top: Radius.circular(30)),
//                           ),
//                           child: Column(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: [
//                               Row(
//                                 mainAxisAlignment: MainAxisAlignment.center,
//                                 children: [
//                                   Expanded(
//                                       flex: 3,
//                                       child: ReusableInput(
//                                           labelText: Locales.string(
//                                               context, "Reason"),
//                                           controller: txtReason)),
//                                 ],
//                               ),
//                               sizedBox10,
//                               Row(
//                                 children: [
//                                   Expanded(
//                                       child: CustomButton(
//                                           borderRadius: 10,
//                                           padding: 10,
//                                           onTap: () {
//                                             setState(() {
//                                               if (txtQuantity.text.isNotEmpty) {
//                                                 if (double.parse(txtQuantity.text) > 1) {
//                                                   txtQuantity.text =
//                                                       (int.parse(txtQuantity.text) - 1)
//                                                           .toString();
//                                                   selectedItems.last.quantity =
//                                                       int.parse(txtQuantity.text.trim());
//                                                 }
//                                               }
//                                             });
//                                           },
//                                           widget: Center(
//                                             child: Icon(
//                                               Icons.remove,
//                                               color: kWhiteColor,
//                                               size: 15,
//                                             ),
//                                           ))),
//                                   sizedBoxWidth(2),
//                                   Expanded(
//                                     child: SizedBox(
//                                       height: 38,
//                                       child: TextField(
//                                         textAlignVertical: TextAlignVertical.center,
//                                         textAlign: TextAlign.center,
//                                         keyboardType: TextInputType.datetime,
//                                         controller: txtQuantity,
//                                         decoration: InputDecoration(
//                                             border: OutlineInputBorder(
//                                                 borderRadius: appSurfaceRadius)),
//                                       ),
//                                     ),
//                                   ),
//                                   sizedBoxWidth(2),
//                                   Expanded(
//                                       child: CustomButton(
//                                           borderRadius: 10,
//                                           padding: 10,
//                                           onTap: () {
//                                             if (txtQuantity.text.isEmpty) {
//                                               txtQuantity.text = "1";
//                                             } else {
//                                               txtQuantity.text =
//                                                   (int.parse(txtQuantity.text) + 1)
//                                                       .toString();
//                                               selectedItems.last.quantity =
//                                                   int.parse(txtQuantity.text.trim());
//                                             }
//                                             setState(() {});
//                                           },
//                                           widget: Center(
//                                             child: Icon(
//                                               Icons.add,
//                                               color: kWhiteColor,
//                                               size: 15,
//                                             ),
//                                           ))),
//                                 ],
//                               ),
//
//                             ],
//                           ),
//                         )
//                       ],
//                     ),
//                   )
//                       : const Center(
//                     child: Text(" "),
//                   ),
//                 ],
//               )),
//         ],
//       ),
//       persistentFooterButtons: [
//         Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Expanded(
//                 child: CustomButton(
//                     onTap: () async {
//                       if (isValidate()) {
//                         var status ;
//                         if(isBulk){
//                           for(var item in selectedItems){
//                             status = await addReceivingOrderLine(
//                                 item.toMap());
//                           }
//                           if(status == 200){
//                             selectedItems.clear();
//                             setState(() {
//                             });
//                             showAlert(
//                                 context,
//                                 Locales.string(context,
//                                     "Record updated successfully"));
//                           }else{
//                             showError(context,
//                                 "Failed to add record $status");
//                           }
//                         }else{
//                           int status =  await addReceivingOrderLine(
//                               selectedItems.last.toMap());
//                           if(status == 200){
//                             selectedItems.remove(selectedItems.last);
//                             setState(() {
//                             });
//                             showAlert(
//                                 context,
//                                 Locales.string(context,
//                                     "Record updated successfully"));
//                           }else{
//                             showError(context,
//                                 "Failed to add record $status");
//                           }
//
//                         }
//                         // ignore: use_build_context_synchronously
//                         // showDialog(
//                         //   context: context,
//                         //   builder:
//                         //       (BuildContext context) {
//                         //     return AlertDialog(
//                         //       title: LocaleText(
//                         //           'Please draw your signature'),
//                         //       content: Column(
//                         //         children: <Widget>[
//                         //           Signature(
//                         //             width: MediaQuery.of(
//                         //                 context)
//                         //                 .size
//                         //                 .width /
//                         //                 1.2,
//                         //             height: MediaQuery.of(
//                         //                 context)
//                         //                 .size
//                         //                 .height /
//                         //                 1.6,
//                         //             backgroundColor:
//                         //             kGreyColor[
//                         //             200]!,
//                         //             controller:
//                         //             signatureController,
//                         //           ),
//                         //           SizedBox(
//                         //               height: 16),
//                         //         ],
//                         //       ),
//                         //       actions: [
//                         //         TextButton(
//                         //           onPressed: () {
//                         //             setState(() {
//                         //               signatureController
//                         //                   .clear();
//                         //             });
//                         //           },
//                         //           child:
//                         //           Text('Clear'),
//                         //         ),
//                         //         ElevatedButton(
//                         //           onPressed:
//                         //               () async {
//                         //             Uint8List?
//                         //             byteData =
//                         //             await signatureController
//                         //                 .toPngBytes();
//                         //             List<int>
//                         //             pngBytes =
//                         //             byteData!
//                         //                 .buffer
//                         //                 .asUint8List();
//                         //             var base64 =
//                         //             base64Encode(
//                         //                 pngBytes);
//                         //             String id =
//                         //             Uuid().v4();
//                         //
//                         //             await addSignature({
//                         //               "OrderId": id,
//                         //               // "OrderId":widget.inventoryCounting["inventory_counting_id"],
//                         //               "signature":
//                         //               base64
//                         //             });
//                         //             Navigator.pop(
//                         //                 context);
//                         //           },
//                         //           child: Text('Save'),
//                         //         ),
//                         //         TextButton(
//                         //           child:
//                         //           Text('Close'),
//                         //           onPressed: () {
//                         //             Navigator.of(
//                         //                 context)
//                         //                 .pop();
//                         //           },
//                         //         ),
//                         //       ],
//                         //     );
//                         //   },
//                         // );
//                       }
//                     },
//                     padding: 6,
//                     borderRadius: 30,
//                     widget: Center(
//                       child: LocaleText(
//                         "Save",style: textNormalWhiteStyle,
//                       ),
//                     ))),
//           ],
//         )
//       ],
//     );
//   }
//   Container buildRow({required String title, required String description}) {
//     return Container(
//       padding: paddingBy5,
//       decoration: BoxDecoration(
//           borderRadius: roundedRadiusBy15,
//           border: Border.all(width: 1, color: kGreyColor.withValues(alpha: 0.6))),
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         crossAxisAlignment: CrossAxisAlignment.center,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               LocaleText(
//                 title,
//                 style: TextStyle(
//                   fontSize: 18,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//               Text(": "),
//               sizedBox5,
//             ],
//           ),
//           Container(
//             alignment: Alignment.center,
//             width: getWidth(context) / 3,
//             child: Text(
//               description,
//               textAlign: TextAlign.center,
//               style: const TextStyle(
//                 fontSize: 16,
//                 fontWeight: FontWeight.w400,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   bool isValidate() {
//     // if (txtReason.text.isEmpty) {
//     //   showErrorSnackBar(
//     //       context, Locales.string(context, "Please enter reason"));
//     //   return false;
//     // }
//     if(selectedItems.isEmpty){
//       return false;
//     }
//     if (txtQuantity.text.isEmpty) {
//       showErrorSnackBar(
//           context, Locales.string(context, "Please enter quantity"));
//       return false;
//     }
//     return true;
//   }
// }
//
// class CustomItem extends StatefulWidget {
//   final InventoryReceivingLine item;
//   final Function onCount;
//   final Function onDelete;
//
//   const CustomItem(
//       {super.key,
//         required this.item,
//         required this.onCount,
//         required this.onDelete});
//
//   @override
//   State<CustomItem> createState() => _CustomItemState();
// }
//
// class _CustomItemState extends State<CustomItem> {
//   var txtQuantity = TextEditingController();
//   var txtReason = TextEditingController();
//
//   @override
//   void initState() {
//     // TODO: implement initState
//     super.initState();
//     // txtQuantity.text = double.parse(widget.item.quantity!)>0?
//     // double.parse(widget.item.quantity!).toStringAsFixed(2):"1";
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     txtQuantity.text = widget.item.quantity.toString();
//     return Container(
//       height: 120,
//       width: getWidth(context),
//       margin: EdgeInsets.only(bottom: 5),
//       child: Material(
//         elevation: 5,
//         shape: RoundedRectangleBorder(borderRadius: roundedRadiusBy15),
//         child: Padding(
//           padding: EdgeInsets.all(kPaddingSmall),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Expanded(
//                 child: Column(
//                   children: <Widget>[
//                     Row(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: <Widget>[
//                         LocaleText(
//                           textAlign: TextAlign.center,
//                           "Item",
//                           style: textNormalBlackStyle.copyWith(
//                             fontSize: getWidth(context) < 600 ? 10 : 12,
//                           ),
//                         ),
//                         Text(": "),
//                         sizedBox5,
//                         Expanded(
//                           child: Text(
//                             widget.item.name ?? "",
//                             style: TextStyle(
//                               fontSize: getWidth(context) < 600 ? 10 : 12,
//                               fontWeight: FontWeight.w400,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                     Row(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: <Widget>[
//                         LocaleText('Barcode',
//                             style: textNormalBlackStyle.copyWith(
//                               fontSize: getWidth(context) < 600 ? 10 : 12,
//                             ),
//                             textAlign: TextAlign.center),
//                         Text(": "),
//                         sizedBox5,
//                         Expanded(
//                           child: Text(
//                             widget.item.barcode ?? "...",
//                             style: textNormalBlackStyle.copyWith(
//                               fontSize: getWidth(context) < 600 ? 10 : 12,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                     sizedBoxHeight(2),
//                     Row(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: <Widget>[
//                         LocaleText('Matrix',
//                             style: textNormalBlackStyle.copyWith(
//                               fontSize: getWidth(context) < 600 ? 10 : 12,
//                             ),
//                             textAlign: TextAlign.center),
//                         Text(": "),
//                         sizedBox5,
//                         Expanded(
//                           child: Text(
//                             widget.item.matrixCodeName ?? "...",
//                             style: textNormalBlackStyle.copyWith(
//                               fontSize: getWidth(context) < 600 ? 10 : 12,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//               Container(
//                 margin: EdgeInsets.symmetric(horizontal: 5),
//                 height: getWidth(context) / 3,
//                 color: kBlackColor.withValues(alpha: 0.54),
//                 width: 1,
//               ),
//               Expanded(
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Row(
//                       children: [
//                         Expanded(
//                             child: CustomButton(
//                                 borderRadius: 10,
//                                 padding: 10,
//                                 onTap: () {
//                                   setState(() {
//                                     if (txtQuantity.text.isNotEmpty) {
//                                       if (double.parse(txtQuantity.text) > 1) {
//                                         txtQuantity.text =
//                                             (int.parse(txtQuantity.text) - 1)
//                                                 .toString();
//                                         widget.item.quantity =
//                                             int.parse(txtQuantity.text.trim());
//                                         widget.onCount(widget.item);
//                                       }
//                                     }
//                                   });
//                                 },
//                                 widget: Center(
//                                   child: Icon(
//                                     Icons.remove,
//                                     color: kWhiteColor,
//                                     size: 15,
//                                   ),
//                                 ))),
//                         sizedBoxWidth(2),
//                         Expanded(
//                           child: SizedBox(
//                             height: 38,
//                             child: TextField(
//                               textAlignVertical: TextAlignVertical.center,
//                               textAlign: TextAlign.center,
//                               keyboardType: TextInputType.datetime,
//                               controller: txtQuantity,
//                               decoration: InputDecoration(
//                                   border: OutlineInputBorder(
//                                       borderRadius: appSurfaceRadius)),
//                             ),
//                           ),
//                         ),
//                         sizedBoxWidth(2),
//                         Expanded(
//                             child: CustomButton(
//                                 borderRadius: 10,
//                                 padding: 10,
//                                 onTap: () {
//                                   if (txtQuantity.text.isEmpty) {
//                                     txtQuantity.text = "1";
//                                   } else {
//                                     txtQuantity.text =
//                                         (int.parse(txtQuantity.text) + 1)
//                                             .toString();
//                                     widget.item.quantity =
//                                         int.parse(txtQuantity.text.trim());
//                                     widget.onCount(widget.item);
//                                   }
//                                   setState(() {});
//                                 },
//                                 widget: Center(
//                                   child: Icon(
//                                     Icons.add,
//                                     color: kWhiteColor,
//                                     size: 15,
//                                   ),
//                                 ))),
//                       ],
//                     ),
//                     sizedBox10,
//                     Row(
//                       children: [
//                         Expanded(
//                           child: Container(
//                             height: 30,
//                             child: ReusableInput(
//                                 borderRadius: 10,
//                                 labelText: "Reason",
//                                 controller: txtReason),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
