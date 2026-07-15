import 'package:flutter/cupertino.dart';
import 'package:resturantpos/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_locales/flutter_locales.dart';

import '../../constants.dart';
import '../../global/global_functions.dart';
import '../../global/global_vars.dart';
import '../../models/inventory_movement_status.dart';
import '../../models/item.dart';
import '../../pages/catalogs/choose_products.dart';
import '../../pages/inventories/inventory pages/wms/select_wms_entries.dart';
import '../../repositories/branch_inventory_movement_repository.dart';
import '../../repositories/branch_repository.dart';
import '../../services/purchase_order_service.dart';
import '../../services/log_service.dart';
import 'inventory_movements_list_refresh_signal.dart';

/// [branchTransfer]: `AddItemToBranchTransfer`. [inventoryAddLine]: `Addline`.
enum BranchTransferItemMode { branchTransfer, inventoryAddLine }

/// Add items to a branch transfer (inventory movement) — similar to [ItemPurchasePage].
/// Use [mode] to switch between branch-transfer API and inventory `Addline` API.
class BranchTransferItemPage extends StatefulWidget {
  const BranchTransferItemPage({
    super.key,
    required this.movement,
    this.mode = BranchTransferItemMode.branchTransfer,
  });

  final Map<String, dynamic> movement;
  final BranchTransferItemMode mode;

  @override
  State<BranchTransferItemPage> createState() => _BranchTransferItemPageState();
}

class _BranchTransferLine {
  _BranchTransferLine({
    required this.itemId,
    required this.name,
    required this.barcode,
    required this.quantity,
    required this.price,
    required this.priceWithTax,
    this.serverLineId,
    this.matrixId,
    this.matrixCode = '',
    this.matrixCodeName = '',
    this.matrixBarcode = '',
    this.matrixSku = '',
    this.lotNo = '',
    this.serialNo = '',
    this.position = '',
    this.measureUnitId,
    this.wmsPositionId,
  });

  /// Set when line came from API — do not POST again on Save.
  final String? serverLineId;
  final String itemId;
  final String name;
  final String barcode;
  double quantity;
  final double price;
  final double priceWithTax;
  final String? matrixId;
  final String matrixCode;
  final String matrixCodeName;
  final String matrixBarcode;
  final String matrixSku;
  String lotNo;
  String serialNo;
  String position;
  final String? measureUnitId;
  String? wmsPositionId;
}

class _BranchTransferItemPageState extends State<BranchTransferItemPage> {
  BranchTransferItemMode get _mode => widget.mode;

  final _repo = BranchInventoryMovementRepository();
  final _branchRepo = BranchRepository();
  final _barcode = TextEditingController();
  final _barcodeFocus = FocusNode(debugLabel: 'branchTransferBarcode');
  final _poBarcode = PurchaseOrderService();

  late Map<String, dynamic> _movement;
  final List<_BranchTransferLine> _pending = [];
  bool _bulk = false;
  bool _saving = false;
  bool _loading = false;
  bool _scanning = false;
  /// Merged [branchIdToNameMapFromGlobals] + [BranchRepository.getAllBranches] for labels.
  Map<String, String> _branchIdToName = {};

  String get _movementId =>
      BranchInventoryMovementRepository.movementId(_movement) ?? '';

  String _sourceBranchId() =>
      (_movement['sourceBranchId'] ?? _movement['source_branch_id'])
          ?.toString() ??
      '';

  String _measureUnitId() {
    final m = getLocalAdministrationByName(defaultMeasureKey);
    final v = m?['administrationValue']?.toString();
    if (v != null && v.isNotEmpty) return v;
    return nullId;
  }

  int get _orderStatus => InventoryMovementStatus.parse(
        _movement['orderStatusId'] ?? _movement['order_status_id'],
      );

  Color _statusAccentColor(int status) {
    switch (status) {
      case InventoryMovementStatus.opened:
        return kBlueColor;
      case InventoryMovementStatus.requested:
        return kOrangeColor;
      case InventoryMovementStatus.moveOut:
        return kPrimaryColor;
      case InventoryMovementStatus.inWarehouse:
        return kBlueAccentColor;
      case InventoryMovementStatus.increaseInWarehouse:
        return kGreenColor;
      case InventoryMovementStatus.decreaseInWarehouse:
        return kGreyColor;
      case InventoryMovementStatus.requestAccepted:
        return kPrimaryColor;
      default:
        return kGreyColor.withValues(alpha: 0.6);
    }
  }

  String _movementBranchLabel({required bool source}) {
    final m = _movement;
    final apiCandidates = source
        ? [
            m['b1Name'],
            m['b1_name'],
            m['sourceBranchName'],
            m['source_branch_name'],
          ]
        : [
            m['b2Name'],
            m['b2_name'],
            m['destinationBranchName'],
            m['destination_branch_name'],
          ];
    for (final n in apiCandidates) {
      if (n == null) continue;
      final s = n.toString().trim();
      if (s.isNotEmpty) return s;
    }
    final id = (source
            ? (m['sourceBranchId'] ?? m['source_branch_id'])
            : (m['destinationBranchId'] ?? m['destination_branch_id']))
        ?.toString()
        .trim();
    if (id == null || id.isEmpty || id == nullId) return '—';
    return _resolvedBranchName(id) ?? Locales.string(context, 'unknown');
  }

  /// Case-insensitive: API / movement ids may differ in casing from [branches].
  String? _resolvedBranchName(String id) {
    if (id.isEmpty) return null;
    final direct = _branchIdToName[id] ?? _branchIdToName[id.toLowerCase()];
    if (direct != null && direct.isNotEmpty) return direct;
    for (final e in _branchIdToName.entries) {
      if (e.key.toLowerCase() == id.toLowerCase()) return e.value;
    }
    final g = branchDisplayNameFromGlobals(id);
    if (g != null && g.isNotEmpty) return g;
    final sb = signedBranch;
    if (sb != null) {
      final bid =
          (sb['branchId'] ?? sb['branch_id'])?.toString().trim() ?? '';
      if (bid.isNotEmpty && bid.toLowerCase() == id.toLowerCase()) {
        final n =
            (sb['name'] ?? sb['branchName'] ?? sb['branch_name'] ?? '')
                .toString()
                .trim();
        if (n.isNotEmpty) return n;
      }
    }
    return null;
  }

  Future<void> _loadBranchDirectory() async {
    final merged = Map<String, String>.from(branchIdToNameMapFromGlobals());
    try {
      final raw = await _branchRepo.getAllBranches();
      if (raw is List) {
        for (final e in raw) {
          if (e is! Map) continue;
          final b = Map<String, dynamic>.from(e);
          final bid = (b['branchId'] ?? b['branch_id'] ?? b['id'])
                  ?.toString()
                  .trim() ??
              '';
          if (bid.isEmpty) continue;
          final name = (b['name'] ??
                  b['branchName'] ??
                  b['branch_name'] ??
                  '')
              .toString()
              .trim();
          if (name.isNotEmpty) {
            merged.putIfAbsent(bid, () => name);
            merged.putIfAbsent(bid.toLowerCase(), () => name);
          }
        }
      }
    } catch (_) {}
    if (mounted) setState(() => _branchIdToName = merged);
  }

  @override
  void initState() {
    super.initState();
    _movement = Map<String, dynamic>.from(widget.movement);
    _hydrateFromMovement();
    _branchIdToName = Map<String, String>.from(branchIdToNameMapFromGlobals());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadBranchDirectory();
      if (mounted) _barcodeFocus.requestFocus();
    });
  }

  void _requestBarcodeFocus() {
    if (!mounted) return;
    if (_loading || _saving || _scanning) return;
    FocusScope.of(context).requestFocus(_barcodeFocus);
  }

  void _hydrateFromMovement() {
    _pending.clear();
    final raw = _movement['lines'] ??
        _movement['lineDetails'] ??
        _movement['line_details'];
    if (raw is List) {
      for (final e in raw) {
        if (e is! Map) continue;
        final m = Map<String, dynamic>.from(e);
        final id = (m['itemId'] ?? m['item_id'])?.toString() ?? '';
        if (id.isEmpty) continue;
        final sid = (m['inventory_movement_lines_id'] ??
                m['inventoryMovementLinesId'] ??
                m['lineId'] ??
                m['line_id'])
            ?.toString();
        _pending.add(
          _BranchTransferLine(
            serverLineId:
                (sid != null && sid.isNotEmpty && sid != nullId) ? sid : null,
            itemId: id,
            name: (m['itemName'] ?? m['item_name'] ?? '').toString(),
            barcode: (m['itemBarcode'] ?? m['item_barcode'] ?? '').toString(),
            quantity: _toD(m['quantity'] ?? m['actual_quantity']),
            price: _toD(m['price']),
            priceWithTax: _toD(m['pricewTax'] ?? m['priceWithTax']),
            matrixId: (m['r_item_matrix_id'] ?? m['matrixId'])?.toString(),
            matrixCode: (m['matrixCode'] ?? '').toString(),
            matrixCodeName: (m['matrixCodeName'] ?? '').toString(),
            matrixBarcode: (m['matrixBarcode'] ?? '').toString(),
            matrixSku: (m['sku'] ?? '').toString(),
            lotNo: (m['lotNO'] ?? m['lotNo'] ?? '').toString(),
            serialNo: (m['serialNo'] ?? '').toString(),
            position: (m['position'] ?? '').toString(),
            measureUnitId: (m['measureUnitId'] ?? m['measure_unit_id'])
                ?.toString(),
            wmsPositionId: (m['wmsPositionId'] ?? m['wms_position_id'])
                ?.toString(),
          ),
        );
      }
    }
    setState(() {});
  }

  double _toD(dynamic v) {
    if (v is num) return v.toDouble();
    return double.tryParse(v?.toString() ?? '') ?? 0;
  }

  /// Maps barcode/catalog JSON into a line with matrix + serial fields for [addItemToBranchTransfer].
  _BranchTransferLine _lineFromItemJson(Map<dynamic, dynamic> raw) {
    final m = Map<String, dynamic>.from(raw);
    final p = Product.fromJson(m);
    return _BranchTransferLine(
      itemId: p.itemId ?? '',
      name: p.name ?? '',
      barcode: (p.barcode ?? '').toString(),
      quantity: 1,
      price: p.price ?? 0,
      priceWithTax: p.pricewithTax ?? p.price ?? 0,
      serverLineId: null,
      matrixId: (m['r_item_matrix_id'] ?? m['matrixId'] ?? m['matrix_id'])
          ?.toString(),
      matrixCode: (m['matrixCode'] ?? m['matrix_code'] ?? '').toString(),
      matrixCodeName:
          (m['matrixCodeName'] ?? m['matrix_code_name'] ?? '').toString(),
      matrixBarcode: (m['matrixBarcode'] ??
              m['matrix_barcode'] ??
              m['barcode'] ??
              p.barcode ??
              '')
          .toString(),
      matrixSku: (m['sku'] ?? m['upc_sku'] ?? m['upcSku'] ?? p.upcSku ?? '')
          .toString(),
      lotNo: '',
      serialNo: (m['serialNo'] ??
              m['serial_no'] ??
              m['serialNumber'] ??
              m['serial_number'] ??
              '')
          .toString(),
      position: '',
      measureUnitId: (m['measureUnitId'] ?? m['measure_unit_id'])
              ?.toString() ??
          _measureUnitId(),
      wmsPositionId: (m['wmsPositionId'] ?? m['wms_position_id'] ?? p.wmsPositionId)
          ?.toString(),
    );
  }

  void _removeUnsavedLineAt(int index) {
    if (index < 0 || index >= _pending.length) return;
    if (_pending[index].serverLineId != null) return;
    setState(() => _pending.removeAt(index));
  }

  @override
  void dispose() {
    _barcodeFocus.dispose();
    _barcode.dispose();
    super.dispose();
  }

  void _dedupAdd(_BranchTransferLine line) {
    if (line.serverLineId != null) {
      _pending.add(line);
      return;
    }
    final idx = _pending.indexWhere(
        (x) => x.itemId == line.itemId && x.serverLineId == null);
    if (idx >= 0) {
      _pending[idx].quantity += line.quantity;
    } else {
      _pending.add(line);
    }
  }

  Future<void> _scanBarcode() async {
    if (_scanning) return;
    final code = _barcode.text.trim();
    if (code.isEmpty) {
      showErrorSnackBar(
          context, Locales.string(context, 'please_enter_a_search_key'));
      return;
    }
    setState(() => _scanning = true);
    try {
      final m = await _poBarcode.getItemByBarcode(code);
      if (!mounted) return;
      if (m == null) {
        showErrorSnackBar(
            context, Locales.string(context, 'no_item_with_this_barcode'));
        return;
      }
      final raw = Map<dynamic, dynamic>.from(m);
      final line = _lineFromItemJson(raw);
      setState(() {
        if (!_bulk) {
          _pending.removeWhere((l) => l.serverLineId == null);
        }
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
            final line = _lineFromItemJson(raw);
            setState(() {
              if (!_bulk) {
                _pending.removeWhere((l) => l.serverLineId == null);
              }
              _dedupAdd(line);
            });
          },
        ),
      ),
    );
  }

  Future<void> _pickWms(_BranchTransferLine line) async {
    if (line.itemId.isEmpty) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SelectWmsEntries(
          itemId: line.itemId,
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

  Future<bool> _pushLine(_BranchTransferLine line) async {
    final mid = _movementId;
    if (mid.isEmpty) return false;
    final emp = signedUser?.employeeId ?? nullId;
    final bid = _sourceBranchId();
    if (bid.isEmpty) {
      showErrorSnackBar(
          context, Locales.string(context, 'please_select_a_branch'));
      return false;
    }
    final payload = <String, dynamic>{
      'inventoryMovementId': mid,
      'itemId': line.itemId,
      'employeeId': emp,
      'branchId': bid,
      'quantity': line.quantity,
      'price': line.price,
      'priceWithTax': line.priceWithTax,
      'measureUnitId': line.measureUnitId ?? _measureUnitId(),
      'matrixId': (line.matrixId != null && line.matrixId!.trim().isNotEmpty)
          ? line.matrixId!
          : nullId,
      'matrixCode': line.matrixCode,
      'matrixCodeName': line.matrixCodeName,
      'matrixBarcode': line.matrixBarcode,
      'matrixSku': line.matrixSku,
      'lotNO': line.lotNo,
      'serialNo': line.serialNo,
      'position': line.position.trim(),
    };
    final res = await _repo.addItemToBranchTransfer(payload);
    if (!mounted) return false;
    if (res['isSuccessful'] != true) {
      showErrorSnackBar(
          context, res['message']?.toString() ?? 'save_failed');
      return false;
    }
    return true;
  }

  Future<bool> _pushAddLine(_BranchTransferLine line) async {
    final mid = _movementId;
    if (mid.isEmpty) return false;
    final matrixId = (line.matrixId != null && line.matrixId!.trim().isNotEmpty)
        ? line.matrixId!.trim()
        : nullId;
    final payload = BranchInventoryMovementRepository.buildAddLineBody(
      inventoryMovementId: mid,
      orderStatusId: _orderStatus,
      itemName: line.name,
      itemBarcode: line.barcode,
      itemId: line.itemId,
      sku: line.matrixSku,
      price: line.price,
      priceWithTax: line.priceWithTax,
      matrixCode: line.matrixCode,
      rItemMatrixId: matrixId,
      matrixCodeName: line.matrixCodeName,
      lotNO: line.lotNo,
      comments: '',
      reasonQuantityNotArrived: '',
      actualQuantity: line.quantity,
    );
    final res = await _repo.addLine(payload);
    if (!mounted) return false;
    if (res['isSuccessful'] != true) {
      showErrorSnackBar(
          context, res['message']?.toString() ?? 'save_failed');
      return false;
    }
    return true;
  }

  Future<void> _save() async {
    final toSave = _pending.where((l) => l.serverLineId == null).toList();
    if (toSave.isEmpty) {
      showErrorSnackBar(
          context, Locales.string(context, 'please_select_a_product'));
      return;
    }
    setState(() => _saving = true);
    try {
      for (final line in toSave) {
        final ok = _mode == BranchTransferItemMode.inventoryAddLine
            ? await _pushAddLine(line)
            : await _pushLine(line);
        if (!ok) return;
      }
      if (!mounted) return;
      setState(() => _pending.clear());
      InventoryMovementsListRefreshSignal.notify(
        linesSaved: true,
        snackMessageKey: _mode == BranchTransferItemMode.inventoryAddLine
            ? 'inv_lines_added'
            : 'lines_saved',
      );
      Navigator.of(context).pop(true);
    } catch (e) {
      await LogService()
          .log('ERROR', 'IM save movement lines', stackTrace: e.toString());
      if (mounted) showErrorSnackBar(context, e.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _movementSummaryCard(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final st = _orderStatus;
    final accent = _statusAccentColor(st);
    final statusLabel =
        Locales.string(context, InventoryMovementStatus.labelKey(st));
    final movNo = (_movement['inventoryMovementNo'] ??
            _movement['inventory_movement_no'] ??
            '')
        .toString();
    final branchNo = (_movement['inventoryMovementBranchNo'] ??
            _movement['inventory_movement_branch_no'] ??
            '')
        .toString();
    final src = _movementBranchLabel(source: true);
    final dst = _movementBranchLabel(source: false);

    return Card(
      elevation: 0,
      color: cs.surfaceContainerHighest.withValues(alpha: 0.65),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Padding(
        padding: EdgeInsets.all(kPaddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.all(kPaddingSmall),
                  decoration: BoxDecoration(
                    color: kPrimaryColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.sync_alt_rounded,
                    color: kPrimaryColor,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${Locales.string(context, 'inventory_movement_no')} $movNo'
                        '${branchNo.isNotEmpty ? ' · $branchNo' : ''}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          Text(
                            '${Locales.string(context, 'inv_movement_status')}:',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: cs.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          _StatusChip(label: statusLabel, color: accent),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Divider(height: 1, color: cs.outlineVariant.withValues(alpha: 0.6)),
            const SizedBox(height: 12),
            _routeRow(
              context,
              icon: Icons.outbound_rounded,
              labelKey: 'inv_from',
              value: src,
            ),
            const SizedBox(height: 8),
            _routeRow(
              context,
              icon: Icons.flag_rounded,
              labelKey: 'inv_to',
              value: dst,
            ),
          ],
        ),
      ),
    );
  }

  Widget _routeRow(
    BuildContext context, {
    required IconData icon,
    required String labelKey,
    required String value,
  }) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: cs.primary),
        const SizedBox(width: 10),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: theme.textTheme.bodyMedium?.copyWith(
                color: cs.onSurface,
                height: 1.35,
              ),
              children: [
                TextSpan(
                  text: '${Locales.string(context, labelKey)}: ',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                TextSpan(text: value),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _editToolbar(BuildContext context) {
    return Column(
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.symmetric(horizontal: kPaddingMedium),
          title: const LocaleText('bulk_mode'),
          value: _bulk,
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
                  focusNode: _barcodeFocus,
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
                tooltip: Locales.string(context, 'search'),
                icon: const Icon(Icons.qr_code_scanner),
                onPressed: _scanning ? null : _scanBarcode,
              ),
              IconButton(
                tooltip: Locales.string(context, 'products'),
                icon: const Icon(Icons.apps),
                onPressed: _scanning ? null : _chooseProduct,
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _lineCard(
    BuildContext context,
    int index,
    _BranchTransferLine line,
    String fromLabel,
    String toLabel,
  ) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final routeText =
        '${Locales.string(context, 'inv_from')}: $fromLabel  →  ${Locales.string(context, 'inv_to')}: $toLabel';

    return Card(
      margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Padding(
        padding: EdgeInsets.all(kPaddingSmall),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: kPaddingSmall),
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.alt_route, size: 18, color: cs.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      routeText,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: cs.onSurfaceVariant,
                        height: 1.3,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              line.name.isEmpty ? '—' : line.name,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            if (line.barcode.isNotEmpty) Text(line.barcode),
            if (line.matrixCodeName.isNotEmpty || line.matrixCode.isNotEmpty)
              Padding(
                padding: EdgeInsets.only(top: 4),
                child: Text(
                  [line.matrixCodeName, line.matrixCode]
                      .where((e) => e.isNotEmpty)
                      .join(' · '),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ),
            if (line.matrixSku.isNotEmpty)
              Text(
                'SKU: ${line.matrixSku}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: cs.onSurfaceVariant,
                ),
              ),
            if (line.matrixBarcode.isNotEmpty &&
                line.matrixBarcode != line.barcode)
              Text(
                '${Locales.string(context, 'barcode')}: ${line.matrixBarcode}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: cs.onSurfaceVariant,
                ),
              ),
            if (line.serialNo.isNotEmpty)
              Padding(
                padding: EdgeInsets.only(top: 4),
                child: Text(
                  '${Locales.string(context, 'serial_number')}: ${line.serialNo}',
                  style: theme.textTheme.bodySmall,
                ),
              ),
            const SizedBox(height: 8),
            Row(
              children: [
                IconButton(
                  onPressed: () {
                    setState(() {
                      if (line.quantity > 1) line.quantity -= 1;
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
            TextFormField(
              key: ValueKey(
                  'bt-lot-${line.serverLineId ?? 'new'}-${line.itemId}-$index'),
              initialValue: line.lotNo,
              decoration: InputDecoration(
                labelText: Locales.string(context, 'lot_no'),
                border: const OutlineInputBorder(),
              ),
              onChanged: (v) => line.lotNo = v,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _pickWms(line),
                    child: Text(
                      line.position.isNotEmpty
                          ? line.position
                          : Locales.string(context, 'select_wms'),
                    ),
                  ),
                ),
              ],
            ),
            Align(
              alignment: Alignment.centerRight,
              child: line.serverLineId == null
                  ? IconButton(
                      icon: const Icon(Icons.delete, color: kRedColor),
                      onPressed: () => _removeUnsavedLineAt(index),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyLines(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.playlist_add_check_outlined,
              size: 72,
              color: cs.outline.withValues(alpha: 0.85),
            ),
            const SizedBox(height: 16),
            Text(
              Locales.string(context, 'no_lines'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 10),
            Text(
              Locales.string(context, 'please_select_a_product'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _blockingOverlay(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Positioned.fill(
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
                const SizedBox(height: 16),
                Text(
                  Locales.string(context, 'loading'),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w500,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final fromLabel = _movementBranchLabel(source: true);
    final toLabel = _movementBranchLabel(source: false);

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
          Locales.string(
            context,
            _mode == BranchTransferItemMode.inventoryAddLine
                ? 'inv_add_lines'
                : 'branch_transfer_items',
          ),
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
      bottomNavigationBar: _loading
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
                  Locales.string(
                    context,
                    _mode == BranchTransferItemMode.inventoryAddLine
                        ? 'inv_add_lines_submit'
                        : 'po_save_lines',
                  ),
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: _requestBarcodeFocus,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: _movementSummaryCard(context),
                ),
                _editToolbar(context),
                Expanded(
                  child: _pending.isEmpty
                      ? _emptyLines(context)
                      : ListView.builder(
                          padding: EdgeInsets.only(top: 8, bottom: 20),
                          itemCount: _pending.length,
                          itemBuilder: (context, i) => _lineCard(
                            context,
                            i,
                            _pending[i],
                            fromLabel,
                            toLabel,
                          ),
                        ),
                ),
              ],
            ),
          ),
          if (_loading || _saving || _scanning) _blockingOverlay(context),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
      ),
    );
  }
}
