import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:resturantpos/constants.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';

class RolesDataSource extends DataGridSource {
  /// Creates the employee data source class with required details.
  RolesDataSource({required List roles}) {
    _employeeData = roles.map<DataGridRow>((role) {
      return DataGridRow(cells: [
        DataGridCell<String>(columnName: 'Name', value: role["roleName"] ?? ""),
        DataGridCell<String>(columnName: 'Description', value: role["roleDescription"] ?? ""),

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
        child: e.columnName == "image"?
        Row(
          children: [
           e.value != null ? ClipRRect(
                borderRadius: roundedRadiusBy5,
                child: Image.memory(base64Decode(e.value),fit: BoxFit.cover,width: 50 ,height: 50,)):SizedBox.shrink(),
          ],
        )
            : Row(
              children: [
                Text(e.value.toString(),style: textNormalStyle.copyWith(fontSize: textSmallStyle.fontSize),textAlign: TextAlign.center,),
              ],
            ),
      );
    }).toList());
  }
}
