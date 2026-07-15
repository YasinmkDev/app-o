import 'package:flutter/cupertino.dart';
import 'package:resturantpos/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';

import '../../constants.dart';
import '../../global/global_functions.dart';
import '../../models/inventory_movement_status.dart';
import '../../repositories/branch_inventory_movement_repository.dart';

/// Header + lines for one inventory movement. Lines load from the movement map
/// when present; otherwise from `GET /inventory_movement/GetLines`.
class InventoryMovementInfoPage extends StatefulWidget {
  const InventoryMovementInfoPage({
    super.key,
    required this.movement,
    this.branchIdToName = const {},
  });

  final Map<String, dynamic> movement;
  /// Optional id→name map (e.g. list page merge); also uses [global_vars.branches] via [branchDisplayNameFromGlobals].
  final Map<String, String> branchIdToName;

  @override
  State<InventoryMovementInfoPage> createState() =>
      _InventoryMovementInfoPageState();
}

class _InventoryMovementInfoPageState extends State<InventoryMovementInfoPage> {
  final _repo = BranchInventoryMovementRepository();
  List<Map<String, dynamic>> _lines = [];
  bool _linesLoading = false;
  String? _linesError;

  static String _branchLine(
    Map<String, dynamic> m, {
    required bool source,
    Map<String, String> idToName = const {},
  }) {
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
    if (id == null || id.isEmpty || id == nullId) return '';
    final fromMap = idToName[id];
    if (fromMap != null && fromMap.isNotEmpty) return fromMap;
    final fromGlobals = branchDisplayNameFromGlobals(id);
    if (fromGlobals != null && fromGlobals.isNotEmpty) return fromGlobals;
    return '';
  }

  @override
  void initState() {
    super.initState();
    final embedded =
        BranchInventoryMovementRepository.linesFromMovement(widget.movement);
    if (embedded.isNotEmpty) {
      _lines = embedded;
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadLinesFromApi());
    }
  }

  Future<void> _loadLinesFromApi() async {
    final id = BranchInventoryMovementRepository.movementId(widget.movement);
    if (id == null || id.isEmpty) {
      return;
    }
    setState(() {
      _linesLoading = true;
      _linesError = null;
    });
    try {
      final list = await _repo.fetchLinesForMovement(id);
      if (!mounted) return;
      setState(() {
        _lines = list;
        _linesLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _linesError = e.toString();
        _lines = [];
        _linesLoading = false;
      });
    }
  }

  Widget _kv(BuildContext context, String key, String value) {
    if (value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: Text(
              Locales.string(context, key),
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Theme.of(context).hintColor,
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: Text(value),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final movement = widget.movement;
    final no = (movement['inventoryMovementNo'] ??
            movement['inventory_movement_no'] ??
            '')
        .toString();
    final branchNo = (movement['inventoryMovementBranchNo'] ??
            movement['inventory_movement_branch_no'] ??
            '')
        .toString();
    final desc = (movement['description'] ?? '').toString();
    var src = _branchLine(movement,
        source: true, idToName: widget.branchIdToName);
    var dst = _branchLine(movement,
        source: false, idToName: widget.branchIdToName);
    if (src.isEmpty) {
      final id = (movement['sourceBranchId'] ?? movement['source_branch_id'])
          ?.toString()
          .trim();
      if (id != null && id.isNotEmpty && id != nullId) {
        src = Locales.string(context, 'unknown');
      }
    }
    if (dst.isEmpty) {
      final id = (movement['destinationBranchId'] ??
              movement['destination_branch_id'])
          ?.toString()
          .trim();
      if (id != null && id.isNotEmpty && id != nullId) {
        dst = Locales.string(context, 'unknown');
      }
    }
    final st = InventoryMovementStatus.parse(
        movement['orderStatusId'] ?? movement['order_status_id']);
    final statusLabel = Locales.string(
      context,
      InventoryMovementStatus.labelKey(st),
    );

    return Scaffold(
      appBar: AppBar(
        title: const LocaleText('inventory_movement_info'),
        actions: [
          if (_linesLoading)
            const Padding(
              padding: EdgeInsets.only(right: 12),
              child: Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CupertinoActivityIndicator(),
                ),
              ),
            )
          else if (_linesError != null)
            IconButton(
              tooltip: Locales.string(context, 'retry'),
              onPressed: () {
                setState(() {
                  _linesError = null;
                  _lines = [];
                });
                _loadLinesFromApi();
              },
              icon: const Icon(Icons.refresh),
            ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.all(kPaddingMedium),
        children: [
          _kv(context, 'inventory_movement_no', '$no / $branchNo'),
          _kv(context, 'inv_movement_status', statusLabel),
          if (src.isNotEmpty) _kv(context, 'source_branch', src),
          if (dst.isNotEmpty) _kv(context, 'destination_branch', dst),
          if (desc.isNotEmpty) _kv(context, 'description', desc),
          const Divider(height: 24),
          Text(
            Locales.string(context, 'branch_transfer_lines'),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (_linesLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CupertinoActivityIndicator()),
            )
          else if (_linesError != null)
            Padding(
              padding: EdgeInsets.symmetric(vertical: kPaddingSmall),
              child: Text(
                _linesError!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.error,
                    ),
              ),
            )
          else if (_lines.isNotEmpty)
            ..._lines.map((m) {
              final name = (m['itemName'] ??
                      m['item_name'] ??
                      m['name'] ??
                      '')
                  .toString();
              final qty = (m['quantity'] ?? m['actual_quantity'] ?? '')
                  .toString();
              return ListTile(
                dense: true,
                title: Text(name.isEmpty ? '—' : name),
                subtitle: Text('${Locales.string(context, 'quantity')}: $qty'),
              );
            })
          else
            Text(Locales.string(context, 'no_lines')),
        ],
      ),
    );
  }
}
