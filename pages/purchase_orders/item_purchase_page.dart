import 'package:flutter/cupertino.dart';
import 'package:resturantpos/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:uuid/uuid.dart';

import '../../constants.dart';
import '../../global/global_functions.dart';
import '../../global/global_vars.dart';
import '../../models/item.dart';
import '../../models/po_line_item.dart';
import '../../pages/catalogs/choose_products.dart';
import '../../pages/inventories/inventory pages/wms/select_wms_entries.dart';
import '../../services/api_services.dart';
import '../../services/purchase_order_service.dart';
import '../../services/log_service.dart';
import '../../widgets/tax/tax_id_dropdown_form_field.dart';

/// Line editor for a single purchase order.
class ItemPurchasePage extends StatefulWidget {
  const ItemPurchasePage({super.key, required this.purchaseOrder});

  final Map<String, dynamic> purchaseOrder;

  @override
  State<ItemPurchasePage> createState() => _ItemPurchasePageState();
}

class _ItemPurchasePageState extends State<ItemPurchasePage> {
  final _service = PurchaseOrderService();
  final _barcode = TextEditingController();

  late Map<String, dynamic> _po;
  final List<PoLineItem> _lines = [];
  bool _bulk = false;
  bool _saving = false;
  bool _scanning = false;

  bool get _locked {
    final c = _po['isCancelled'] == true || _po['is_cancelled'] == true;
    if (c) return true;
    final st = _po['orderStatusId'] ?? _po['order_status_id'] ?? 0;
    final n = st is int ? st : int.tryParse(st.toString()) ?? 0;
    return n >= 2;
  }

  String get _poId =>
      (_po['purchaseOrderId'] ?? _po['purchase_order_id'])?.toString() ?? '';

  String _measureUnitId() {
    final m = getLocalAdministrationByName(defaultMeasureKey);
    final v = m?['administrationValue']?.toString();
    if (v != null && v.isNotEmpty) return v;
    return nullId;
  }

  @override
  void initState() {
    super.initState();
    _po = Map<String, dynamic>.from(widget.purchaseOrder);
    _hydrateLines();
  }

  void _hydrateLines() {
    _lines.clear();
    final raw = _po['lines'] ?? _po['lineDetails'] ?? _po['line_details'];
    if (raw is List) {
      for (final e in raw) {
        if (e is Map) {
          _lines.add(PoLineItem.fromApiMap(Map<String, dynamic>.from(e)));
        }
      }
    }
    setState(() {});
  }

  @override
  void dispose() {
    _barcode.dispose();
    super.dispose();
  }

  void _dedupAdd(PoLineItem line) {
    final id = line.itemId?.toString().trim() ?? '';
    final bc = line.itemBarcode?.toString().trim() ?? '';

    if (id.isEmpty && bc.isEmpty) {
      _lines.add(line);
      return;
    }

    var idx = -1;
    if (id.isNotEmpty) {
      idx = _lines.indexWhere((x) => (x.itemId ?? '').toString().trim() == id);
    }
    if (idx < 0 && bc.isNotEmpty) {
      idx = _lines.indexWhere(
          (x) => (x.itemBarcode ?? '').toString().trim() == bc);
    }

    if (idx >= 0) {
      _lines[idx].quantity += line.quantity;
    } else {
      _lines.add(line);
    }
  }

  Future<void> _scanBarcode() async {
    if (_locked || _scanning) return;
    final code = _barcode.text.trim();
    if (code.isEmpty) {
      showErrorSnackBar(
          context, Locales.string(context, 'please_enter_a_search_key'));
      return;
    }

    setState(() => _scanning = true);
    try {
      final m = await _service.getItemByBarcode(code);
      if (!mounted) return;
      if (m == null) {
        showErrorSnackBar(
            context, Locales.string(context, 'no_item_with_this_barcode'));
        return;
      }
      if (getLocalAdministrationByName(showInventoryBalanceKey)?[
                  "administrationValue"] ==
              "true" &&
          selectedInventory != null) {
        try {
          await getInventoryBalance(
            m['item_id']?.toString() ?? m['itemId']?.toString() ?? '',
            selectedInventory!['inventoryListId']?.toString() ?? nullId,
            nullId,
            signedBranch?['branchId']?.toString() ?? branchId,
          );
        } catch (_) {}
      }
      final p = Product.fromJson(Map<dynamic, dynamic>.from(m));
      final line = PoLineItem.fromProduct(p, newLineId: const Uuid().v4());
      // Do not clear _lines here: non-bulk previously wiped the list so a
      // second scan of the same item could never increment quantity.
      setState(() {
        _dedupAdd(line);
        _barcode.clear();
      });
    } catch (e) {
      if (mounted) showErrorSnackBar(context, e.toString());
    } finally {
      if (mounted) setState(() => _scanning = false);
    }
  }

  Future<void> _chooseProduct() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChooseProducts(
          onSelect: (raw) {
            if (raw is! Map) return;
            final m = Map<dynamic, dynamic>.from(raw);
            final p = Product.fromJson(m);
            final line = PoLineItem.fromProduct(p, newLineId: const Uuid().v4());
            setState(() {
              if (!_bulk) _lines.clear();
              _dedupAdd(line);
            });
          },
        ),
      ),
    );
  }

  Future<void> _pickWms(PoLineItem line) async {
    final itemId = line.itemId ?? '';
    if (itemId.isEmpty) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SelectWmsEntries(
          itemId: itemId,
          onSelect: (map) {
            final id = (map['inventoryWmsId'] ??
                    map['inventory_wms_id'] ??
                    map['wmsPositionId'] ??
                    nullId)
                .toString();
            setState(() {
              line.wmsPositionId = id.isEmpty ? nullId : id;
              line.position = (map['position'] ?? '').toString();
            });
          },
        ),
      ),
    );
  }

  Future<void> _moveLine(PoLineItem line) async {
    if (!_linePersisted(line)) {
      showErrorSnackBar(
          context, Locales.string(context, 'please_save_lines_first'));
      return;
    }
    try {
      final map = <String, dynamic>{
        'purchaseOrderLineId': line.purchaseOrderLineId,
        'position': line.position ?? '',
        'wmsPosition': line.position ?? '',
        'wmsPositionId': line.wmsPositionId,
        'quantity': line.quantity,
      };
      final body = PurchaseOrderService.buildMoveLineBody(_po, map);
      final r = await _service.moveLineToWarehouse(body);
      if (!mounted) return;
      if (r['isSuccessful'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(Locales.string(context, 'po_moved_wh'))),
        );
      } else {
        showErrorSnackBar(
            context, r['message']?.toString() ?? 'save_failed');
      }
    } catch (e) {
      if (mounted) showErrorSnackBar(context, e.toString());
    }
  }

  bool _linePersisted(PoLineItem line) =>
      line.isUpdate && line.purchaseOrderLineId.isNotEmpty;

  Future<void> _removeLine(int index) async {
    final line = _lines[index];
    if (_linePersisted(line)) {
      try {
        final r = await _service.removeLine(
          purchaseOrderId: _poId,
          purchaseOrderLineId: line.purchaseOrderLineId,
        );
        if (!mounted) return;
        if (r['isSuccessful'] != true) {
          showErrorSnackBar(
              context, r['message']?.toString() ?? 'save_failed');
          return;
        }
      } catch (e) {
        if (mounted) showErrorSnackBar(context, e.toString());
        return;
      }
    }
    setState(() => _lines.removeAt(index));
  }

  Future<void> _save() async {
    if (_lines.isEmpty) {
      showErrorSnackBar(
          context, Locales.string(context, 'please_select_a_product'));
      return;
    }
    final invId = selectedInventory?['inventoryListId']?.toString() ?? nullId;
    final companyId =
        signedBranch?['companyId'] ?? defaultCompany?['companyId'] ?? nullId;
    final measureId = _measureUnitId();

    setState(() => _saving = true);
    try {
      for (final line in _lines) {
        final payload = line.toFlatLinePayload(
          purchaseOrderId: _poId,
          inventoryListId: invId,
          measureUnitId: measureId,
          createdCompanyId: companyId.toString(),
        );
        final Map<String, dynamic> res;
        if (line.isUpdate) {
          res = await _service.updateExistingLine(payload);
        } else {
          res = await _service.addFlatLine(payload);
        }
        if (res['isSuccessful'] != true) {
          if (mounted) {
            showErrorSnackBar(
                context, res['message']?.toString() ?? 'save_failed');
          }
          return;
        }
        line.isUpdate = true;
        final d = res['data'];
        if (d is Map) {
          final newId = (d['purchaseOrderLineId'] ??
                  d['purchase_order_line_id'])
              ?.toString();
          if (newId != null && newId.isNotEmpty) {
            line.purchaseOrderLineId = newId;
          }
        }
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(Locales.string(context, 'lines_saved'))),
      );
      setState(() {});
    } catch (e) {
      await LogService().log('ERROR', 'PO save lines', stackTrace: e.toString());
      if (mounted) showErrorSnackBar(context, e.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle:
            isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
        backgroundColor: scheme.surface,
        surfaceTintColor: scheme.surfaceTint,
        foregroundColor: scheme.onSurface,
        iconTheme: IconThemeData(color: scheme.onSurface),
        title: Text(
          Locales.string(context, 'item_purchase'),
          style: theme.textTheme.titleLarge?.copyWith(
            color: scheme.onSurface,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.2,
          ),
        ),
        centerTitle: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(appSurfaceRadiusValue + 4),
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(
            height: 1,
            thickness: 1,
            color: scheme.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
      ),
      bottomNavigationBar: _locked
          ? null
          : SafeArea(
              minimum: EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: FilledButton(
                style: FilledButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: kPaddingMedium),
                  shape: RoundedRectangleBorder(
                    borderRadius: appButtonRadius,
                  ),
                ),
                onPressed: (_saving || _scanning) ? null : _save,
                child: Text(
                  Locales.string(context, 'po_save_lines'),
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
      body: Stack(
        children: [
          Column(
            children: [
              if (_locked)
                MaterialBanner(
                  content: Text(
                    Locales.string(context, 'po_locked_no_edit'),
                  ),
                  actions: const [SizedBox.shrink()],
                ),
              if (!_locked) ...[
                SwitchListTile(
                  title: const LocaleText('bulk_mode'),
                  value: _bulk,
                  activeTrackColor:
                      scheme.primary.withValues(alpha: 0.45),
                  onChanged: _scanning
                      ? null
                      : (v) => setState(() => _bulk = v),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _barcode,
                          readOnly: _scanning,
                          decoration: InputDecoration(
                            hintText: Locales.string(context, 'search'),
                            border: const OutlineInputBorder(),
                          ),
                          onSubmitted: (_) {
                            if (!_scanning) _scanBarcode();
                          },
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.qr_code_scanner),
                        onPressed: _scanning ? null : _scanBarcode,
                      ),
                      IconButton(
                        icon: const Icon(Icons.apps),
                        onPressed: _scanning ? null : _chooseProduct,
                      ),
                    ],
                  ),
                ),
              ],
              Expanded(
                child: ListView.builder(
                  itemCount: _lines.length,
                  itemBuilder: (context, i) {
                    final line = _lines[i];
                    return Card(
                      margin: EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      child: Padding(
                        padding: EdgeInsets.all(kPaddingSmall),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              line.itemName ?? '',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold),
                            ),
                            Text(line.itemBarcode ?? ''),
                            if (!_locked) ...[
                              Row(
                                children: [
                                  IconButton(
                                    onPressed: () {
                                      setState(() {
                                        if (line.quantity > 1) {
                                          line.quantity -= 1;
                                        }
                                      });
                                    },
                                    icon: const Icon(Icons.remove),
                                  ),
                                  Text(line.quantity.toStringAsFixed(2)),
                                  IconButton(
                                    onPressed: () {
                                      setState(() => line.quantity += 1);
                                    },
                                    icon: const Icon(Icons.add),
                                  ),
                                ],
                              ),
                              TaxIdDropdownFormField(
                                selectedTaxId: line.taxId,
                                onChanged: (id, pct, _) {
                                  setState(() {
                                    line.taxId = id;
                                    line.taxPercent = pct;
                                    line.recomputePriceWithTax();
                                  });
                                },
                              ),
                              TextFormField(
                                key: ValueKey('lot-${line.purchaseOrderLineId}'),
                                initialValue: line.lotNo,
                                decoration: InputDecoration(
                                  labelText:
                                      Locales.string(context, 'lot_no'),
                                ),
                                onChanged: (v) => line.lotNo = v,
                              ),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () => _pickWms(line),
                                      child: Text(
                                        line.position?.isNotEmpty == true
                                            ? line.position!
                                            : Locales.string(
                                                context, 'select_wms'),
                                      ),
                                    ),
                                  ),
                                  if (_linePersisted(line))
                                    TextButton(
                                      onPressed: () => _moveLine(line),
                                      child: const LocaleText(
                                          'move_line_wh'),
                                    ),
                                ],
                              ),
                            ],
                            Align(
                              alignment: Alignment.centerRight,
                              child: !_locked
                                  ? IconButton(
                                      icon: const Icon(Icons.delete,
                                          color: kRedColor),
                                      onPressed: () => _removeLine(i),
                                    )
                                  : null,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          if (_saving || _scanning)
            Positioned.fill(
              child: AbsorbPointer(
                child: ColoredBox(
                  color: scheme.scrim.withValues(alpha: 0.35),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CupertinoActivityIndicator(
                          radius: 16,
                          color: scheme.primary,
                        ),
                        if (_scanning) ...[
                          const SizedBox(height: 16),
                          Text(
                            Locales.string(context, 'loading'),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurface,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
