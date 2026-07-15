
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';
import '../constants.dart';

class QuantitiesDataSource extends DataGridSource {
  /// Creates the employee data source class with required details.
  QuantitiesDataSource({required List<Map<int, double>> quantities, required Map selectedBranch,required Map selectedBalance}) {
    _employeeData = quantities.map<DataGridRow>((entry) {
      return DataGridRow(cells:[
        DataGridCell(columnName:'Branch', value: selectedBranch["name"]),
        DataGridCell(columnName:'inventory quantity', value: selectedBalance["balance"]),
      ...entry.entries.map((e) {
        return DataGridCell(columnName: e.key.toString(), value: e.value);
      }),]
        // DataGridCell<String>(columnName: 'Purchased quantity', value: selectedInventory!=null?selectedInventory!["name"] : ""),
        // DataGridCell<String>(columnName: 'Refund quantity', value: inventory!["order_no"].toString()),
        // DataGridCell<String>(columnName:'Return quantity', value: (inventory["balance"]-inventory["quantity"] ).toString()),
      );
    }).toList();
  }

  List<DataGridRow> _employeeData = [];

  @override
  List<DataGridRow> get rows => _employeeData;

  @override
  DataGridRowAdapter buildRow (DataGridRow row) {
    return DataGridRowAdapter(
        cells: row.getCells().map<Widget>((e) {
      return Container(
        alignment: Alignment.center,
        padding: EdgeInsets.all(kPaddingSmall),
        child:Text(
          e.value.toString(),style: textNormalStyle.copyWith(fontSize: 12),textAlign: TextAlign.center,),
      );
    }).toList());
  }
}
