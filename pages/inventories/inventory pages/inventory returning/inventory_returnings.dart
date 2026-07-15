import 'package:expandable/expandable.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:resturantpos/pages/inventories/inventory%20pages/inventory%20returning/return_item.dart';

import '../../../../constants.dart';
import '../../../../global/global_functions.dart';
import '../../../../services/inventory counting services/i_c_api_services.dart';
import 'package:resturantpos/constants.dart';


class InventoryReturningsPage extends StatefulWidget {
  const InventoryReturningsPage({
    Key? key,
  }) : super(key: key);

  @override
  State<InventoryReturningsPage> createState() =>
      _InventoryReturningsPageState();
}

class _InventoryReturningsPageState extends State<InventoryReturningsPage> {
  int offset = 0;
  List inventoryReturnings = [];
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
    List newItems = await getInventoryReturnings(offset);
    inventoryReturnings.addAll(newItems);
    print(inventoryReturnings.length);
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
                    "Returning Orders",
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
                      List filteredItems = inventoryReturnings
                          .where((reception) => reception["order_no"]
                              .toString()
                              .toLowerCase()
                              .contains(v))
                          .toList();
                      setState(() {
                        inventoryReturnings = filteredItems;
                      });
                      if (inventoryReturnings.isEmpty) {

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
                    placeholder: Locales.string(context, 'order NO'),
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
              child: inventoryReturnings.isNotEmpty
                  ? ListView.builder(
                      controller: scrollController,
                      padding:
                          EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 20),
                      shrinkWrap: true,
                      itemCount: isLoadingMore
                          ? inventoryReturnings.length + 1
                          : inventoryReturnings.length,
                      itemBuilder: (context, index) {
                        if (index < inventoryReturnings.length) {
                          return InkWell(
                            onTap: () {
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => ItemReturningPage(
                                            inventoryReturning:
                                                inventoryReturnings[index],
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
                                                  "Order no",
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
                                                  inventoryReturnings[index]
                                                          ["order_no"]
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
                                                inventoryReturnings[index]
                                                            ["date"] !=
                                                        null
                                                    ? Text(
                                                        (inventoryReturnings[
                                                                index]["date"])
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
                                                      inventoryReturnings[index]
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
                                                      inventoryReturnings[index]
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
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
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
                                                    inventoryReturnings[index]
                                                                ["comments"] !=
                                                            null
                                                        ? Container(
                                                            width: getWidth(
                                                                    context) /
                                                                1.5,
                                                            child: Text(
                                                              (inventoryReturnings[
                                                                      index]
                                                                  ["comments"]),
                                                              style: textLargeStyle.copyWith(
                                                                  color: Colors
                                                                          .grey[
                                                                      700],
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w500,
                                                                  fontSize: 14),
                                                            ),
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
                                                      "Branch",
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
                                                    inventoryReturnings[index][
                                                                "branch_name"] !=
                                                            null
                                                        ? Text(
                                                            (inventoryReturnings[
                                                                        index][
                                                                    "branch_name"])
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
