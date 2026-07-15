
import 'package:flutter/material.dart';
import 'package:resturantpos/constants.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';

class MatrixDataSource extends DataGridSource {
  /// Creates the employee data source class with required details.
  MatrixDataSource({required List matrixes}) {
    _employeeData = matrixes.map<DataGridRow>((matrix) {
      final name = matrix["matrix_atributes_name"] ??
          matrix["matrixAttributesName"] ??
          matrix["matrix_attributes_name"] ??
          "";
      return DataGridRow(cells: [
        DataGridCell<String>(columnName: 'Name', value: name.toString()),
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
      return Row(
        children: [
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(kPaddingSmall),
              child: Text(
                e.value.toString(),style: textNormalStyle.copyWith(fontSize: 12),textAlign: TextAlign.center,),
            ),
          ),
        ],
      );
    }).toList());
  }
}
