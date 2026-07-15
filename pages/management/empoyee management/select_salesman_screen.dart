import 'package:resturantpos/constants.dart';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';

/// Picks a salesman [employeeId] from pre-filtered [candidates] (maps from API).
class SelectSalesmanScreen extends StatefulWidget {
  const SelectSalesmanScreen({
    super.key,
    required this.candidates,
  });

  final List<Map<String, dynamic>> candidates;

  @override
  State<SelectSalesmanScreen> createState() => _SelectSalesmanScreenState();
}

class _SelectSalesmanScreenState extends State<SelectSalesmanScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  List<Map<String, dynamic>> _filtered = [];

  @override
  void initState() {
    super.initState();
    _filtered = List<Map<String, dynamic>>.from(widget.candidates);
    _searchCtrl.addListener(_applyFilter);
  }

  @override
  void dispose() {
    _searchCtrl.removeListener(_applyFilter);
    _searchCtrl.dispose();
    super.dispose();
  }

  String _displayName(Map<String, dynamic> m) {
    final fn = (m['firstName'] ?? '').toString().trim();
    final sn = (m['surname'] ?? m['surName'] ?? '').toString().trim();
    return '$fn $sn'.trim();
  }

  String _phones(Map<String, dynamic> m) {
    final mobile = (m['contactMobilePhone'] ?? m['contact_mobilephone'] ?? '')
        .toString()
        .trim();
    final office = (m['contactOfficePhone'] ?? '').toString().trim();
    final home = (m['contactHomePhone'] ?? '').toString().trim();
    return [mobile, office, home].where((s) => s.isNotEmpty).join(' · ');
  }

  void _applyFilter() {
    final q = _searchCtrl.text.trim().toLowerCase();
    if (q.isEmpty) {
      setState(() => _filtered = List<Map<String, dynamic>>.from(widget.candidates));
      return;
    }
    final res = widget.candidates.where((m) {
      final name = _displayName(m).toLowerCase();
      final phones = _phones(m).toLowerCase();
      final email = (m['email'] ?? '').toString().toLowerCase();
      return name.contains(q) || phones.contains(q) || email.contains(q);
    }).toList();
    setState(() => _filtered = res);
  }

  Widget? _avatarImage(Map<String, dynamic> m) {
    final raw = m['photo']?.toString();
    if (raw == null || raw.isEmpty) return null;
    try {
      final cleaned = raw.contains(',') ? raw.split(',').last : raw;
      final bytes = base64Decode(cleaned);
      return Image.memory(
        bytes,
        fit: BoxFit.cover,
        gaplessPlayback: true,
        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: LocaleText('select_salesman'),
        centerTitle: true,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: Locales.string(context, 'search_salesman_hint'),
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                isDense: true,
              ),
            ),
          ),
          Expanded(
            child: _filtered.isEmpty
                ? Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        Locales.string(context, 'no_salesmen_found'),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    itemCount: _filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 6),
                    itemBuilder: (context, i) {
                      final m = _filtered[i];
                      final eid =
                          (m['employeeId'] ?? m['employee_id'])?.toString() ?? '';
                      final img = _avatarImage(m);
                      return Material(
                        color: colorScheme.surfaceContainerHighest
                            .withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: eid.isEmpty
                              ? null
                              : () => Navigator.pop(context, eid),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: kPaddingSmall,
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 26,
                                  backgroundColor:
                                      colorScheme.surfaceContainerHigh,
                                  child: img != null
                                      ? ClipOval(
                                          child: SizedBox(
                                            width: 52,
                                            height: 52,
                                            child: img,
                                          ),
                                        )
                                      : Icon(
                                          Icons.person_outline,
                                          color: colorScheme.onSurfaceVariant,
                                        ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _displayName(m).isEmpty
                                            ? '—'
                                            : _displayName(m),
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      if (_phones(m).isNotEmpty)
                                        Text(
                                          _phones(m),
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                            color:
                                                colorScheme.onSurfaceVariant,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.chevron_right,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
