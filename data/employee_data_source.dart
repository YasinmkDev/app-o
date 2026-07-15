import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';
import 'package:resturantpos/constants.dart';

class EmployeeDataSource extends DataGridSource {
  final BuildContext context;
  /// Creates the employee data source class with required details.
  EmployeeDataSource({required List employees,required this.context, }) {
    customerData = employees.map<DataGridRow>((employee)  { return DataGridRow(cells: [
      DataGridCell<String>(columnName: 'Name', value: employee["firstName"]??""),
      DataGridCell<String>(columnName: 'surname', value: employee["surName"]??"",),
      DataGridCell<String>(columnName: 'mobile', value: employee["contactMobilePhone"]??""),
      DataGridCell<String>(columnName: 'Address', value: employee["address"]??""),
      DataGridCell<Widget>(columnName: 'icon', value:null),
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
                    //         builder: (_) => EditEmployee(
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
                  style: e.columnName == "Status"?TextStyle(color: e.value == "Busy"?kOrangeColor:kGreenColor):null,),
              ],
            );
        }).toList());

  }
}