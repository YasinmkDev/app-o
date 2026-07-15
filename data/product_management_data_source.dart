import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:resturantpos/constants.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';

class ProductManagementDataSource extends DataGridSource {
  /// Creates the product management data source with all required columns.
  ProductManagementDataSource({required List products}) {
    _buildRows(products);
  }

  List<DataGridRow> _rows = [];

  void _buildRows(List products) {
    if (products.isEmpty) {
      _rows = [];
      notifyListeners();
      return;
    }

    _rows = products.map<DataGridRow>((product) {
      final Map<String, dynamic> p = Map<String, dynamic>.from(product);

      String boolToYesNo(dynamic v) {
        if (v == null) return 'No';
        if (v is bool) return v ? 'Yes' : 'No';
        if (v is String) {
          return (v.toLowerCase() == 'true' || v == '1') ? 'Yes' : 'No';
        }
        return 'No';
      }

      // Ensure all 13 cells are created in the correct order
      return DataGridRow(cells: [
        DataGridCell<String>(
            columnName: 'name', value: (p['name'] ?? '').toString()),
        DataGridCell<String>(
            columnName: 'upc_sku', value: (p['upc_sku'] ?? '').toString()),
        DataGridCell<String>(
            columnName: 'barcode', value: (p['barcode'] ?? '').toString()),
        DataGridCell<String>(
            columnName: 'price', value: (p['price'] ?? '').toString()),
        DataGridCell<String>(
            columnName: 'price_with_tax',
            value: (p['pricewithTax'] ?? p['price_with_tax'] ?? '').toString()),
        DataGridCell<String>(
            columnName: 'cost', value: (p['cost'] ?? '').toString()),
        DataGridCell<String>(
            columnName: 'tax', value: (p['tax'] ?? '').toString()),
        DataGridCell<String>(
            columnName: 'min_price',
            value: (p['minimumPrice'] ?? p['min_price'] ?? '').toString()),
        DataGridCell<String>(
            columnName: 'max_price',
            value: (p['maximumPrice'] ?? p['max_price'] ?? '').toString()),
        DataGridCell<String>(
            columnName: 'requires_quantity',
            value: boolToYesNo(p['requires_quantity'])),
        DataGridCell<String>(
            columnName: 'use_modifiers',
            value: boolToYesNo(p['use_modifiers'])),
        DataGridCell<String>(
            columnName: 'use_matrix', value: boolToYesNo(p['use_matrix'])),
      ]);
    }).toList();
    notifyListeners();
  }

  @override
  List<DataGridRow> get rows => _rows;

  @override
  DataGridRowAdapter buildRow(DataGridRow row) {
    return DataGridRowAdapter(
      cells: row.getCells().map<Widget>((e) {
        return Container(
          alignment: Alignment.center,
          child:
          // e.columnName == "image"
          //     ? Row(
          //         children: [
          //           e.value != null && e.value.toString().trim().isNotEmpty
          //               ? ClipRRect(
          //                   borderRadius: roundedRadiusBy5,
          //                   child: Image.memory(
          //                     base64Decode(e.value.toString().trim()),
          //                     fit: BoxFit.cover,
          //                     width: 50,
          //                     height: 50,
          //                     errorBuilder: (context, error, stackTrace) {
          //                       return Container(
          //                         width: 50,
          //                         height: 50,
          //                         color: kGreyColor.withValues(alpha: 0.2),
          //                         child: const Icon(
          //                           Icons.broken_image,
          //                           size: 24,
          //                           color: kGreyColor,
          //                         ),
          //                       );
          //                     },
          //                   ),
          //                 )
          //               : SizedBox.shrink(),
          //         ],
          //       )
          //     :
          Row(
                  children: [
                    Text(
                      e.value?.toString() ?? '',
                      style: textNormalStyle.copyWith(fontSize: textSmallStyle.fontSize),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
        );
      }).toList(),
    );
  }
}
