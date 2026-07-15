import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:resturantpos/utils.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';
import '../global/global_vars.dart';

class MoneyCountListDataSource extends DataGridSource {
  /// Creates the employee data source class with required details.
  final BuildContext context;
  int index = 0;
  MoneyCountListDataSource({required List moneyCountLists, required BuildContext this.context}) {
    data = moneyCountLists.where((element) => element["theoreticalAmount"]>0).map<DataGridRow>((moneyCountList)  {
      index+=1;
      Map paymentType = paymentTypes.firstWhere((element) => element["payments_type_id"]==moneyCountList["paymentsTypeId"],orElse: ()=>{});
      // print(paymentType);
      return DataGridRow(cells: [
      DataGridCell<String>(columnName: 'Name', value: paymentType["payments_type_name"].toString(),),
      DataGridCell<String>(columnName: 'Amount', value: moneyCountList["theoreticalAmount"].toString()),
     ]
      );
  }
    )
          .toList();
  }
  List<DataGridRow> data = [];
  @override
  List<DataGridRow> get rows => data;
  @override
  DataGridRowAdapter buildRow(DataGridRow row) {
    return DataGridRowAdapter(
        cells: row.getCells().map<Widget>((e) {
          return
          e.columnName == "Amount"?
          Row(
            children: [
              Text(Utils.formatCurrency("c",double.parse(e.value)),
              ),
            ],
          )
              :
           Row(
             children: [
               Text(e.value.toString(),
               ),
             ],
           );
        }).toList());
  }
}