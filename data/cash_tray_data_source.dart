import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';

class CashTrayDataSource extends DataGridSource {
  /// Creates the employee data source class with required details.
  final BuildContext context;
  CashTrayDataSource({required List cashTrays, required BuildContext this.context}) {
    cashTrayData = cashTrays.map<DataGridRow>((cashTray)  { return DataGridRow(cells: [
      DataGridCell<String>(columnName: 'Name', value: cashTray["name"]??""),
     ]
      );
  }
    )
        .toList();
  }
  List<DataGridRow> cashTrayData = [];
  @override
  List<DataGridRow> get rows => cashTrayData;
  @override
  DataGridRowAdapter buildRow(DataGridRow row) {
    return DataGridRowAdapter(
        cells: row.getCells().map<Widget>((e) {
          return
            e.columnName == "icon"?
            Row(
              children: [
                IconButton(
                  icon: Icon(Icons.edit),
                  onPressed: () {
                    // Navigator.push(
                    //     context,
                    //     CupertinoPageRoute(
                    //         builder: (_) => EditCustomer(
                    //             customer:
                    //             Customer.fromJson(e.value))))
                    //     .then((value) => () async {
                    //   customers =
                    //   await getAllCustomers();
                    // });
                    // Handle edit action
                  },
                ),
                IconButton(
                  icon: Icon(Icons.delete),
                  onPressed: () {

                  },
                ),
              ],
            ):Row(
              children: [
                Text(e.value.toString(),
                ),
              ],
            );
        }).toList());

  }
}