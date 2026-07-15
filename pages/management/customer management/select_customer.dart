import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:resturantpos/constants.dart';
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/pages/management/customer%20management/add_or_edit_customer.dart';

class SelectCustomer extends StatefulWidget {
  const SelectCustomer({super.key, this.onSelect});
  final void Function(Map<String, dynamic> customer)? onSelect;

  @override
  State<SelectCustomer> createState() => _SelectCustomerState();
}

class _SelectCustomerState extends State<SelectCustomer> {
  final TextEditingController _searchCtrl = TextEditingController();
  final ScrollController _scroll = ScrollController();

  List<Map<String, dynamic>> _all = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> _filtered = <Map<String, dynamic>>[];

  @override
  void initState() {
    super.initState();
    _bootstrap();
    _searchCtrl.addListener(_applyFilter);
  }

  @override
  void dispose() {
    _searchCtrl.removeListener(_applyFilter);
    _searchCtrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _bootstrap() async {
    final List<Map<String, dynamic>> data = customers
        .where((e) =>
            e['isActive'] == true ||
            e['is_active'] == true ||
            e['isActive'] == 'true' ||
            e['is_active'] == 'true')
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    _all = data;
    _all.sort((a, b) =>
        _displayName(a).toLowerCase().compareTo(_displayName(b).toLowerCase()));
    setState(() => _filtered = List<Map<String, dynamic>>.from(_all));
  }

  Future<void> _onAddCustomer() async {
    final bool? saved = await Navigator.push<bool>(
      context,
      CupertinoPageRoute(
        builder: (_) => const AddOrEditCustomerPage(),
      ),
    );
    if (saved == true && mounted) {
      await _bootstrap();
    }
  }

  void _applyFilter() {
    final q = _searchCtrl.text.trim().toLowerCase();
    if (q.isEmpty) {
      setState(() => _filtered = List<Map<String, dynamic>>.from(_all));
      return;
    }
    final res = _all.where((c) {
      final name = _displayName(c).toLowerCase();
      final email = _getStr(c, const ['email', 'Email']);
      final phone = _getStr(c, const [
        'contactMobilePhone',
        'contact_mobilephone',
        'ContactMobilePhone'
      ]);
      final code = _getStr(c, const ['customerNo', 'CustomerNo']);
      return name.contains(q) ||
          (email?.toLowerCase().contains(q) ?? false) ||
          (phone?.toLowerCase().contains(q) ?? false) ||
          (code?.toLowerCase().contains(q) ?? false);
    }).toList();
    setState(() => _filtered = res);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: LocaleText('select_customer'),
        centerTitle: true,
        elevation: 0,
      ),
      body: Column(
        children: [
          Material(
            color: colorScheme.surfaceContainerLow,
            child: Padding(
              padding: EdgeInsets.fromLTRB(12, 8, 12, 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: _SearchBar(controller: _searchCtrl),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: _onAddCustomer,
                    icon: const Icon(CupertinoIcons.person_badge_plus, size: 20),
                    label: Text(
                      Locales.string(context, 'add_customer'),
                      style: const TextStyle(fontWeight: FontWeight.w800),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    style: FilledButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: appSurfaceRadius,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Container(
              color: theme.scaffoldBackgroundColor,
              child: _filtered.isEmpty
                  ? const _EmptyState()
                  : ListView.separated(
                      controller: _scroll,
                      padding: EdgeInsets.fromLTRB(12, 8, 12, 16),
                      itemBuilder: (context, i) {
                        final c = _filtered[i];
                        return _CustomerCard(
                          customer: c,
                          onTap: () {
                            widget.onSelect?.call(c);
                            Navigator.pop(context);
                          },
                        );
                      },
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemCount: _filtered.length,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

// ———————————————————————————————————————————————— UI Pieces

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.controller});
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return DecoratedBox(
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: appSurfaceRadius,
            border: Border.all(
              color: colorScheme.outline.withValues(alpha: 0.22),
            ),
            boxShadow: [
              BoxShadow(
                color: kBlackColor.withValues(
                  alpha: theme.brightness == Brightness.dark ? 0.35 : 0.06,
                ),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              const SizedBox(width: 8),
              Icon(
                CupertinoIcons.search,
                size: 18,
                color: colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: controller,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurface,
                    fontSize: 13,
                  ),
                  decoration: InputDecoration(
                    hintText: Locales.string(context, 'customer_search_hint'),
                    hintStyle: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontSize: 13,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              if (controller.text.isNotEmpty)
                IconButton(
                  icon: Icon(
                    CupertinoIcons.xmark_circle_fill,
                    size: 18,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  onPressed: () => controller.clear(),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _CustomerCard extends StatelessWidget {
  const _CustomerCard({required this.customer, this.onTap});
  final Map<String, dynamic> customer;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final name = _displayName(customer);
    final email = _getStr(customer, const ['email', 'Email']);
    final phone = _getStr(customer, const [
      'contactMobilePhone',
      'contact_mobilephone',
      'ContactMobilePhone'
    ]);
    final code = _getStr(customer, const ['customerNo', 'CustomerNo']);
    final isCompany = _getBool(customer, const ['isCompany']) ?? false;
    final isActive = _getBool(customer, const ['isActive']) ?? true;
    final initials =
        _initialsFrom(name.isEmpty ? (code ?? '?') : name);

    final Color cardBgStart = isDark
        ? colorScheme.surfaceContainerHigh.withValues(alpha: 0.95)
        : colorScheme.surface;
    final Color cardBgEnd = isDark
        ? colorScheme.surfaceContainerHighest.withValues(alpha: 0.9)
        : colorScheme.surfaceContainerLow.withValues(alpha: 0.65);
    final Color nameColor = colorScheme.onSurface;
    final Color subtleColor = colorScheme.onSurfaceVariant;

    final Color chipBg =
        isActive ? colorScheme.primaryContainer.withValues(alpha: 0.65) : colorScheme.errorContainer.withValues(alpha: 0.65);
    final Color chipFg =
        isActive ? colorScheme.onPrimaryContainer : colorScheme.onErrorContainer;

    return Material(
      color: kTransparentColor,
      child: InkWell(
        onTap: onTap,
        borderRadius: appSurfaceRadius,
        child: Ink(
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [cardBgStart, cardBgEnd],
            ),
            borderRadius: appSurfaceRadius,
            boxShadow: [
              BoxShadow(
                color: kBlackColor.withValues(alpha: isDark ? 0.35 : 0.08),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
            border: Border.all(
              color: colorScheme.outline.withValues(alpha: isDark ? 0.35 : 0.12),
            ),
          ),
          child: Row(
            children: [
              _AvatarBadge(initials: initials, isCompany: isCompany),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            name.isEmpty ? '—' : name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: nameColor,
                            ),
                          ),
                        ),
                        if (code != null && code.trim().isNotEmpty)
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: kPaddingSmall,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: colorScheme.surfaceContainerHighest
                                  .withValues(alpha: 0.85),
                              borderRadius: appSurfaceRadius,
                            ),
                            child: Text(
                              '#${code.trim()}',
                              style: TextStyle(
                                fontSize: textSmallStyle.fontSize,
                                color: subtleColor,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 14,
                      runSpacing: 4,
                      children: [
                        if (phone != null && phone.trim().isNotEmpty)
                          _InfoRow(
                            icon: CupertinoIcons.phone_fill,
                            text: phone,
                          ),
                        if (email != null && email.trim().isNotEmpty)
                          _InfoRow(
                            icon: CupertinoIcons.envelope_fill,
                            text: email,
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        _StatusChip(
                          icon: isCompany
                              ? CupertinoIcons.briefcase_fill
                              : CupertinoIcons.person_2_fill,
                          label: Locales.string(
                            context,
                            isCompany ? 'company' : 'individual',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: kPaddingSmall,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: chipBg,
                            borderRadius: appSurfaceRadius,
                          ),
                          child: Text(
                            Locales.string(
                              context,
                              isActive ? 'active' : 'inactive',
                            ),
                            style: TextStyle(
                              fontSize: textSmallStyle.fontSize,
                              color: chipFg,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                CupertinoIcons.chevron_forward,
                size: 18,
                color: subtleColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AvatarBadge extends StatelessWidget {
  const _AvatarBadge({required this.initials, required this.isCompany});
  final String initials;
  final bool isCompany;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = isCompany
        ? <Color>[
            colorScheme.primary,
            colorScheme.primary.withValues(alpha: 0.75),
          ]
        : <Color>[
            const Color(0xFF26A69A),
            const Color(0xFF2BBBAD),
          ];
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          height: 52,
          width: 52,
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: colors),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: kBlackColor.withValues(alpha: 0.25),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Center(
            child: Text(
              initials,
              style: const TextStyle(
                color: kWhiteColor,
                fontWeight: FontWeight.w900,
                fontSize: 18,
              ),
            ),
          ),
        ),
        Positioned(
          right: -2,
          bottom: -2,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              shape: BoxShape.circle,
            ),
            child: Padding(
              padding: EdgeInsets.all(2.0),
              child: Icon(
                isCompany
                    ? CupertinoIcons.briefcase_fill
                    : CupertinoIcons.person_fill,
                size: 14,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final subtle = Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: subtle),
        const SizedBox(width: 6),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 220),
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              color: subtle,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 4),
      decoration: BoxDecoration(
        color: colorScheme.secondaryContainer.withValues(alpha: 0.55),
        borderRadius: appSurfaceRadius,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: colorScheme.onSecondaryContainer),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: textSmallStyle.fontSize,
              color: colorScheme.onSecondaryContainer,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            CupertinoIcons.person_crop_circle_badge_plus,
            size: 56,
            color: colorScheme.onSurfaceVariant.withValues(alpha: 0.65),
          ),
          const SizedBox(height: 12),
          Text(
            Locales.string(context, 'no_customer'),
            style: TextStyle(
              color: colorScheme.onSurfaceVariant,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            Locales.string(context, 'tap_add_customer_to_create_one'),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colorScheme.outline,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

// ———————————————————————————————————————————————— Data helpers

String _displayName(Map<String, dynamic> c) {
  final first = _getStr(c, const ['firstName', 'firstname', 'FirstName']);
  final last = _getStr(c, const ['surname', 'lastName', 'Surname', 'LastName']);
  final title = _getStr(c, const ['title', 'Title']);
  final fallback =
      _getStr(c, const ['customerNo', 'CustomerNo']) ?? '';
  final parts = [
    if (title != null && title.isNotEmpty) title,
    if (first != null && first.isNotEmpty) first,
    if (last != null && last.isNotEmpty) last
  ];
  return parts.isNotEmpty ? parts.join(' ') : fallback;
}

String _initialsFrom(String s) {
  final parts =
      s.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return '?';
  final letters =
      parts.take(2).map((p) => p.characters.first.toUpperCase()).join();
  return letters;
}

String? _getStr(Map<String, dynamic> map, List<String> keys) {
  for (final k in keys) {
    final v = map[k];
    if (v is String && v.trim().isNotEmpty) return v.trim();
  }
  return null;
}

bool? _getBool(Map<String, dynamic> map, List<String> keys) {
  for (final k in keys) {
    final v = map[k];
    if (v is bool) return v;
    if (v is String) {
      final s = v.toLowerCase();
      if (s == 'true' || s == '1' || s == 'yes') return true;
      if (s == 'false' || s == '0' || s == 'no') return false;
    }
  }
  return null;
}
