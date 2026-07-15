import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';

class StationDataSource extends DataGridSource {
  /// Creates the employee data source class with required details.
  final BuildContext context;
  StationDataSource({required List stations, required BuildContext this.context}) {
    stationData = stations.map<DataGridRow>((station)  {return DataGridRow(cells: [
      DataGridCell<String>(columnName: 'Name', value: station["name"]??""),
     ]
      );
  }
    )
        .toList();
  }
  List<DataGridRow> stationData = [];
  @override
  List<DataGridRow> get rows => stationData;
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
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(e.value.toString(),textAlign: TextAlign.center,
                  ),
                ),
              ],
            );
        }).toList());

  }
}