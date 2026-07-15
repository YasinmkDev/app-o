import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';

import '../../constants.dart';
import '../../global/global_functions.dart';
import '../../global/global_vars.dart';
import '../../services/purchase_order_service.dart';
import '../../services/log_service.dart';
import 'add_purchase_order_page.dart';
import 'item_purchase_page.dart';
import 'purchase_order_info_page.dart';

/// List of purchase orders for the current branch.
class PurchaseOrdersPage extends StatefulWidget {
  const PurchaseOrdersPage({super.key});

  @override
  State<PurchaseOrdersPage> createState() => _PurchaseOrdersPageState();
}

class _PurchaseOrdersPageState extends State<PurchaseOrdersPage> {
  final _service = PurchaseOrderService();
  final _search = TextEditingController();

  bool _loading = true;
  String _query = '';
  List<Map<String, dynamic>> _orders = [];

  int _status(dynamic po) {
    final v = po['orderStatusId'] ?? po['order_status_id'];
    if (v is int) return v;
    return int.tryParse(v?.toString() ?? '') ?? 0;
  }

  bool _cancelled(dynamic po) {
    final v = po['isCancelled'] ?? po['is_cancelled'];
    if (v is bool) return v;
    return v == 1 || v == '1' || v == 'true';
  }

  String _dateStr(Map<String, dynamic> po) {
    return (po['date'] ?? po['Date'] ?? po['orderDate'] ?? '').toString();
  }

  @override
  void initState() {
    super.initState();
    _search.addListener(() {
      final q = _search.text.trim();
      if (q != _query) setState(() => _query = q);
    });
    _refresh();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final bid = signedBranch?['branchId'] ?? branchId;
    if (bid == null || bid.toString().isEmpty) {
      if (mounted) {
        setState(() {
          _loading = false;
          _orders = [];
        });
        showErrorSnackBar(
            context, Locales.string(context, 'please_select_a_branch'));
      }
      return;
    }
    if (!mounted) return;
    setState(() => _loading = true);
    try {
      final res = await _service.getByBranch(
        branchId: bid.toString(),
        showLines: true,
      );
      if (!mounted) return;
      if (res['isSuccessful'] != true) {
        showErrorSnackBar(
            context, res['message']?.toString() ?? 'error_loading_purchase_orders');
        setState(() => _orders = []);
        return;
      }
      final data = res['data'];
      final list = <Map<String, dynamic>>[];
      if (data is List) {
        for (final e in data) {
          if (e is Map) list.add(Map<String, dynamic>.from(e));
        }
      }
      list.sort((a, b) => _dateStr(b).compareTo(_dateStr(a)));
      setState(() => _orders = list);
    } catch (e) {
      await LogService()
          .log('ERROR', 'PO getByBranch', stackTrace: e.toString());
      if (mounted) {
        showErrorSnackBar(context, e.toString());
        setState(() => _orders = []);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<Map<String, dynamic>> get _filtered {
    final q = _query.toLowerCase();
    if (q.isEmpty) return _orders;
    return _orders.where((po) {
      final no = (po['orderNo'] ?? po['order_no'] ?? '').toString();
      final series = (po['orderSeries'] ?? po['order_series'] ?? '').toString();
      final c = (po['comments'] ?? po['Comments'] ?? '').toString();
      return no.toLowerCase().contains(q) ||
          series.toLowerCase().contains(q) ||
          c.toLowerCase().contains(q);
    }).toList();
  }

  int get _openCount => _orders.where((po) {
        return _status(po) == 0 && !_cancelled(po);
      }).length;

  int get _acceptedCount =>
      _orders.where((po) => _status(po) == 2 && !_cancelled(po)).length;

  Future<void> _accept(Map<String, dynamic> po) async {
    final id = (po['purchaseOrderId'] ?? po['purchase_order_id'])?.toString();
    if (id == null || id.isEmpty) return;
    final emp = signedUser?.employeeId ?? nullId;
    try {
      final r = await _service.acceptOrder(purchaseOrderId: id, employeeId: emp);
      if (!mounted) return;
      if (r['isSuccessful'] == true) {
        po['orderStatusId'] = 2;
        po['order_status_id'] = 2;
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(Locales.string(context, 'po_accepted')),
            backgroundColor: kGreenColor,
          ),
        );
      } else {
        showErrorSnackBar(
            context, r['message']?.toString() ?? 'save_failed');
      }
    } catch (e) {
      if (mounted) showErrorSnackBar(context, e.toString());
    }
  }

  Future<void> _cancel(Map<String, dynamic> po) async {
    final id = (po['purchaseOrderId'] ?? po['purchase_order_id'])?.toString();
    if (id == null || id.isEmpty) return;
    final emp = signedUser?.employeeId ?? nullId;
    try {
      final r =
          await _service.cancelOrder(purchaseOrderId: id, employeeId: emp);
      if (!mounted) return;
      if (r['isSuccessful'] == true) {
        po['isCancelled'] = true;
        po['is_cancelled'] = true;
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(Locales.string(context, 'po_cancelled')),
            backgroundColor: kOrangeColor,
          ),
        );
      } else {
        showErrorSnackBar(
            context, r['message']?.toString() ?? 'save_failed');
      }
    } catch (e) {
      if (mounted) showErrorSnackBar(context, e.toString());
    }
  }

  Future<void> _moveAll(Map<String, dynamic> po) async {
    final lines = po['lines'] ?? po['lineDetails'] ?? po['line_details'] ?? [];
    if (lines is! List || lines.isEmpty) {
      showErrorSnackBar(
          context, Locales.string(context, 'please_save_lines_first'));
      return;
    }
    try {
      final body = PurchaseOrderService.buildMoveBody(po, lines);
      final r = await _service.moveToWarehouse(body);
      if (!mounted) return;
      if (r['isSuccessful'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(Locales.string(context, 'po_moved_wh')),
            backgroundColor: kGreenColor,
          ),
        );
        await _refresh();
      } else {
        showErrorSnackBar(
            context, r['message']?.toString() ?? 'save_failed');
      }
    } catch (e) {
      if (mounted) showErrorSnackBar(context, e.toString());
    }
  }

  Future<void> _delete(Map<String, dynamic> po) async {
    final id = (po['purchaseOrderId'] ?? po['purchase_order_id'])?.toString();
    if (id == null || id.isEmpty) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const LocaleText('delete_order'),
        content: const LocaleText('confirm_delete_po'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const LocaleText('cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const LocaleText('delete'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      final r = await _service.deletePO(id);
      if (!mounted) return;
      if (r['isSuccessful'] == true) {
        setState(() => _orders.removeWhere((e) =>
            (e['purchaseOrderId'] ?? e['purchase_order_id'])?.toString() ==
            id));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(Locales.string(context, 'po_deleted')),
            backgroundColor: kGreenColor,
          ),
        );
      } else {
        showErrorSnackBar(
            context, r['message']?.toString() ?? 'save_failed');
      }
    } catch (e) {
      if (mounted) showErrorSnackBar(context, e.toString());
    }
  }

  bool _locked(Map<String, dynamic> po) =>
      _cancelled(po) || _status(po) >= 2;

  @override
  Widget build(BuildContext context) {
    final list = _filtered;
    return Scaffold(
      appBar: AppBar(
        title: const LocaleText('purchase_orders'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _refresh),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddPurchaseOrderPage()),
          ).then((_) {
            if (mounted) _refresh();
          });
        },
        icon: const Icon(Icons.add),
        label: const LocaleText('add_new_purchase_order'),
      ),
      body: _loading
          ? const Center(child: CupertinoActivityIndicator())
          : Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: TextField(
                    controller: _search,
                    decoration: InputDecoration(
                      hintText: Locales.string(context, 'please_enter_a_search_key'),
                      prefixIcon: const Icon(Icons.search),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: kPaddingMedium),
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      Chip(
                        label: Text(
                            '${Locales.string(context, 'po_open')}: $_openCount'),
                      ),
                      Chip(
                        label: Text(
                            '${Locales.string(context, 'accepted')}: $_acceptedCount'),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: list.isEmpty
                      ? Center(child: const LocaleText('no_purchase_orders'))
                      : RefreshIndicator(
                          onRefresh: _refresh,
                          child: ListView.builder(
                            padding: EdgeInsets.all(12),
                            itemCount: list.length,
                            itemBuilder: (context, i) {
                              final po = list[i];
                              return _PoCard(
                                po: po,
                                locked: _locked(po),
                                status: _status(po),
                                cancelled: _cancelled(po),
                                onOpenLines: () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          ItemPurchasePage(purchaseOrder: po),
                                    ),
                                  );
                                  _refresh();
                                },
                                onInfo: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          PurchaseOrderInfoPage(purchaseOrder: po),
                                    ),
                                  );
                                },
                                onAccept: () => _accept(po),
                                onCancel: () => _cancel(po),
                                onMove: () => _moveAll(po),
                                onDelete: () => _delete(po),
                              );
                            },
                          ),
                        ),
                ),
              ],
            ),
    );
  }
}

class _PoCard extends StatelessWidget {
  const _PoCard({
    required this.po,
    required this.locked,
    required this.status,
    required this.cancelled,
    required this.onOpenLines,
    required this.onInfo,
    required this.onAccept,
    required this.onCancel,
    required this.onMove,
    required this.onDelete,
  });

  final Map<String, dynamic> po;
  final bool locked;
  final int status;
  final bool cancelled;
  final VoidCallback onOpenLines;
  final VoidCallback onInfo;
  final VoidCallback onAccept;
  final VoidCallback onCancel;
  final VoidCallback onMove;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final series = (po['orderSeries'] ?? po['order_series'] ?? '').toString();
    final no = (po['orderNo'] ?? po['order_no'] ?? '').toString();
    final supplier = (po['supplierName'] ??
            po['contactName'] ??
            po['name'] ??
            '')
        .toString();
    final date = (po['date'] ?? '').toString();

    return Card(
      margin: EdgeInsets.only(bottom: 10),
      child: ExpansionTile(
        title: Text(
          '$series / $no',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          supplier.isEmpty ? date : '$supplier · $date',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton(
                  onPressed: onOpenLines,
                  child: const LocaleText('item_purchase'),
                ),
                OutlinedButton(
                  onPressed: onInfo,
                  child: const LocaleText('purchase_order_info'),
                ),
                if (!locked && !cancelled)
                  FilledButton(
                    onPressed: onAccept,
                    child: const LocaleText('accept_order'),
                  ),
                if (!locked && !cancelled)
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: kOrangeColor,
                    ),
                    onPressed: onCancel,
                    child: const LocaleText('cancel_order'),
                  ),
                if (status == 2 && !cancelled)
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: kPrimaryColor,
                    ),
                    onPressed: onMove,
                    child: const LocaleText('move_to_warehouse'),
                  ),
                if (!cancelled)
                  TextButton(
                    onPressed: onDelete,
                    child: Text(
                      Locales.string(context, 'delete_order'),
                      style: const TextStyle(color: kRedColor),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
