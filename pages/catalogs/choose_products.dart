import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:resturantpos/global/global_vars.dart';

import '../../constants.dart';
import '../../global/global_functions.dart';

/// Simple full-catalog list picker for **inventory, combos, modifiers** (`onSelect` + pop).
///
/// For **orders** (swap line item, drag-and-drop, categories, grid), use
/// `SelectProduct` (`lib/pages/select_product.dart`) instead — different API and UX.
class ChooseProducts extends StatefulWidget {
  final Function onSelect;
  const ChooseProducts({
    Key? key, required this.onSelect,
  }) : super(key: key);
  @override
  State<ChooseProducts> createState() => _ChooseProductsState();
}
class _ChooseProductsState extends State<ChooseProducts> {
  List posItems = [];
  final scrollController = ScrollController();
  final txtSearch = TextEditingController();
  // bool isLoadingMore = false;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    fetchItems();

    // scrollController.addListener(sc rollListener);
  }

  void fetchItems() {
    posItems = List<dynamic>.from(items);
    if (mounted) setState(() {});
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: Column(
          children: [
            Container(
              padding: EdgeInsets.only(right: 20,left: 20,bottom: 10,top: 30),
              height: 220,
              decoration: BoxDecoration(
                  color: kPrimaryColor,
                  borderRadius: BorderRadius.vertical(bottom: appSurfaceRadius.bottomLeft)
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(
                          Icons.arrow_back_ios_rounded,
                          color: kWhiteColor,
                        ),
                      ),
                      Expanded(
                        child: Center(
                          child: LocaleText(
                            "Products",
                            style: textLargeStyle.copyWith(
                              color: kWhiteColor,
                              fontSize: 22,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                  const SizedBox(height: 15,),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      sizedBoxWidth10,
                      Expanded(child: CupertinoTextField(
                        onChanged: (String v) {
                          final q = v.toLowerCase();
                          if (v.isEmpty) {
                            posItems = List<dynamic>.from(items);
                          } else {
                            posItems = items
                                .where((item) =>
                                    item["name"]
                                        .toString()
                                        .toLowerCase()
                                        .contains(q) ||
                                    item["barcode"]
                                        .toString()
                                        .toLowerCase()
                                        .contains(q))
                                .toList();
                          }
                          setState(() {});
                        },
                        padding: paddingBy10,
                        prefix: const Padding(
                          padding: EdgeInsets.only(left: 8.0),
                          child: Icon(Icons.search,color: kGreyColor,),
                        ),
                        decoration: BoxDecoration(
                            borderRadius: roundedRadiusBy30,
                            color: kWhiteColor
                        ),
                        placeholderStyle: const TextStyle(fontSize: 14,color: kGreyColor),
                        placeholder: Locales.string(context,selectedAppType !=AppType.Waiter? 'Name OR Barcode':"Name"), controller: txtSearch,)),
                      sizedBoxWidth10,

                    ],
                  ),
                  sizedBox10,

                ],
              ),
            ),
            Expanded(
              child: SizedBox(
                  width: getWidth(context),
                  child: ListView.builder(
                      controller: scrollController,
                      padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 20),
                      shrinkWrap: true,
                      itemCount:
                      posItems.length,
                      itemBuilder: (context, index) {
                        if (index < posItems.length) {
                          return InkWell(
                              onTap: (){
                                widget.onSelect(posItems[index]);
                                Navigator.pop(context);
                              },
                              child:
                              Card(
                                shape: RoundedRectangleBorder(borderRadius: roundedRadiusBy15),
                                child: Padding(
                                  padding: EdgeInsets.symmetric( vertical: kPaddingSmall),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(
                                        height: 20,
                                      ),

                                      //icon + pickup
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const SizedBox(width: 8),
                                          (posItems[index]["item_image"] !=
                                                  null)
                                              ? ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.vertical(
                                                    top: appSurfaceRadius.topLeft,
                                                  ),
                                                  child: Image.memory(
                                                    base64Decode(posItems[index]
                                                        ["item_image"]),
                                                    fit: BoxFit.cover,
                                                    width: 100,
                                                    height: 100,
                                                  ),
                                                )
                                              : SizedBox(
                                                  width: 100,
                                                  height: 100,
                                                  child: Icon(
                                                    Icons.image_not_supported,
                                                    color: kPrimaryColor,
                                                  ),
                                                ),
                                          sizedBoxWidth10,
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Text(
                                                  posItems[index]["name"] ?? "",
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 16,
                                                  ),
                                                ),
                                                sizedBox10,
                                                Text(
                                                  "${getDisplayPriceForItem(Map<String, dynamic>.from(posItems[index])).toStringAsFixed(2)} USD",
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    color: kGreyColor,
                                                  ),
                                                ),
                                                if (posItems[index]
                                                        ["barcode"] !=
                                                    null) ...[
                                                  sizedBox10,
                                                  Text(
                                                    posItems[index]["barcode"]!
                                                        .toString(),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      color: Colors
                                                          .grey.withValues(alpha: 0.6),
                                                    ),
                                                  ),
                                                ],
                                                if (posItems[index]
                                                        ["description"] !=
                                                    null) ...[
                                                  sizedBox10,
                                                  Text(
                                                    posItems[index]
                                                            ["description"]!
                                                        .toString(),
                                                    maxLines: 2,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      color: Colors
                                                          .grey.withValues(alpha: 0.6),
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                        ],
                                      ),
                                      //trip time and date
                                    ],
                                  ),
                                ),
                              )
                              );
                        } else {
                          return const Center(
                              child: CupertinoActivityIndicator(
                                color: kPrimaryColor,
                                radius: 15,
                              ));
                        }
                      })
              ),
            ),
          ],
        ));
  }

  void filterItems(categoryId) {
    posItems = List<dynamic>.from(items);
    posItems = posItems
        .where((item) => item["menu_category_id"] == categoryId)
        .toList();
    if (posItems.isEmpty) {
      setState(() {
        posItems = List<dynamic>.from(items);
      });
    }
    setState(() {});
  }
}
