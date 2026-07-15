// widgets/components/data_grid_component.dart
import 'package:flutter/material.dart';
import 'package:resturantpos/constants.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:syncfusion_flutter_core/theme.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';

class ReusableDataGrid extends StatelessWidget {
  final List<String> columnNames;
  final DataGridSource dataSource;
  final void Function(DataGridCellTapDetails)? onCellTap;
  final void Function(DataGridCellLongPressDetails)? onCellLongPress;
  final void Function(DataGridCellDoubleTapDetails)? onCellDoubleTap;
  final ScrollController? verticalScrollController;
  final DataGridController? controller;
  final bool? allowFiltering;
  final bool? allowSort;
  final bool? centerTitle;
  final ColumnWidthMode? columnWidthMode;
  final double? rowHeight;
  final double? headerRowHeight;
  final SelectionMode? selectionMode;
  /// When true, grid expands vertically to fill the parent (e.g. full-screen summary).
  final bool fillHeight;
  final EdgeInsetsGeometry gridPadding;
  final double borderRadius;

  const ReusableDataGrid({
    Key? key,
    required this.columnNames,
    required this.dataSource,
    this.onCellTap,
    this.onCellLongPress,
    this.onCellDoubleTap,
    this.verticalScrollController,
    this.controller,
    this.allowFiltering,
    this.allowSort,
    this.centerTitle,
    this.columnWidthMode,
    this.rowHeight,
    this.headerRowHeight,
    this.selectionMode,
    this.fillHeight = false,
    this.gridPadding = const EdgeInsets.all(kPaddingMedium),
    this.borderRadius = 12.0,
  }) : super(key: key);
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isPhone = size.width < 600;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final headerBg = theme.cardColor;
    final headerTextColor = kTextColor;
    final gridLine = theme.dividerColor.withValues(alpha: 0.4);
    final resolvedRowHeight = rowHeight ?? (isPhone ? 36.0 : 38.0);
    final resolvedHeaderHeight = headerRowHeight ?? (isPhone ? 38.0 : 40.0);
    final resolvedColumnWidthMode = columnWidthMode ?? ColumnWidthMode.fill;
    final resolvedShrinkWrap = fillHeight ? false : true;

    return Padding(
      padding: gridPadding,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: headerBg, // Prevents drop shadow from bleeding through transparent rows
            boxShadow: const [
              BoxShadow(
                  color: Color(0x18000000),
                  blurRadius: 12,
                  offset: Offset(0, 6)),
            ],
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          child: SfDataGridTheme(
            data: SfDataGridThemeData(
              headerColor: headerBg,
              gridLineColor: gridLine,
              gridLineStrokeWidth: 0.7,
              rowHoverColor: colorScheme.primary.withValues(alpha: 0.10),
              selectionColor:
                  Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
              sortIconColor: headerTextColor,
              filterIcon: Icon(Icons.filter_alt_outlined,
                  color: headerTextColor, size: 16),
              sortIcon: Icon(Icons.keyboard_arrow_down_rounded,
                  color: headerTextColor, size: 16),
            ),
            child: SfDataGrid(
              verticalScrollController: verticalScrollController,
              controller: controller,
              source: dataSource,
              onCellTap: onCellTap,
              onCellLongPress: onCellLongPress,
              onCellDoubleTap: onCellDoubleTap,
              allowSorting: allowSort == true,
              allowFiltering: allowFiltering == true,
              headerGridLinesVisibility: GridLinesVisibility.both,
              gridLinesVisibility: GridLinesVisibility.both,
              showHorizontalScrollbar: true,
              showVerticalScrollbar: true,
              isScrollbarAlwaysShown: true,
              highlightRowOnHover: true,
              columnWidthMode: resolvedColumnWidthMode,
              rowHeight: resolvedRowHeight,
              headerRowHeight: resolvedHeaderHeight,
              columns: columnNames.map((name) {
                final lname = name.toLowerCase();
                final isNumericCol = lname == 'total' ||
                    lname == 'discount' ||
                    lname == 'quantity' ||
                    lname == 'amount' ||
                    lname.contains('price') ||
                    lname.contains('cost') ||
                    lname.contains('tax') ||
                    lname.contains('starting amount') ||
                    lname.contains('actual amount') ||
                    lname == 'difference';

                double minWidth = 80.0;
                if (name == 'image' || name == 'summary_col_table_image') {
                  minWidth = 76.0;
                } else if (name == 'name' || name == 'product name') {
                  minWidth = 150.0;
                } else if (name == 'ingredients') {
                  minWidth = 220.0;
                } else if (name == 'barcode' || name == 'upc_sku') {
                  minWidth = 120.0;
                } else if (name == 'Station ID' || name == 'Cash Tray' || name == 'Branch ID') {
                  minWidth = 130.0;
                } else if (name == 'Total Starting Amount' ||
                    name == 'Total Actual Amount') {
                  minWidth = 140.0;
                } else if (name == 'Starting Time' || name == 'End Time') {
                  minWidth = 100.0;
                } else if (name.contains('price') ||
                    name.contains('cost') ||
                    name.contains('tax')) {
                  minWidth = 100.0;
                } else if (name.contains('requires') || name.contains('use_')) {
                  minWidth = 110.0;
                }

                return GridColumn(
                  columnName: name,
                  minimumWidth: minWidth,
                  label: Container(
                    alignment: centerTitle == true
                        ? Alignment.center
                        : (isNumericCol
                            ? Alignment.centerRight
                            : Alignment.centerLeft),
                    padding: EdgeInsets.symmetric(horizontal: kPaddingSmall),
                    child: LocaleText(
                      name,
                      style: TextStyle(
                          color: headerTextColor,
                          fontSize: isPhone ? 12 : 13,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                );
              }).toList(),
              selectionMode: selectionMode ?? SelectionMode.single,
              showSortNumbers: true,
              shrinkWrapRows: resolvedShrinkWrap,
              frozenRowsCount: 0,
            ),
          ),
        ),
      ),
    );
  }
}
