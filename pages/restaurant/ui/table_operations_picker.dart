// ignore_for_file: use_build_context_synchronously
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';

import '../../../constants.dart';
import '../../../global/global_functions.dart';
import '../../../global/global_vars.dart';
import '../../../repositories/tables_repository.dart';
import 'table_widgets.dart';

// ---------------------------------------------------------------------------
// Operation type enum
// ---------------------------------------------------------------------------

enum TablePickerOperation {
  merge,
  changeTable,
  moveGuest,
}

extension TablePickerOperationX on TablePickerOperation {
  String get titleKey {
    switch (this) {
      case TablePickerOperation.merge:
        return 'merge_tables';
      case TablePickerOperation.changeTable:
        return 'change_table';
      case TablePickerOperation.moveGuest:
        return 'move_guest';
    }
  }

  String get subtitleKey {
    switch (this) {
      case TablePickerOperation.merge:
        return 'merge_tables_subtitle';
      case TablePickerOperation.changeTable:
        return 'change_table_subtitle';
      case TablePickerOperation.moveGuest:
        return 'move_guest_subtitle';
    }
  }

  IconData get icon {
    switch (this) {
      case TablePickerOperation.merge:
        return Icons.call_merge_rounded;
      case TablePickerOperation.changeTable:
        return Icons.swap_horiz_rounded;
      case TablePickerOperation.moveGuest:
        return Icons.person_pin_circle_rounded;
    }
  }

  Color get accentColor {
    switch (this) {
      case TablePickerOperation.merge:
        return kPrimaryColor;
      case TablePickerOperation.changeTable:
        return kBlueColor;
      case TablePickerOperation.moveGuest:
        return kGreenColor;
    }
  }

  /// Whether the target table must be FREE (no active session).
  bool get requiresFreeTarget {
    switch (this) {
      case TablePickerOperation.merge:
        return false; // merge can target an occupied table
      case TablePickerOperation.changeTable:
        return true;
      case TablePickerOperation.moveGuest:
        return true;
    }
  }
}

// ---------------------------------------------------------------------------
// Public entry point
// ---------------------------------------------------------------------------

/// Shows the table-picker sheet for [operation] and executes the API call.
///
/// [sourceTable] is the table the user tapped on.
/// [allPositions] is the full list of positions to pick from.
/// [onSuccess] is called after a successful operation so the caller can refresh.
Future<void> showTableOperationPicker({
  required BuildContext context,
  required TablePickerOperation operation,
  required Map sourceTable,
  required List allPositions,
  required VoidCallback onSuccess,
}) async {
  await showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'TableOperationPicker',
    barrierColor: Colors.black54,
    transitionDuration: const Duration(milliseconds: 280),
    pageBuilder: (ctx, _, __) => _TableOperationPickerSheet(
      operation: operation,
      sourceTable: sourceTable,
      allPositions: allPositions,
      onSuccess: onSuccess,
    ),
    transitionBuilder: (ctx, anim, _, child) => FadeTransition(
      opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut),
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.96, end: 1.0)
            .animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
        child: child,
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// Sheet widget
// ---------------------------------------------------------------------------

class _TableOperationPickerSheet extends StatefulWidget {
  const _TableOperationPickerSheet({
    required this.operation,
    required this.sourceTable,
    required this.allPositions,
    required this.onSuccess,
  });

  final TablePickerOperation operation;
  final Map sourceTable;
  final List allPositions;
  final VoidCallback onSuccess;

  @override
  State<_TableOperationPickerSheet> createState() =>
      _TableOperationPickerSheetState();
}

class _TableOperationPickerSheetState
    extends State<_TableOperationPickerSheet> {
  final TextEditingController _search = TextEditingController();
  List _filtered = [];
  Map? _selected;
  bool _isLoading = false;
  // Zone tab state
  late List<Map> _zoneTabs; // [{id, name, isAll}]
  int _selectedZoneIndex = 0; // 0 = All

  String get _sourceId =>
      (widget.sourceTable['positionId'] ??
          widget.sourceTable['position_id'] ??
          '')
          .toString();

  @override
  void initState() {
    super.initState();
    _buildZoneTabs();
    _buildFilteredList('');
    _search.addListener(() => _buildFilteredList(_search.text));
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// Build zone tab list from global [zones] + an "All" entry.
  void _buildZoneTabs() {
    // Import global zones list (from global_vars.dart)
    final rawZones = zones;
    final named = rawZones
        .whereType<Map>()
        .where((z) =>
            (z['positionZoneName'] ?? '').toString().trim().isNotEmpty &&
            z['isSystem'] != true)
        .toList();
    // Sort alphabetically
    named.sort((a, b) =>
        (a['positionZoneName'] ?? '').toString().compareTo(
            (b['positionZoneName'] ?? '').toString()));

    _zoneTabs = [
      {'id': null, 'name': 'All', 'isAll': true},
      ...named.map((z) => {
            'id': z['positionZoneId'],
            'name': (z['positionZoneName'] ?? '').toString(),
            'isAll': false,
          }),
    ];
  }

  /// Returns all candidate positions (excluding source, excluding busy if
  /// required) — before zone/search filtering.
  List _candidatesBase() {
    final sourceId = _sourceId;
    return widget.allPositions.where((p) {
      if (p is! Map) return false;
      final id = (p['positionId'] ?? p['position_id'] ?? '').toString();
      if (id == sourceId) return false;
      if (widget.operation.requiresFreeTarget) {
        if (p['positionEntry'] != null) return false;
      }
      return true;
    }).toList();
  }

  /// Returns the count of available tables for a given zone id (null = all).
  int _countForZone(dynamic zoneId) {
    final base = _candidatesBase();
    if (zoneId == null) return base.length;
    return base.where((p) {
      final pid = ((p as Map)['positionZoneId'] ?? p['position_zone_id'])
          ?.toString();
      return pid == zoneId?.toString();
    }).length;
  }

  void _buildFilteredList(String query) {
    final term = query.trim().toLowerCase();
    final sourceId = _sourceId;
    final selectedZoneId = _zoneTabs.isNotEmpty
        ? _zoneTabs[_selectedZoneIndex]['id']
        : null;

    List candidates = widget.allPositions.where((p) {
      if (p is! Map) return false;
      final id =
          (p['positionId'] ?? p['position_id'] ?? '').toString();
      // Exclude the source table itself.
      if (id == sourceId) return false;

      // For operations that require a free target, exclude occupied tables.
      if (widget.operation.requiresFreeTarget) {
        if (p['positionEntry'] != null) return false;
      }

      // Zone filter
      if (selectedZoneId != null) {
        final pid =
            (p['positionZoneId'] ?? p['position_zone_id'])?.toString();
        if (pid != selectedZoneId.toString()) return false;
      }

      if (term.isEmpty) return true;
      final number = (p['number'] ?? '').toString().toLowerCase();
      final name = (p['name'] ?? '').toString().toLowerCase();
      return number.contains(term) || name.contains(term);
    }).toList();

    setState(() {
      _filtered = candidates;
      // Deselect if the selected table is no longer in the filtered list.
      if (_selected != null) {
        final selId = (_selected!['positionId'] ??
            _selected!['position_id'] ??
            '')
            .toString();
        final stillPresent =
            candidates.any((p) =>
                (p['positionId'] ?? p['position_id'] ?? '').toString() ==
                selId);
        if (!stillPresent) _selected = null;
      }
    });
  }

  Future<void> _confirm() async {
    if (_selected == null) return;
    setState(() => _isLoading = true);

    final repo = TablesRepository();
    final empId = signedUser?.employeeId ?? nullId;
    final targetId =
        (_selected!['positionId'] ?? _selected!['position_id'] ?? '')
            .toString();

    try {
      TableOperationResult result;

      switch (widget.operation) {
        case TablePickerOperation.merge:
          result = await repo.mergeTables(
            sourcePositionId: _sourceId,
            destinationPositionId: targetId,
            employeeId: empId,
          );
          break;
        case TablePickerOperation.changeTable:
          result = await repo.changeTable(
            sourcePositionId: _sourceId,
            destinationPositionId: targetId,
            employeeId: empId,
          );
          break;
        case TablePickerOperation.moveGuest:
          result = await repo.moveGuest(
            sourcePositionId: _sourceId,
            destinationPositionId: targetId,
            employeeId: empId,
          );
          break;
      }

      if (!mounted) return;

      if (result.isSuccessful) {
        Navigator.of(context).pop();
        widget.onSuccess();
        showSuccess(
          result.message.isNotEmpty
              ? result.message
              : tr(context, 'operation_successful',
                  fallback: 'Operation completed successfully'),
          context,
        );
      } else {
        showError(result.message, context);
      }
    } catch (e) {
      if (mounted) showError(e.toString(), context);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final op = widget.operation;
    final accent = op.accentColor;

    final sourceNumber =
        (widget.sourceTable['number'] ?? '').toString();

    final hasZones = _zoneTabs.length > 1; // more than just "All"

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 680,
          maxHeight: MediaQuery.of(context).size.height * 0.88,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: ClipRRect(
            borderRadius: appSurfaceRadius,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Material(
                color: cs.surface.withValues(alpha: 0.97),
                borderRadius: appSurfaceRadius,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // ── Header ──────────────────────────────────────────
                    _Header(
                      operation: op,
                      accent: accent,
                      sourceNumber: sourceNumber,
                      cs: cs,
                      tt: tt,
                    ),
                    const Divider(height: 1),
                    // ── Zone tabs (only shown when zones exist) ──────────
                    if (hasZones)
                      _ZoneTabBar(
                        zoneTabs: _zoneTabs,
                        selectedIndex: _selectedZoneIndex,
                        accent: accent,
                        cs: cs,
                        tt: tt,
                        countForZone: _countForZone,
                        onZoneSelected: (index) {
                          setState(() => _selectedZoneIndex = index);
                          _buildFilteredList(_search.text);
                        },
                      ),
                    if (hasZones) const Divider(height: 1),
                    // ── Search bar ──────────────────────────────────────
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                      child: TextField(
                        controller: _search,
                        autofocus: false,
                        decoration: InputDecoration(
                          hintText: tr(context, 'search_table',
                              fallback: 'Search table…'),
                          prefixIcon: const Icon(Icons.search_rounded,
                              size: 20),
                          suffixIcon: _search.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear_rounded,
                                      size: 18),
                                  onPressed: () {
                                    _search.clear();
                                    _buildFilteredList('');
                                  },
                                )
                              : null,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                              vertical: 10, horizontal: 14),
                          border: OutlineInputBorder(
                            borderRadius: appSurfaceRadius,
                            borderSide: BorderSide(
                                color: cs.outline.withValues(alpha: 0.4)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: appSurfaceRadius,
                            borderSide: BorderSide(
                                color: cs.outline.withValues(alpha: 0.3)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: appSurfaceRadius,
                            borderSide:
                                BorderSide(color: accent, width: 1.5),
                          ),
                          filled: true,
                          fillColor:
                              cs.surfaceContainerHighest.withValues(alpha: 0.5),
                        ),
                      ),
                    ),
                    // ── Table grid ──────────────────────────────────────
                    Flexible(
                      child: _filtered.isEmpty
                          ? _EmptyState(cs: cs, tt: tt)
                          : Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12),
                              child: GridView.builder(
                                padding: const EdgeInsets.only(
                                    top: 4, bottom: 12),
                                gridDelegate:
                                    const SliverGridDelegateWithMaxCrossAxisExtent(
                                  maxCrossAxisExtent: 160,
                                  crossAxisSpacing: 8,
                                  mainAxisSpacing: 8,
                                  childAspectRatio: 1,
                                ),
                                itemCount: _filtered.length,
                                itemBuilder: (_, i) {
                                  final table = _filtered[i];
                                  final id = (table['positionId'] ??
                                          table['position_id'] ??
                                          '')
                                      .toString();
                                  final isSelected =
                                      (_selected != null &&
                                          (_selected!['positionId'] ??
                                                  _selected![
                                                      'position_id'] ??
                                                  '')
                                              .toString() ==
                                          id);
                                  return _SelectableTableCard(
                                    table: table,
                                    isSelected: isSelected,
                                    accent: accent,
                                    onTap: () => setState(
                                        () => _selected = table),
                                  );
                                },
                              ),
                            ),
                    ),
                    const Divider(height: 1),
                    // ── Footer ──────────────────────────────────────────
                    _Footer(
                      selected: _selected,
                      isLoading: _isLoading,
                      accent: accent,
                      cs: cs,
                      tt: tt,
                      onCancel: () => Navigator.of(context).pop(),
                      onConfirm: _confirm,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Zone Tab Bar
// ---------------------------------------------------------------------------

class _ZoneTabBar extends StatefulWidget {
  const _ZoneTabBar({
    required this.zoneTabs,
    required this.selectedIndex,
    required this.accent,
    required this.cs,
    required this.tt,
    required this.countForZone,
    required this.onZoneSelected,
  });

  final List<Map> zoneTabs;
  final int selectedIndex;
  final Color accent;
  final ColorScheme cs;
  final TextTheme tt;
  final int Function(dynamic zoneId) countForZone;
  final void Function(int index) onZoneSelected;

  @override
  State<_ZoneTabBar> createState() => _ZoneTabBarState();
}

class _ZoneTabBarState extends State<_ZoneTabBar> {
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ListView.separated(
        controller: _scroll,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        itemCount: widget.zoneTabs.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final zone = widget.zoneTabs[index];
          final isSelected = index == widget.selectedIndex;
          final zoneId = zone['id'];
          final name = zone['name'] as String;
          final count = widget.countForZone(zoneId);

          return _ZoneTabChip(
            name: name,
            count: count,
            isSelected: isSelected,
            accent: widget.accent,
            cs: widget.cs,
            tt: widget.tt,
            onTap: () => widget.onZoneSelected(index),
          );
        },
      ),
    );
  }
}

class _ZoneTabChip extends StatelessWidget {
  const _ZoneTabChip({
    required this.name,
    required this.count,
    required this.isSelected,
    required this.accent,
    required this.cs,
    required this.tt,
    required this.onTap,
  });

  final String name;
  final int count;
  final bool isSelected;
  final Color accent;
  final ColorScheme cs;
  final TextTheme tt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: isSelected
              ? accent.withValues(alpha: 0.12)
              : cs.surfaceContainerHighest.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? accent.withValues(alpha: 0.7)
                : cs.outline.withValues(alpha: 0.25),
            width: isSelected ? 1.5 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: accent.withValues(alpha: 0.15),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              name,
              style: tt.labelMedium?.copyWith(
                color: isSelected ? accent : cs.onSurfaceVariant,
                fontWeight:
                    isSelected ? FontWeight.w700 : FontWeight.w500,
                letterSpacing: -0.1,
              ),
            ),
            const SizedBox(width: 6),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: isSelected
                    ? accent
                    : cs.onSurfaceVariant.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: isSelected
                      ? kWhiteColor
                      : cs.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}



// ---------------------------------------------------------------------------
// Sub-widgets
// ---------------------------------------------------------------------------

class _Header extends StatelessWidget {
  const _Header({
    required this.operation,
    required this.accent,
    required this.sourceNumber,
    required this.cs,
    required this.tt,
  });

  final TablePickerOperation operation;
  final Color accent;
  final String sourceNumber;
  final ColorScheme cs;
  final TextTheme tt;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 12, 14),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: appSurfaceRadius,
            ),
            child: Icon(operation.icon, color: accent, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LocaleText(
                  operation.titleKey,
                  style: tt.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: cs.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                RichText(
                  text: TextSpan(
                    style: tt.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant),
                    children: [
                      TextSpan(
                          text: tr(context, 'from_table',
                              fallback: 'From: ')),
                      TextSpan(
                        text: 'Table $sourceNumber',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: accent,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: Icon(Icons.close_rounded,
                color: cs.onSurfaceVariant, size: 20),
            tooltip: tr(context, 'close', fallback: 'Close'),
          ),
        ],
      ),
    );
  }
}

class _SelectableTableCard extends StatelessWidget {
  const _SelectableTableCard({
    required this.table,
    required this.isSelected,
    required this.accent,
    required this.onTap,
  });

  final Map table;
  final bool isSelected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isBusy = table['positionEntry'] != null;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        borderRadius: appSurfaceRadius,
        border: Border.all(
          color: isSelected
              ? accent
              : cs.outline.withValues(alpha: 0.25),
          width: isSelected ? 2.5 : 1,
        ),
        color: isSelected
            ? accent.withValues(alpha: 0.08)
            : cs.surfaceContainerHighest.withValues(alpha: 0.5),
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: accent.withValues(alpha: 0.18),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                )
              ]
            : null,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: appSurfaceRadius,
        child: Stack(
          children: [
            // Table card content
            Padding(
              padding: const EdgeInsets.all(4),
              child: TableCard(
                table: table,
                detailed: false,
                onTap: onTap,
              ),
            ),
            // Selected checkmark badge
            if (isSelected)
              Positioned(
                top: 6,
                right: 6,
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: accent,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check_rounded,
                      color: kWhiteColor, size: 14),
                ),
              ),
            // Busy indicator badge
            if (isBusy && !isSelected)
              Positioned(
                top: 6,
                right: 6,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: kOrangeColor,
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: cs.surface, width: 1.5),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.cs, required this.tt});

  final ColorScheme cs;
  final TextTheme tt;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.table_restaurant_outlined,
              size: 48,
              color: cs.onSurfaceVariant.withValues(alpha: 0.4)),
          const SizedBox(height: 12),
          Text(
            tr(context, 'no_tables_available',
                fallback: 'No tables available'),
            style: tt.bodyMedium
                ?.copyWith(color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({
    required this.selected,
    required this.isLoading,
    required this.accent,
    required this.cs,
    required this.tt,
    required this.onCancel,
    required this.onConfirm,
  });

  final Map? selected;
  final bool isLoading;
  final Color accent;
  final ColorScheme cs;
  final TextTheme tt;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final selectedNumber =
        selected != null ? (selected!['number'] ?? '').toString() : null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      child: Row(
        children: [
          // Selection indicator
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: selected == null
                  ? Text(
                      tr(context, 'select_a_table',
                          fallback: 'Select a target table'),
                      key: const ValueKey('none'),
                      style: tt.bodySmall
                          ?.copyWith(color: cs.onSurfaceVariant),
                    )
                  : Row(
                      key: const ValueKey('selected'),
                      children: [
                        Icon(Icons.check_circle_rounded,
                            color: accent, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          '${tr(context, 'table', fallback: 'Table')} $selectedNumber',
                          style: tt.bodySmall?.copyWith(
                            color: accent,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
          const SizedBox(width: 12),
          // Cancel
          TextButton(
            onPressed: isLoading ? null : onCancel,
            child: Text(
              tr(context, 'cancel', fallback: 'Cancel'),
              style: tt.labelLarge
                  ?.copyWith(color: cs.onSurfaceVariant),
            ),
          ),
          const SizedBox(width: 8),
          // Confirm
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            child: FilledButton.icon(
              onPressed:
                  (selected == null || isLoading) ? null : onConfirm,
              style: FilledButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: kWhiteColor,
                disabledBackgroundColor:
                    cs.onSurface.withValues(alpha: 0.12),
                minimumSize: const Size(120, 44),
                shape: RoundedRectangleBorder(
                    borderRadius: appSurfaceRadius),
              ),
              icon: isLoading
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: kWhiteColor,
                      ),
                    )
                  : const Icon(Icons.check_rounded, size: 18),
              label: Text(
                isLoading
                    ? tr(context, 'processing',
                        fallback: 'Processing…')
                    : tr(context, 'confirm', fallback: 'Confirm'),
                style: tt.labelLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
