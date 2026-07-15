import 'package:expandable/expandable.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';

import '../../../../constants.dart';
import '../../../../global/global_functions.dart';
import '../../../../services/inventory counting services/i_c_api_services.dart';
import 'item_movement.dart';
import 'package:resturantpos/constants.dart';


class InventoryMovementsPage extends StatefulWidget {
  const InventoryMovementsPage({
    Key? key,
  }) : super(key: key);

  @override
  State<InventoryMovementsPage> createState() => _InventoryMovementsPageState();
}

class _InventoryMovementsPageState extends State<InventoryMovementsPage> {
  int offset = 0;
  List inventoryMovements = [];
  final scrollController = ScrollController();
  final txtSearch = TextEditingController();
  bool isLoadingMore = false;
  bool isLoading = true;
  bool isInitial = true;
  var imageData;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    fetchItems();
    scrollController.addListener(scrollListener);
  }

  Future<void> fetchItems() async {
    print(offset);
    List newItems = await getInventoryMovements(offset);
    inventoryMovements.addAll(newItems);
    print(inventoryMovements.length);
    if (isInitial) {
      isInitial = false;
      isLoading = false;
    }
    setState(() {});
  }

  void scrollListener() async {
    if (isLoadingMore) return;
    if (scrollController.position.pixels ==
        scrollController.position.maxScrollExtent) {
      offset += 30;
      setState(() {
        isLoadingMore = true;
      });
      await fetchItems();
      setState(() {
        isLoadingMore = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: Column(
      children: [
        Container(
          padding: EdgeInsets.only(right: 20, left: 20, bottom: 10, top: 20),
          height: 150,
          decoration: BoxDecoration(
              color: kPrimaryColor,
              borderRadius: BorderRadius.vertical(bottom: appSurfaceRadius.topLeft)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CupertinoNavigationBarBackButton(
                    color: kWhiteColor,
                  ),
                  LocaleText(
                    "Inventory movements",
                    style: textLargeStyle.copyWith(
                        color: kWhiteColor, fontSize: 22),
                  ),
                  Text("")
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
                      child: CupertinoTextField(
                    onChanged: (String v) {
                      List filteredItems = inventoryMovements
                          .where((inventory) =>
                              inventory["inventory_movement_NO"]
                                  .toString()
                                  .toLowerCase()
                                  .contains(v))
                          .toList();
                      setState(() {
                        inventoryMovements = filteredItems;
                      });
                      if (inventoryMovements.isEmpty) {
                        showToast(Locales.string(context, "No item"));
                      }
                      if (txtSearch.text.isEmpty) {
                        fetchItems();
                      }
                    },
                    padding: paddingBy10,
                    prefix: Padding(
                      padding: EdgeInsets.only(left: 8.0),
                      child: Icon(
                        Icons.search,
                        color: kGreyColor,
                      ),
                    ),
                    decoration: BoxDecoration(
                        borderRadius: roundedRadiusBy30, color: kWhiteColor),
                    placeholderStyle:
                        TextStyle(fontSize: 14, color: kGreyColor),
                    placeholder:
                        Locales.string(context, 'inventory movement no'),
                    controller: txtSearch,
                  )),
                  sizedBoxWidth10,
                ],
              ),
              SizedBox(
                height: 15,
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: kPaddingSmall),
              )
            ],
          ),
        ),
        Expanded(
          child: Container(
              width: getWidth(context),
              child: inventoryMovements.isNotEmpty
                  ? ListView.builder(
                      controller: scrollController,
                      padding:
                          EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 20),
                      shrinkWrap: true,
                      itemCount: isLoadingMore
                          ? inventoryMovements.length + 1
                          : inventoryMovements.length,
                      itemBuilder: (context, index) {
                        if (index < inventoryMovements.length) {
                          return InkWell(
                            onTap: () {
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => ItemMovementPage(
                                            inventoryMovement:
                                                inventoryMovements[index],
                                          )));
                            },
                            child: Card(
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
                                                  "Inventory no",
                                                  style:
                                                      textLargeStyle.copyWith(
                                                          color: kBlackColor,
                                                          fontWeight:
                                                              FontWeight.w400,
                                                          fontSize: 14),
                                                ),
                                                Text(":"),
                                                sizedBoxWidth10,
                                                Text(
                                                  inventoryMovements[index][
                                                          "inventory_movement_NO"]
                                                      .toString(),
                                                  style:
                                                      textLargeStyle.copyWith(
                                                          color: kBlackColor,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          fontSize: 18),
                                                ),
                                              ],
                                            ),
                                            SizedBox(
                                              height: 5,
                                            ),
                                            Row(
                                              children: [
                                                LocaleText(
                                                  "Requested Date",
                                                  style:
                                                      textLargeStyle.copyWith(
                                                          color: kBlackColor,
                                                          fontWeight:
                                                              FontWeight.w400,
                                                          fontSize: 14),
                                                ),
                                                Text(":"),
                                                sizedBoxWidth10,
                                                inventoryMovements[index][
                                                            "requested_date"] !=
                                                        null
                                                    ? Text(
                                                        (inventoryMovements[
                                                                    index][
                                                                "requested_date"])
                                                            .toString()
                                                            .substring(0, 16),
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
                                                    : LocaleText("Empty"),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ],
                                )),
                                expanded: Padding(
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
                                                    LocaleText(
                                                      "Manager Employee",
                                                      style: textLargeStyle
                                                          .copyWith(
                                                              color:
                                                                  kBlackColor,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w400,
                                                              fontSize: 14),
                                                    ),
                                                    Text(":"),
                                                    sizedBoxWidth10,
                                                    Text(
                                                      inventoryMovements[index]
                                                              ["firstname"]
                                                          .toString(),
                                                      style: textLargeStyle
                                                          .copyWith(
                                                              color:
                                                                  kBlackColor,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                              fontSize: 16),
                                                    ),
                                                    sizedBoxWidth10,
                                                    Text(
                                                      inventoryMovements[index]
                                                              ["surname"]
                                                          .toString(),
                                                      style: textLargeStyle
                                                          .copyWith(
                                                              color:
                                                                  kBlackColor,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                              fontSize: 16),
                                                    ),
                                                  ],
                                                ),
                                                SizedBox(
                                                  height: 5,
                                                ),
                                                Row(
                                                  children: [
                                                    LocaleText(
                                                      "Comment",
                                                      style: textLargeStyle
                                                          .copyWith(
                                                              color:
                                                                  kBlackColor,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w400,
                                                              fontSize: 14),
                                                    ),
                                                    Text(":"),
                                                    sizedBoxWidth10,
                                                    inventoryMovements[index]
                                                                ["comments"] !=
                                                            null
                                                        ? Text(
                                                            (inventoryMovements[
                                                                    index]
                                                                ["comments"]),
                                                            style: textLargeStyle.copyWith(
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
                                                        : LocaleText("Empty"),
                                                  ],
                                                ),
                                                SizedBox(
                                                  height: 5,
                                                ),
                                                Row(
                                                  children: [
                                                    LocaleText(
                                                      "Source Branch",
                                                      style: textLargeStyle
                                                          .copyWith(
                                                              color:
                                                                  kBlackColor,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w400,
                                                              fontSize: 14),
                                                    ),
                                                    Text(":"),
                                                    sizedBoxWidth10,
                                                    inventoryMovements[index]
                                                                ["b1_name"] !=
                                                            null
                                                        ? Text(
                                                            (inventoryMovements[
                                                                        index]
                                                                    ["b1_name"])
                                                                .toString(),
                                                            style: textLargeStyle.copyWith(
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
                                                        : Text("Empty"),
                                                  ],
                                                ),
                                                SizedBox(
                                                  height: 5,
                                                ),
                                                Row(
                                                  children: [
                                                    LocaleText(
                                                      "Destination Branch",
                                                      style: textLargeStyle
                                                          .copyWith(
                                                              color:
                                                                  kBlackColor,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w400,
                                                              fontSize: 14),
                                                    ),
                                                    Text(":"),
                                                    sizedBoxWidth10,
                                                    inventoryMovements[index]
                                                                ["b1_name"] !=
                                                            null
                                                        ? Text(
                                                            (inventoryMovements[
                                                                        index]
                                                                    ["b1_name"])
                                                                .toString(),
                                                            style: textLargeStyle.copyWith(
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
                                                        : LocaleText("Empty"),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ],
                                    )),
                              ),
                            ),
                          );
                        } else {
                          return const Center(
                              child: CupertinoActivityIndicator(
                            color: kPrimaryColor,
                            radius: 15,
                          ));
                        }
                      })
                  : isLoading
                      ? Center(
                          child: CupertinoActivityIndicator(
                            radius: 15,
                            color: kPrimaryColor,
                          ),
                        )
                      : Center(
                          child: LocaleText(
                          "Empty",
                          style: textNormalBlackStyle,
                        ))),
        ),
      ],
    ));
  }
}
