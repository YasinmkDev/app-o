import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';

import '../../../../constants.dart';
import '../../../../global/global_functions.dart';
import '../../../../global/global_vars.dart';
import '../../../../services/inventory counting services/i_c_api_services.dart';
import 'package:resturantpos/constants.dart';

class ICProductInfoScreen extends StatefulWidget {
   ICProductInfoScreen({super.key, required this.item});
  final Map item;

  @override
  _ICProductInfoScreenState createState() => _ICProductInfoScreenState();
}

class _ICProductInfoScreenState extends State<ICProductInfoScreen> {
   late Timer timer;
  String ? category ;


  Map ? itemBalance ;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getTimerInterval();
  }
  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    timer.cancel();
  }
  Future fetchItemInventory ()async{
    try {
      category = await getItemCategory(widget.item["menu_category_id"]);
      setState(() {});
      itemBalance = await getInventoryBalance(widget.item["item_id"],
          selectedInventory?["inventoryListId"] ??
              "00000000-0000-0000-0000-000000000000",
          "00000000-0000-0000-0000-000000000000", branchId);
      setState(() {
      });
    }catch(error){
      print(error);
    }
  }
  void getTimerInterval()async{
    Map ? adValue = getLocalAdministrationByName(productInfoIntervalSecondsKey);
    await fetchItemInventory();
    print(adValue);
    print("********* is the interval");
  // timer =  Timer.periodic(Duration(seconds: int.parse(adValue?["administrationValue"]??"20")), (timer) {
  //   if(mounted) {
  //   }
  // });
    }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:AppBar(
        title: const LocaleText("Item info"),
        centerTitle: true,
        elevation: 0,
        actions: [
          // Padding(
          //       padding: EdgeInsets.only(right: 20.0,bottom: 10,top: 10),
          //   child: GestureDetector(
          //     onTap: (){
          //       Navigator.push(context, CupertinoPageRoute(builder: (_)=>
          //           CountingHistories(item: widget.item,category: category,)));
          //     },
          //     child: Container(
          //       width: 70,
          //         padding: EdgeInsets.symmetric(horizontal: 5.0,vertical: 2),
          //         decoration: BoxDecoration(
          //           border: Border.all(width: 2,color: kBlackColor ),
          //           borderRadius: BorderRadius.circular( 15),
          //         ),
          //         child: Center(child: Text("History",style: textNormalBlackStyle.copyWith(fontSize: 13),))),
          //   ),
          // )
        ],
      ),
      body:getWidth(context)>800?Padding(
        padding: EdgeInsets.all(kPaddingSmall),
        child: Column(
          children: [
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Material(
                    shape: RoundedRectangleBorder(borderRadius: roundedRadiusBy10),
                    elevation: 10,
                    child: Container(
                        height: MediaQuery.of(context).size.width / 3,
                        width: MediaQuery.of(context).size.width / 2 - 100,
                        decoration: BoxDecoration(
                          borderRadius: roundedRadiusBy10,
                        ),
                        child:ClipRRect(
                            borderRadius: roundedRadiusBy10,
                            child:widget.item["item_image"]!=null
                                ? Image.memory(base64Decode(widget.item["item_image"]!),width: 100,fit: BoxFit.cover,)
                                : Center(child: Container(width:100,child: const Icon(Icons.error,color: kPrimaryColor,)),)
                        )
                    ),
                  ),
                  sizedBoxWidth20,
                  Expanded(
                    child: ListView(
                      children: [
                        Column(
                          children: [
                            sizedBox20,
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  widget.item["name"]??"",
                                  textAlign: TextAlign.center,
                                  style: textLargeStyle.copyWith(color: kBlackColor,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                            const Divider(color: kBlackColor,),
                            Row(
                              children: [
                                LocaleText(
                                  'price',
                                  style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.87), fontSize: 16),
                                ),
                                Text(": "),
                                Text(
                                  (widget.item["price"]).toStringAsFixed(2),
                                  style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.54), fontSize: 16),
                                ),
                              ],
                            ),
                            const Divider(color: kBlackColor,),
                            Row(
                              children: [
                                LocaleText(
                                  'price with tax',
                                  style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.87), fontSize: 16),
                                ),
                                Text(": "),
                                Text(
                                  doFormat(widget.item["pricewithTax"]??0.0),
                                  style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.54), fontSize: 16),
                                ),
                              ],
                            ),

                            const Divider(color: kBlackColor,),
                            Row(
                              children: [
                                Text(
                                  'sku: ',
                                  style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.87), fontSize: 16),
                                ),
                                Text(
                                  widget.item["upc_sku"] ?? "...",
                                  style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.54), fontSize: 16),
                                ),
                              ],
                            ),

                            const Divider(color: kBlackColor,),

                            Row(
                              children: [
                                Text(
                                  'plu: ',
                                  style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.87), fontSize: 16),
                                ),
                                Text(
                                  widget.item["plu"] ?? "",
                                  style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.54), fontSize: 16),
                                ),
                              ],
                            ),
                            const Divider(color: kBlackColor,),
                            Row(
                              children: [
                                Text(
                                  'Tax: ',
                                  style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.87), fontSize: 16),
                                ),
                                Text(
                                  (widget.item["tax"]).toString(),
                                  style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.54), fontSize: 16),
                                ),
                              ],
                            ),                            const Divider(color: kBlackColor,),

                            Row(
                              children: [
                                Text(
                                  'Created on: ',
                                  style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.87), fontSize: 16),
                                ),
                                Text(
                                  widget.item["created_on"] ?? "",
                                  style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.54), fontSize: 16),
                                ),
                              ],
                            ),
                            const Divider(color: kBlackColor,),
                            Row(
                              children: [
                                Text(
                                  'Updated on: ',
                                  style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.87), fontSize: 16),
                                ),
                                Text(
                                  widget.item["updated_on"] ?? "",
                                  style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.54), fontSize: 16),
                                ),
                              ],
                            ),
                            const Divider(color: kBlackColor,),
                            Row(
                              children: [
                                Text(
                                  'Quantity in the box: ',
                                  style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.87), fontSize: 16),
                                ),
                                Text(
                                  "0",
                                  style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.54), fontSize: 16),
                                ),
                              ],
                            ),
                            const Divider(color: kBlackColor,),
                            Row(
                              children: [
                                Text(
                                  'Price per unit: ',
                                  style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.87), fontSize: 16),
                                ),
                                Text(
                                  "0.0",
                                  style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.54), fontSize: 16),
                                ),
                              ],
                            ),                            const Divider(color: kBlackColor,),

                            Row(
                              children: [
                                Text(
                                  'Quantity on hand: ',
                                  style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.87), fontSize: 16),
                                ),
                                Text(
                                  "0.0",
                                  style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.54), fontSize: 16),
                                ),
                              ],
                            ),
                            const Divider(color: kBlackColor,),
                            Row(
                              children: [
                                Text(
                                  'Quantity in movement: ',
                                  style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.87), fontSize: 16),
                                ),
                                Text(
                                  "0.0",
                                  style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.54), fontSize: 16),
                                ),
                              ],
                            ),                            const Divider(color: kBlackColor,),

                            Row(
                              children: [
                                Text(
                                  'Quantity in purchase: ',
                                  style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.87), fontSize: 16),
                                ),
                                Text(
                                  "0.0",
                                  style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.54), fontSize: 16),
                                ),
                              ],
                            ),

                            const Divider(color: kBlackColor,),

                            Row(
                              children: [
                                LocaleText(
                                  'barcode',
                                  style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.87), fontSize: 16),
                                ),
                                Text(": "),
                                Text(
                                  widget.item["barcode"] ?? "Empty",
                                  style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.54), fontSize: 16),
                                ),
                              ],
                            ),
                            const Divider(color: kBlackColor,),

                            Row(
                              children: [
                                LocaleText(
                                  'category',
                                  style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.87), fontSize: 16),
                                ),
                                Text(": "),
                                Text(
                                  category ?? "...",
                                  style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.54), fontSize: 16),
                                ),
                              ],
                            ),
                            const Divider(color: kBlackColor,),

                            Row(
                              children: [
                                (showInventoryQuantity?["administrationValue"]=="true")?
                                LocaleText(
                                  'quantity',
                                  style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.87), fontSize: 16),
                                ):Text(""),
                              ],
                            ),
                            const Divider(
                              color: kBlackColor,
                            ),
                            Row(
                              children: [
                                LocaleText(
                                  'balance',
                                  style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.87), fontSize: 16),
                                ),Text(": "),
                                 itemBalance!=null
                                    ? Text(
                                  doFormat(itemBalance!["balance"]),
                                  style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.54), fontSize: 16),
                                )
                                    : const Center(
                                  child: Text(""),
                                ),
                              ],
                            ),
                            const Divider(color: kBlackColor,),



                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ):  ListView(
        padding: EdgeInsets.symmetric(horizontal: 20,vertical: 30),
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(
                height: 20,
              ),
              Material(
                shape: RoundedRectangleBorder(borderRadius: roundedRadiusBy10),
                elevation: 10,
                child: Container(
                  height: MediaQuery.of(context).size.width / 2,
                  width: MediaQuery.of(context).size.width / 2 + 100,
                  decoration: BoxDecoration(
                    borderRadius: roundedRadiusBy10,
                  ),
                  child:ClipRRect(
                    borderRadius: roundedRadiusBy10,
                    child:widget.item["item_image"]!=null
               ? Image.memory(base64Decode(widget.item["item_image"]),width: 100,fit: BoxFit.cover,)
                : Center(child: Container(width:100,child: const Icon(Icons.error,color: kPrimaryColor,)),)
                  )
                ),
              ),
              const SizedBox(
                height: 20,
              ),
              sizedBoxWidth10,
              Container(
                width: getWidth(context)/1.3,
                child: Text(
                  widget.item["name"],
                  textAlign: TextAlign.center,
                  style: textLargeStyle.copyWith(color: kBlackColor,
                      fontSize: 18,

                      fontWeight: FontWeight.w600),
                ),
              ),
              sizedBox20,
              Row(
                children: [
                  LocaleText(
                    'price',
                    style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.87), fontSize: 16),
                  ),
                  Text(": "),
                  Text(
                    (widget.item["price"]).toStringAsFixed(2),
                    style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.54), fontSize: 16),
                  ),
                ],
              ),
              const Divider(
                color: kBlackColor,
              ),
              sizedBox10,
              Row(
                children: [
                  LocaleText(
                    'price with tax',
                    style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.87), fontSize: 16),
                  ),
                  Text(": "),
                  Text(
                    doFormat(widget.item["pricewithTax"]??0.0),
                    style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.54), fontSize: 16),
                  ),
                ],
              ),
              const Divider(
                color: kBlackColor,
              ),
              sizedBox10,
              Row(
                children: [
                  Text(
                    'sku: ',
                    style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.87), fontSize: 16),
                  ),
                  Text(
                     widget.item["upc_sku"] ?? "...",
                    style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.54), fontSize: 16),
                  ),
                ],
              ),
              const Divider(color: kBlackColor,),

              Row(
                children: [
                  Text(
                    'plu: ',
                    style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.87), fontSize: 16),
                  ),
                  Text(
                    widget.item["plu"] ?? "",
                    style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.54), fontSize: 16),
                  ),
                ],
              ),
              const Divider(color: kBlackColor,),
              Row(
                children: [
                  Text(
                    'Tax: ',
                    style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.87), fontSize: 16),
                  ),
                  Text(
                    doFormat(widget.item["tax"]??0.0),
                    style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.54), fontSize: 16),
                  ),
                ],
              ),                            const Divider(color: kBlackColor,),

              Row(
                children: [
                  Text(
                    'Created on: ',
                    style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.87), fontSize: 16),
                  ),
                  Text(
                    widget.item["created_on"] ?? "",
                    style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.54), fontSize: 16),
                  ),
                ],
              ),
              const Divider(color: kBlackColor,),
              Row(
                children: [
                  Text(
                    'Updated on: ',
                    style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.87), fontSize: 16),
                  ),
                  Text(
                    widget.item["updated_on"] ?? "",
                    style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.54), fontSize: 16),
                  ),
                ],
              ),
              const Divider(color: kBlackColor,),
              Row(
                children: [
                  Text(
                    'Quantity in the box: ',
                    style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.87), fontSize: 16),
                  ),
                  Text(
                    "0",
                    style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.54), fontSize: 16),
                  ),
                ],
              ),
              const Divider(color: kBlackColor,),
              Row(
                children: [
                  Text(
                    'Price per unit: ',
                    style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.87), fontSize: 16),
                  ),
                  Text(
                    "0.0",
                    style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.54), fontSize: 16),
                  ),
                ],
              ),                            const Divider(color: kBlackColor,),

              Row(
                children: [
                  Text(
                    'Quantity on hand: ',
                    style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.87), fontSize: 16),
                  ),
                  Text(
                    "0.0",
                    style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.54), fontSize: 16),
                  ),
                ],
              ),                            const Divider(color: kBlackColor,),

              Row(
                children: [
                  Text(
                    'Quantity in movement: ',
                    style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.87), fontSize: 16),
                  ),
                  Text(
                    "0.0",
                    style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.54), fontSize: 16),
                  ),
                ],
              ),                            const Divider(color: kBlackColor,),

              Row(
                children: [
                  Text(
                    'Quantity in purchase: ',
                    style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.87), fontSize: 16),
                  ),
                  Text(
                    "0.0",
                    style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.54), fontSize: 16),
                  ),
                ],
              ),

              const Divider(color: kBlackColor,),

              sizedBox10,
              Row(
                children: [
                  LocaleText(
                    'barcode',
                    style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.87), fontSize: 16),
                  ),
                  Text(": "),
                  Text(
                   widget.item["barcode"] ?? "Empty",
                    style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.54), fontSize: 16),
                  ),
                ],
              ),
              const Divider(
                color: kBlackColor,
              ),
              sizedBox10,
              Row(
                children: [
                  LocaleText(
                    'category',
                    style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.87), fontSize: 16),
                  ),
                  Text(": "),
                  Text(
                   category ?? "...",
                    style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.54), fontSize: 16),
                  ),
                ],
              ),
              const Divider(
                color: kBlackColor,
              ),
              sizedBox10,
              Row(
                children: [
                  (showInventoryQuantity!["administrationValue"]=="true")?    LocaleText(
                    'quantity',
                    style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.87), fontSize: 16),
                  ):Text(""),
                ],
              ),
              const Divider(
                color: kBlackColor,
              ),
              Row(
                children: [
                  LocaleText(
                    'balance',
                    style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.87), fontSize: 16),
                  ),
                  Text(": "),
                  itemBalance!=null
                      ? Text(
                    doFormat(itemBalance!["balance"]),
                    style: textLargeStyle.copyWith(color: kBlackColor.withValues(alpha: 0.54), fontSize: 16),
                  )
                      : const Center(
                    child: Text(""),
                  ),
                ],
              ),
              const Divider(color: kBlackColor,),
              sizedBox10,
            ],
          )
        ],
      ),
    );
  }
}
