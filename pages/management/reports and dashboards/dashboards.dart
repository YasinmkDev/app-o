import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:resturantpos/constants.dart';
import 'package:resturantpos/global/global_functions.dart';

import 'dashboard_details.dart';


class Dashboards extends StatefulWidget {
  const Dashboards({super.key, required this.dashboards, required this.categories});
  final List dashboards;
  final List categories;
  @override
  State<Dashboards> createState() => _DashboardsState();
}

class _DashboardsState extends State<Dashboards> {
  ScrollController controller = ScrollController();
   List dashboards = [];
   Map ? selectedCategory;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    dashboards = widget.dashboards.where((element)=>element["report_module_id"]!="00000000-0000-0000-0000-000000000000").toList();
  }
  @override
  Widget build(BuildContext context) {
    return  Container(
      padding: paddingBy10,
      height:getHeight(context)-kToolbarHeight,
        child:Row(
          children: [
            Container(
              width: getWidth(context)<600?100:150,
              height: getHeight(context)-kToolbarHeight,
              child: Column(
                children: [
                  LocaleText("Categories",style: textLargeStyle.copyWith(
                      color: kPrimaryColor,fontSize: 18
                  ),),
                  sizedBoxHeight(10),
                  Expanded(
                    child: ListView.builder(
                      itemCount:  widget.categories.length,
                      itemBuilder: (BuildContext context, int index) {
                        return  InkWell(
                          onTap: (){
                            setState(() {
                              selectedCategory = widget.categories[index];
                            dashboards  = widget.dashboards.where((report)=> report["report_module_id"]== selectedCategory!["reportModuleId"]).toList();
                            });
                          },
                          child: Container(
                            margin: EdgeInsets.only(bottom: 5),
                            child: Material(
                              color: selectedCategory == widget.categories[index]?kPrimaryColor:null,
                              shape: RoundedRectangleBorder(
                                borderRadius: roundedRadiusBy10,
                              ),
                              child: Padding(
                                padding: EdgeInsets.all(15.0),
                                child: Center(
                                  child: Text(widget.categories[index]["name"],style:
                                  textNormalWhiteStyle.copyWith(color:
                                  selectedCategory == widget.categories[index]?kWhiteColor:
                                  kTextColor,fontSize: getWidth(context)<600 ?10:12),),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  )
                ],
              ),
            ),
        Expanded(
              child: widget.dashboards.isNotEmpty?
              Scrollbar(
                controller: controller,
                thumbVisibility: true,
                child: GridView.builder(
                  controller: controller,
                  itemCount: dashboards.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: getWidth(context)<600 ?3:
                      getWidth(context)<1000?5:7),
                  itemBuilder: (BuildContext context, int index) {
                    return InkWell(
                      onTap:
                      () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => DashboardDetailsPage(dashboard: dashboards[index],)));
                      },
                      child: Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: roundedRadiusBy10,
                        ),
                        child: Padding(padding: paddingBy10,
                          child: Center(
                            child: Text(dashboards[index]["dashboard_name"],
                              textAlign: TextAlign.center,style: textNormalWhiteStyle.copyWith(
                                fontSize: getWidth(context)<600?10:12,
                                color: kTextColor
                              ),),
                          ),
                        ),
                      ),
                    );
                  },

                 ),
              ):Center(child: Text("..."),),
            )
          ],
        ),);
  }
}
