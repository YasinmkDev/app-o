import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:resturantpos/constants.dart';
import 'package:resturantpos/utils.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';
import '../global/global_vars.dart';

class PaymentsDataSource extends DataGridSource {
  /// Creates the employee data source class with required details.
  final BuildContext context;
  int index = 0;
  PaymentsDataSource({required List payments, required BuildContext this.context}) {
      data = payments.map<DataGridRow>((payment)  {
      index+=1;
      Map paymentType = paymentTypes.firstWhere((element) => element["payments_type_id"]==payment["payments_type_id"],orElse: ()=>{});
      // print(paymentType);
      return DataGridRow(cells: [
      DataGridCell<String>(columnName: 'Name', value: paymentType["name"]??"",),
      DataGridCell<String>(columnName: 'Amount', value: (payment["totalWithTaxes"]??0).toString()),
     ]
      );
  }
    )
          .toList();
  }
  List<DataGridRow> data = [];
  @override
  List<DataGridRow> get rows => data;
  @override
  DataGridRowAdapter buildRow(DataGridRow row) {
    final int rowIndex = data.indexOf(row);
    final Color rowColor =
        rowIndex.isOdd ? kPrimaryColor.withValues(alpha: 0.03) : kWhiteColor;

    return DataGridRowAdapter(
      color: rowColor,
      cells: row.getCells().map<Widget>((e) {
        final isAmount = e.columnName == "Amount";
        final raw = e.value?.toString().trim() ?? "";
        final display = isAmount
            ? Utils.formatCurrency("c", double.tryParse(raw) ?? 0)
            : (raw.isEmpty ? "—" : raw);

        return Container(
          alignment: isAmount ? Alignment.centerRight : Alignment.centerLeft,
          padding:
              const EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 4),
          child: Text(
            display,
            textAlign: isAmount ? TextAlign.right : TextAlign.left,
            overflow: TextOverflow.ellipsis,
            style: textSmallStyle.copyWith(
              color: (!isAmount && raw.isEmpty) ? kGreyColor : kTextColor,
              fontWeight: isAmount ? FontWeight.w600 : FontWeight.w400,
              fontFeatures:
                  isAmount ? const [FontFeature.tabularFigures()] : null,
            ),
          ),
        );
      }).toList(),
    );
  }
}