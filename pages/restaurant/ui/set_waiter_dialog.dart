// ignore_for_file: use_build_context_synchronously
import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../constants.dart';
import '../../../global/global_functions.dart';
import '../../../global/global_vars.dart';
import '../../../models/employee.dart';
import '../../../repositories/tables_repository.dart';

/// Shows a waiter-selection dialog and calls SetWaiter on the selected employee.
Future<void> showSetWaiterDialog({
  required BuildContext context,
  required Map tablePosition,
  required VoidCallback onSuccess,
}) async {
  await showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'SetWaiter',
    barrierColor: Colors.black54,
    transitionDuration: const Duration(milliseconds: 260),
    pageBuilder: (ctx, _, __) => _SetWaiterSheet(
      tablePosition: tablePosition,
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

class _SetWaiterSheet extends StatefulWidget {
  const _SetWaiterSheet({
    required this.tablePosition,
    required this.onSuccess,
  });

  final Map tablePosition;
  final VoidCallback onSuccess;

  @override
  State<_SetWaiterSheet> createState() => _SetWaiterSheetState();
}

class _SetWaiterSheetState extends State<_SetWaiterSheet> {
  final TextEditingController _search = TextEditingController();
  List _filtered = [];
  Map? _selected;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _buildFilteredList('');
    _search.addListener(() => _buildFilteredList(_search.text));
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String _empName(dynamic e) {
    if (e is Employee) {
      return '${e.firstName ?? ''} ${e.surName ?? ''}'.trim();
    }
    if (e is Map) {
      final first = (e['firstName'] ?? e['first_name'] ?? '').toString().trim();
      final last = (e['surname'] ?? e['surName'] ?? e['lastName'] ?? e['last_name'] ?? '').toString().trim();
      final full = '$first $last'.trim();
      if (full.isNotEmpty) return full;
      return (e['employeeName'] ?? e['employee_name'] ?? e['name'] ?? '').toString().trim();
    }
    return '';
  }

  String _empId(dynamic e) {
    if (e is Employee) return e.employeeId ?? '';
    if (e is Map) return (e['employeeId'] ?? e['employee_id'] ?? '').toString();
    return '';
  }

  void _buildFilteredList(String query) {
    final term = query.trim().toLowerCase();
    final filtered = employees.where((e) {
      if (term.isEmpty) return true;
      return _empName(e).toLowerCase().contains(term);
    }).toList();
    setState(() {
      _filtered = filtered;
      if (_selected != null) {
        final selId = _empId(_selected);
        if (!filtered.any((e) => _empId(e) == selId)) _selected = null;
      }
    });
  }

  Future<void> _confirm() async {
    if (_selected == null) return;
    setState(() => _isLoading = true);

    final positionId = (widget.tablePosition['positionId'] ??
            widget.tablePosition['position_id'] ??
            '')
        .toString();
    final empId = _empId(_selected);

    try {
      final result = await TablesRepository().setWaiter(
        positionId: positionId,
        employeeId: empId,
      );

      if (!mounted) return;

      if (result.isSuccessful) {
        Navigator.of(context).pop();
        widget.onSuccess();
        showSuccess(
          result.message.isNotEmpty
              ? result.message
              : tr(context, 'waiter_assigned', fallback: 'Waiter assigned successfully'),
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
    final tableNumber =
        (widget.tablePosition['number'] ?? '').toString();

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 520,
          maxHeight: MediaQuery.of(context).size.height * 0.75,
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
                    // Header
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 12, 14),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: kOrangeColor.withValues(alpha: 0.12),
                              borderRadius: appSurfaceRadius,
                            ),
                            child: const Icon(Icons.person_rounded,
                                color: kOrangeColor, size: 22),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tr(context, 'set_waiter',
                                      fallback: 'Set Waiter'),
                                  style: tt.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: cs.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                RichText(
                                  text: TextSpan(
                                    style: tt.bodySmall
                                        ?.copyWith(color: cs.onSurfaceVariant),
                                    children: [
                                      TextSpan(
                                          text: tr(context, 'for_table',
                                              fallback: 'For: ')),
                                      TextSpan(
                                        text: 'Table $tableNumber',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: kOrangeColor,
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
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    // Search
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                      child: TextField(
                        controller: _search,
                        decoration: InputDecoration(
                          hintText: tr(context, 'search_employee',
                              fallback: 'Search employee…'),
                          prefixIcon:
                              const Icon(Icons.search_rounded, size: 20),
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                              vertical: 10, horizontal: 14),
                          border: OutlineInputBorder(
                              borderRadius: appSurfaceRadius),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: appSurfaceRadius,
                            borderSide: BorderSide(
                                color: cs.outline.withValues(alpha: 0.3)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: appSurfaceRadius,
                            borderSide: const BorderSide(
                                color: kOrangeColor, width: 1.5),
                          ),
                          filled: true,
                          fillColor: cs.surfaceContainerHighest
                              .withValues(alpha: 0.5),
                        ),
                      ),
                    ),
                    // Employee list
                    Flexible(
                      child: _filtered.isEmpty
                          ? Padding(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 32),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.person_off_outlined,
                                      size: 40,
                                      color: cs.onSurfaceVariant
                                          .withValues(alpha: 0.4)),
                                  const SizedBox(height: 10),
                                  Text(
                                    tr(context, 'no_employees_found',
                                        fallback: 'No employees found'),
                                    style: tt.bodyMedium?.copyWith(
                                        color: cs.onSurfaceVariant),
                                  ),
                                ],
                              ),
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 4),
                              itemCount: _filtered.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 4),
                              itemBuilder: (_, i) {
                                final emp = _filtered[i];
                                final empId = _empId(emp);
                                final name = _empName(emp);
                                final isSelected = _selected != null &&
                                    _empId(_selected) == empId;

                                return AnimatedContainer(
                                  duration:
                                      const Duration(milliseconds: 160),
                                  decoration: BoxDecoration(
                                    borderRadius: appSurfaceRadius,
                                    color: isSelected
                                        ? kOrangeColor.withValues(alpha: 0.1)
                                        : Colors.transparent,
                                    border: Border.all(
                                      color: isSelected
                                          ? kOrangeColor
                                          : cs.outline
                                              .withValues(alpha: 0.15),
                                      width: isSelected ? 1.5 : 1,
                                    ),
                                  ),
                                  child: ListTile(
                                    dense: true,
                                    onTap: () =>
                                        setState(() => _selected = emp),
                                    leading: CircleAvatar(
                                      radius: 18,
                                      backgroundColor: isSelected
                                          ? kOrangeColor
                                          : cs.surfaceContainerHighest,
                                      child: Text(
                                        name.isNotEmpty
                                            ? name[0].toUpperCase()
                                            : '?',
                                        style: TextStyle(
                                          color: isSelected
                                              ? kWhiteColor
                                              : cs.onSurfaceVariant,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                    title: Text(
                                      name,
                                      style: tt.bodyMedium?.copyWith(
                                        fontWeight: isSelected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        color: isSelected
                                            ? kOrangeColor
                                            : cs.onSurface,
                                      ),
                                    ),
                                    trailing: isSelected
                                        ? const Icon(
                                            Icons.check_circle_rounded,
                                            color: kOrangeColor,
                                            size: 20)
                                        : null,
                                  ),
                                );
                              },
                            ),
                    ),
                    const Divider(height: 1),
                    // Footer
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                      child: Row(
                        children: [
                          Expanded(
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 200),
                              child: _selected == null
                                  ? Text(
                                      tr(context, 'select_a_waiter',
                                          fallback: 'Select a waiter'),
                                      key: const ValueKey('none'),
                                      style: tt.bodySmall?.copyWith(
                                          color: cs.onSurfaceVariant),
                                    )
                                  : Row(
                                      key: const ValueKey('selected'),
                                      children: [
                                        const Icon(
                                            Icons.check_circle_rounded,
                                            color: kOrangeColor,
                                            size: 16),
                                        const SizedBox(width: 6),
                                        Flexible(
                                          child: Text(
                                            _empName(_selected),
                                            style: tt.bodySmall?.copyWith(
                                              color: kOrangeColor,
                                              fontWeight: FontWeight.w700,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          TextButton(
                            onPressed:
                                _isLoading ? null : () => Navigator.of(context).pop(),
                            child: Text(
                              tr(context, 'cancel', fallback: 'Cancel'),
                              style: tt.labelLarge
                                  ?.copyWith(color: cs.onSurfaceVariant),
                            ),
                          ),
                          const SizedBox(width: 8),
                          FilledButton.icon(
                            onPressed:
                                (_selected == null || _isLoading) ? null : _confirm,
                            style: FilledButton.styleFrom(
                              backgroundColor: kOrangeColor,
                              foregroundColor: kWhiteColor,
                              disabledBackgroundColor:
                                  cs.onSurface.withValues(alpha: 0.12),
                              minimumSize: const Size(120, 44),
                              shape: RoundedRectangleBorder(
                                  borderRadius: appSurfaceRadius),
                            ),
                            icon: _isLoading
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: kWhiteColor),
                                  )
                                : const Icon(Icons.check_rounded, size: 18),
                            label: Text(
                              _isLoading
                                  ? tr(context, 'processing',
                                      fallback: 'Processing…')
                                  : tr(context, 'assign',
                                      fallback: 'Assign'),
                              style: tt.labelLarge?.copyWith(
                                  fontWeight: FontWeight.w700),
                            ),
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
      ),
    );
  }
}
