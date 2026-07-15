import 'package:flutter/material.dart';
import 'package:resturantpos/constants.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';

class InventoriesDataSource extends DataGridSource {
  /// Creates the employee data source class with required details.
  final BuildContext context;
  InventoriesDataSource({required List inventories, required BuildContext this.context}) {
    branchData = inventories.map<DataGridRow>((inventory)  { return DataGridRow(cells: [
      DataGridCell<String>(columnName: 'Name', value: inventory["name"]??""),
     ]
      );
  }
    )
        .toList();
  }
  List<DataGridRow> branchData = [];
  @override
  List<DataGridRow> get rows => branchData;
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
            ):Container(
            alignment: Alignment.center,
            padding: EdgeInsets.all(kPaddingSmall),
            child: Text(e.value.toString(),
            )
            );
        }).toList());

  }
}