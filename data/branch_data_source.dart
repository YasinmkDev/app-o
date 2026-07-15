import 'package:flutter/material.dart';
import 'package:resturantpos/constants.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';

class BranchDataSource extends DataGridSource {
  /// Creates the employee data source class with required details.
  final BuildContext context;
  BranchDataSource({required List branches, required BuildContext this.context}) {
    branchData = branches.map<DataGridRow>((branch)  { return DataGridRow(cells: [
      DataGridCell<String>(columnName: 'Name', value: branch["name"]??""),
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
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(e.value.toString(),textAlign: TextAlign.center,
                  ),
                ),
              ],
            )
            );
        }).toList());

  }
}