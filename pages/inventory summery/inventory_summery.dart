import 'package:flutter/cupertino.dart';
import 'package:resturantpos/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/repositories/branch_repository.dart';
import 'package:resturantpos/services/api_services.dart';

import '../../constants.dart';
import '../../global/global_functions.dart';
import 'package:intl/intl.dart';
import '../../repositories/inventory_repository.dart';
import 'inventory_item_detail_page.dart';
import 'inventory_row_snapshot.dart';
import 'inventory_themed_cards.dart';

class InventorySummerPage extends StatefulWidget {
  const InventorySummerPage({Key? key}) : super(key: key);

  @override
  State<InventorySummerPage> createState() => _InventorySummerPageState();
}

class _InventorySummerPageState extends State<InventorySummerPage> {
  final ScrollController balanceScrollController = ScrollController();
  dynamic selectedInventoryList;
  dynamic selectedBranch;

  final TextEditingController txtFromDate = TextEditingController();
  final TextEditingController txtToDate = TextEditingController();

  bool isLoading = true;

  List posBalances = [];
  List allBalances = [];
  List posInventoryLists = [];

  final InventoryRepository _inventoryRepository = InventoryRepository();
  final DateFormat _dateFormatter = DateFormat('yyyy-MM-dd');
  DateTime? _fromDate;
  DateTime? _toDate;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      fetchData();
    });
  }

  Future<void> fetchData() async {
    if (!mounted) return;
    setState(() {
      isLoading = true;
    });

    try {
      await _ensureBranchesLoaded();
      await _ensureInventoryListsLoaded();

      final List<dynamic> balances = await getAllInventoryBalances();
      allBalances = List.from(balances);
      _applyFilters();
    } catch (error) {
      showError(error.toString(), context);
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> _ensureBranchesLoaded() async {
    if (branches.isNotEmpty) return;
    try {
      final result = await BranchRepository().getAllBranches();
      branches = List.from(result ?? []);
    } catch (error) {
      rethrow;
    }
  }

  Future<void> _ensureInventoryListsLoaded() async {
    if (inventoryLists.isNotEmpty) return;
    try {
      final result = await _inventoryRepository.getInventoryLists();
      final listResult = result is List ? result : [];
      inventoryLists = List.from(listResult);
    } catch (error) {
      rethrow;
    }
  }

  DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is String && value.isNotEmpty) {
      try {
        return DateTime.parse(value).toLocal();
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  void _applyFilters() {
    List filteredInventoryLists = List.from(inventoryLists);
    if (selectedBranch != null) {
      final branchId = selectedBranch['branchId'];
      filteredInventoryLists = filteredInventoryLists
          .where((inv) => (inv['branchId'] ?? inv['branch_id']) == branchId)
          .toList();
    }

    if (selectedInventoryList != null &&
        !filteredInventoryLists.any((inv) =>
            inv['inventoryListId'] ==
            selectedInventoryList['inventoryListId'])) {
      selectedInventoryList = null;
    }

    List filteredBalances = List.from(allBalances);
    if (selectedBranch != null) {
      final branchId = selectedBranch['branchId'];
      filteredBalances = filteredBalances
          .where((balance) =>
              (balance['branchId'] ?? balance['branch_id']) == branchId)
          .toList();
    }

    if (selectedInventoryList != null) {
      final inventoryListId = selectedInventoryList['inventoryListId'];
      filteredBalances = filteredBalances
          .where((balance) =>
              (balance['inventoryListId'] ?? balance['inventory_list_id']) ==
              inventoryListId)
          .toList();
    }

    if (_fromDate != null && _toDate != null) {
      final from = DateTime(_fromDate!.year, _fromDate!.month, _fromDate!.day);
      final to = DateTime(
          _toDate!.year, _toDate!.month, _toDate!.day, 23, 59, 59, 999);
      filteredBalances = filteredBalances.where((balance) {
        final date = _parseDate(balance['transactionDate'] ??
            balance['transaction_date'] ??
            balance['createdOn'] ??
            balance['created_on']);
        if (date == null) return true;
        return !date.isBefore(from) && !date.isAfter(to);
      }).toList();
    }

    filteredBalances.sort((a, b) {
      final dateA = _parseDate(a['transactionDate'] ?? a['transaction_date']);
      final dateB = _parseDate(b['transactionDate'] ?? b['transaction_date']);
      final safeA = dateA ?? DateTime.fromMillisecondsSinceEpoch(0);
      final safeB = dateB ?? DateTime.fromMillisecondsSinceEpoch(0);
      return safeB.compareTo(safeA);
    });

    if (mounted) {
      setState(() {
        posInventoryLists = filteredInventoryLists;
        posBalances = filteredBalances;
      });
    }
  }

  Future<void> _pickDate({required bool isFrom}) async {
    final initialDate =
        isFrom ? (_fromDate ?? DateTime.now()) : (_toDate ?? DateTime.now());
    final firstDate = DateTime(2000);
    final lastDate = DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: kPrimaryColor,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        final normalized = DateTime(picked.year, picked.month, picked.day);
        if (isFrom) {
          _fromDate = normalized;
          txtFromDate.text = _dateFormatter.format(normalized);
          if (_toDate != null && _fromDate!.isAfter(_toDate!)) {
            _toDate = _fromDate;
            txtToDate.text = _dateFormatter.format(_toDate!);
          }
        } else {
          _toDate = normalized;
          txtToDate.text = _dateFormatter.format(normalized);
          if (_fromDate != null && _toDate!.isBefore(_fromDate!)) {
            _fromDate = _toDate;
            txtFromDate.text = _dateFormatter.format(_fromDate!);
          }
        }
      });
    }
  }

  void _onBranchChanged(dynamic value) {
    setState(() {
      selectedBranch = value;
      selectedInventoryList = null;
    });
    _applyFilters();
  }

  void _onInventoryChanged(dynamic value) {
    setState(() {
      selectedInventoryList = value;
    });
    _applyFilters();
  }

  Future<void> _openItemDetail(Map<dynamic, dynamic> row) async {
    if (!mounted) return;
    await Navigator.of(context).push<void>(
      buildInventoryDetailRoute(
        balanceRow: row,
        filteredBalances: List<dynamic>.from(posBalances),
        selectedBranch: selectedBranch,
        selectedInventoryList: selectedInventoryList,
      ),
    );
  }

  /// Cash-tray style status pill (strong colors).
  Widget _inventoryStatusBadge(BuildContext context, String status) {
    final s = status.toLowerCase();
    Color bg;
    if (s.contains('below zero')) {
      bg = const Color(0xFFC62828);
    } else if (s.contains('overload')) {
      bg = const Color(0xFFEF6C00);
    } else if (s.contains('below minimum')) {
      bg = const Color(0xFFF9A825);
    } else if (s.contains('out of stock')) {
      bg = const Color(0xFF616161);
    } else {
      bg = const Color(0xFF2E7D32);
    }
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 140),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 4),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          status,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: kWhiteColor,
            fontSize: textSmallStyle.fontSize,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.2,
          ),
        ),
      ),
    );
  }

  Widget _summaryMetric(
    BuildContext context,
    String label,
    String value,
    Color? valueColor,
  ) {
    if (value.isEmpty) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    final base = Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 13);
    return Padding(
      padding: EdgeInsets.only(right: 16, bottom: 4),
      child: Text.rich(
        TextSpan(
          style: base,
          children: [
            TextSpan(
              text: '$label: ',
              style: TextStyle(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
            TextSpan(
              text: value,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: valueColor ?? scheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color? _statusTextColor(String status) {
    final s = status.toLowerCase();
    if (s.contains('below zero')) return const Color(0xFFC62828);
    if (s.contains('overload')) return const Color(0xFFEF6C00);
    if (s.contains('below minimum')) return const Color(0xFFF57F17);
    if (s.contains('out of stock')) return const Color(0xFF616161);
    if (s.contains('ok')) return const Color(0xFF2E7D32);
    return null;
  }

  /// Full-width list row, similar to Cash Tray cards (not a grid).
  Widget _buildBalanceCard(BuildContext context, Map<dynamic, dynamic> row) {
    final snap = InventoryRowSnapshot.fromBalance(row);
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final wide = MediaQuery.sizeOf(context).width >= 720;

    final cardBg = dark
        ? scheme.surfaceContainerHigh
        : (snap.quantity < 0
            ? const Color(0xFFFFF5F5)
            : snap.quantity > 0
                ? const Color(0xFFF5FBF7)
                : kWhiteColor);

    final cardBorder = dark
        ? scheme.outlineVariant.withValues(alpha: 0.55)
        : (snap.quantity < 0
            ? const Color(0xFFFFCDD2)
            : snap.quantity > 0
                ? const Color(0xFFC8E6C9)
                : const Color(0xFFE0E0E0));

    return Padding(
      padding: EdgeInsets.only(bottom: 6),
      child: Material(
        color: kTransparentColor,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => _openItemDetail(row),
          child: Ink(
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: cardBorder),
              boxShadow: [
                BoxShadow(
                  color: kBlackColor.withValues(alpha: dark ? 0.25 : 0.06),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (snap.quantity > 0)
                    Container(
                      height: 3,
                      color: const Color(0xFF43A047),
                    )
                  else if (snap.quantity < 0)
                    Container(
                      height: 3,
                      color: const Color(0xFFE53935),
                    ),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: wide ? 12 : 10,
                      vertical: wide ? 10 : 8,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _inventoryStatusBadge(context, snap.status),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                snap.name.isEmpty ? '—' : snap.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: wide ? 16 : 15,
                                  fontWeight: FontWeight.w700,
                                  color: scheme.onSurface,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            inventoryQuantityPill(context, snap.quantity),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: scheme.onSurfaceVariant,
                              size: 22,
                            ),
                          ],
                        ),
                        if (snap.barcode.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            snap.barcode,
                            style: TextStyle(
                              fontSize: 12,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                        const SizedBox(height: 10),
                        if (wide)
                          Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              _summaryMetric(
                                context,
                                Locales.string(context, 'category'),
                                snap.category,
                                null,
                              ),
                              _summaryMetric(
                                context,
                                Locales.string(context, 'status'),
                                snap.status,
                                _statusTextColor(snap.status),
                              ),
                              _summaryMetric(
                                context,
                                Locales.string(context, 'minimum_stock'),
                                snap.minStock,
                                null,
                              ),
                              _summaryMetric(
                                context,
                                Locales.string(context, 'maximum_stock'),
                                snap.maxStock,
                                null,
                              ),
                            ],
                          )
                        else
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _summaryMetric(
                                context,
                                Locales.string(context, 'category'),
                                snap.category,
                                null,
                              ),
                              _summaryMetric(
                                context,
                                Locales.string(context, 'status'),
                                snap.status,
                                _statusTextColor(snap.status),
                              ),
                              _summaryMetric(
                                context,
                                Locales.string(context, 'minimum_stock'),
                                snap.minStock,
                                null,
                              ),
                              _summaryMetric(
                                context,
                                Locales.string(context, 'maximum_stock'),
                                snap.maxStock,
                                null,
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBalancesListView() {
    return ListView.builder(
      controller: balanceScrollController,
      padding: EdgeInsets.fromLTRB(12, 6, 12, 12),
      itemCount: posBalances.length,
      itemBuilder: (context, index) {
        final raw = posBalances[index];
        if (raw is! Map) return const SizedBox.shrink();
        final row = Map<dynamic, dynamic>.from(raw);
        return _buildBalanceCard(context, row);
      },
    );
  }

  Widget _branchDropdown(BuildContext context, {required bool expanded}) {
    final scheme = Theme.of(context).colorScheme;
    final dd = DropdownButtonFormField<dynamic>(
      // Controlled selection; `value` still required for updates after setState.
      // ignore: deprecated_member_use
      value: selectedBranch,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: Locales.string(context, 'branch'),
        border: OutlineInputBorder(
          borderRadius: appSurfaceRadius,
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        filled: true,
        fillColor: scheme.surfaceContainerHighest,
      ),
      items: [
        DropdownMenuItem<dynamic>(
          value: null,
          child: Text(Locales.string(context, 'all_branches')),
        ),
        ...branches.map<DropdownMenuItem<dynamic>>((b) {
          return DropdownMenuItem<dynamic>(
            value: b,
            child: Text(
              (b['name'] ?? '').toString(),
              overflow: TextOverflow.ellipsis,
            ),
          );
        }),
      ],
      onChanged: _onBranchChanged,
    );
    if (expanded) return Expanded(child: dd);
    return dd;
  }

  Widget _inventoryDropdown(BuildContext context, {required bool expanded}) {
    final scheme = Theme.of(context).colorScheme;
    final dd = DropdownButtonFormField<dynamic>(
      // ignore: deprecated_member_use
      value: selectedInventoryList,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: Locales.string(context, 'inventories'),
        border: OutlineInputBorder(
          borderRadius: appSurfaceRadius,
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        filled: true,
        fillColor: scheme.surfaceContainerHighest,
      ),
      items: [
        DropdownMenuItem<dynamic>(
          value: null,
          child: Text(Locales.string(context, 'all_inventories')),
        ),
        ...posInventoryLists.map<DropdownMenuItem<dynamic>>((inv) {
          return DropdownMenuItem<dynamic>(
            value: inv,
            child: Text(
              (inv['name'] ?? '').toString(),
              overflow: TextOverflow.ellipsis,
            ),
          );
        }),
      ],
      onChanged: _onInventoryChanged,
    );
    if (expanded) return Expanded(child: dd);
    return dd;
  }

  Widget _buildFilterStrip(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final wide = MediaQuery.sizeOf(context).width >= 1100;

    final applyBtn = SizedBox(
      width: wide ? null : double.infinity,
      child: FilledButton.icon(
        onPressed: () => _applyFilters(),
        icon: const Icon(Icons.filter_alt_outlined, size: 20),
        label: Text(Locales.string(context, 'apply_filters')),
        style: FilledButton.styleFrom(
          backgroundColor: kPrimaryColor,
          foregroundColor: kWhiteColor,
          padding: EdgeInsets.symmetric(vertical: 14, horizontal: kPaddingMedium),
          shape: RoundedRectangleBorder(borderRadius: appSurfaceRadius),
        ),
      ),
    );

    return Card(
      margin: EdgeInsets.fromLTRB(12, 10, 12, 6),
      elevation: 0,
      color: scheme.surfaceContainerHighest,
      shape: RoundedRectangleBorder(
        borderRadius: appSurfaceRadius,
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: _datePickerTile(
                      context: context,
                      labelKey: 'from_date',
                      controller: txtFromDate,
                      onTap: () => _pickDate(isFrom: true),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _datePickerTile(
                      context: context,
                      labelKey: 'to_date',
                      controller: txtToDate,
                      onTap: () => _pickDate(isFrom: false),
                    ),
                  ),
                  const SizedBox(width: 10),
                  _branchDropdown(context, expanded: true),
                  const SizedBox(width: 10),
                  _inventoryDropdown(context, expanded: true),
                  const SizedBox(width: 10),
                  applyBtn,
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: _datePickerTile(
                          context: context,
                          labelKey: 'from_date',
                          controller: txtFromDate,
                          onTap: () => _pickDate(isFrom: true),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _datePickerTile(
                          context: context,
                          labelKey: 'to_date',
                          controller: txtToDate,
                          onTap: () => _pickDate(isFrom: false),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _branchDropdown(context, expanded: false),
                  const SizedBox(height: 10),
                  _inventoryDropdown(context, expanded: false),
                  const SizedBox(height: 12),
                  applyBtn,
                ],
              ),
      ),
    )
        .animate()
        .fadeIn(duration: 280.ms, curve: Curves.easeOutCubic)
        .slideY(begin: -0.04, end: 0, duration: 280.ms, curve: Curves.easeOutCubic);
  }

  Widget _datePickerTile({
    required BuildContext context,
    required String labelKey,
    required TextEditingController controller,
    required VoidCallback onTap,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: kTransparentColor,
      child: InkWell(
        onTap: onTap,
        borderRadius: appSurfaceRadius,
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: Locales.string(context, labelKey),
            suffixIcon: Icon(Icons.calendar_today_outlined,
                size: 18, color: scheme.onSurfaceVariant),
            border: OutlineInputBorder(
              borderRadius: appSurfaceRadius,
              borderSide: BorderSide(color: scheme.outlineVariant),
            ),
            filled: true,
            fillColor: scheme.surface,
          ),
          child: Text(
            controller.text.isEmpty ? ' ' : controller.text,
            style: TextStyle(
              color: controller.text.isEmpty
                  ? scheme.onSurfaceVariant
                  : scheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBalancesSwitcher() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 280),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      layoutBuilder: (currentChild, previousChildren) {
        return Stack(
          alignment: Alignment.center,
          children: <Widget>[
            ...previousChildren,
            if (currentChild != null) currentChild,
          ],
        );
      },
      child: isLoading
          ? Center(
              key: const ValueKey('loading'),
              child: CupertinoActivityIndicator(
                radius: 15,
                color: kPrimaryColor,
              ),
            )
          : posBalances.isEmpty
              ? Center(
                  key: const ValueKey('empty'),
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.inventory_2_outlined,
                          size: 48,
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.35),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          Locales.string(context, 'inventory_summary_empty'),
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withValues(alpha: 0.65),
                              ),
                        ),
                      ],
                    ),
                  ),
                )
              : KeyedSubtree(
                  key: const ValueKey('cards'),
                  child: _buildBalancesListView(),
                ),
    );
  }

  @override
  void dispose() {
    balanceScrollController.dispose();
    txtFromDate.dispose();
    txtToDate.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: const LocaleText('inventory_summery'),
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: Locales.string(context, 'refresh'),
            onPressed: isLoading ? null : () => fetchData(),
            icon: isLoading
                ? SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  )
                : const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildFilterStrip(context),
          Expanded(child: _buildBalancesSwitcher()),
        ],
      ),
    );
  }
}
