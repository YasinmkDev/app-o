import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:resturantpos/data/product_data_source.dart';
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/pages/catalogs/combos.dart';
import 'package:resturantpos/pages/catalogs/product_info.dart';
import 'package:syncfusion_flutter_core/theme.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';

import '../../constants.dart';
import '../../global/global_functions.dart';
import '../../models/category.dart';
import '../../widgets/components/pos_category_card.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/simple_product_card.dart';

class Products extends StatefulWidget {
  const Products({
    Key? key,
  }) : super(key: key);
  @override
  State<Products> createState() => _ProductsState();
}
class _ProductsState extends State<Products> {
  int offset = 0;
  List posItems = [];
  final scrollController = ScrollController();
  final txtSearch = TextEditingController();
  // bool isLoadingMore = false;
  int buttonIndex = 1;
  List<ItemCategory> allCategories = [];
  List<ItemCategory> helpingCategories = [];
  bool productsVisible = false;
    ScrollController dataGridController = ScrollController();
    DataGridController sfController = DataGridController();

  ItemCategory ? selectedCategory;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    fetchCategories();
    // scrollController.addListener(sc rollListener);
  }
  void fetchCategories() async {
    for (var category in categories) {
      ItemCategory itemCategory = ItemCategory.fromJson(category);
      allCategories.add(itemCategory);
      helpingCategories.add(itemCategory);
    }
    setState(() {});
    fetchItems();
  }

  Future<void> fetchItems() async {
    List newItems  = items;
    posItems.addAll(newItems);
    setState(() {});
  }

  // void scrollListener() async {
  //   if (isLoadingMore) return;
  //   if (scrollController.position.pixels ==
  //       scrollController.position.maxScrollExtent) {
  //     offset += 30;
  //     setState(() {
  //       isLoadingMore = true;
  //     });
  //     await fetchItems();
  //     setState(() {
  //       isLoadingMore = false;
  //     });
  //   }
  // }

  @override
  Widget build(BuildContext context) {

    ProductDataSource dataSource =
    ProductDataSource(products: posItems);
    return Scaffold(
        body: Column(
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.only(right: 20, left: 20, bottom: 10, top: 24),
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                boxShadow: [
                  BoxShadow(
                      color: kBlackColor.withValues(alpha: 0.1), blurRadius: 4, offset: Offset(0, 2))
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(onPressed: (){
                        if(productsVisible){
                          setState(() {
                            productsVisible = false;
                          });
                        }else{
                        Navigator.pop(context);
                        }
                        }, icon:  Icon(Icons.arrow_back_ios_rounded,color: kTextColor,)),
                      Padding(
                        padding: EdgeInsets.only(right: 8.0),
                        child: LocaleText("Products",style: textLargeStyle.copyWith(color: kTextColor,fontSize: 22, fontWeight: FontWeight.w700),),
                      ),
                      LocaleText("",style: textLargeStyle.copyWith(color: kTextColor,fontSize: 22),),
                    ],
                  ),
                  const SizedBox(height: 15,),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      sizedBoxWidth10,
                      Expanded(child: CupertinoTextField(
                        onChanged: (String v) {
                          if(productsVisible && buttonIndex == 3){
                        posItems = items;
                        List filteredItems = posItems
                            .where((item) =>
                                item["name"]
                                    .toString()
                                    .toLowerCase()
                                    .contains(v) ||
                                item["barcode"]
                                    .toString()
                                    .toLowerCase()
                                    .contains(v))
                            .toList();
                        setState(() {
                          posItems = filteredItems;
                        });
                        if (txtSearch.text.isEmpty) {
                          fetchItems();
                        }
                      }else if(productsVisible){
                            allCategories= helpingCategories;
                            List<ItemCategory> filteredItems = allCategories.where((category) => category.categoryName.toString().toLowerCase().contains(v)).toList();
                            setState(() {
                              allCategories = filteredItems;
                            });
                            if(txtSearch.text.isEmpty ){
                              allCategories= helpingCategories;
                            }
                          }else{
                            posItems = items;
                            List filteredItems = posItems
                                .where((item) =>
                            item["name"]
                                .toString()
                                .toLowerCase()
                                .contains(v) ||
                                item["barcode"]
                                    .toString()
                                    .toLowerCase()
                                    .contains(v))
                                .toList();
                            setState(() {
                              posItems = filteredItems;
                            });
                            if (txtSearch.text.isEmpty) {
                              fetchItems();
                            }
                          }
                    },
                        padding: paddingBy10,
                        prefix: const Padding(
                          padding: EdgeInsets.only(left: 8.0),
                          child: Icon(Icons.search,color: kGreyColor,),
                        ),
                        decoration: BoxDecoration(
                            borderRadius: roundedRadiusBy30,
                            color: kBlackColor.withValues(alpha: 0.12)
                        ),
                        placeholderStyle: const TextStyle(fontSize: 14,color: kGreyColor),
                        style: const TextStyle(fontSize: 14,color: kBlackColor),
                        placeholder: Locales.string(context,selectedAppType !=AppType.Waiter? 'Name OR Barcode':"Name"), controller: txtSearch,)),
                      sizedBoxWidth10,

                    ],
                  ),
                  const SizedBox(height: 15,),
                  Builder(builder: (context) {
                    final narrow =
                        MediaQuery.sizeOf(context).width < 600;
                    Widget shortViewChild(Color fg) {
                      final icon = Icon(Icons.short_text, color: fg, size: narrow ? 22 : 20);
                      if (narrow) {
                        return Tooltip(
                          message: Locales.string(context, "short_view"),
                          child: icon,
                        );
                      }
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          icon,
                          sizedBoxWidth5,
                          Flexible(
                            child: LocaleText(
                              "short_view",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textNormalBlackStyle.copyWith(
                                color: fg,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      );
                    }

                    Widget buttonsModeChild(Color fg) {
                      final icon =
                          Icon(Icons.grid_view, color: fg, size: narrow ? 22 : 20);
                      if (narrow) {
                        return Tooltip(
                          message: Locales.string(context, "buttons"),
                          child: icon,
                        );
                      }
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          icon,
                          sizedBoxWidth5,
                          Flexible(
                            child: LocaleText(
                              "buttons",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textNormalBlackStyle.copyWith(
                                color: fg,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      );
                    }

                    Widget combosModeChild(Color fg) {
                      final icon =
                          Icon(Icons.layers, color: fg, size: narrow ? 22 : 20);
                      if (narrow) {
                        return Tooltip(
                          message: Locales.string(context, "Combos"),
                          child: icon,
                        );
                      }
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          icon,
                          sizedBoxWidth5,
                          Flexible(
                            child: LocaleText(
                              "Combos",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textNormalBlackStyle.copyWith(
                                color: fg,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      );
                    }

                    return Row(
                    textDirection: TextDirection.ltr,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 45,
                          child: InkWell(
                              onTap: (){
                                setState(() {
                                    buttonIndex = 1;
                                });
                              }, child:  Container(
                              decoration: BoxDecoration(
                                  color: buttonIndex == 1 ? kPrimaryColor : Theme.of(context).colorScheme.surfaceContainer,
                                  borderRadius: roundedRadiusBy30,
                                  border: Border.all(color: buttonIndex == 1 ? kPrimaryColor : Theme.of(context).colorScheme.outline.withValues(alpha: 0.26))
                              ),
                              child: Center(
                                child: shortViewChild(
                                  buttonIndex == 1 ? kWhiteColor : Theme.of(context).colorScheme.onSurface,
                                ),
                              ))),
                        ),
                      ),
                      sizedBoxWidth(5),
                      Expanded(
                        child: SizedBox(
                          height: 45,
                          child: InkWell(
                              onTap: (){
                                setState(() {
                                    buttonIndex = 3;
                                });
                              }, child:  Container(
                              decoration: BoxDecoration(
                                  color: buttonIndex==3 ? kPrimaryColor : Theme.of(context).colorScheme.surfaceContainer,
                                  borderRadius: roundedRadiusBy30,
                                  border: Border.all(color: buttonIndex == 3 ? kPrimaryColor : Theme.of(context).colorScheme.outline.withValues(alpha: 0.26))
                              ),
                              child: Center(
                                child: buttonsModeChild(
                                  buttonIndex == 3 ? kWhiteColor : Theme.of(context).colorScheme.onSurface,
                                ),
                              ))),
                        ),
                      ),
                      sizedBoxWidth(5),
                      Expanded(
                        child: SizedBox(
                          height: 45,
                          child: InkWell(
                              onTap: (){
                                Navigator.push(context, MaterialPageRoute(builder: (_)=>ComboPage(isFromMenu: true,)));
                              }, child:  Container(
                              decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.surfaceContainer,
                                  borderRadius: roundedRadiusBy30,
                                  border: Border.all(color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.26))
                              ),
                              child: Center(
                                child: combosModeChild(
                                  Theme.of(context).colorScheme.onSurface,
                                ),
                              ))),
                        ),
                      )
                    ],
                  );
                  }),
                  const SizedBox(height: 6),

                ],
              ),
            ),
            sizedBoxHeight(10),
            productsVisible? Container(
              padding: EdgeInsets.symmetric(horizontal: kPaddingMedium),
              child:  Row(
                  children: [
                    Expanded(
                        child: SizedBox(
                          height: 44,
                          child: CustomButton(
                            padding: 8,
                            onTap: () {
                              setState(() {
                                productsVisible = false;
                              });
                            },
                            widget: Padding(
                              padding: EdgeInsets.symmetric(horizontal: kPaddingSmall),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Icon(Icons.home,size: 15,color: kWhiteColor,),
                                  LocaleText("Home",style: textNormalWhiteStyle),
                                  Text("")
                                ],
                              ),
                            )

                          ),
                        )),
                    sizedBoxWidth(10),
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: CustomButton(
                          color: kGreyColor,
                          padding: 5,
                          onTap: () {
                            setState(() {
                              productsVisible = false;
                            });
                          },
                          widget: Center(
                              child:
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: kPaddingSmall),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Icon(Icons.arrow_back_ios,size: 15,color: kWhiteColor,),
                                    LocaleText("Back",style: textNormalWhiteStyle),
                                    Text("")
                                  ],
                                ),
                              ))),
                      ),
                    ),
                  ],
                )
            ):SizedBox.shrink(),
            sizedBoxHeight(10),
            Expanded(
              child: SizedBox(
                  width: getWidth(context),
                  child: posItems.isNotEmpty
                      ? buttonIndex == 1?
                  ListView.builder(
                      controller: scrollController,
                      padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 20),
                      shrinkWrap: true,
                      itemCount:
                       posItems.length,
                      itemBuilder: (context, index) {
                        if (index < posItems.length) {
                          return SimpleProductCard(item: posItems[index], index: (index+1).toString(),);
                        } else {
                          return const Center(
                              child: CupertinoActivityIndicator(
                                color: kPrimaryColor,
                                radius: 15,
                              ));
                        }
                      }):
                   productsVisible?
                   (getLocalAdministrationByName(posProductMenuasGridKey)?["administrationValue"]=="true"?true:false)?
                   SfDataGridTheme(
                     data: SfDataGridThemeData(
                         headerColor: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                         sortIconColor: Theme.of(context).colorScheme.onSurfaceVariant),
                     child: SfDataGrid(
                       verticalScrollController:
                       dataGridController,
                       rowHeight: 70, // Added to increase padding top and bottom
                       highlightRowOnHover: true,
                       allowColumnsResizing: true,
                       allowSorting: true,
                       allowFiltering: true,
                       columnWidthMode: ColumnWidthMode.lastColumnFill,
                       showSortNumbers: true,
                       source: dataSource,
                       onCellTap: (CellDetail){
                         if(CellDetail.rowColumnIndex.rowIndex >0){
                           int index = CellDetail.rowColumnIndex.rowIndex-1;
                           Navigator.push(context, CupertinoPageRoute(builder: (_)=>
                           selectedAppType == AppType.Jobber?
                           ProductInfoScreen(item: posItems[index], )
                               : ProductInfoScreen(item: posItems[index], )));
                         }
                       },
                       columns: <GridColumn>[
                         GridColumn(
                             columnName:
                             "Image",
                             label: Container(
                                 alignment:
                                 Alignment.center,
                                 child: LocaleText(
                                   'Image',
                                   style: TextStyle(
                                     fontSize: 12,
                                     fontWeight: FontWeight.w600,
                                     color: Theme.of(context).colorScheme.onSurfaceVariant,
                                     letterSpacing: 0.5,
                                   ),
                                 ))),
                         GridColumn(
                             columnName: 'Name',
                             label: Container(
                                 alignment:
                                 Alignment.center,
                                 child: LocaleText(
                                   'Name',
                                   style: TextStyle(
                                     fontSize: 12,
                                     fontWeight: FontWeight.w600,
                                     color: Theme.of(context).colorScheme.onSurfaceVariant,
                                     letterSpacing: 0.5,
                                   ),
                                 ))),
                         GridColumn(
                             columnName: 'upc_sku',
                             label: Container(
                                 alignment:
                                 Alignment.center,
                                 child: LocaleText(
                                   'UPC sku',
                                   style: TextStyle(
                                     fontSize: 12,
                                     fontWeight: FontWeight.w600,
                                     color: Theme.of(context).colorScheme.onSurfaceVariant,
                                     letterSpacing: 0.5,
                                   ),
                                 ))),
                         GridColumn(
                             columnName: 'Barcode',
                             label: Container(
                                 alignment:
                                 Alignment.center,
                                 child: LocaleText(
                                   'Barcode',
                                   style: TextStyle(
                                     fontSize: 12,
                                     fontWeight: FontWeight.w600,
                                     color: Theme.of(context).colorScheme.onSurfaceVariant,
                                     letterSpacing: 0.5,
                                   ),
                                 ))),
                       ],
                     ),
                   )
                   :GridView.builder(
                    controller: scrollController,
                    shrinkWrap: true,
                    itemCount: posItems.length,
                    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 220,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 0.9,
                    ),
                    itemBuilder: (BuildContext context, int index) {
                    // if (index < posItems.length) {
                      return GestureDetector(
                        onTap: (){
                          Navigator.push(context, CupertinoPageRoute(builder: (_)=>
                             selectedAppType == AppType.Jobber?
                             ProductInfoScreen(item: posItems[index], )
                                 : ProductInfoScreen(item: posItems[index], )));
                        },
                        child: Card(
                          elevation: 10,
                          margin: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                              borderRadius: roundedRadiusBy10
                          ),
                          child: Column(
                            children: [
                              Expanded(
                                child:
                          (posItems[index]["item_image"]!=null)?
                         ClipRRect(
                        borderRadius: BorderRadius.vertical(top: appSurfaceRadius.topLeft),
                        child:
                        Image.memory(base64Decode(posItems[index]["item_image"]),fit: BoxFit.cover,))
                        :
                         const Center(child: SizedBox(width:100,child: Icon(Icons.error,color: kPrimaryColor,)),)

                              ),
                              const Divider(height: 1,color: kGreyColor,),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [Expanded(
                                  child: Container(
                                    padding:  EdgeInsets.symmetric(vertical: 5,horizontal: 2),
                                    child: Text(
                                      posItems[index]["name"]??"",textAlign: TextAlign.center,style: textSmallStyle.copyWith(color: kTextColor,fontSize: 14,overflow: TextOverflow.ellipsis),
                                    ),
                                  ),
                                )],
                              ),

                            ],
                          ),
                        ),
                      );
                    // } else {
                    //   return  Center(
                    //       child:!isLoadingMore?Container(): const CupertinoActivityIndicator(
                    //         color: kPrimaryColor,
                    //         radius: 15,
                    //       ));
                    // }
                  },):
                   GridView.builder(
                     padding: EdgeInsets.zero,
                     controller: scrollController,
                     shrinkWrap: true,
                     itemCount: allCategories.length,
                     gridDelegate:
                     SliverGridDelegateWithMaxCrossAxisExtent(
                       maxCrossAxisExtent: getWidth(context) < 600 ? 140 : 180,
                       mainAxisSpacing: 10,
                       crossAxisSpacing: 10,
                       childAspectRatio: isMobileView ? 0.55 : 0.95,
                     ),
                     itemBuilder: (BuildContext context,
                         int index) {
                       // if (index < productItems.length) {
                       return GestureDetector(
                           onTap: () async {
                             setState(() {
                               productsVisible = true;
                               selectedCategory = allCategories[index];
                               filterItems(allCategories[index].categoryId);
                             });
                           },
                           child: PosCategoryCard(
                             category: allCategories[index],
                             horizontal: getLocalAdministrationByName(
                                     showProductsAndCategoriesHorizontalKey)?[
                                 "administrationValue"] ==
                                 "true",
                           )
                       );
                       // }
                       // else {
                       //   return isLoadingMore
                       //       ? Center(
                       //           child: LoadingAnimationWidget
                       //               .fourRotatingDots(
                       //           color: kGreyColor,
                       //           size: 30,
                       //         ))
                       //       : Container();
                       // }
                     },
                   )


                      : const Center(
                    child: CupertinoActivityIndicator(
                      radius: 15,
                      color: kPrimaryColor,
                    ),
                  )),
            ),
          ],
        ));
  }

  void filterItems(categoryId) {
    posItems = items;
    posItems = posItems
        .where((item) => item["menu_category_id"] == categoryId)
        .toList();
    if (posItems.isEmpty) {
      setState(() {
        posItems = items;
      });
    }
    setState(() {});
  }
}
