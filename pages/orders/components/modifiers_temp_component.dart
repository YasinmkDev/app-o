import 'package:flutter/material.dart';
import 'package:resturantpos/constants.dart';

/// --- Helpers ---------------------------------------------------------------

Map<String, dynamic> _stylesFallback = {
  'primary': const Color(0xFF0A84FF),
  'text': kBlackColor,
};

T _get<T>(Map src, String key, T fallback) {
  final v = src[key];
  return v is T ? v : fallback;
}

/// Unique groups by `modifier_group_id`
List<Map<String, dynamic>> _uniqueGroups(List<Map<String, dynamic>> mods) {
  final map = <String, Map<String, dynamic>>{};
  for (final m in mods) {
    final id = (m['modifier_group_id'] ?? '').toString();
    if (id.isEmpty) continue;
    map[id] = m;
  }
  return map.values.toList();
}

/// Convenience API: show dialog and return selected modifiers (or null if canceled)
Future<List<Map<String, dynamic>>?> showModifiersPicker({
  required BuildContext context,
  required Map<String, dynamic> item,
  required List<Map<String, dynamic>> itemModifiers,
  List<Map<String, dynamic>> initialSelected = const [],
  int? maxCount,
}) {
  return showDialog<List<Map<String, dynamic>>>(
    context: context,
    barrierDismissible: true,
    builder: (_) => ModifiersDialog(
      item: item,
      itemModifiers: itemModifiers,
      initialSelected: initialSelected,
      maxCount: maxCount ?? (item['modifiers_number'] as int?) ?? 0, // 0 = unlimited
    ),
  );
}

/// --- Dialog ----------------------------------------------------------------

class ModifiersDialog extends StatefulWidget {
  const ModifiersDialog({
    Key? key,
    required this.item,
    required this.itemModifiers,
    this.initialSelected = const [],
    this.maxCount = 0, // 0 = unlimited
    this.title,
    this.onCancel,
    this.onConfirm,
  }) : super(key: key);

  final Map<String, dynamic> item;
  final List<Map<String, dynamic>> itemModifiers;
  final List<Map<String, dynamic>> initialSelected;
  final int maxCount; // total selection cap (0=unlimited)
  final String? title;

  /// Optional: you can also listen here. (Dialog will still return via pop)
  final VoidCallback? onCancel;
  final void Function(List<Map<String, dynamic>> selected)? onConfirm;

  @override
  State<ModifiersDialog> createState() => _ModifiersDialogState();
}

class _ModifiersDialogState extends State<ModifiersDialog> {
  late final List<Map<String, dynamic>> _groups;
  late int _selectedGroupIndex;

  /// Selected modifiers (as a Map list)
  late List<Map<String, dynamic>> _selected;

  /// Quick membership by modifier_id for faster toggle checks
  final Set<String> _selectedIds = <String>{};

  Color get primary =>
      (const bool.fromEnvironment('dart.vm.product') ? null : null) ??
          (_stylesFallback['primary'] as Color);

  Color get textColor =>
      (const bool.fromEnvironment('dart.vm.product') ? null : null) ??
          (_stylesFallback['text'] as Color);

  @override
  void initState() {
    super.initState();
    _groups = _uniqueGroups(widget.itemModifiers);
    _selectedGroupIndex = 0;

    _selected = List<Map<String, dynamic>>.from(widget.initialSelected);
    for (final m in _selected) {
      final id = (m['modifier_id'] ?? m['id'] ?? '').toString();
      if (id.isNotEmpty) _selectedIds.add(id);
    }
  }

  List<Map<String, dynamic>> get _currentGroupMods {
    if (_groups.isEmpty) return const [];
    final gid = (_groups[_selectedGroupIndex]['modifier_group_id'] ?? '').toString();
    return widget.itemModifiers
        .where((e) => (e['modifier_group_id'] ?? '').toString() == gid)
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  bool _isUniqueOptionGroup(int groupIndex) {
    if (_groups.isEmpty) return false;
    final g = _groups[groupIndex];
    return (g['modifier_group_unique_option'] == true);
  }

  int _maxTotal() => widget.maxCount <= 0 ? 1 << 30 : widget.maxCount;

  void _toggleModifier(Map<String, dynamic> mod) {
    final id = (mod['modifier_id'] ?? mod['id'] ?? '').toString();
    if (id.isEmpty) return;

    final isUniqueGroup = _isUniqueOptionGroup(_selectedGroupIndex);

    // If this group is unique option → only one from this group at a time
    if (isUniqueGroup) {
      final currentGroupId =
      (_groups[_selectedGroupIndex]['modifier_group_id'] ?? '').toString();
      _selected.removeWhere((m) =>
      (m['modifier_group_id'] ?? '').toString() == currentGroupId);
      _selectedIds.removeWhere((mid) {
        // find ids that belonged to this group
        final idx = _selected.indexWhere((x) =>
        (x['modifier_id'] ?? x['id'] ?? '').toString() == mid);
        if (idx == -1) return false;
        return (_selected[idx]['modifier_group_id'] ?? '').toString() == currentGroupId;
      });
      // Add the new one
      _selected.add(mod);
      _selectedIds.add(id);
      setState(() {});
      return;
    }

    // Multi-select group
    final already = _selectedIds.contains(id);
    if (already) {
      // remove it
      _selected.removeWhere(
              (m) => (m['modifier_id'] ?? m['id'] ?? '').toString() == id);
      _selectedIds.remove(id);
      setState(() {});
      return;
    }

    // Not selected yet: enforce total cap if any
    if (_selected.length >= _maxTotal()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Maximum number of modifiers selected.'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: kRedColor,
        ),
      );
      return;
    }

    _selected.add(mod);
    _selectedIds.add(id);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final itemName = (widget.item['name'] ?? widget.item['product_name'] ?? '').toString();

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: appSurfaceRadius),
      titlePadding: EdgeInsets.fromLTRB(16, 16, 8, 0),
      contentPadding: EdgeInsets.fromLTRB(16, 12, 16, 8),
      actionsPadding: EdgeInsets.fromLTRB(16, 0, 16, 12),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const SizedBox(width: 48),
          Text(
            widget.title ?? itemName,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          IconButton(
            splashRadius: 20,
            onPressed: () {
              widget.onCancel?.call();
              Navigator.of(context).pop<List<Map<String, dynamic>>>(null);
            },
            icon: const Icon(Icons.close),
          ),
        ],
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900, maxHeight: 480),
        child: _groups.isEmpty
            ? const Center(child: Text('No modifiers found.'))
            : Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Selected chips
            if (_selected.isNotEmpty)
              Padding(
                padding: EdgeInsets.only(bottom: 8.0),
                child: Wrap(
                  spacing: 6,
                  runSpacing: -6,
                  children: _selected.map((m) {
                    final label = (m['name'] ?? m['product_name'] ?? '').toString();
                    final id =
                    (m['modifier_id'] ?? m['id'] ?? '').toString();
                    return Chip(
                      backgroundColor: primary.withValues(alpha: .12),
                      label: Text(
                        label,
                        style: TextStyle(color: primary),
                      ),
                      deleteIconColor: primary,
                      onDeleted: () {
                        _selected.removeWhere((x) =>
                        (x['modifier_id'] ?? x['id'] ?? '').toString() ==
                            id);
                        _selectedIds.remove(id);
                        setState(() {});
                      },
                    );
                  }).toList(),
                ),
              ),

            Expanded(
              child: Row(
                children: [
                  // Groups list
                  SizedBox(
                    width: 220,
                    child: ListView.builder(
                      itemCount: _groups.length,
                      itemBuilder: (ctx, i) {
                        final g = _groups[i];
                        final name = (g['modifier_group_name'] ??
                            g['group_name'] ??
                            'Group')
                            .toString();
                        final selected = i == _selectedGroupIndex;
                        final unique = g['modifier_group_unique_option'] == true;

                        return Padding(
                          padding: EdgeInsets.only(bottom: 8.0),
                          child: Material(
                            color: selected ? primary : kWhiteColor,
                            borderRadius: appSurfaceRadius,
                            child: InkWell(
                              borderRadius: appSurfaceRadius,
                              onTap: () => setState(() {
                                _selectedGroupIndex = i;
                              }),
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 12),
                                child: Row(
                                  children: [
                                    Icon(
                                      unique
                                          ? Icons.radio_button_checked
                                          : Icons.check_box,
                                      size: 18,
                                      color: selected
                                          ? kWhiteColor
                                          : primary,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: selected
                                              ? kWhiteColor
                                              : textColor,
                                          fontWeight: selected
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 16),

                  // Modifiers grid
                  Expanded(
                    child: GridView.builder(
                      itemCount: _currentGroupMods.length,
                      gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        mainAxisExtent: 54,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                      ),
                      itemBuilder: (ctx, i) {
                        final m = _currentGroupMods[i];
                        final name = (m['name'] ??
                            m['product_name'] ??
                            'Modifier')
                            .toString();
                        final id =
                        (m['modifier_id'] ?? m['id'] ?? '').toString();
                        final selected = _selectedIds.contains(id);

                        return Material(
                          color: selected ? kBlackColor : kWhiteColor,
                          elevation: 2,
                          borderRadius: appSurfaceRadius,
                          child: InkWell(
                            borderRadius: appSurfaceRadius,
                            onTap: () => _toggleModifier(m),
                            child: Center(
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                    horizontal: kPaddingSmall),
                                child: Text(
                                  name,
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: selected
                                        ? kWhiteColor
                                        : kBlackColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            // Footnote: max count
            if (widget.maxCount > 0)
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  '${_selected.length}/${widget.maxCount} selected',
                  style: TextStyle(
                    fontSize: 12,
                    color: kGreyColor.withValues(alpha: 0.7),
                  ),
                ),
              ),
          ],
        ),
      ),
      actions: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  widget.onCancel?.call();
                  Navigator.of(context).pop<List<Map<String, dynamic>>>(null);
                },
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: appSurfaceRadius),
                ),
                child: const Text('Cancel'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  widget.onConfirm?.call(_selected);
                  Navigator.of(context)
                      .pop<List<Map<String, dynamic>>>(_selected);
                },
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  backgroundColor: primary,
                  shape: RoundedRectangleBorder(
                      borderRadius: appSurfaceRadius),
                ),
                child: const Text('OK'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
