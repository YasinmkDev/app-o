import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:resturantpos/pages/management/customer%20management/add_or_edit_customer.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';
import '../global/global_vars.dart';
import '../repositories/customer_repository.dart';
import 'package:resturantpos/constants.dart';

class CustomerDataSource extends DataGridSource {
  /// Creates the employee data source class with required details.
  final BuildContext context;
  CustomerDataSource({required List customers, required BuildContext this.context}) {
    customerData = customers.map<DataGridRow>((customer)  { return DataGridRow(cells: [
      DataGridCell<String>(columnName: 'Name', value: customer["firstname"]??""),
      DataGridCell<String>(columnName: 'surname', value: customer["surname"]??"",),
      DataGridCell<String>(columnName: 'mobile', value: customer["contact_mobilephone"]??""),
      DataGridCell<String>(columnName: 'Address', value: customer["address"]??""),
      DataGridCell<Map>(columnName: 'edit', value:customer),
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
            e.columnName == "edit"?
            Row(
              children: [
                IconButton(
                  icon: Icon(Icons.edit),
                  onPressed: () {
                    Navigator.push(
                        context,
                        CupertinoPageRoute(
                            builder: (_) => AddOrEditCustomerPage(
                                customer:
                                (e.value))))
                        .then((_) async {
                      customers = await CustomerRepository()
                          .getAllCustomersByBranch(branchId);
                    });
                  },
                ),
                IconButton(
                  icon: Icon(Icons.delete),
                  onPressed: () {
                  },
                ),
              ],
            ):
            Row(
              children: [
                Text(e.value.toString(),
                  style: e.columnName == "Status"?TextStyle(color: e.value == "Busy"?kOrangeColor:kGreenColor):null,),
              ],
            );
        }).toList());

  }
}