
import 'package:expandable/expandable.dart';
import 'package:resturantpos/constants.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:resturantpos/utils.dart';

import '../../constants.dart';
import '../../global/global_functions.dart';
import '../../global/global_vars.dart';
import '../../models/order_line.dart';
import '../../services/api_services.dart';

class TableOrderLinesPage extends StatefulWidget {
  final Map position;
  const TableOrderLinesPage({
    Key? key, required this.position,
  }) : super(key: key);

  @override
  State<TableOrderLinesPage> createState() => _TableOrderLinesPageState();
}

class _TableOrderLinesPageState extends State<TableOrderLinesPage> {
  int offset = 0;
  List<OrderLine> orderLines = [];
  List modifiers = [];
  final scrollController = ScrollController();
  bool isLoading = true;

  String errorText = "";
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    print(widget.position["positionId"] ?? widget.position["position_id"]);
    fetchOrderLines();
  }

  Future<void> fetchOrderLines() async {
    Map ? lastOrder  =await getLastOrderOfPosition(widget.position["positionEntry"]?["position_entry_id"]??nullId, 0, context).catchError((err){
      errorText  = err.message;
      setState(() {
        isLoading = false;
      });
      return null;
    });
    print(lastOrder);
    if(lastOrder != null && lastOrder["lines"] != null) {
      final seenLineIds = <String>{};
      for (var raw in lastOrder['lines'] as List) {
        final orderLine = raw as Map<dynamic, dynamic>;
        if (isApiModifierOrChildOrderLineRow(orderLine)) {
          modifiers.add(orderLine);
          continue;
        }
        final rowId = apiOrderLineRowId(orderLine);
        if (rowId != null && seenLineIds.contains(rowId)) {
          continue;
        }
        if (rowId != null) seenLineIds.add(rowId);

        Map ? matrix = matrixes.firstWhere((element)=> element["r_item_matrix_id"]== orderLine["r_item_matrix_id"] ,orElse: ()=>null);
        OrderLine newOrderLine = OrderLine.fromMap(Map<String, dynamic>.from(orderLine));
        newOrderLine.matrix = matrix;
        orderLines.add(newOrderLine);
      }
        for(var orderLine in orderLines) {
          for (var modifier in modifiers) {
            // print(orderLine.orderLineId);
            if (
            modifier["parent_order_line_id"] !=
                nullId &&
                orderLine.orderLineId == modifier["parent_order_line_id"]) {
              orderLine.modifiers.add(modifier);
            }
          }
        }
        // if (orderLine.matrix!=null) {
        //   await addItemMatrix(orderLine.matrix!["r_item_matrix_id"], orderLine.orderLineId, context)
        //       .catchError((error) {
        //     print(error);
        //     showError(error.toString(), context);
        //   });
        // }
      setState(() {});
    }

    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context)  {
    // Navigator.pop(context);
    return Scaffold(
        body: Column(
          children: [
            Container(
              padding: EdgeInsets.only(right: 20,left: 20,bottom: 10,top: 30),
              height: 100,
              decoration: BoxDecoration(
                  color: kPrimaryColor,
                  borderRadius: BorderRadius.vertical(bottom: appSurfaceRadius.topLeft)
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                          onPressed: (){Navigator.pop(context);}, icon: const Icon(Icons.arrow_back_ios_rounded,color: kWhiteColor,)),
                      Padding(
                        padding: EdgeInsets.only(right: 8.0),
                        child: LocaleText("Table Products",style: textLargeStyle.copyWith(color: kWhiteColor,fontSize: 22),),
                      ),
                      LocaleText("",style: textLargeStyle.copyWith(color: kTextColor,fontSize: 22),),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: SizedBox(
                  width: getWidth(context),
                  child: orderLines.isNotEmpty
                      ?
                  ListView.builder(
                      controller: scrollController,
                      padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 20),
                      shrinkWrap: true,
                      itemCount:orderLines.length,
                      itemBuilder: (context, index) {
                          return  Card(
                            margin: EdgeInsets.only(bottom: 10),
                            shape: RoundedRectangleBorder(
                                borderRadius: appSurfaceRadius),
                            elevation: 5,
                            child: ExpandablePanel(
                              key: GlobalKey(),
                              collapsed: Container(),
                              header: Center(
                                  child: Row(
                                    mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                        children: [
                                          Padding(
                                            padding: EdgeInsets.all(kPaddingSmall),
                                            child: Container(
                                              width: 60,
                                              height: 60,
                                              decoration: BoxDecoration(
                                                  borderRadius:
                                                  appSurfaceRadius,
                                                  border: Border.all(
                                                      color: kPrimaryColor,
                                                      width: 4)),
                                              child: Center(
                                                  child: Padding(
                                                    padding:
                                                    EdgeInsets.all(kPaddingSmall),
                                                    child: Text(
                                                      (index + 1).toString(),
                                                      style: textNormalBlackStyle
                                                          .copyWith(
                                                          color: kPrimaryColor,
                                                          fontWeight:
                                                          FontWeight.w900,
                                                          fontSize: 18),
                                                    ),
                                                  )),
                                            ),
                                          ),
                                          const SizedBox(
                                            width: 10,
                                          ),
                                          Column(
                                            mainAxisAlignment:
                                            MainAxisAlignment.start,
                                            crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  LocaleText(
                                                    "Name",
                                                    style:
                                                    textLargeStyle.copyWith(
                                                        color: kTextColor,
                                                        fontWeight:
                                                        FontWeight.w400,
                                                        fontSize: 14),
                                                  ),
                                                  const Text(":"),
                                                  sizedBoxWidth10,
                                                  Text(
                                                    orderLines[index].name
                                                        .toString(),
                                                    style:
                                                    textLargeStyle.copyWith(
                                                        color: kTextColor,
                                                        fontWeight:
                                                        FontWeight.w600,
                                                        fontSize: 18),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(
                                                height: 5,
                                              ),
                                              Row(
                                                children: [
                                                  LocaleText(
                                                    "Quantity",
                                                    style:
                                                    textLargeStyle.copyWith(
                                                        color:kTextColor,
                                                        fontWeight:
                                                        FontWeight.w400,
                                                        fontSize: 14),
                                                  ),
                                                  const Text(":"),
                                                  sizedBoxWidth10,
                                                 Text(
                                                    (orderLines[
                                                    index].quantity.toString()),
                                                     style: textLargeStyle
                                                        .copyWith(
                                                        color: Colors
                                                            .grey[700],
                                                        fontWeight:
                                                        FontWeight
                                                            .w500,
                                                        overflow:
                                                        TextOverflow
                                                            .ellipsis,
                                                        fontSize: 14),
                                                  )
                                                ],
                                              ),
                                              Row(
                                                children: [
                                                  LocaleText(
                                                    "Price",
                                                    style:
                                                    textLargeStyle.copyWith(
                                                        color:kTextColor,
                                                        fontWeight:
                                                        FontWeight.w400,
                                                        fontSize: 14),
                                                  ),
                                                  const Text(":"),
                                                  sizedBoxWidth10,
                                                 Text(
                                                   Utils.formatPrice(orderLines[index].price??0),
                                                   style: textLargeStyle
                                                        .copyWith(
                                                        color: Colors
                                                            .grey[700],
                                                        fontWeight:
                                                        FontWeight
                                                            .w500,
                                                        overflow:
                                                        TextOverflow
                                                            .ellipsis,
                                                        fontSize: 14),
                                                  )
                                                ],
                                              ),
                                              Row(
                                                children: [
                                                  LocaleText(
                                                    "Total",
                                                    style:
                                                    textLargeStyle.copyWith(
                                                        color:kTextColor,
                                                        fontWeight:
                                                        FontWeight.w400,
                                                        fontSize: 14),
                                                  ),
                                                  const Text(":"),
                                                  sizedBoxWidth10,
                                                 Text(
                                                   Utils.formatPrice(orderLines[index].total??0),
                                                     style: textLargeStyle
                                                        .copyWith(
                                                        color: Colors
                                                            .grey[700],
                                                        fontWeight:
                                                        FontWeight
                                                            .w500,
                                                        overflow:
                                                        TextOverflow
                                                            .ellipsis,
                                                        fontSize: 14),
                                                  )
                                                ],
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ],
                                  )),
                              expanded: Column(
                                children:
                                orderLines[index].modifiers.isNotEmpty?
                                 (orderLines[index].modifiers).map((line) {
                                     return Padding(
                                         padding: EdgeInsets.all(kPaddingSmall),
                                         child: Row(
                                           mainAxisAlignment:
                                           MainAxisAlignment.spaceBetween,
                                           children: [
                                             Row(
                                               crossAxisAlignment:
                                               CrossAxisAlignment.center,
                                               children: [
                                                 const SizedBox(
                                                   width: 10,
                                                 ),
                                                 Column(
                                                   mainAxisAlignment:
                                                   MainAxisAlignment.start,
                                                   crossAxisAlignment:
                                                   CrossAxisAlignment.start,
                                                   children: [
                                                     Row(
                                                       children: [
                                                         Text(
                                                           line["product_name"]
                                                               .toString(),
                                                           style: textLargeStyle
                                                               .copyWith(
                                                               color:kTextColor,
                                                               fontWeight:
                                                               FontWeight
                                                                   .w600,
                                                               fontSize: 16),
                                                         ),

                                                       ],
                                                     ),
                                                   ],
                                                 ),
                                               ],
                                             ),
                                           ],
                                         ));
                                 }).toList()
                                    :[
                                      Center(child: Text("..."),)
                                ]

                              ),
                              theme: ExpandableThemeData(
                                iconColor: kTextColor

                              ),
                            ),
                          );
                      })

                      : isLoading? const Center(
                    child: CupertinoActivityIndicator(
                      radius: 15,
                      color: kPrimaryColor,
                    ),
                  ):
                 errorText.isNotEmpty?Center(child: Text(errorText),): const Center(child: LocaleText("This table has no product yet"),)),
            ),
          ],
        ));
    }
}
