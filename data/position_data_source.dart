import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';

import '../constants.dart';
import '../global/global_functions.dart';
import '../global/global_vars.dart';

/// Column name keys (resolved via LocaleText / Locales in the grid header).
class TableSummaryGridColumns {
  static const List<String> keys = [
    'summary_col_table_name',
    'summary_col_table_image',
    'summary_col_from_time',
    'summary_col_total_time',
    'summary_col_guest_number',
    'summary_col_customer_name',
    'summary_col_waiter_name',
    'summary_col_total_order',
    'summary_col_paid_amount',
    'summary_col_avg_per_guest',
    'summary_col_order_comment',
  ];
}

String _formatDurationSinceArrival(Map? entry) {
  if (entry == null) return '';
  final raw = entry['arrival_time'];
  if (raw == null) return '';
  try {
    final arrival = DateTime.parse(raw.toString());
    final d = DateTime.now().difference(arrival);
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    final s = d.inSeconds.remainder(60);
    return '${h}h ${m}m ${s}s';
  } catch (_) {
    return '';
  }
}

String _guestCount(Map position, Map? entry, Map? order) {
  int? n = int.tryParse(
      '${order?['guest_no'] ?? order?['guestNo'] ?? entry?['guest_no'] ?? position['guest_number'] ?? position['guestNumber'] ?? ''}');
  if (n != null && n > 0) return '$n';
  final pt = position['positionType'];
  if (pt is Map) {
    final g = int.tryParse('${pt['guest_no'] ?? ''}');
    if (g != null && g > 0) return '$g';
  }
  return '';
}

String _customerNameFromOrder(Map? order) {
  if (order == null) return '';
  final c = order['customer'];
  if (c is Map) {
    final n = c['customerName'] ??
        c['customer_name'] ??
        c['CustomerName'] ??
        c['name'];
    if (n != null && '$n'.trim().isNotEmpty) return '$n';
  }
  final direct = order['customerName'] ??
      order['customer_name'] ??
      order['CustomerName'];
  if (direct != null && '$direct'.trim().isNotEmpty) return '$direct';
  return '';
}

String _waiterNameFromOrder(Map? order) {
  if (order == null) return '';
  final id = order['sale_employee_id'] ??
      order['saleEmployeeId'] ??
      order['created_by'] ??
      order['createdBy'];
  final sid = id?.toString() ?? '';
  if (sid.isEmpty || sid == nullId) return '';
  for (final e in employees) {
    if (e is! Map) continue;
    final eid = (e['employeeId'] ?? e['employee_id'])?.toString();
    if (eid == sid) {
      final fn = e['firstName'] ?? '';
      final sn = e['surName'] ?? e['lastName'] ?? '';
      final name = ('$fn $sn').trim();
      if (name.isNotEmpty) return name;
      return (e['employeeName'] ?? e['fullName'] ?? sid).toString();
    }
  }
  return sid;
}

double? _parseMoney(dynamic v) {
  if (v == null) return null;
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString());
}

double? _totalOrderFromOrder(Map? order) {
  if (order == null) return null;
  return _parseMoney(order['totalwithDisocunt'] ??
      order['totalWithDiscount'] ??
      order['total_order'] ??
      order['totalOrder']);
}

double? _paidAmountFromOrder(Map? order) {
  if (order == null) return null;
  final payments = order['payments'] ?? order['paymentOrders'] ?? order['orderPayments'];
  if (payments is List) {
    double sum = 0;
    for (final p in payments) {
      if (p is! Map) continue;
      sum += _parseMoney(p['amount'] ??
              p['paid_amount'] ??
              p['payment_amount'] ??
              p['total']) ??
          0;
    }
    if (sum > 0) return sum;
  }
  final direct = _parseMoney(order['paid_amount'] ??
      order['total_paid'] ??
      order['amount_paid'] ??
      order['totalPaid']);
  if (direct != null && direct > 0) return direct;
  final isPayed = order['is_payed'] == 1 ||
      order['is_payed'] == true ||
      order['isPayed'] == true;
  if (isPayed) {
    final t = _totalOrderFromOrder(order);
    if (t != null) return t;
  }
  return null;
}

String _orderCommentFrom(Map? order, Map position) {
  final o = order?['remarks'] ??
      order?['order_comment'] ??
      order?['orderComment'] ??
      order?['comment'] ??
      order?['notes'];
  if (o != null && '$o'.trim().isNotEmpty) return '$o';
  final r = position['remarks'];
  if (r != null && '$r'.trim().isNotEmpty) return '$r';
  return '';
}

class PositionDataSource extends DataGridSource {
  PositionDataSource({
    required List positions,
    this.lastOrderByEntryId,
  }) {
    _lastOrders = lastOrderByEntryId != null
        ? Map<String, Map<String, dynamic>?>.from(lastOrderByEntryId!)
        : <String, Map<String, dynamic>?>{};
    _rows = positions
        .map<Map<String, dynamic>>(
            (p) => Map<String, dynamic>.from(p as Map))
        .toList();

    _gridRows = _rows.map<DataGridRow>((position) {
      return DataGridRow(
        cells: TableSummaryGridColumns.keys
            .map((name) => DataGridCell<Map<String, dynamic>>(
                  columnName: name,
                  value: position,
                ))
            .toList(),
      );
    }).toList();
  }

  final Map<String, Map<String, dynamic>?>? lastOrderByEntryId;
  late final List<Map<String, dynamic>> _rows;
  late final Map<String, Map<String, dynamic>?> _lastOrders;
  late List<DataGridRow> _gridRows;

  @override
  List<DataGridRow> get rows => _gridRows;

  Map<String, dynamic>? _orderForPosition(Map position) {
    final entry = position['positionEntry'];
    if (entry is! Map) return null;
    final id = entry['position_entry_id']?.toString();
    if (id == null || id.isEmpty) return null;
    return _lastOrders[id];
  }

  @override
  DataGridRowAdapter buildRow(DataGridRow row) {
    return DataGridRowAdapter(
      cells: row.getCells().map<Widget>((e) {
        final position = e.value as Map<String, dynamic>;
        final entry = position['positionEntry'];
        final isBusy = entry != null;
        final order = _orderForPosition(position);

        switch (e.columnName) {
          // ── Table Name ──────────────────────────────────────────────────
          case 'summary_col_table_name':
            final name = (position['number'] ?? '').toString().trim();
            return _padded(Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name.isNotEmpty ? name : '—',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (!isBusy) ...[
                  const SizedBox(width: 6),
                  _freeChip(),
                ],
              ],
            ));

          // ── Table Image ──────────────────────────────────────────────────
          case 'summary_col_table_image':
            return _padded(_tableImage(position));

          // ── From Time ────────────────────────────────────────────────────
          case 'summary_col_from_time':
            if (!isBusy) return _naCell(freeTable: true);
            if (entry is Map && entry['arrival_time'] != null) {
              try {
                return _padded(Text(
                  getFormattedDateAndTime(entry['arrival_time'].toString()),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ));
              } catch (_) {}
            }
            return _naCell();

          // ── Total Time ───────────────────────────────────────────────────
          case 'summary_col_total_time':
            if (!isBusy) return _naCell(freeTable: true);
            final dur = entry is Map ? _formatDurationSinceArrival(entry) : '';
            return dur.isNotEmpty
                ? _padded(Text(dur,
                    maxLines: 2, overflow: TextOverflow.ellipsis))
                : _naCell();

          // ── Guest Number ─────────────────────────────────────────────────
          case 'summary_col_guest_number':
            if (!isBusy) return _naCell(freeTable: true);
            final gc = _guestCount(
                position, entry is Map ? entry : null, order);
            return gc.isNotEmpty
                ? _padded(Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.people_outline_rounded,
                          size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(gc,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600)),
                    ],
                  ))
                : _naCell();

          // ── Customer Name ────────────────────────────────────────────────
          case 'summary_col_customer_name':
            if (!isBusy) return _naCell(freeTable: true);
            final cn = _customerNameFromOrder(order);
            return cn.isNotEmpty
                ? _padded(Text(cn,
                    maxLines: 2, overflow: TextOverflow.ellipsis))
                : _naCell();

          // ── Waiter Name ──────────────────────────────────────────────────
          case 'summary_col_waiter_name':
            if (!isBusy) return _naCell(freeTable: true);
            final wn = _waiterNameFromOrder(order);
            return wn.isNotEmpty
                ? _padded(Text(wn,
                    maxLines: 2, overflow: TextOverflow.ellipsis))
                : _naCell();

          // ── Total Order ──────────────────────────────────────────────────
          case 'summary_col_total_order':
            if (!isBusy) return _naCell(freeTable: true);
            final t = _totalOrderFromOrder(order);
            return t != null
                ? _padded(Text(doFormat(t),
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: kPrimaryColor,
                    ),
                    maxLines: 1))
                : _naCell();

          // ── Paid Amount ──────────────────────────────────────────────────
          case 'summary_col_paid_amount':
            if (!isBusy) return _naCell(freeTable: true);
            final p = _paidAmountFromOrder(order);
            return p != null
                ? _padded(Text(doFormat(p),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.green,
                    ),
                    maxLines: 1))
                : _naCell();

          // ── Avg Per Guest ────────────────────────────────────────────────
          case 'summary_col_avg_per_guest':
            if (!isBusy) return _naCell(freeTable: true);
            final total = _totalOrderFromOrder(order);
            final gs = int.tryParse(_guestCount(
                    position, entry is Map ? entry : null, order)) ??
                0;
            if (total != null && gs > 0) {
              return _padded(Text(doFormat(total / gs),
                  style: const TextStyle(fontWeight: FontWeight.w500),
                  maxLines: 1));
            }
            return _naCell();

          // ── Order Comment ────────────────────────────────────────────────
          case 'summary_col_order_comment':
            if (!isBusy) return _naCell(freeTable: true);
            final comment = _orderCommentFrom(order, position);
            return comment.isNotEmpty
                ? _padded(Text(comment,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontStyle: FontStyle.italic)))
                : _naCell();

          default:
            return _padded(Text(e.value.toString()));
        }
      }).toList(),
    );
  }

  Widget _padded(Widget child) {
    return Container(
      alignment: Alignment.centerLeft,
      padding: EdgeInsets.symmetric(
          horizontal: kPaddingSmall, vertical: kPaddingSmall),
      child: child,
    );
  }

  /// Muted "N/A" placeholder for missing data.
  /// [freeTable] shows a lighter "—" when the table has no active session.
  Widget _naCell({bool freeTable = false}) {
    return Container(
      alignment: Alignment.centerLeft,
      padding: EdgeInsets.symmetric(
          horizontal: kPaddingSmall, vertical: kPaddingSmall),
      child: Text(
        '—',
        style: TextStyle(
          color: Colors.grey.withValues(alpha: freeTable ? 0.35 : 0.55),
          fontSize: 13,
          fontWeight: FontWeight.w400,
        ),
      ),
    );
  }

  /// Small "Free" status chip for unoccupied tables (only shown in name column).
  Widget _freeChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.green.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
            color: Colors.green.withValues(alpha: 0.35), width: 0.8),
      ),
      child: const Text(
        'Free',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: Colors.green,
        ),
      ),
    );
  }

  Widget _tableImage(Map position) {
    final entry = position['positionEntry'];
    // Busy (use the busy image) when there is an active entry that isn't in a
    // turnover state (Waiting_Kitchen / Need_Cleaning).
    final busy = entry != null &&
        entry['reservation_status'] != ReservationStatus.WaitingKitchen.value &&
        entry['reservation_status'] != ReservationStatus.NeedCleaning.value;
    final pt = position['positionType'];
    if (pt is! Map) {
      return const SizedBox(width: 44, height: 44, child: Icon(Icons.table_bar));
    }
    final raw = busy
        ? (pt['image_data_busy'] ?? pt['image_data'])
        : (pt['image_data'] ?? pt['image_data_busy']);
    if (raw == null || raw.toString().isEmpty) {
      return const SizedBox(width: 44, height: 44, child: Icon(Icons.table_bar));
    }
    try {
      final bytes = base64Decode(raw.toString());
      return ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Image.memory(
          bytes,
          width: 44,
          height: 44,
          fit: BoxFit.cover,
          gaplessPlayback: true,
          errorBuilder: (_, __, ___) => const Icon(Icons.table_bar, size: 36),
        ),
      );
    } catch (_) {
      return const SizedBox(width: 44, height: 44, child: Icon(Icons.table_bar));
    }
  }

  /// Row index in the current (unsorted) data — matches [tablePositions] when sorting is off.
  Map<String, dynamic>? getPositionAtIndex(int index) {
    if (index < 0 || index >= _rows.length) return null;
    return _rows[index];
  }
}

