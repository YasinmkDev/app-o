import 'package:flutter/material.dart';
import 'package:resturantpos/constants.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';

class WmsEntriesDataSource extends DataGridSource {
  final BuildContext context;
  final List wmsEntries;

  WmsEntriesDataSource({
    required this.wmsEntries,
    required this.context,
  }) {
    _rows = wmsEntries.map<DataGridRow>((entry) {
      return DataGridRow(cells: [
        DataGridCell<String>(
            columnName: 'Position', value: (entry['position'] ?? '').toString()),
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
        return Container(
          alignment: Alignment.center,
          padding: EdgeInsets.all(kPaddingSmall),
          child: Text(e.value?.toString() ?? ''),
        );
      }).toList(),
    );
  }
}
