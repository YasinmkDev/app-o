import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:resturantpos/constants.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';

class OrderLinesDataSource extends DataGridSource {
  final BuildContext context;
  /// Creates the employee data source class with required details.
  OrderLinesDataSource({required List orderLines,required this.context, }) {
    orderLineData = orderLines.map<DataGridRow>((orderLine)  { return DataGridRow(cells: [
      DataGridCell<String>(columnName: 'product name', value: orderLine["product_name"]??""),
      DataGridCell<String>(columnName: 'barcode', value: orderLine["barcode"]??""),
      DataGridCell<String>(columnName: 'quantity', value: (orderLine["quantity"]??0).toString(),),
      DataGridCell<String>(columnName: 'cost', value: (orderLine["cost"]??0).toString(),),
      DataGridCell<String>(columnName: 'price', value: (orderLine["price"]??0).toString(),),
      DataGridCell<String>(columnName: 'Price with tax', value: (orderLine["pricewithTax"]??0).toString(),),
      DataGridCell<String>(columnName: 'discount', value: (orderLine["discount"]??0).toString(),),
      DataGridCell<String>(columnName: 'ingredients', value: getIngredientsText(orderLine),),
      DataGridCell<String>(columnName: 'total', value: (orderLine["total"]??0).toString(),),
      DataGridCell<String>(columnName: 'tax', value: (orderLine["tax"]??0).toString(),),
     ]
      );
  }
    )
        .toList();
  }
  List<DataGridRow> orderLineData = [];

  static String getIngredientsText(dynamic orderLine) {
    if (orderLine is! Map) return "";
    final note = (orderLine["product_description"] ?? orderLine["note"] ?? "").toString();
    if (note.contains("__ING__")) {
      final parts = note.split("__ING__");
      if (parts.length > 1) {
        try {
          final j = jsonDecode(parts[1]);
          final w = List<dynamic>.from(j["w"] ?? []);
          final o = List<dynamic>.from(j["o"] ?? []);
          final a = List<dynamic>.from(j["a"] ?? []);
          final List<String> result = [];
          if (w.isNotEmpty) result.add("With: ${w.join(', ')}");
          if (o.isNotEmpty) result.add("Without: ${o.join(', ')}");
          if (a.isNotEmpty) result.add("Aside: ${a.join(', ')}");
          return result.join(" | ");
        } catch (_) {}
      }
    }
    return "";
  }

  @override
  List<DataGridRow> get rows => orderLineData;

  @override
  DataGridRowAdapter buildRow(DataGridRow row) {
    // Subtle zebra striping for readability (matches the orders grid).
    final int rowIndex = orderLineData.indexOf(row);
    final Color rowColor = rowIndex.isOdd
        ? kPrimaryColor.withValues(alpha: 0.03)
        : Theme.of(context).colorScheme.surface;

    // Text columns left-align and may wrap to 2 lines; everything else is
    // numeric and right-aligns. Alignment-based cells avoid the fixed-width
    // Container that caused vertical overflow at small row heights.
    const textCols = {'product name', 'barcode', 'ingredients'};

    return DataGridRowAdapter(
      color: rowColor,
      cells: row.getCells().map<Widget>((e) {
        final name = e.columnName;
        final isText = textCols.contains(name);
        final raw = e.value?.toString().trim() ?? "";
        final display = raw.isEmpty ? "—" : raw;
        final isProduct = name == 'product name';

        return Container(
          alignment: isText ? Alignment.centerLeft : Alignment.centerRight,
          padding:
              const EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 4),
          child: Text(
            display,
            textAlign: isText ? TextAlign.left : TextAlign.right,
            maxLines: isText ? 2 : 1,
            overflow: TextOverflow.ellipsis,
            style: textSmallStyle.copyWith(
              color: raw.isEmpty ? kGreyColor : kTextColor,
              fontWeight: isProduct ? FontWeight.w600 : FontWeight.w400,
              fontFeatures:
                  isText ? null : const [FontFeature.tabularFigures()],
            ),
          ),
        );
      }).toList(),
    );
  }
}