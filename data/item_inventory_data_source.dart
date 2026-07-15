
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';
import '../constants.dart';
import '../global/global_vars.dart';
import '../utils.dart';

class ItemInventoryDataSource extends DataGridSource {
  /// Creates the employee data source class with required details.
  ItemInventoryDataSource({required List itemInventories, required String itemId}) {
    _employeeData = itemInventories.map<DataGridRow>((inventory) {
      Map  ? item = items.firstWhere((element)=>element["item_id"]==itemId,orElse: ()=>null);
      Map? matrix  =  matrixes.firstWhere((element)=>element["item_id"]==itemInventories.first["item_id"],orElse: ()=>null);
      return DataGridRow(cells: [
          DataGridCell<String>(columnName:'Entry Type', value: EntryTypes.values[inventory["entry_type"]].name),
        DataGridCell<String>(columnName: 'Date', value:(Utils.formatDate(DateTime.parse(inventory["transaction_date"])))),
        DataGridCell<String>(columnName: 'Barcode', value: item?["barcode"] ?? ""),
        DataGridCell<String>(columnName: 'Name', value: item?["name"] ?? ""),
        DataGridCell<String>(columnName: 'Matrix', value: matrix!=null?matrix["matrix_atributes_name"] : ""),
        DataGridCell<String>(columnName: 'Inventory', value: selectedInventory!=null?selectedInventory!["name"] : ""),
        DataGridCell<String>(columnName: 'Order No', value: inventory!["order_no"].toString()),
        DataGridCell<String>(columnName:'Inventory before', value: (inventory["balance"]-inventory["quantity"] ).toString()),
        DataGridCell<String>(columnName:'Quantity', value: (inventory["quantity"] ).toString()),
        DataGridCell<String>(columnName:'Balance', value: (inventory["balance"] ).toString()),
      ]);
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
