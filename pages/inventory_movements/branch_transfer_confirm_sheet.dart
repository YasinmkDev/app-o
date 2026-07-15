import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';

import '../../constants.dart';
import '../../global/global_vars.dart';
import '../../repositories/branch_inventory_movement_repository.dart';
import '../inventories/inventory pages/wms/select_wms_entries.dart';

/// Shows a bottom sheet to review/edit `lineDetails`, then calls transfer API.
Future<void> showBranchTransferConfirmSheet(
  BuildContext context, {
  required Map<String, dynamic> movement,
  required bool transferToDestination,
  required Future<void> Function() onSuccessRefresh,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
      child: _BranchTransferConfirmBody(
        movement: movement,
        transferToDestination: transferToDestination,
        hostContext: context,
        onSuccessRefresh: onSuccessRefresh,
      ),
    ),
  );
}

void _snack(BuildContext context, String msg, {bool error = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(msg),
      backgroundColor: error ? kRedColor : null,
      duration: Duration(seconds: error ? 5 : 3),
    ),
  );
}

class _TransferLineRow {
  _TransferLineRow({
    required this.lineId,
    required this.wmsPosition,
    required this.wmsPositionId,
    required this.serial,
    required this.itemId,
    required this.itemName,
  });

  String lineId;
  String wmsPosition;
  String wmsPositionId;
  String serial;
  final String itemId;
  final String itemName;

  factory _TransferLineRow.fromLineMap(Map<String, dynamic> line) {
    final d = BranchInventoryMovementRepository.lineDetailFromMovementLine(line);
    final lid = BranchInventoryMovementRepository.movementLineIdOf(line) ?? '';
    return _TransferLineRow(
      lineId: lid,
      wmsPosition: (d['wmsPosition'] ?? '').toString(),
      wmsPositionId: (d['wmsPositionId'] ?? nullId).toString(),
      serial: (d['serial'] ?? '').toString(),
      itemId: (line['itemId'] ?? line['item_id'] ?? '').toString(),
      itemName: (line['itemName'] ?? line['item_name'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toPayload() => <String, dynamic>{
        'lineId': lineId.isEmpty ? nullId : lineId,
        'wmsPosition': wmsPosition,
        'wmsPositionId':
            wmsPositionId.trim().isEmpty ? nullId : wmsPositionId.trim(),
        'serial': serial,
      };

  bool get hasValidLineId =>
      lineId.isNotEmpty && lineId != nullId;

  bool get hasWms =>
      wmsPositionId.trim().isNotEmpty && wmsPositionId.trim() != nullId;
}

class _BranchTransferConfirmBody extends StatefulWidget {
  const _BranchTransferConfirmBody({
    required this.movement,
    required this.transferToDestination,
    required this.hostContext,
    required this.onSuccessRefresh,
  });

  final Map<String, dynamic> movement;
  final bool transferToDestination;
  final BuildContext hostContext;
  final Future<void> Function() onSuccessRefresh;

  @override
  State<_BranchTransferConfirmBody> createState() =>
      _BranchTransferConfirmBodyState();
}

class _BranchTransferConfirmBodyState extends State<_BranchTransferConfirmBody> {
  final _repo = BranchInventoryMovementRepository();
  final List<_TransferLineRow> _rows = [];
  bool _loading = true;
  bool _submitting = false;
  String? _loadError;

  String get _mid =>
      BranchInventoryMovementRepository.movementOrderIdForTransfer(
          widget.movement);

  @override
  void initState() {
    super.initState();
    _loadLines();
  }

  Future<void> _loadLines() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      var list = BranchInventoryMovementRepository.linesFromMovement(
          widget.movement);
      if (list.isEmpty && _mid.isNotEmpty) {
        list = await _repo.fetchLinesForMovement(_mid);
      }
      if (!mounted) return;
      if (list.isEmpty) {
        setState(() {
          _loadError = Locales.string(
              context, 'please_save_lines_first');
          _rows.clear();
        });
        return;
      }
      setState(() {
        _rows
          ..clear()
          ..addAll(list.map(_TransferLineRow.fromLineMap));
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _loadError = e.toString();
          _rows.clear();
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }


  Future<void> _pickWms(_TransferLineRow row) async {
    if (row.itemId.isEmpty) {
      _snack(context, Locales.string(context, 'please_select_a_product'),
          error: true);
      return;
    }
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => SelectWmsEntries(
          itemId: row.itemId,
          onSelect: (map) {
            final id = (map['inventoryWmsId'] ??
                    map['inventory_wms_id'] ??
                    map['wmsPositionId'] ??
                    nullId)
                .toString();
            setState(() {
              row.wmsPositionId = id.isEmpty ? nullId : id;
              row.wmsPosition = (map['position'] ?? '').toString();
            });
          },
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _submit() async {
    if (_rows.isEmpty) return;
    for (final r in _rows) {
      if (!r.hasValidLineId) {
        _snack(
            context,
            Locales.string(context, 'inv_transfer_line_id_missing'),
            error: true);
        return;
      }
      if (!r.hasWms) {
        _snack(
            context,
            Locales.string(context, 'inv_transfer_wms_required'),
            error: true);
        return;
      }
    }

    final emp = signedUser?.employeeId ?? nullId;
    if (_mid.isEmpty || emp == nullId) {
      _snack(context, Locales.string(context, 'error_loading_data'),
          error: true);
      return;
    }

    setState(() => _submitting = true);
    try {
      final lineDetails = _rows.map((e) => e.toPayload()).toList();
      final Map<String, dynamic> res;
      if (widget.transferToDestination) {
        final body = BranchInventoryMovementRepository.buildTransferToBranchBody(
          movementOrderId: _mid,
          employeeId: emp,
          updateQtySendBack: true,
          lines: lineDetails,
        );
        res = await _repo.transferToBranch(body);
      } else {
        final body =
            BranchInventoryMovementRepository.buildTransferFromBranchBody(
          movementOrderId: _mid,
          employeeId: emp,
          lines: lineDetails,
        );
        res = await _repo.transferFromBranch(body);
      }
      if (!mounted) return;
      if (res['isSuccessful'] == true) {
        Navigator.pop(context);
        _snack(
          widget.hostContext,
          Locales.string(
            widget.hostContext,
            widget.transferToDestination
                ? 'inv_movement_transfer_to_ok'
                : 'inv_movement_transfer_from_ok',
          ),
        );
        await widget.onSuccessRefresh();
      } else {
        final msg = res['message']?.toString() ?? 'save_failed';
        _snack(widget.hostContext, msg, error: true);
      }
    } catch (e) {
      if (mounted) {
        _snack(widget.hostContext, e.toString(), error: true);
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final titleKey = widget.transferToDestination
        ? 'transfer_to_branch'
        : 'transfer_from_branch';

    final sheetH = MediaQuery.sizeOf(context).height * 0.88;
    return SizedBox(
      height: sheetH,
      child: Material(
        color: scheme.surface,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
              Padding(
                padding: EdgeInsets.fromLTRB(20, 8, 20, 4),
                child: Text(
                  Locales.string(context, titleKey),
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: LocaleText(
                  'inv_transfer_review_hint',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              if (_loading)
                const Expanded(
                  child: Center(child: CupertinoActivityIndicator()),
                )
              else if (_loadError != null)
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(20, 0, 20, 16),
                    children: [
                      Text(
                        _loadError!,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: scheme.error,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Center(
                        child: FilledButton.tonalIcon(
                          onPressed: _loading ? null : _loadLines,
                          icon: const Icon(Icons.refresh),
                          label: Text(Locales.string(context, 'retry')),
                        ),
                      ),
                    ],
                  ),
                )
              else
                Expanded(
                  child: ListView.builder(
                    padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
                    itemCount: _rows.length,
                    itemBuilder: (context, i) {
                      final row = _rows[i];
                      return Card(
                        margin: EdgeInsets.only(bottom: 10),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(
                            color: scheme.outlineVariant
                                .withValues(alpha: 0.55),
                          ),
                        ),
                        child: Padding(
                          padding: EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                row.itemName.isEmpty ? '—' : row.itemName,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (!row.hasValidLineId)
                                Padding(
                                  padding: EdgeInsets.only(top: 6),
                                  child: Text(
                                    Locales.string(
                                        context, 'inv_transfer_line_id_missing'),
                                    style: theme.textTheme.labelMedium?.copyWith(
                                      color: scheme.error,
                                    ),
                                  ),
                                ),
                              const SizedBox(height: 8),
                              TextFormField(
                                key: ValueKey(
                                    'wmspos-${row.lineId}-${row.wmsPosition}-${row.wmsPositionId}'),
                                initialValue: row.wmsPosition,
                                decoration: InputDecoration(
                                  labelText:
                                      Locales.string(context, 'select_wms'),
                                  border: const OutlineInputBorder(),
                                  isDense: true,
                                ),
                                onChanged: (v) => row.wmsPosition = v,
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: _submitting
                                          ? null
                                          : () => _pickWms(row),
                                      icon: const Icon(Icons.place_outlined,
                                          size: 18),
                                      label: Text(
                                        row.hasWms
                                            ? (row.wmsPosition.isNotEmpty
                                                ? row.wmsPosition
                                                : Locales.string(
                                                    context, 'select_wms'))
                                            : Locales.string(
                                                context, 'select_wms'),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                initialValue: row.serial,
                                decoration: InputDecoration(
                                  labelText: Locales.string(
                                      context, 'serial_number'),
                                  border: const OutlineInputBorder(),
                                  isDense: true,
                                ),
                                onChanged: (v) => row.serial = v,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              SafeArea(
                minimum: EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed:
                            _submitting ? null : () => Navigator.pop(context),
                        child: Text(Locales.string(context, 'cancel')),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: FilledButton(
                        onPressed: (_loading ||
                                _loadError != null ||
                                _rows.isEmpty ||
                                _submitting)
                            ? null
                            : _submit,
                        child: _submitting
                            ? const SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: kWhiteColor,
                                ),
                              )
                            : Text(Locales.string(context, 'confirm')),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
    );
  }
}
