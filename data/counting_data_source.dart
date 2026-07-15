import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';
import 'package:resturantpos/constants.dart';
import 'package:resturantpos/utils.dart';

class CountingDataSource extends DataGridSource {
  final List countings;

  CountingDataSource({required this.countings}) {
    _rows = countings.map<DataGridRow>((c) {
      final status = c['status'] ?? 0;
      final statusStr = status == 0 ? 'Open' : (status == 1 ? 'In progress' : 'Closed');
      final dateRaw = c['inventoryDate'];
      String dateStr = (dateRaw ?? '').toString();
      if (dateStr.isNotEmpty) {
        try {
          final dt = DateTime.parse(dateStr);
          dateStr = Utils.formatDate(dt);
        } catch (_) {}
      }
      return DataGridRow(cells: [
        DataGridCell<String>(columnName: 'Status', value: statusStr),
        DataGridCell<String>(columnName: 'Date', value: dateStr),
        DataGridCell<String>(columnName: 'Description', value: (c['description'] ?? '').toString()),
        DataGridCell<String>(columnName: 'Reason', value: (c['reason'] ?? '').toString()),
        DataGridCell<String>(columnName: 'Inventory No', value: (c['inventoryNo'] ?? '').toString()),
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
