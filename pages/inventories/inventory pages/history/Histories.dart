import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';

import '../../../../constants.dart';
import '../../../../global/global_functions.dart';
import '../../../../widgets/custom_cupertino_dialog.dart';
import '../../models/history.dart';
import 'package:resturantpos/constants.dart';
class Histories extends StatefulWidget {
  final String page;
  const Histories({
    Key? key, required this.page,
  }) : super(key: key);

  @override
  State<Histories> createState() => _HistoriesState();
}

class _HistoriesState extends State<Histories> {
  int offset = 0;
  List<ItemHistory> histories = [];
  final scrollController = ScrollController();
  final txtSearch = TextEditingController();
  bool isLoadingMore = false;
  // DataServices dataServices = DataServices();
  bool isLoading = false;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    fetchItems();
    scrollController.addListener(scrollListener);
  }

  Future<void> fetchItems() async {
    setState(() {
      isLoading = true;
    });
    // List<ItemHistory> newItems  = await dataServices.getHistories(offset, widget.page);
    // histories.addAll(newItems);
    setState(() {
      isLoading = false;
    });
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
              padding: EdgeInsets.only(right: 20,left: 20,bottom: 10,top: 22),
              height:150,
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
                      CupertinoNavigationBarBackButton(color: kWhiteColor,),
                      LocaleText("Counting History",style: textLargeStyle.copyWith(color: kWhiteColor,fontSize: 22),),
                      IconButton(onPressed: (){
                        if(histories.isNotEmpty) {
                          showCupertinoModalPopup(
                              context: context, builder: (_) {
                            return CustomCupertinoDialog(
                              alertText: 'Do you want to clear all history!',
                              contentText: 'All data will be lost!',
                              yesPressed: () async {
                                showLoadingProgress(context);
                                // DataServices services = DataServices();
                                // await services.deleteHistory("counting");
                                Navigator.pop(context);
                                Navigator.pop(context);
                                setState(() {histories.clear();});
                                // Navigator.pop(context);
                              }, noPressed: () {
                              Navigator.pop(context);
                            },
                            );
                          });
                        }else{
                          showToast( Locales.string(context,"No History"));
                        }
                      }, icon: Icon(Icons.auto_delete,color: kWhiteColor,size: 25,))
                    ],
                  ),
                  SizedBox(height: 15,),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      sizedBoxWidth10,
                      Expanded(child: CupertinoTextField(
                        onChanged: (String v) {
                          List<ItemHistory> filteredItems = histories.where((item) => item.name.toString().toLowerCase().contains(v)).toList();
                          setState(() {
                            histories = filteredItems;
                          });
                          if(histories.isEmpty){
                            showToast( Locales.string(context,"No History found"));
                          }
                          if(txtSearch.text.isEmpty ){
                            fetchItems();
                          }
                        },
                        padding: paddingBy10,
                        prefix: Padding(
                          padding: EdgeInsets.only(left: 8.0),
                          child: Icon(Icons.search,color: kGreyColor,),
                        ),
                        decoration: BoxDecoration(
                            borderRadius: roundedRadiusBy30,
                            color: kWhiteColor
                        ),
                        placeholderStyle: TextStyle(fontSize: 14,color: kGreyColor),
                        placeholder:  Locales.string(context,'name'), controller: txtSearch,)),
                      sizedBoxWidth10,

                    ],
                  ),
                  SizedBox(height: 15,),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: kPaddingSmall),
                  )

                ],
              ),
            ),
            Expanded(
              child: Container(
                  width: getWidth(context),
                  child:!isLoading ? histories.isNotEmpty
                      ?  ListView.builder(
                      controller: scrollController,
                      padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 20),
                      shrinkWrap: true,
                      itemCount:
                      isLoadingMore ? histories.length + 1 : histories.length,
                      itemBuilder: (context, index) {
                        if (index < histories.length) {
                          return InkWell(
                            onTap: (){
                              // Navigator.push(context, MaterialPageRoute(builder: (_)=>ItemMovementPage(inventoryMovement: histories[index],)));
                            },
                            child: Card(
                              margin: EdgeInsets.only(bottom: 10),
                              shape: RoundedRectangleBorder(
                                  borderRadius: appSurfaceRadius
                              ),
                              elevation: 5,
                              child: Center(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        children: [
                                          Padding(
                                            padding: EdgeInsets.all(kPaddingSmall),
                                            child: Container(
                                              width: 60,
                                              height: 60,
                                              decoration: BoxDecoration(
                                                  borderRadius: BorderRadius.circular(
                                                      100),
                                                  border: Border.all(
                                                      color: kPrimaryColor, width: 4)
                                              ),
                                              child:  Center(child: Padding(
                                                padding: EdgeInsets.all(kPaddingSmall),
                                                child: Text((index+1).toString(),style: textNormalBlackStyle.copyWith(color: kPrimaryColor,fontWeight: FontWeight.w900,fontSize: 18),),
                                              )),),
                                          ),
                                          const SizedBox(width: 10,),
                                          Column(
                                            mainAxisAlignment: MainAxisAlignment
                                                .start,
                                            crossAxisAlignment: CrossAxisAlignment
                                                .start,
                                            children: [
                                              Row(
                                                children: [
                                                  LocaleText(
                                                    "Item name",
                                                    style: textLargeStyle.copyWith(
                                                        color: kBlackColor,
                                                        fontWeight: FontWeight.w400,
                                                        fontSize: 14),),Text(":"),
                                                  sizedBoxWidth10,
                                                  Text(
                                                    histories[index].name!,
                                                    style: textLargeStyle.copyWith(
                                                        color: kBlackColor,
                                                        fontWeight: FontWeight.w600,
                                                        fontSize: 18),),
                                                ],
                                              ),
                                              SizedBox(height: 5,),
                                              Row(
                                                children: [
                                                  LocaleText(
                                                    "Barcode",
                                                    style: textLargeStyle.copyWith(
                                                        color: kBlackColor,
                                                        fontWeight: FontWeight.w400,
                                                        fontSize: 14),),Text(":"),
                                                  sizedBoxWidth10,
                                                  Text(
                                                    histories[index].barcode!,
                                                    style: textLargeStyle.copyWith(
                                                        color: kGreyColor.withValues(alpha: 0.7),
                                                        fontWeight: FontWeight.w500,
                                                        overflow: TextOverflow.ellipsis,
                                                        fontSize: 14),)
                                                ],
                                              ),

                                            ],
                                          ),
                                        ],

                                      ),
                                    ],
                                  )
                              ),
                            ),
                          );
                        }
                        else {
                          return const Center(
                              child: CupertinoActivityIndicator(
                                color: kPrimaryColor,
                                radius: 15,
                              ));
                        }
                      }):
                  Center(
                    child:Text( Locales.string(context,"No history")),
                  )
                  : Center(
                    child: CupertinoActivityIndicator(
                      radius: 15,
                      color: kPrimaryColor,
                    ),
                  )
              ),
            ),
          ],
        ));
  }
}
