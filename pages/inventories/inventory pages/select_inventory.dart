
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:resturantpos/pages/inventories/inventory%20pages/inventory_pages.dart';
import 'package:resturantpos/repositories/inventory_repository.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';

import '../../../constants.dart';
import '../../../global/global_functions.dart';
import '../../../global/global_vars.dart';

class SelectInventory extends StatefulWidget {
  final Function ? onSelect;
  final bool  isSelecting;
  const SelectInventory({
    Key? key,  this.onSelect,required this.isSelecting,
  }) : super(key: key);
  @override
  State<SelectInventory> createState() => _SelectInventoryState();
}
class _SelectInventoryState extends State<SelectInventory> {
  List posInventories = [];
  List allPosInventories = [];
  final scrollController = ScrollController();
  final txtSearch = TextEditingController();
  // bool isLoadingMore = false;
    ScrollController dataGridController = ScrollController();
    DataGridController sfController = DataGridController();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    fetchItems();

    // scrollController.addListener(sc rollListener);
  }
  Future<void> fetchItems() async {
    List newItems = [];
    if(inventoryLists.isEmpty){
     newItems = await InventoryRepository().getInventoryLists().catchError((er) {
        showError(context, er.message);
      });
    }else{
      newItems = inventoryLists;
        }
    posInventories = newItems.where((element)=>element["branchId"]==branchId).toList();
    allPosInventories = newItems.where((element)=>element["branchId"]==branchId).toList();

  }
  @override
  Widget build(BuildContext context) {
    // print(inventoryLists);
    // print(branchId??"");
    return Scaffold(
        body: Column(
          children: [
            Container(
              padding: EdgeInsets.only(right: 20,left: 20,bottom: 10,top: 20),
                height: 160,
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
                      IconButton(onPressed: (){
                          Navigator.pop(context);
                      }, icon:  Icon(Icons.arrow_back_ios_rounded,color: kWhiteColor,)),
                      Padding(
                        padding: EdgeInsets.only(right: 8.0),
                        child: LocaleText("Inventory Lists",style: textLargeStyle.copyWith(color: kWhiteColor,fontSize: 22),),
                      ),
                      LocaleText("",style: textLargeStyle.copyWith(color: kBlackColor,fontSize: 22),),
                    ],
                  ),
                  const SizedBox(height: 15,),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      sizedBoxWidth10,
                      Expanded(child: CupertinoTextField(
                        onChanged: (String v) {
                            posInventories = allPosInventories;
                            List filteredItems = posInventories
                                .where((item) =>
                            item["name"]
                                .toString()
                                .toLowerCase()
                                .contains(v))
                                .toList();
                            setState(() {
                              posInventories = filteredItems;
                            });
                            if (txtSearch.text.isEmpty) {
                              fetchItems();
                            }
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
                        placeholder: Locales.string(context,'Name'), controller: txtSearch,)),
                      sizedBoxWidth10,
                    ],
                  ),
                  sizedBox10,

                ],
              ),
            ),
            Expanded(
              child:posInventories.isEmpty
            ? Center(child: LocaleText("No inventory in this branch"),)
                  :ListView.builder(
                  controller: scrollController,
                  padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 20),
                  shrinkWrap: true,
                  itemCount:
                  posInventories.length,
                  itemBuilder: (context, index) {
                    if (index < posInventories.length) {
                      return InkWell(
                          onTap: ()async{
                            if(widget.isSelecting) {
                              widget.onSelect!(posInventories[index]);
                              Navigator.pop(context);
                            }else{
                              selectedInventory = posInventories[index];
                              Navigator.push(context, CupertinoPageRoute(builder: (_)=>InventoryPages()));
                            }
                          },
                          child:
                          Card(
                            shape: RoundedRectangleBorder(borderRadius: roundedRadiusBy15),
                            child: Padding(
                              padding: EdgeInsets.symmetric( vertical: 20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [

                                  //icon + pickup
                                  Row(
                                    children: [
                                      const SizedBox(
                                        width: 8,
                                      ),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          SizedBox(
                                            width: getWidth(context)-150,
                                            child: Text(
                                              posInventories[index]["name"]??"",
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 16,
                                              ),
                                            ),
                                          ),

                                        ],
                                      ),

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
          ],
        ));
  }

  void filterItems(categoryId) {
    posInventories = items;
    posInventories = posInventories
        .where((item) => item["menu_category_id"] == categoryId)
        .toList();
    if (posInventories.isEmpty) {
      setState(() {
        posInventories = items;
      });
    }
    setState(() {});
  }
}
