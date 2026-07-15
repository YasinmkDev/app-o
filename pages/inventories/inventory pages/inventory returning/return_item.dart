import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_barcode_listener/flutter_barcode_listener.dart';
// import 'package:flutter_barcode_scanner/flutter_barcode_scanner.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:resturantpos/global/global_vars.dart';
import 'package:uuid/uuid.dart';
import 'package:visibility_detector/visibility_detector.dart';

import '../../../../constants.dart';
import '../../../../global/global_data.dart';
import '../../../../global/global_functions.dart';
import '../../../../services/inventory counting services/i_c_api_services.dart';
import '../../../../widgets/build_row.dart';
import '../../../../widgets/custom_button.dart';
import '../../../../widgets/reusable_input.dart';
import '../../../catalogs/choose_products.dart';
import '../../models/return_order_line.dart';
import '../history/Histories.dart';
import 'package:resturantpos/constants.dart';

List<ReturningOrderLine> returnItems = [];
class ItemReturningPage extends StatefulWidget {
  final Map inventoryReturning;
  const ItemReturningPage({
    Key? key,
    required this.inventoryReturning,
  }) : super(key: key);

  @override
  State<ItemReturningPage> createState() => _ItemReturningPageState();
}

class _ItemReturningPageState extends State<ItemReturningPage> {
  int offset = 0;
  final txtSearch = TextEditingController();
  bool isLoadingMore = false;
  bool isLoading = true;
  String _barcodeScanRes = "";
  Map? item;
  Map? itemMatrix;
  Map? itemInventory;
  var txtLotNumber = TextEditingController();
  var txtReason = TextEditingController();
  bool visible = false;
  var txtQuantity = TextEditingController();
  @override
  void initState() {
    // TODO: implement initState
    setState(() {
    });
    super.initState();
  }

  // Future<void> _scanBarcode() async {
  //   String barcodeScanRes = await FlutterBarcodeScanner.scanBarcode(
  //     "#FF0000",
  //     "Cancel",
  //     true,
  //     ScanMode.BARCODE,
  //   );
  //   if (barcodeScanRes != '-1') {
  //     setState(() {
  //       _barcodeScanRes = barcodeScanRes;
  //       item = null;
  //     });
  //     showLoadingProgress(context);
  //     item = items and modifiers.firstWhere((element)=>element["barcode"]==_barcodeScanRes,orElse:(()=>null));
  //     if (item == null) {
  //       showErrorSnackBar(context, "Invalid barcode");
  //       return;
  //     }
  //     itemInventory = await getItemInventory(item!["item_id"]);
  //     setState(() {});
  //     Navigator.pop(context);
  //     itemMatrix = await matrixes.firstWhere((element) => element['item_id'] == item!["item_id"],orElse: ()=>null);
  //     if( Provider.of<GlobalData>(context,listen:false).signedUser.isAdministrator != 1){
  //       returnItems.clear();
  //     }
  //     String newId = Uuid().v4();
  //     returnItems.add(
  //         ReturningOrderLine(
  //           id: newId,
  //           name: item!["name"],
  //           itemId: item!["item_id"],
  //           barcode: item!["barcode"],
  //           quantity: itemInventory!["quantity"].toString(),
  //           price:  item!["price"].toString(),
  //           priceWTax: item!["PricewithTax"] == null ? "0" : item!["PricewithTax"].toString(),
  //           matrixCode: itemMatrix != null ? itemMatrix!["codeMatrix"] : "",
  //           rItemMatrixId: itemMatrix != null ? itemMatrix!["r_item_matrix_id"] : Uuid.NAMESPACE_NIL,
  //           matrixCodeName: itemMatrix != null ? itemMatrix!["matrix_atributes_name"] : "",
  //           matrixBarcode: itemMatrix != null ? itemMatrix!["matrix_barcode"] : "",
  //           matrixSku: itemMatrix != null ? itemMatrix!["matrix_sku"] : "",
  //           sku:item!["upc_sku"] == null ? "":item!["upc_sku"],
  //           returningOrderId:  widget.inventoryReturning["returnOrderId"],
  //           orderStatusId: "0",
  //           tax:"0",
  //         )
  //     );
  //
  //     setState(() {});
  //
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: Column(
          children: [
            Container(
              padding: EdgeInsets.only(right: 20, left: 20, bottom: 20, top: 25),
              decoration: BoxDecoration(
                  color: kPrimaryColor,
                  borderRadius: BorderRadius.vertical(bottom: appSurfaceRadius.topLeft)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CupertinoNavigationBarBackButton(color: kWhiteColor,),
                      Padding(
                        padding:  EdgeInsets.only(left: getWidth(context)/8),
                        child: LocaleText(
                          "Return Order",
                          style: textLargeStyle.copyWith(
                              color: kWhiteColor, fontSize: 22),
                        ),
                      ),
                      IconButton(onPressed: (){
                        Navigator.push(context, MaterialPageRoute(builder: (_)=>Histories(page: 'returning',)));
                      }, icon: Icon(Icons.history),color: kWhiteColor,iconSize: 35,)
                    ],
                  ),
                  SizedBox(
                    height: 15,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      sizedBoxWidth10,
                      Expanded(
                          flex: 3,
                          child: CupertinoTextField(
                            clearButtonMode: OverlayVisibilityMode.editing,
                            padding: paddingBy10,
                            prefix: Padding(
                              padding: EdgeInsets.only(left: 8.0),
                              child: Icon(
                                Icons.search,
                                color: kGreyColor,
                              ),
                            ),
                            decoration: BoxDecoration(
                                borderRadius: roundedRadiusBy30,
                                color: kWhiteColor),
                            placeholderStyle:
                            TextStyle(fontSize: 14, color: kGreyColor),
                            placeholder:  Locales.string(context,'Scan Barcode'),
                            controller: txtSearch,
                          )),
                      sizedBoxWidth10,
                      Expanded(
                          child: CustomButton(
                              onTap: () async {
                                if (txtSearch.text.isNotEmpty) {
                                  FocusScope.of(context).unfocus();
                                  item = null;
                                  showLoadingProgress(context);
                                  _barcodeScanRes = txtSearch.text.trim();
                                  item = items.firstWhere((element)=>element["barcode"]==_barcodeScanRes,orElse:(()=>null));
                                  if (item == null) {
                                    showErrorSnackBar(context, "Invalid barcode");
                                    return;
                                  }
                                  itemInventory =
                                  await getItemInventory(item!["item_id"]);
                                  setState(() {});
                                  Navigator.pop(context);
                                  itemMatrix = matrixes.firstWhere((element) => element['item_id'] == item!["item_id"],orElse: ()=>null);
                                  // ignore: use_build_context_synchronously
                                  if( Provider.of<GlobalData>(context,listen:false).signedUser.isAdministrator != 1){
                                    returnItems.clear();
                                  }
                                  String newId = Uuid().v4();
                                  returnItems.add(
                                      ReturningOrderLine(
                                    id: newId,
                                    name: item!["name"],
                                    itemId: item!["item_id"],
                                    barcode: item!["barcode"],
                                    quantity: itemInventory!["quantity"].toString(),
                                    price:  item!["price"].toString(),
                                        priceWTax: item!["PricewithTax"] == null ? "0" : item!["PricewithTax"].toString(),
                                        matrixCode: itemMatrix != null ? itemMatrix!["codeMatrix"] : "",
                                        rItemMatrixId: itemMatrix != null ? itemMatrix!["r_item_matrix_id"] : Uuid.NAMESPACE_NIL,
                                        matrixCodeName: itemMatrix != null ? itemMatrix!["matrix_atributes_name"] : "",
                                        matrixBarcode: itemMatrix != null ? itemMatrix!["matrix_barcode"] : "",
                                        matrixSku: itemMatrix != null ? itemMatrix!["matrix_sku"] : "",
                                        sku:item!["upc_sku"] == null ? "":item!["upc_sku"],
                                    returningOrderId:  widget.inventoryReturning["returnOrderId"],
                                    orderStatusId: "0",
                                    tax: "0",
                                  )
                                  );
                                  setState(() {});
                                } else {
                                  showErrorSnackBar(
                                      context, "Please enter a barcode");
                                }
                              },
                              padding: 6,
                              color: kTransparentColor,
                              borderRadius: 30,
                              borderColor: kBlackColor,
                              widget: Center(
                                child: LocaleText(
                                  "Search",
                                  style: textNormalBlackStyle,
                                ),
                              ))),
                      sizedBoxWidth(10),
                      Expanded(
                          child: CustomButton(
                              onTap:
                              // isMobileView
                              //     ? _scanBarcode
                              //     :

                                  () {
                                Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) => ChooseProducts(
                                            onSelect: (product)async {
                                              item = product;
                                              print(item);
                                              itemInventory = await getItemInventory(item!["item_id"]);
                                              itemMatrix = matrixes.firstWhere(
                                                      (element) => element["item_id"] == item!["item_id"], orElse: () => null);
                                              String newId = Uuid().v4();
                                              returnItems.add(
                                                  ReturningOrderLine(
                                                    id: newId,
                                                    name: item!["name"],
                                                    itemId: item!["item_id"],
                                                    barcode: item!["barcode"],
                                                    quantity: itemInventory!=null?itemInventory!["quantity"].toString():"0",
                                                    price:  item!["price"].toString(),
                                                    priceWTax: item!["PricewithTax"] == null ? "0" : item!["PricewithTax"].toString(),
                                                    matrixCode: itemMatrix != null ? itemMatrix!["codeMatrix"] : "",
                                                    rItemMatrixId: itemMatrix != null ? itemMatrix!["r_item_matrix_id"] : Uuid.NAMESPACE_NIL,
                                                    matrixCodeName: itemMatrix != null ? itemMatrix!["matrix_atributes_name"] : "",
                                                    matrixBarcode: itemMatrix != null ? itemMatrix!["matrix_barcode"] : "",
                                                    matrixSku: itemMatrix != null ? itemMatrix!["matrix_sku"] : "",
                                                    sku:item!["upc_sku"] == null ? "":item!["upc_sku"],
                                                    returningOrderId:  widget.inventoryReturning["returnOrderId"],
                                                    orderStatusId: "0",
                                                    tax: "0",
                                                  )
                                              );
                                              setState(() {
                                              });
                                            })));
                              },
                              padding: 6,
                              color: kBlackColor,
                              borderRadius: 30,
                              borderColor: kBlackColor,
                              widget: Center(
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      isMobileView
                                          ? Icons.barcode_reader
                                          : Icons.add,
                                      size: 20,
                                      color: kWhiteColor,
                                    ),
                                    LocaleText(
                                      isMobileView
                                          ? "Scan a barcode"
                                          : "products",
                                      style: textNormalWhiteStyle.copyWith(
                                          fontSize: 8.w
                                      ),
                                    ),
                                  ],
                                ),
                              )))

                    ],
                  ),
                  SizedBox(
                    height: 15,
                  ),
                ],
              ),
            ),
            Expanded(
                child: ListView(
                  padding: EdgeInsets.all(kPaddingSmall),
                  children: [
                    Center(
                      // Add visiblity detector to handle barcode
                      // values only when widget is visible
                      child: VisibilityDetector(
                        onVisibilityChanged: (VisibilityInfo info) {
                          visible = info.visibleFraction > 0;
                        },
                        key: Key('visible-detector-key'),
                        child: BarcodeKeyboardListener(
                          bufferDuration: Duration(milliseconds: 200),
                          onBarcodeScanned: (barcode)async {
                            if (!visible) return;
                            print(barcode);
                            setState(() {
                              _barcodeScanRes = barcode;
                            });
                            showLoadingProgress(context);
                            item = items.firstWhere((element)=>element["barcode"]==_barcodeScanRes,orElse:(()=>null));
                            if (item == null) {
                              showErrorSnackBar(context, "Invalid barcode");
                              return;
                            }
                            itemInventory = await getItemInventory(item!["item_id"]);
                            setState(() {});
                            Navigator.pop(context);
                            itemMatrix = await matrixes.firstWhere((element) => element['item_id'] == item!["item_id"],orElse: ()=>null);
                            // ignore: use_build_context_synchronously
                            if( Provider.of<GlobalData>(context,listen:false).signedUser.isAdministrator != 1){
                              returnItems.clear();
                            }
                            String newId = Uuid().v4();
                            returnItems.add(
                                ReturningOrderLine(
                              id: newId,
                              name: item!["name"],
                              itemId: item!["item_id"],
                              barcode: item!["barcode"],
                              quantity: itemInventory!["quantity"].toString(),
                              price:  item!["price"].toString(),
                              priceWTax: item!["PricewithTax"] == null ? "0" : item!["PricewithTax"].toString(),
                              matrixCode: itemMatrix != null ? itemMatrix!["codeMatrix"] : "",
                              rItemMatrixId: itemMatrix != null ? itemMatrix!["r_item_matrix_id"] : Uuid.NAMESPACE_NIL,
                              matrixCodeName: itemMatrix != null ? itemMatrix!["matrix_atributes_name"] : "",
                              matrixBarcode: itemMatrix != null ? itemMatrix!["matrix_barcode"] : "",
                              matrixSku: itemMatrix != null ? itemMatrix!["matrix_sku"] : "",
                              sku:item!["upc_sku"] == null ? "":item!["upc_sku"],
                              returningOrderId:  widget.inventoryReturning["returnOrderId"],
                              orderStatusId: "0",
                              tax: "0",
                            )
                            );

                            setState(() {});

                          },
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: <Widget>[
                              Text(
                                _barcodeScanRes.isEmpty ? ""
                                    :  Locales.string(context,'BARCODE')+":" '$_barcodeScanRes',
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    returnItems.isNotEmpty ?
                    Provider.of<GlobalData>(context,listen:false).signedUser.isAdministrator!?
                    Padding(
                      padding: EdgeInsets.all(kPaddingSmall),
                      child: Column(
                        children: [
                          if (returnItems.isNotEmpty) ListView.builder(
                              physics: NeverScrollableScrollPhysics(),
                              shrinkWrap: true,
                              itemCount: returnItems.length,
                              itemBuilder: (context,index){
                                return CustomItem(inventoryReturningItem: returnItems[index],itemInventory:itemInventory!);
                              }) else Container(),
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 20, vertical: kPaddingSmall),
                            decoration: BoxDecoration(
                              borderRadius:
                              BorderRadius.vertical(top: Radius.circular(30)),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                sizedBox10,
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Expanded(
                                        flex: 3,
                                        child: ReusableInput(
                                            labelText:  Locales.string(context,"Reason"),
                                            controller: txtReason)),
                                    sizedBoxWidth10,
                                    Expanded(
                                        flex:2,
                                        child: ReusableInput(
                                            labelText: Locales.string(context, "Lot Number"),
                                            controller: txtLotNumber)),
                                  ],
                                ),
                                sizedBox20,
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Expanded(
                                        child: CustomButton(
                                            onTap: () async {
                                              if (isValidate()) {
                                                // for(var item in returnItems){
                                                //   showLoadingProgress(context);
                                                //   FocusScope.of(context).unfocus();
                                                //   item.reason = txtReason.text;
                                                //   item.lotNO = txtLotNumber.text.trim();
                                                //   await addReturningOrderLine(
                                                //       item.toMap(),
                                                //       widget.inventoryReturning["returnOrderId"]).whenComplete(() {
                                                //     // DataServices services = DataServices();
                                                //     // services.addHistory(ItemHistory(
                                                //     //   itemId:  item.itemId,
                                                //     //   name:  item.name,
                                                //     //   barcode:  item.barcode,
                                                //     //   page:  "returning",
                                                //     //   price:  item.price,
                                                //     //   inventoryLines: item.id,
                                                //     //   quantity:  item.quantity,
                                                //     // ));
                                                //   });
                                                //   Navigator.pop(context);
                                                //   showAlert(context,
                                                //       Locales.string(context,"Record added successfully"));
                                                // }

                                              }
                                            },
                                            padding: 6,
                                              borderRadius: 30,
                                            widget: Center(
                                              child: LocaleText(
                                                "Save",
                                                style: textNormalWhiteStyle,
                                              ),
                                            ))),
                                  ],
                                )
                              ],
                            ),
                          )

                        ],
                      ),
                    )
                        :  Padding(
                      padding: EdgeInsets.all(20.0),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child:  BuildRow(title: "Item", description: returnItems[0].name!)),
                              sizedBoxWidth5,
                              Expanded(child: BuildRow(title: "Quantity", description: returnItems[0].quantity ??"")),
                            ],
                          ),
                          sizedBox10,
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: BuildRow(title: "Matrix Code", description: returnItems[0].matrixCode ??"")),
                              sizedBoxWidth5,
                              Expanded(child: BuildRow(title: "Matrix Name", description: returnItems[0].matrixCodeName ??"")),
                            ],
                          ),
                          sizedBox10,
                          Divider(
                            color: kBlackColor,
                          ),
                          sizedBox10,
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 20, vertical: kPaddingSmall),
                            decoration: BoxDecoration(
                              borderRadius:
                              BorderRadius.vertical(top: Radius.circular(30)),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Expanded(
                                        flex: 3,
                                        child: ReusableInput(
                                            labelText: Locales.string(context, "Reason"),
                                            controller: txtReason)),
                                  ],
                                ),
                                sizedBox10,
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Expanded(
                                        child: ReusableInput(
                                            labelText:  Locales.string(context,"Enter Quantity"),
                                            keyboardType: TextInputType.number,
                                            controller: txtQuantity)),
                                    sizedBoxWidth10,
                                    Expanded(
                                        flex:2,
                                        child: ReusableInput(
                                            labelText: Locales.string(context, "Lot Number"),
                                            controller: txtLotNumber)),
                                  ],
                                ),
                                sizedBox100,
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Expanded(
                                        child: CustomButton(
                                            onTap: () async {
                                              if (isValidate()) {
                                                showLoadingProgress(context);
                                                FocusScope.of(context).unfocus();
                                                returnItems[0].reason = txtReason.text;
                                                returnItems[0].quantity = txtQuantity.text;
                                                returnItems[0].lotNO = txtLotNumber.text.trim();
                                                // await addReturningOrderLine(returnItems[0].toMap(),widget.inventoryReturning["returnOrderId"]).whenComplete(() {
                                                  // DataServices services = DataServices();
                                                  // services.addHistory(ItemHistory(
                                                  //   itemId:  item!["item_id"],
                                                  //   name:  item!["name"],
                                                  //   barcode:  item!["barcode"],
                                                  //   page:  "receiving",
                                                  //   price:  item!["price"].toString(),
                                                  //   quantity:  itemInventory!["quantity"].toString(),
                                                  // ));
                                                // });
                                                Navigator.pop(context);
                                                showAlert(context,
                                                    Locales.string(context,"Record added successfully"));
                                              }
                                            },
                                            padding: 6,
                                            borderRadius: 30,
                                            widget: Center(
                                              child: LocaleText(
                                                "Save",
                                                style: textNormalWhiteStyle,
                                              ),
                                            ))),
                                  ],
                                )
                              ],
                            ),
                          )
                        ],
                      ),
                    )
                        : const Center(
                      child: Text(" "),
                    ),
                  ],
                )),
          ],
        ));
  }


  bool isValidate() {
    if(txtReason.text.isEmpty){
    showErrorSnackBar(context, "Please enter reason");
    return false;
  }

    if(txtLotNumber.text.isEmpty){
      showErrorSnackBar(context, "Please enter a lot number");
      return false;
    }

    return true;
  }

}

class CustomItem extends StatefulWidget {
  final ReturningOrderLine inventoryReturningItem;
  final Map itemInventory;
  const CustomItem({Key? key, required this.inventoryReturningItem, required this.itemInventory, }) : super(key: key);

  @override
  State<CustomItem> createState() => _CustomItemState();
}

class _CustomItemState extends State<CustomItem> {
  var txtQuantity = TextEditingController();
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }
  @override
  void dispose() {
    // TODO: implement dispose
    returnItems.clear();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 150,
      margin: EdgeInsets.only(bottom: 5),
      child: Material(
        elevation: 5,
        shape: RoundedRectangleBorder(borderRadius: roundedRadiusBy15),
        child: Container(
          padding: paddingBy10,
          decoration: BoxDecoration(
              borderRadius: roundedRadiusBy15
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      LocaleText(
                        "Item",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),Text(":"),
                      sizedBox5,
                      Text(
                        widget.inventoryReturningItem.name!,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      LocaleText(
                        'Quantity',
                        style: textLargeStyle.copyWith(
                            color: kTextColor, fontSize: 14),
                      ),Text(":"),
                      sizedBox5,
                      widget.itemInventory.isNotEmpty
                          ? Text(
                        (widget.itemInventory["quantity"])
                            .toStringAsFixed(2),
                        style: textLargeStyle.copyWith(
                            fontWeight: FontWeight.w400,
                            color: kTextColor,
                            fontSize: 16),
                      )
                          : const Center(
                        child: Text("..."),
                      ),
                    ],
                  ),
                  sizedBox5,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      LocaleText(
                        'Price',
                        style: textLargeStyle.copyWith(
                            color: kTextColor, fontSize: 14),
                      ),Text(":"),
                      sizedBox5,
                      widget.inventoryReturningItem.price !=
                          null
                          ? Text(
                        double.parse(widget.inventoryReturningItem.price!)
                            .toStringAsFixed(2),
                        style: textLargeStyle.copyWith(
                            color: kTextColor,
                            fontSize: 16),
                      )
                          : Container(),
                    ],
                  ),
                  Row(
                    children: <Widget>[
                      LocaleText(
                        'Matrix',
                        style: textLargeStyle.copyWith(
                            color: kTextColor, fontSize: 14),
                      ),Text(":"),
                      sizedBox5,
                      widget.inventoryReturningItem.matrixCodeName != null
                          ? Text(
                        widget. inventoryReturningItem.matrixCodeName!,
                        style: textLargeStyle.copyWith(
                            color: kTextColor,
                            fontSize: 16),
                      )
                          : const Center(
                        child: Text("..."),
                      ),
                    ],
                  ),
                  sizedBox5,
                  Row(
                    children: <Widget>[
                      LocaleText(
                        'Barcode',
                        style: textLargeStyle.copyWith(
                            color: kTextColor, fontSize: 14),
                      ),Text(": "),
                      sizedBox5,
                      widget.inventoryReturningItem.matrixCodeName != null
                          ? Text(
                        widget. inventoryReturningItem.barcode!,
                        style: textLargeStyle.copyWith(
                            color: kTextColor,
                            fontSize: 16),
                      )
                          : const Center(
                        child: Text("..."),
                      ),
                    ],
                  ),


                ],
              ),
              Container(
                margin: EdgeInsets.symmetric(horizontal: 5),
                height: getWidth(context)/3,
                color: kBlackColor.withValues(alpha: 0.54),
                width: 1,
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: getWidth(context)/3,
                    child: ReusableInput(
                        labelText:  Locales.string(context,"Enter Quantity"),
                        keyboardType: TextInputType.number,
                        controller: txtQuantity),
                  ),
                  sizedBox10,
                  Container(
                    width: getWidth(context)/3,
                    child: Row(
                      children: [
                        Flexible(child: CustomButton(
                            padding: 10,
                            onTap: (){
                              setState(() {
                                if( txtQuantity.text.isNotEmpty ) {
                                  if (double.parse(txtQuantity.text) > 0) {
                                    txtQuantity.text =
                                        (double.parse(txtQuantity.text) - 1)
                                            .toString();
                                    widget.inventoryReturningItem.quantity = txtQuantity.text.trim();
                                    print("you are here");
                                    returnItems[returnItems.indexOf(widget.inventoryReturningItem)] = widget.inventoryReturningItem;
                                  }
                                }
                              });
                            }, widget: Center(child: Icon(Icons.remove,color: kWhiteColor,),))) ,
                        sizedBoxWidth10,
                        Flexible(child: CustomButton(
                            padding: 10,
                            onTap: (){
                              setState(() {
                                if(txtQuantity.text.isEmpty){
                                  txtQuantity.text = "1";
                                }else {
                                  txtQuantity.text =
                                      (double.parse(txtQuantity.text) + 1).toString();
                                  widget.inventoryReturningItem.quantity = txtQuantity.text.trim();
                                  returnItems[returnItems.indexOf(widget.inventoryReturningItem)] = widget.inventoryReturningItem;
                                }
                              });
                            }, widget: Center(child: Icon(Icons.add,color: kWhiteColor,),))),
                      ],
                    ),
                  ),

                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
