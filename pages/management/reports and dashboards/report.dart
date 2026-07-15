import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:resturantpos/constants.dart';
import 'package:resturantpos/global/global_functions.dart';
import 'package:resturantpos/pages/management/reports and dashboards/report_details.dart';

class Reports extends StatefulWidget {
  const Reports({super.key, required this.reports, required this.categories});
  final List reports;
  final List categories;
  @override
  State<Reports> createState() => _ReportsState();
}
class _ReportsState extends State<Reports> {
  ScrollController controller = ScrollController();
  List reports =[];
  Map ? selectedCategory;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    reports = widget.reports.where((element)=>element["report_module_id"]!="00000000-0000-0000-0000-000000000000").toList();
  }
  @override
  Widget build(BuildContext context) {
    // Navigator.pop(context);
    return  Container(
      padding: paddingBy10,
      height:getHeight(context)-kToolbarHeight,
      child:Row(
        children: [
          Container(
            width: 100,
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
                          });
                          reports  = widget.reports.where((report)=> report["report_module_id"]== selectedCategory!["reportModuleId"]).toList();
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
                                textNormalWhiteStyle.copyWith(
                                  fontSize:  getWidth(context)<600 ?10:12,
                                  color:
                                selectedCategory == widget.categories[index]?kWhiteColor:kTextColor,
                                ),),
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
            child: widget.reports.isNotEmpty?
            Scrollbar(
              controller: controller,
              thumbVisibility: true,
              child: GridView.builder(
                itemCount: reports.length,
                controller: controller,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: getWidth(context)<600 ?3:
                    getWidth(context)<1000?5:7),
                itemBuilder: (BuildContext context, int index) {
                  return InkWell(
                    onTap: (){
                      Navigator.push(context, MaterialPageRoute(builder: (_) => ReportDetailsPage(report: reports[index],)));
                    },
                    child: Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: roundedRadiusBy10,
                      ),
                      child: Padding(padding: paddingBy10,
                        child: Center(
                          child: Text(reports[index]["reportName"]??"",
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
