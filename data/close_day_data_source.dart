import 'package:flutter/material.dart';
import 'package:resturantpos/utils.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';
import 'package:resturantpos/constants.dart';

class CloseDayDataSource extends DataGridSource {
  /// Creates the employee data source class with required details.
  final BuildContext context;
  CloseDayDataSource({required List moneyCounts, required BuildContext this.context}) {
    customerData = moneyCounts.map<DataGridRow>((moneyCount)  { return DataGridRow(cells: [
      DataGridCell<String>(columnName: 'mcNumber', value: moneyCount["moneyCountNO"].toString()),
      DataGridCell<String>(columnName: 'totalAmount', value: moneyCount["totalAmount"].toString(),),
      DataGridCell<String>(columnName: 'totalStarted', value: moneyCount["totalStarted"].toString()),
      DataGridCell<String>(columnName: 'totalFinishPhysical', value: moneyCount["totalFinishPhysical"].toString()),
      DataGridCell<String>(columnName: 'Date', value: (Utils.formatDate(DateTime.parse(moneyCount["date"]))).toString()),
      DataGridCell<String>(columnName: 'StartingTime', value: (moneyCount["startingTime"]).toString().substring(11,moneyCount["startingTime"].length-6)),
      DataGridCell<String>(columnName: 'EndTime', value: (moneyCount["endTime"]).toString().substring(11,moneyCount["startingTime"].length-6)),
      DataGridCell<int>(columnName: 'status', value: moneyCount["status"],),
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
            }else if(e.value ==0){
              status = "Open";
            }
          }
          return
            e.columnName == "status"?
                Row(
                  children: [
                    Text(status),
                  ],
                )
                :Row(
                  children: [
                    Text(e.value.toString(),
                    ),
                  ],
                );
        }).toList());

  }

}