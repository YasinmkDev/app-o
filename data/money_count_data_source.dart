import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';

import 'package:resturantpos/constants.dart';
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/utils.dart';

/// Status helpers shared by the cash-tray session table.
String moneyCountStatusText(int status) {
  switch (status) {
    case 0:
    case 1:
      return 'Open';
    case 2:
      return 'Closed';
    case 3:
      return 'Settled';
    default:
      return 'Status $status';
  }
}

Color moneyCountStatusColor(int status) {
  switch (status) {
    case 0:
    case 1:
      return kGreenColor;
    case 2:
      return kRedColor;
    case 3:
      return kBlueColor;
    default:
      return kGreyColor;
  }
}

String _formatMoneyCountTime(dynamic raw) {
  final time = raw?.toString() ?? '';
  if (time.isEmpty) return '-';
  if (time.length > 10) {
    try {
      return time.substring(11, time.length > 16 ? 16 : time.length);
    } catch (_) {}
  }
  return time;
}

double _toDouble(dynamic v) {
  if (v is num) return v.toDouble();
  return double.tryParse(v?.toString() ?? '') ?? 0.0;
}

String _lookupName(List list, String id, List<String> idKeys, List<String> nameKeys) {
  if (id.isEmpty) return '-';
  for (final raw in list) {
    if (raw is! Map) continue;
    final m = Map<String, dynamic>.from(raw);
    final match = idKeys.any((k) => (m[k]?.toString() ?? '') == id);
    if (!match) continue;
    for (final k in nameKeys) {
      final name = m[k]?.toString().trim() ?? '';
      if (name.isNotEmpty) return name;
    }
  }
  return id;
}

String resolveCashTrayDisplayName(dynamic cashTrayId) {
  return _lookupName(
    cashTrays,
    cashTrayId?.toString() ?? '',
    const ['cashTrayId', 'cash_tray_id', 'id', 'accountsId'],
    const ['name', 'description', 'cashTrayName'],
  );
}

String resolveStationDisplayName(dynamic stationId) {
  return _lookupName(
    stations,
    stationId?.toString() ?? '',
    const ['stationConfigId', 'stationId', 'station_id', 'id'],
    const ['name', 'stationName', 'description'],
  );
}

String resolveBranchDisplayName(dynamic branchId) {
  return _lookupName(
    branches,
    branchId?.toString() ?? '',
    const ['branchId', 'branch_id', 'id'],
    const ['name', 'branchName', 'description'],
  );
}

const EdgeInsets _kCellPadding =
    EdgeInsets.symmetric(horizontal: kPaddingSmall);

/// Sessions table source matching the classic cash-tray summary columns.
class MoneyCountSessionsDataSource extends DataGridSource {
  final BuildContext context;

  MoneyCountSessionsDataSource({
    required List moneyCounts,
    required this.context,
  }) {
    _rows = moneyCounts.map<DataGridRow>((mc) {
      final m = mc as Map;
      String dateStr = '-';
      try {
        dateStr = Utils.formatDate(DateTime.parse(m['date'].toString()));
      } catch (_) {}
      final status = (m['status'] is int)
          ? m['status'] as int
          : int.tryParse(m['status']?.toString() ?? '') ?? -1;
      return DataGridRow(cells: [
        DataGridCell<String>(columnName: 'Date', value: dateStr),
        DataGridCell<String>(
            columnName: 'Starting Time',
            value: _formatMoneyCountTime(m['startingTime'])),
        DataGridCell<String>(
            columnName: 'End Time',
            value: _formatMoneyCountTime(m['endTime'])),
        DataGridCell<int>(columnName: 'Status', value: status),
        DataGridCell<String>(
            columnName: 'Station ID',
            value: resolveStationDisplayName(m['stationId'])),
        DataGridCell<double>(
            columnName: 'Total Starting Amount',
            value: _toDouble(m['totalStarted'])),
        DataGridCell<double>(
            columnName: 'Total Actual Amount',
            value: _toDouble(m['totalAmount'])),
        DataGridCell<double>(
            columnName: 'Difference', value: _toDouble(m['difference'])),
        DataGridCell<String>(
            columnName: 'Cash Tray',
            value: resolveCashTrayDisplayName(m['cashTray'])),
        DataGridCell<String>(
            columnName: 'Branch ID',
            value: resolveBranchDisplayName(m['branchId'])),
      ]);
    }).toList();
  }

  List<DataGridRow> _rows = [];

  @override
  List<DataGridRow> get rows => _rows;

  @override
  DataGridRowAdapter buildRow(DataGridRow row) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    return DataGridRowAdapter(
      cells: row.getCells().map<Widget>((cell) {
        switch (cell.columnName) {
          case 'Status':
            return _statusBadge(cell.value as int);
          case 'Total Starting Amount':
          case 'Total Actual Amount':
            return _amountCell(
                cell.value as double, onSurface.withValues(alpha: 0.9));
          case 'Difference':
            final v = cell.value as double;
            final color = v > 0
                ? kGreenColor
                : (v < 0 ? kRedColor : onSurface.withValues(alpha: 0.7));
            final label =
                '${v >= 0 ? '' : '-'}${Utils.formatCurrency('c', v.abs())}';
            return _amountCell(null, color, override: label);
          default:
            return _cell(cell.value.toString(),
                color: onSurface.withValues(alpha: 0.85));
        }
      }).toList(),
    );
  }

  Widget _cell(String text,
      {required Color color,
      FontWeight weight = FontWeight.w500,
      Alignment alignment = Alignment.centerLeft}) {
    return Container(
      alignment: alignment,
      padding: _kCellPadding,
      child: Text(
        text,
        style: TextStyle(fontSize: 12, fontWeight: weight, color: color),
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _amountCell(double? value, Color color, {String? override}) {
    return _cell(
      override ?? Utils.formatCurrency('c', value ?? 0),
      color: color,
      weight: FontWeight.w700,
      alignment: Alignment.centerRight,
    );
  }

  Widget _statusBadge(int status) {
    return Container(
      alignment: Alignment.centerLeft,
      padding: _kCellPadding,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: moneyCountStatusColor(status).withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: moneyCountStatusColor(status).withValues(alpha: 0.35),
          ),
        ),
        child: Text(
          moneyCountStatusText(status),
          style: TextStyle(
            color: moneyCountStatusColor(status),
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

/// Payment-breakdown table source (Name / Amount) for the selected session.
class MoneyCountPaymentsDataSource extends DataGridSource {
  final BuildContext context;

  MoneyCountPaymentsDataSource({
    required List<Map<String, dynamic>> paymentRows,
    required this.context,
  }) {
    _rows = paymentRows.map<DataGridRow>((r) {
      return DataGridRow(cells: [
        DataGridCell<String>(
            columnName: 'Name', value: r['Name']?.toString() ?? 'Unknown'),
        DataGridCell<double>(
            columnName: 'Amount', value: _toDouble(r['Amount'])),
      ]);
    }).toList();
  }

  List<DataGridRow> _rows = [];

  @override
  List<DataGridRow> get rows => _rows;

  @override
  DataGridRowAdapter buildRow(DataGridRow row) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    return DataGridRowAdapter(
      cells: row.getCells().map<Widget>((cell) {
        if (cell.columnName == 'Amount') {
          final v = cell.value as double;
          return Container(
            alignment: Alignment.centerRight,
            padding: _kCellPadding,
            child: Text(
              Utils.formatCurrency('c', v),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: v > 0 ? kGreenColor : onSurface.withValues(alpha: 0.6),
              ),
            ),
          );
        }
        return Container(
          alignment: Alignment.centerLeft,
          padding: _kCellPadding,
          child: Text(
            cell.value.toString(),
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: onSurface.withValues(alpha: 0.85)),
            overflow: TextOverflow.ellipsis,
          ),
        );
      }).toList(),
    );
  }
}
