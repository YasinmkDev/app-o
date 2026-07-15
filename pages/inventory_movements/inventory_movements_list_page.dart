import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:provider/provider.dart';

import '../../constants.dart';
import '../../global/global_data.dart';
import '../../global/global_functions.dart';
import '../../global/global_vars.dart';
import '../../models/inventory_movement_status.dart';
import '../../models/user.dart';
import '../../repositories/branch_inventory_movement_repository.dart';
import '../../repositories/branch_repository.dart';
import '../../services/log_service.dart';
import '../../utils.dart';
import '../../utils/inventory_movement_access.dart';
import 'add_inventory_movement_page.dart';
import 'branch_inventory_routes.dart';
import 'branch_transfer_confirm_sheet.dart';
import 'inventory_movement_info_page.dart';
import 'inventory_movements_list_cache.dart';
import 'inventory_movements_list_refresh_signal.dart';

/// Branch inventory movements for the selected branch (same spirit as [PurchaseOrdersPage]).
class InventoryMovementsListPage extends StatefulWidget {
  const InventoryMovementsListPage({super.key});

  @override
  State<InventoryMovementsListPage> createState() =>
      _InventoryMovementsListPageState();
}

class _InventoryMovementsListPageState extends State<InventoryMovementsListPage> {
  final _repo = BranchInventoryMovementRepository();
  final _branchRepo = BranchRepository();
  final _search = TextEditingController();

  bool _loading = true;
  String _query = '';
  List<Map<String, dynamic>> _items = [];
  List<Map<String, dynamic>> _branches = [];
  Map<String, String> _branchIdToName = {};
  String? _filterBranchId;

  User? get _user =>
      Provider.of<GlobalData>(context, listen: false).signedUser;

  @override
  void initState() {
    super.initState();
    InventoryMovementsListRefreshSignal.register(_onTransferLinesSavedRefresh);
    _filterBranchId = InventoryMovementActions.myBranchId();
    _search.addListener(() {
      final q = _search.text.trim();
      if (q != _query) setState(() => _query = q);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _bootstrap();
    });
  }

  List<Map<String, dynamic>> _branchMapsFromGlobals() => branches
      .whereType<Map>()
      .map((e) => Map<String, dynamic>.from(e))
      .toList();

  /// Seeds id→name from [global_vars.branches], then fills gaps from API.
  Future<void> _loadBranchesForLookup() async {
    final fromGlobals = branchIdToNameMapFromGlobals();
    final fallbackBranchList = _branchMapsFromGlobals();

    try {
      final raw = await _branchRepo.getAllBranches();
      if (!mounted) return;
      if (raw is List) {
        final list = raw
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
        final merged = Map<String, String>.from(fromGlobals);
        for (final b in list) {
          final id =
              (b['branchId'] ?? b['branch_id'] ?? b['id'])?.toString().trim() ??
                  '';
          if (id.isEmpty) continue;
          final name = (b['name'] ??
                  b['branchName'] ??
                  b['branch_name'] ??
                  '')
              .toString()
              .trim();
          if (name.isNotEmpty) {
            merged.putIfAbsent(id, () => name);
            merged.putIfAbsent(id.toLowerCase(), () => name);
          }
        }
        setState(() {
          _branches = list.isNotEmpty ? list : fallbackBranchList;
          _branchIdToName = merged;
        });
      } else if (mounted) {
        setState(() {
          _branches = fallbackBranchList;
          _branchIdToName = fromGlobals;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _branches = fallbackBranchList;
          _branchIdToName = fromGlobals;
        });
      }
    }
  }

  void _onTransferLinesSavedRefresh({
    bool linesSaved = false,
    String? snackMessageKey,
  }) {
    _refresh().then((_) {
      if (!mounted) return;
      if (linesSaved) {
        final key = snackMessageKey ?? 'lines_saved';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(Locales.string(context, key))),
        );
      }
    });
  }

  Future<void> _bootstrap() async {
    if (mounted) {
      setState(() {
        _branchIdToName = branchIdToNameMapFromGlobals();
      });
    }
    await _loadBranchesForLookup();
    if (!mounted) return;
    final bid = _filterBranchId ?? InventoryMovementActions.myBranchId();
    if (bid.isNotEmpty && InventoryMovementsListCache.matches(bid)) {
      setState(() {
        _items = InventoryMovementsListCache.snapshot();
        _loading = false;
      });
      return;
    }
    await _refresh();
  }

  @override
  void dispose() {
    InventoryMovementsListRefreshSignal.register(null);
    _search.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final bid = _filterBranchId ??
        InventoryMovementActions.myBranchId();
    if (bid.isEmpty) {
      if (mounted) {
        setState(() {
          _loading = false;
          _items = [];
        });
        showErrorSnackBar(
            context, Locales.string(context, 'please_select_a_branch'));
      }
      return;
    }
    if (!mounted) return;
    setState(() => _loading = true);
    try {
      final res = await _repo.getAllByBranch(
        branchId: bid,
      );
      if (!mounted) return;
      if (res['isSuccessful'] != true) {
        showErrorSnackBar(
            context,
            res['message']?.toString() ??
                Locales.string(context, 'error_loading_data'));
        setState(() => _items = []);
        return;
      }
      final data = res['data'];
      final list = <Map<String, dynamic>>[];
      if (data is List) {
        for (final e in data) {
          if (e is Map) list.add(Map<String, dynamic>.from(e));
        }
      }
      setState(() => _items = list);
      InventoryMovementsListCache.put(bid, list);
    } catch (e) {
      await LogService()
          .log('ERROR', 'IM getAllByBranch', stackTrace: e.toString());
      if (mounted) {
        showErrorSnackBar(context, e.toString());
        setState(() => _items = []);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<Map<String, dynamic>> get _filtered {
    final q = _query.toLowerCase();
    if (q.isEmpty) return _items;
    return _items.where((m) {
      final no = (m['inventoryMovementNo'] ??
              m['inventory_movement_no'] ??
              '')
          .toString();
      final desc = (m['description'] ?? '').toString();
      final com = (m['comments'] ?? '').toString();
      final src = _movementBranchLine(m, source: true).toLowerCase();
      final dst = _movementBranchLine(m, source: false).toLowerCase();
      final st = Locales.string(
        context,
        InventoryMovementStatus.labelKey(
          InventoryMovementActions.statusOf(m),
        ),
      ).toLowerCase();
      return no.toLowerCase().contains(q) ||
          desc.toLowerCase().contains(q) ||
          com.toLowerCase().contains(q) ||
          src.contains(q) ||
          dst.contains(q) ||
          st.contains(q);
    }).toList();
  }

  Future<void> _request(Map<String, dynamic> m) async {
    final id = BranchInventoryMovementRepository.movementId(m);
    if (id == null) return;
    final emp = signedUser?.employeeId ?? nullId;
    try {
      final r = await _repo.requestBranchTransfer({
        'inventoryMovementId': id,
        'employeeId': emp,
      });
      if (!mounted) return;
      if (r['isSuccessful'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(Locales.string(context, 'inv_movement_requested')),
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

  Future<void> _accept(Map<String, dynamic> m) async {
    final id = BranchInventoryMovementRepository.movementId(m);
    if (id == null) return;
    final emp = signedUser?.employeeId ?? nullId;
    final bid = InventoryMovementActions.myBranchId();
    try {
      final r = await _repo.acceptBranchTransfer({
        'inventoryMovementId': id,
        'employeeId': emp,
        'branchId': bid.isNotEmpty ? bid : nullId,
      });
      if (!mounted) return;
      if (r['isSuccessful'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(Locales.string(context, 'inv_movement_accepted')),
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

  Future<void> _transferFrom(Map<String, dynamic> m) async {
    await showBranchTransferConfirmSheet(
      context,
      movement: m,
      transferToDestination: false,
      onSuccessRefresh: _refresh,
    );
  }

  Future<void> _transferTo(Map<String, dynamic> m) async {
    await showBranchTransferConfirmSheet(
      context,
      movement: m,
      transferToDestination: true,
      onSuccessRefresh: _refresh,
    );
  }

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

  String? _branchNameFromDirectory(String id) {
    if (id.isEmpty || id == nullId) return null;
    final direct = _branchIdToName[id] ?? _branchIdToName[id.toLowerCase()];
    if (direct != null && direct.isNotEmpty) return direct;
    for (final e in _branchIdToName.entries) {
      if (e.key.toLowerCase() == id.toLowerCase()) return e.value;
    }
    for (final b in _branches) {
      final bid =
          (b['branchId'] ?? b['branch_id'] ?? b['id'])?.toString().trim() ?? '';
      if (bid.toLowerCase() != id.toLowerCase()) continue;
      final name = (b['name'] ?? b['branchName'] ?? b['branch_name'] ?? '')
          .toString()
          .trim();
      if (name.isNotEmpty) return name;
    }
    return branchDisplayNameFromGlobals(id);
  }

  /// Prefer API display names (`b1Name` / `b2Name`), then merged branch directory + globals.
  String _movementBranchLine(Map<String, dynamic> m, {required bool source}) {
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
    return _branchNameFromDirectory(id) ??
        Locales.string(context, 'unknown');
  }

  int _movementLineCount(Map<String, dynamic> m) {
    final raw = m['lines'] ?? m['lineDetails'] ?? m['line_details'];
    if (raw is List) return raw.length;
    return 0;
  }

  String _movementDateLine(Map<String, dynamic> m) {
    const keys = [
      'requestedDate',
      'requested_date',
      'shipmentDate',
      'shipment_date',
    ];
    for (final k in keys) {
      final raw = m[k];
      if (raw == null || raw.toString().trim().isEmpty) continue;
      try {
        return Utils.formatDate(DateTime.parse(raw.toString()));
      } catch (_) {}
    }
    return '';
  }

  String _movementCommentsLine(Map<String, dynamic> m) {
    final c = (m['comments'] ?? m['description'] ?? '').toString().trim();
    return c;
  }

  Widget _movementCard(Map<String, dynamic> m) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final st = InventoryMovementActions.statusOf(m);
    final statusLabel =
        Locales.string(context, InventoryMovementStatus.labelKey(st));
    final accent = _statusAccentColor(st);
    final no = (m['inventoryMovementNo'] ?? m['inventory_movement_no'] ?? '')
        .toString();
    final branchNo = (m['inventoryMovementBranchNo'] ??
            m['inventory_movement_branch_no'] ??
            '')
        .toString();
    final title =
        '${Locales.string(context, 'inventory_movement_no')} $no${branchNo.isNotEmpty ? ' · $branchNo' : ''}';
    final src = _movementBranchLine(m, source: true);
    final dst = _movementBranchLine(m, source: false);
    final dateStr = _movementDateLine(m);
    final linesN = _movementLineCount(m);
    final comments = _movementCommentsLine(m);

    return Card(
      margin: EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.55)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: LayoutBuilder(
          builder: (context, c) {
            final wide = c.maxWidth >= 520;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _ImListStatusChip(label: statusLabel, color: accent),
                  ],
                ),
                const SizedBox(height: 10),
                if (wide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _routeBlock(
                          context,
                          icon: Icons.outbound_rounded,
                          labelKey: 'inv_from',
                          value: src,
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 6),
                        child: Icon(
                          Icons.arrow_forward_rounded,
                          size: 20,
                          color: scheme.outline,
                        ),
                      ),
                      Expanded(
                        child: _routeBlock(
                          context,
                          icon: Icons.flag_rounded,
                          labelKey: 'inv_to',
                          value: dst,
                        ),
                      ),
                    ],
                  )
                else ...[
                  _routeBlock(
                    context,
                    icon: Icons.outbound_rounded,
                    labelKey: 'inv_from',
                    value: src,
                  ),
                  const SizedBox(height: 6),
                  _routeBlock(
                    context,
                    icon: Icons.flag_rounded,
                    labelKey: 'inv_to',
                    value: dst,
                  ),
                ],
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (dateStr.isNotEmpty)
                      _metaChip(
                        context,
                        icon: Icons.event_outlined,
                        text:
                            '${Locales.string(context, 'date')}: $dateStr',
                        maxLabelWidth: (c.maxWidth - 28).clamp(120.0, 280.0),
                      ),
                    _metaChip(
                      context,
                      icon: Icons.view_list_outlined,
                      text:
                          '${Locales.string(context, 'branch_transfer_lines')}: $linesN',
                      maxLabelWidth: (c.maxWidth - 28).clamp(120.0, 280.0),
                    ),
                  ],
                ),
                if (comments.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    comments,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.35,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Divider(
                  height: 1,
                  color: scheme.outlineVariant.withValues(alpha: 0.6),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      FilledButton.tonal(
                        onPressed: () {
                          BranchInventoryRoutes.openTransferLines(context, m);
                        },
                        child: const LocaleText('branch_transfer_items'),
                      ),
                      const SizedBox(width: 8),
                      FilledButton.tonal(
                        onPressed: () {
                          BranchInventoryRoutes.openAddLines(context, m);
                        },
                        child: const LocaleText('inv_add_lines'),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => InventoryMovementInfoPage(
                                movement: m,
                                branchIdToName: _branchIdToName,
                              ),
                            ),
                          );
                        },
                        child: const LocaleText('inventory_movement_info'),
                      ),
                      if (InventoryMovementActions.showRequest(m, _user)) ...[
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: () => _request(m),
                          child: const LocaleText('request_branch_transfer'),
                        ),
                      ],
                      if (InventoryMovementActions.showAccept(m, _user)) ...[
                        const SizedBox(width: 8),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: kGreenColor,
                            foregroundColor: kWhiteColor,
                          ),
                          onPressed: () => _accept(m),
                          child: const LocaleText('accept_branch_transfer'),
                        ),
                      ],
                      if (InventoryMovementActions.showTransferFromBranch(
                          m, _user)) ...[
                        const SizedBox(width: 8),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: kPrimaryColor,
                            foregroundColor: kWhiteColor,
                          ),
                          onPressed: () => _transferFrom(m),
                          child: const LocaleText('transfer_from_branch'),
                        ),
                      ],
                      if (InventoryMovementActions.showTransferToBranch(
                          m, _user)) ...[
                        const SizedBox(width: 8),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: kBlueAccentColor,
                            foregroundColor: kWhiteColor,
                          ),
                          onPressed: () => _transferTo(m),
                          child: const LocaleText('transfer_to_branch'),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _routeBlock(
    BuildContext context, {
    required IconData icon,
    required String labelKey,
    required String value,
  }) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: kPaddingSmall),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: scheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  Locales.string(context, labelKey),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value.isEmpty ? '—' : value,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _metaChip(
    BuildContext context, {
    required IconData icon,
    required String text,
    double? maxLabelWidth,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final label = Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    return Chip(
      avatar: Icon(icon, size: 18, color: scheme.primary),
      label: maxLabelWidth != null
          ? ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxLabelWidth),
              child: label,
            )
          : label,
      side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      backgroundColor: scheme.surfaceContainerHighest,
      padding: EdgeInsets.symmetric(horizontal: 4),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final list = _filtered;
    final manager = InventoryMovementActions.canPickBranchFilter(_user);
    final w = MediaQuery.sizeOf(context).width;
    final horizontalPad = w < 600
        ? 16.0
        : w < 900
            ? 20.0
            : w < 1200
                ? 24.0
                : 32.0;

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
          Locales.string(context, 'inventory_movements'),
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
        actions: [
          IconButton(
            tooltip: Locales.string(context, 'refresh'),
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loading ? null : _refresh,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        elevation: 2,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddInventoryMovementPage(),
            ),
          ).then((_) {
            if (mounted) _refresh();
          });
        },
        icon: const Icon(Icons.add_rounded),
        label: const LocaleText('add_inventory_movement'),
      ),
      body: _loading
          ? Center(
              child: CupertinoActivityIndicator(
                radius: 16,
                color: scheme.primary,
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                    if (manager && _branches.isNotEmpty)
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                            horizontalPad, 12, horizontalPad, 0),
                        child: DropdownButtonFormField<String>(
                          decoration: InputDecoration(
                            labelText: Locales.string(context, 'branch'),
                            border: const OutlineInputBorder(),
                          ),
                          initialValue: _filterBranchId != null &&
                                  _branches.any((b) =>
                                      (b['branchId'] ??
                                              b['branch_id'] ??
                                              b['id'])
                                          ?.toString() ==
                                      _filterBranchId)
                              ? _filterBranchId
                              : null,
                          items: _branches
                              .map(
                                (b) => DropdownMenuItem<String>(
                                  value: (b['branchId'] ??
                                          b['branch_id'] ??
                                          b['id'])
                                      ?.toString(),
                                  child: Text(
                                    (b['name'] ??
                                            b['branchName'] ??
                                            b['branch_name'] ??
                                            b['branchId'] ??
                                            b['branch_id'])
                                        .toString(),
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            setState(() => _filterBranchId = v);
                            _refresh();
                          },
                        ),
                      ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                          horizontalPad, 12, horizontalPad, 8),
                      child: TextField(
                        controller: _search,
                        decoration: InputDecoration(
                          hintText: Locales.string(
                              context, 'please_enter_a_search_key'),
                          prefixIcon: const Icon(Icons.search_rounded),
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ),
                    Expanded(
                      child: list.isEmpty
                          ? Center(
                              child: Padding(
                                padding: EdgeInsets.all(24),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.inventory_2_outlined,
                                      size: 56,
                                      color: scheme.outline,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      Locales.string(
                                          context, 'no_inventory_movements'),
                                      textAlign: TextAlign.center,
                                      style: theme.textTheme.titleMedium,
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : RefreshIndicator(
                              onRefresh: _refresh,
                              color: scheme.primary,
                              child: ListView.builder(
                                padding: EdgeInsets.fromLTRB(
                                    horizontalPad, 4, horizontalPad, 100),
                                itemCount: list.length,
                                itemBuilder: (context, i) =>
                                    _movementCard(list[i]),
                              ),
                            ),
                    ),
                  ],
            ),
    );
  }
}

class _ImListStatusChip extends StatelessWidget {
  const _ImListStatusChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
