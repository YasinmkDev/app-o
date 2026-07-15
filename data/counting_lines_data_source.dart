import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';
import 'package:resturantpos/constants.dart';

class CountingLinesDataSource extends DataGridSource {
  final List countingLines;

  CountingLinesDataSource({required this.countingLines}) {
    _rows = countingLines.map<DataGridRow>((line) {
      return DataGridRow(cells: [
        DataGridCell<String>(columnName: 'ItemName', value: (line['itemName'] ?? line['name'] ?? '').toString()),
        DataGridCell<String>(columnName: 'Physical Quantity', value: (line['physicalQuantity'] ?? line['quantity'] ?? '').toString()),
        DataGridCell<String>(columnName: 'Barcode', value: (line['barcode'] ?? line['itemBarcode'] ?? '').toString()),
        DataGridCell<String>(columnName: 'Price', value: (line['price'] ?? '').toString()),
        DataGridCell<String>(columnName: 'Price with tax', value: (line['priceWithTax'] ?? line['price_with_tax'] ?? 0).toString()),
        DataGridCell<String>(columnName: 'Cost', value: (line['cost'] ?? line['averageCost'] ?? 0).toString()),
        DataGridCell<String>(columnName: 'Position', value: (line['position'] ?? line['wmsPosition'] ?? '').toString()),
      ]);
    }).toList();
  }

  List<DataGridRow> _rows = [];

  @override
  List<DataGridRow> get rows => _rows;

  @override
  DataGridRowAdapter buildRow(DataGridRow row) {
    return DataGridRowAdapter(
      cells: row.getCells().map<Widget>((e) {
        return Row(
          children: [
            Text(
              e.value?.toString() ?? '',
              style: textNormalBlackStyle.copyWith(fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        );
      }).toList(),
    );
  }
}
