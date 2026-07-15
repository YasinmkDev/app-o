import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:resturantpos/constants.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';

class ProductDataSource extends DataGridSource {
  /// Creates the employee data source class with required details.
  /// [wrapCell] when non-null is called with (index, cellWidget) for every cell so the whole row can be wrapped (e.g. each cell in Draggable).
  ProductDataSource({
    required List products,
    Widget Function(int index, Widget cell)? wrapCell,
  })  : _products = products,
        _wrapCell = wrapCell {
    _employeeData = products.map<DataGridRow>((product) {
      return DataGridRow(cells: [
        DataGridCell<String>(columnName: 'image', value: product["item_image"]),
        DataGridCell<String>(columnName: 'Name', value: product["name"] ?? ""),
        DataGridCell<String>(
            columnName: 'upc_sku', value: product["upc_sku"] ?? ""),
        DataGridCell<String>(
            columnName: 'Table Time', value: product["barcode"] ?? ""),
      ]);
    }).toList();
  }

  final List _products;
  final Widget Function(int index, Widget cell)? _wrapCell;
  List<DataGridRow> _employeeData = [];

  @override
  List<DataGridRow> get rows => _employeeData;

  @override
  DataGridRowAdapter buildRow(DataGridRow row) {
    final index = _employeeData.indexOf(row);
    final cells = row.getCells().map<Widget>((e) {
      // Fill the whole cell for hit-testing so Draggable (wrapCell) works from
      // any column — a plain Container+Align only hits the small text/image area.
      final Widget inner = e.columnName == "image"
          ? Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (e.value != null && e.value.toString().isNotEmpty)
                  ClipRRect(
                    borderRadius: roundedRadiusBy5,
                    child: Image.memory(
                      base64Decode(
                        e.value.toString().contains(',')
                            ? e.value.toString().split(',').last
                            : e.value.toString(),
                      ),
                      fit: BoxFit.cover,
                      width: 50,
                      height: 50,
                    ),
                  )
                else
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: kGreyColor.withValues(alpha: 0.2),
                      borderRadius: roundedRadiusBy5,
                    ),
                    child: Icon(
                      Icons.inventory_2_outlined,
                      color: kGreyColor.withValues(alpha: 0.4),
                      size: 25,
                    ),
                  ),
              ],
            )
          : Text(
              e.value.toString(),
              style: textNormalStyle.copyWith(fontSize: textSmallStyle.fontSize),
              textAlign: TextAlign.center,
            );

      Widget cellContent = SizedBox.expand(
        child: ColoredBox(
          color: kTransparentColor,
          child: Align(
            alignment: Alignment.center,
            child: inner,
          ),
        ),
      );
      if (_wrapCell != null && index >= 0 && index < _products.length) {
        cellContent = _wrapCell!(index, cellContent);
      }
      return cellContent;
    }).toList();
    return DataGridRowAdapter(cells: cells);
  }
}
