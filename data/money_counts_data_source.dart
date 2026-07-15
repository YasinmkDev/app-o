import 'package:flutter/material.dart';
import 'package:resturantpos/utils.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';
import '../global/global_vars.dart';
import 'package:resturantpos/constants.dart';

class MoneyCountsDataSource extends DataGridSource {
  /// Creates the employee data source class with required details.
  final BuildContext context;
  // final Function onCloseClicked;
  MoneyCountsDataSource({required List moneyCounts, required BuildContext this.context}) {
    customerData = moneyCounts.map<DataGridRow>((moneyCount)  { return DataGridRow(cells: [
      DataGridCell<int>(columnName: 'status', value: moneyCount["status"],),
      DataGridCell<String>(columnName: 'Date', value: (Utils.formatDateAndTime(DateTime.parse(moneyCount["date"]))).toString()),
      DataGridCell<String>(columnName: 'mcNumber', value: moneyCount["moneyCountNO"].toString()),
      DataGridCell<String>(columnName: 'totalAmount', value: moneyCount["totalAmount"].toString(),),
      DataGridCell<String>(columnName: 'totalStarted', value: moneyCount["totalStarted"].toString()),
      DataGridCell<String>(columnName: 'totalFinishPhysical', value: moneyCount["totalFinishPhysical"].toString()),
      DataGridCell<String>(columnName: 'StartingTime', value: (moneyCount["startingTime"]).toString().substring(11,moneyCount["startingTime"].length-6)),
      DataGridCell<String>(columnName: 'EndTime', value: (moneyCount["endTime"]).toString().substring(11,moneyCount["startingTime"].length-6)),
     ]
      );
  }
    )
          .toList();
  }
  List<DataGridRow> customerData = [];
  @override
  List<DataGridRow> get rows => customerData;
  @override
  DataGridRowAdapter buildRow(DataGridRow row) {
    Color getBackgroundColor() {
        return kGreyColor;
    }
    return DataGridRowAdapter(
      // color: getBackgroundColor(),
        cells: row.getCells().map<Widget>((e) {
          String status = "";
          if(e.columnName == "status"){
            if(e.value == 2){
            status = "Closed";
            }else if(e.value ==0 || e.value == 1){
              status = "Open";
            }
          }
          return
            e.columnName == "status"?
                Row(
                  children: [
                    Text(status,style: TextStyle(fontSize: isMobileView?8:12),),
                    // sizedBoxWidth(5),
                    // e.value ==0 || e.value == 1?
                    //     Expanded(child: SizedBox(
                    //       height: 40,
                    //       child: CustomButton(
                    //          padding: 5,
                    //           borderRadius: 10,
                    //           onTap:(){
                    //            onCloseClicked();
                    //            },
                    //           widget: Center(child:LocaleText("Close",
                    //             style: TextStyle(color: kWhiteColor,fontSize: isMobileView?8:12),))),
                    //     )):SizedBox.shrink()
                  ],
                )
                :  e.columnName == "totalAmount" || e.columnName == "totalStarted" || e.columnName == "totalFinishPhysical"?
            Row(
              children: [
                Text(Utils.formatCurrency("c",double.parse(e.value)),
                ),
              ],
            )
                : Row(
                  children: [
                    Text(e.value.toString(),
                      style:  TextStyle(fontSize: isMobileView?10:12),
                    ),
                  ],
                );
        }).toList());

  }


}