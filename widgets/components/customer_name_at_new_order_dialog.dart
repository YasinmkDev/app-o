import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_locales/flutter_locales.dart';

import '../../constants.dart';
import '../../global/global_vars.dart';
import '../../repositories/customers/cached_customer_repository.dart';

/// Captures the customer for a new order when `customer_name_at_new_order` is
/// enabled.
///
/// The user can either:
///  * pick a pre-existing customer from the (live-filtered) list, or
///  * type a brand-new name to create a walking customer.
///
/// Returns one of the following via `Navigator.pop`:
///  * `{'name': '<typed>'}`                         → create a walking customer
///  * `{'name': '<display>', 'customer': <map>}`    → use the picked customer
///  * `null`                                        → cancelled
///
/// Both the on-screen keyboard and a physical/hardware keyboard drive the same
/// text field, so cashiers can use whichever is faster.
class CustomerNameAtNewOrderDialog extends StatefulWidget {
  const CustomerNameAtNewOrderDialog({
    super.key,
    this.initialName,
    this.excludeNames = const <String>{},
  });

  final String? initialName;

  /// Customer display names to hide from the pickable list (case-insensitive),
  /// e.g. customers already assigned to a split. Does not prevent typing the
  /// name manually.
  final Set<String> excludeNames;

  @override
  State<CustomerNameAtNewOrderDialog> createState() =>
      _CustomerNameAtNewOrderDialogState();
}

/// Lightweight, normalized view of a customer record used for searching/display
/// without re-parsing the raw map on every keystroke.
class _CustomerEntry {
  _CustomerEntry({
    required this.raw,
    required this.name,
    required this.subtitle,
    required this.searchBlob,
  });

  final Map<String, dynamic> raw;
  final String name;
  final String subtitle;
  final String searchBlob;
}

class _CustomerNameAtNewOrderDialogState
    extends State<CustomerNameAtNewOrderDialog> {
  late final TextEditingController _controller;
  // Top-level focus that captures hardware-keyboard input for the whole dialog.
  final FocusNode _kbFocus = FocusNode(debugLabel: 'customer-name-keyboard');

  List<_CustomerEntry> _allCustomers = const [];
  List<_CustomerEntry> _filtered = const [];
  // True while we are fetching the customer list for the first time.
  bool _loadingCustomers = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName ?? '');
    if (_controller.text.isNotEmpty) {
      _controller.selection = TextSelection(
          baseOffset: 0, extentOffset: _controller.text.length);
    }
    _controller.addListener(_onQueryChanged);
    _allCustomers = _buildCustomerEntries();
    _filtered = _applyFilter(_controller.text);
    // The global list is populated by a background load at startup, but that may
    // not have finished (or may have failed). If it's empty, fetch on demand so
    // the picker isn't permanently stuck on "No customers yet".
    if (_allCustomers.isEmpty && branchId.trim().isNotEmpty) {
      _loadCustomers();
    }
  }

  /// Cache-first fetch of the branch's customers when the in-memory list is
  /// empty. Updates the global [customers] cache so other screens benefit too.
  Future<void> _loadCustomers() async {
    if (_loadingCustomers) return;
    setState(() => _loadingCustomers = true);
    try {
      final fetched =
          await CachedCustomerRepository().getAllCustomersByBranch(branchId);
      if (fetched.isNotEmpty) {
        customers = fetched;
      }
    } catch (_) {
      // Swallow: an empty/failed fetch just leaves the "type a name" path.
    } finally {
      if (mounted) {
        setState(() {
          _loadingCustomers = false;
          _allCustomers = _buildCustomerEntries();
          _filtered = _applyFilter(_controller.text);
        });
      }
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onQueryChanged);
    _controller.dispose();
    _kbFocus.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Data
  // ---------------------------------------------------------------------------

  List<_CustomerEntry> _buildCustomerEntries() {
    final excluded =
        widget.excludeNames.map((e) => e.trim().toLowerCase()).toSet();
    final entries = <_CustomerEntry>[];
    for (final c in customers) {
      if (c is! Map) continue;
      final map = Map<String, dynamic>.from(c);
      final id =
          (map['customerId'] ?? map['customer_id'] ?? '').toString().trim();
      // The "walking customer" is what typing a new name produces, so don't
      // offer it as a pickable existing customer.
      if (id == walkingCustomerId) continue;

      final name = _displayNameOf(map);
      if (name.isEmpty) continue;
      // Skip customers already assigned elsewhere (e.g. to another split).
      if (excluded.contains(name.toLowerCase())) continue;
      final subtitle = _subtitleOf(map);
      final blob = [
        name,
        subtitle,
        (map['contactHomePhone'] ?? '').toString(),
      ].join(' ').toLowerCase();

      entries.add(_CustomerEntry(
        raw: map,
        name: name,
        subtitle: subtitle,
        searchBlob: blob,
      ));
    }
    entries.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return entries;
  }

  String _displayNameOf(Map<String, dynamic> m) {
    final isCompany = m['isCompany'] == true ||
        m['is_company'] == true ||
        m['isCompany']?.toString().toLowerCase() == 'true';
    final company =
        (m['company'] ?? m['companyName'] ?? m['company_name'] ?? '')
            .toString()
            .trim();
    if (isCompany && company.isNotEmpty) return company;

    final first =
        (m['firstName'] ?? m['firstname'] ?? m['customerName'] ?? m['name'] ?? '')
            .toString()
            .trim();
    final last =
        (m['surname'] ?? m['lastName'] ?? m['lastname'] ?? '').toString().trim();
    final full = [first, last].where((s) => s.isNotEmpty).join(' ').trim();
    if (full.isNotEmpty) return full;
    if (company.isNotEmpty) return company;
    return (m['email'] ?? '').toString().trim();
  }

  String _subtitleOf(Map<String, dynamic> m) {
    final phone =
        (m['contactMobilePhone'] ?? m['mobile'] ?? m['phone'] ?? '')
            .toString()
            .trim();
    final email = (m['email'] ?? m['Email'] ?? '').toString().trim();
    return [phone, email].where((s) => s.isNotEmpty).join('   •   ');
  }

  List<_CustomerEntry> _applyFilter(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return _allCustomers;
    return _allCustomers.where((e) => e.searchBlob.contains(q)).toList();
  }

  void _onQueryChanged() {
    if (!mounted) return;
    setState(() {
      _filtered = _applyFilter(_controller.text);
    });
  }

  bool get _hasExactMatch {
    final q = _controller.text.trim().toLowerCase();
    if (q.isEmpty) return false;
    return _allCustomers.any((e) => e.name.toLowerCase() == q);
  }

  // ---------------------------------------------------------------------------
  // Editing (shared by on-screen + hardware keyboard)
  // ---------------------------------------------------------------------------

  void _append(String s) {
    final text = _controller.text;
    final selection = _controller.selection;
    if (selection.isValid && !selection.isCollapsed) {
      final newText = text.replaceRange(selection.start, selection.end, s);
      _controller.value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: selection.start + s.length),
      );
    } else {
      final offset = selection.isValid ? selection.baseOffset : text.length;
      final newText = text.substring(0, offset) + s + text.substring(offset);
      _controller.value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: offset + s.length),
      );
    }
    _refocusKeyboard();
  }

  void _backspace() {
    final text = _controller.text;
    if (text.isEmpty) return;
    final selection = _controller.selection;
    if (selection.isValid && !selection.isCollapsed) {
      final newText = text.replaceRange(selection.start, selection.end, '');
      _controller.value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: selection.start),
      );
    } else {
      final offset = selection.isValid ? selection.baseOffset : text.length;
      if (offset == 0) return;
      final newText = text.substring(0, offset - 1) + text.substring(offset);
      _controller.value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: offset - 1),
      );
    }
    _refocusKeyboard();
  }

  void _clear() {
    _controller.clear();
    _refocusKeyboard();
  }

  /// Keep the dialog-level focus so the physical keyboard keeps working even
  /// after the user taps an on-screen key, list row, or button.
  void _refocusKeyboard() {
    if (!_kbFocus.hasFocus) _kbFocus.requestFocus();
  }

  void _submitNewName() {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    Navigator.of(context).pop(<String, dynamic>{'name': name});
  }

  void _selectExisting(_CustomerEntry entry) {
    Navigator.of(context).pop(<String, dynamic>{
      'name': entry.name,
      'customer': entry.raw,
    });
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.backspace) {
      _backspace();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter) {
      if (_controller.text.trim().isNotEmpty) _submitNewName();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.escape) {
      Navigator.of(context).pop(null);
      return KeyEventResult.handled;
    }
    final ch = event.character;
    if (ch != null && ch.isNotEmpty) {
      final code = ch.codeUnitAt(0);
      // Printable characters only (skip control chars + DEL).
      if (code >= 32 && code != 127) {
        _append(ch);
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  // ---------------------------------------------------------------------------
  // UI
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final query = _controller.text.trim();
    final canSubmit = query.isNotEmpty;

    // Bigger, easier-to-tap keys on roomy POS screens; keep a compact keyboard
    // on small phones so the dialog doesn't overflow vertically.
    final screenHeight = MediaQuery.of(context).size.height;
    final keyboardHeight =
        screenHeight >= 780 ? (screenHeight * 0.40).clamp(300.0, 460.0) : 260.0;

    final surface =
        isDark ? cs.surfaceContainerHigh : cs.surfaceContainerLowest;

    // IMPORTANT: Avoid AlertDialog here because it uses IntrinsicWidth internally,
    // which breaks when the keyboard uses LayoutBuilder.
    return Focus(
      focusNode: _kbFocus,
      autofocus: true,
      onKeyEvent: _onKey,
      child: Dialog(
        insetPadding: EdgeInsets.symmetric(horizontal: kPaddingMedium, vertical: 24),
        backgroundColor: surface,
        surfaceTintColor: kTransparentColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Padding(
            padding: EdgeInsets.all(kPaddingMedium),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.person_search_rounded,
                      color: cs.onSurface.withValues(alpha: 0.85),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            Locales.string(context, 'select_or_add_customer'),
                            style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.2,
                                ) ??
                                const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            Locales.string(
                                context, 'pick_existing_or_type_new'),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant.withValues(alpha: 0.8),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: Locales.string(context, 'cancel'),
                      onPressed: () => Navigator.of(context).pop(null),
                      icon: Icon(
                        Icons.close_rounded,
                        color: cs.onSurfaceVariant.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _NameField(
                  controller: _controller,
                  onClear: query.isNotEmpty ? _clear : null,
                ),
                const SizedBox(height: 12),
                _ResultsList(
                  entries: _filtered,
                  query: query,
                  showCreateTile: canSubmit && !_hasExactMatch,
                  loading: _loadingCustomers,
                  onSelect: _selectExisting,
                  onCreate: _submitNewName,
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: keyboardHeight,
                  child: _AlphaNumericKeyboard(
                    onText: _append,
                    onBackspace: _backspace,
                    onClear: _clear,
                    onSpace: () => _append(' '),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(null),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(56),
                          padding: EdgeInsets.symmetric(vertical: 14),
                          side: BorderSide(
                            color: cs.outlineVariant.withValues(alpha: 0.7),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(Locales.string(context, 'cancel')),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 3,
                      child: ElevatedButton.icon(
                        onPressed: canSubmit ? _submitNewName : null,
                        icon: const Icon(Icons.person_add_alt_1_rounded,
                            size: 20),
                        label: Text(
                          canSubmit
                              ? '${Locales.string(context, 'create')} "$query"'
                              : Locales.string(context, 'create_new_customer'),
                          overflow: TextOverflow.ellipsis,
                        ),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(56),
                          padding: EdgeInsets.symmetric(vertical: 14),
                          backgroundColor: kPrimaryColor,
                          foregroundColor: kWhiteColor,
                          disabledBackgroundColor:
                              cs.onSurface.withValues(alpha: 0.12),
                          disabledForegroundColor:
                              cs.onSurface.withValues(alpha: 0.35),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ResultsList extends StatelessWidget {
  const _ResultsList({
    required this.entries,
    required this.query,
    required this.showCreateTile,
    required this.loading,
    required this.onSelect,
    required this.onCreate,
  });

  final List<_CustomerEntry> entries;
  final String query;
  final bool showCreateTile;
  final bool loading;
  final void Function(_CustomerEntry) onSelect;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final border = Border.all(
      color: cs.outlineVariant.withValues(alpha: 0.45),
      width: 1,
    );
    final bg = isDark ? cs.surfaceContainer : cs.surfaceContainerLow;

    final children = <Widget>[];
    if (showCreateTile) {
      children.add(_CreateTile(query: query, onTap: onCreate));
    }
    for (final e in entries) {
      children.add(_CustomerTile(entry: e, onTap: () => onSelect(e)));
    }

    Widget body;
    if (children.isEmpty && loading) {
      // heightFactor: 1 so the placeholder hugs its content instead of
      // stretching to the panel's maxHeight (which would re-create the void).
      body = Align(
        alignment: Alignment.center,
        heightFactor: 1,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 18, horizontal: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: cs.primary,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                Locales.string(context, 'loading_customers'),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: cs.onSurfaceVariant.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ),
      );
    } else if (children.isEmpty) {
      body = Align(
        alignment: Alignment.center,
        heightFactor: 1,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 18, horizontal: 12),
          child: Text(
            query.isEmpty
                ? Locales.string(context, 'no_customers_yet')
                : Locales.string(context, 'no_matching_customers'),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: cs.onSurfaceVariant.withValues(alpha: 0.8),
            ),
          ),
        ),
      );
    } else {
      body = Scrollbar(
        child: ListView.separated(
          padding: EdgeInsets.symmetric(vertical: 4),
          shrinkWrap: true,
          itemCount: children.length,
          separatorBuilder: (_, __) => Divider(
            height: 1,
            thickness: 1,
            color: cs.outlineVariant.withValues(alpha: 0.25),
          ),
          itemBuilder: (_, i) => children[i],
        ),
      );
    }

    // Hug the content so a single "Create …" tile doesn't float in a big empty
    // box; still cap the height and scroll when there are many matches.
    return Container(
      constraints: const BoxConstraints(minHeight: 56, maxHeight: 196),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(appSurfaceRadiusValue + 6),
        border: border,
      ),
      clipBehavior: Clip.antiAlias,
      child: body,
    );
  }
}

class _CreateTile extends StatelessWidget {
  const _CreateTile({required this.query, required this.onTap});

  final String query;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      onTap: onTap,
      // Don't steal hardware-keyboard focus from the dialog.
      focusNode: _NoFocus.node,
      leading: CircleAvatar(
        radius: 18,
        backgroundColor: kPrimaryColor.withValues(alpha: 0.15),
        child: Icon(Icons.add_rounded, color: kPrimaryColor),
      ),
      title: Text(
        '${Locales.string(context, 'create')} "$query"',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.bodyLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: kPrimaryColor,
        ),
      ),
      subtitle: Text(Locales.string(context, 'as_new_walking_customer')),
      dense: true,
    );
  }
}

class _CustomerTile extends StatelessWidget {
  const _CustomerTile({required this.entry, required this.onTap});

  final _CustomerEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final initial =
        entry.name.isNotEmpty ? entry.name.characters.first.toUpperCase() : '?';

    return ListTile(
      onTap: onTap,
      focusNode: _NoFocus.node,
      leading: CircleAvatar(
        radius: 18,
        backgroundColor: cs.primaryContainer.withValues(alpha: 0.7),
        child: Text(
          initial,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: cs.onPrimaryContainer,
          ),
        ),
      ),
      title: Text(
        entry.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.bodyLarge?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: entry.subtitle.isEmpty
          ? null
          : Text(
              entry.subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: cs.onSurfaceVariant.withValues(alpha: 0.85),
              ),
            ),
      trailing: Icon(
        Icons.north_west_rounded,
        size: 18,
        color: cs.onSurfaceVariant.withValues(alpha: 0.6),
      ),
      dense: true,
    );
  }
}

/// A throwaway, never-focusable [FocusNode] so list tiles don't pull focus away
/// from the dialog-level hardware-keyboard listener.
class _NoFocus {
  static final FocusNode node = FocusNode(
    canRequestFocus: false,
    skipTraversal: true,
  );
}

class _NameField extends StatelessWidget {
  const _NameField({required this.controller, this.onClear});

  final TextEditingController controller;
  final VoidCallback? onClear;
  static final FocusNode _noKeyboardFocusNode = FocusNode(
    canRequestFocus: false,
    skipTraversal: true,
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return DecoratedBox(
      decoration: BoxDecoration(
        // Match the results panel below (and the rounded keys/buttons) so the
        // field doesn't read as the one sharp-cornered element.
        borderRadius: BorderRadius.circular(appSurfaceRadiusValue + 6),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
                  cs.surfaceContainerHighest,
                  cs.surfaceContainerHigh,
                ]
              : [
                  cs.surfaceContainerLow,
                  cs.surfaceContainer,
                ],
        ),
        border: Border.all(
          color: cs.outlineVariant.withValues(alpha: 0.55),
          width: 1,
        ),
        boxShadow: [
          // One soft, neutral shadow — no purple glow so the field reads as a
          // calm input, not a perpetually-focused/errored state.
          BoxShadow(
            color: kBlackColor.withValues(alpha: isDark ? 0.30 : 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
            spreadRadius: -8,
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        autofocus: false,
        focusNode: _noKeyboardFocusNode,
        readOnly: true, // input comes from on-screen / hardware keyboard
        enableInteractiveSelection: false,
        showCursor: false,
        textInputAction: TextInputAction.done,
        style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ) ??
            const TextStyle(fontWeight: FontWeight.w700),
        decoration: InputDecoration(
          prefixIcon: Icon(
            Icons.badge_outlined,
            color: cs.onSurfaceVariant.withValues(alpha: 0.7),
          ),
          suffixIcon: onClear == null
              ? null
              : IconButton(
                  tooltip: Locales.string(context, 'clear'),
                  onPressed: onClear,
                  icon: Icon(
                    Icons.cancel_rounded,
                    color: cs.onSurfaceVariant.withValues(alpha: 0.7),
                  ),
                ),
          hintText: Locales.string(context, 'customer_name'),
          hintStyle: theme.textTheme.titleMedium?.copyWith(
            color: cs.onSurfaceVariant.withValues(alpha: 0.65),
            fontWeight: FontWeight.w600,
          ),
          border: InputBorder.none,
          contentPadding:
              EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
      ),
    );
  }
}

class _AlphaNumericKeyboard extends StatelessWidget {
  const _AlphaNumericKeyboard({
    required this.onText,
    required this.onBackspace,
    required this.onClear,
    required this.onSpace,
  });

  final void Function(String text) onText;
  final VoidCallback onBackspace;
  final VoidCallback onClear;
  final VoidCallback onSpace;

  static const _gap = 8.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final w = c.maxWidth.isFinite ? c.maxWidth : 600.0;
      final isNarrow = w < 520;

      // Scale glyphs/icons to the actual key height (5 rows of keys) so a taller
      // keyboard reads as genuinely bigger buttons, not just more padding.
      final h = c.maxHeight.isFinite ? c.maxHeight : 260.0;
      final rowHeight = (h - 4 * _gap) / 5;
      final keyFontSize = (rowHeight * 0.42).clamp(16.0, 30.0).toDouble();
      final keyIconSize = (rowHeight * 0.5).clamp(18.0, 34.0).toDouble();

      final rows = <List<_KeySpec>>[
        [
          for (final s in ['1', '2', '3', '4', '5', '6', '7', '8', '9', '0'])
            _KeySpec.text(s),
        ],
        [
          for (final s in ['Q', 'W', 'E', 'R', 'T', 'Y', 'U', 'I', 'O', 'P'])
            _KeySpec.text(s),
        ],
        [
          _KeySpec.spacer(isNarrow ? 0.4 : 0.8),
          for (final s in ['A', 'S', 'D', 'F', 'G', 'H', 'J', 'K', 'L'])
            _KeySpec.text(s),
          _KeySpec.spacer(isNarrow ? 0.4 : 0.8),
        ],
        [
          _KeySpec.action(Icons.cleaning_services_rounded, onClear,
              flex: isNarrow ? 12 : 10),
          for (final s in ['Z', 'X', 'C', 'V', 'B', 'N', 'M'])
            _KeySpec.text(s),
          _KeySpec.action(Icons.backspace_outlined, onBackspace,
              flex: isNarrow ? 12 : 10),
        ],
        [
          // Full-width space bar. Submitting is the labelled "Create new
          // customer" button below — no duplicate ✓ key here.
          _KeySpec.action(Icons.space_bar_rounded, onSpace, flex: 46),
        ],
      ];

      return Column(
        children: [
          for (int i = 0; i < rows.length; i++) ...[
            Expanded(child: _row(context, rows[i], keyFontSize, keyIconSize)),
            if (i != rows.length - 1) const SizedBox(height: _gap),
          ],
        ],
      );
    });
  }

  Widget _row(BuildContext context, List<_KeySpec> specs, double keyFontSize,
      double keyIconSize) {
    return Row(
      children: [
        for (int i = 0; i < specs.length; i++) ...[
          Expanded(
            flex: specs[i].flex,
            child: specs[i].isSpacer
                ? const SizedBox.shrink()
                : _KeyButton(
                    spec: specs[i],
                    onText: onText,
                    fontSize: keyFontSize,
                    iconSize: keyIconSize,
                  ),
          ),
          if (i != specs.length - 1) const SizedBox(width: _gap),
        ],
      ],
    );
  }
}

class _KeySpec {
  const _KeySpec._({
    this.text,
    this.icon,
    this.onTap,
    this.flex = 10,
    this.isPrimary = false,
    this.isSpacer = false,
  });

  final String? text;
  final IconData? icon;
  final VoidCallback? onTap;
  final int flex;
  final bool isPrimary;
  final bool isSpacer;

  factory _KeySpec.text(String t) => _KeySpec._(text: t, flex: 10);

  factory _KeySpec.action(IconData icon, VoidCallback? onTap,
          {int flex = 10, bool isPrimary = false}) =>
      _KeySpec._(icon: icon, onTap: onTap, flex: flex, isPrimary: isPrimary);

  factory _KeySpec.spacer(double flexFactor) =>
      _KeySpec._(flex: (10 * flexFactor).round().clamp(1, 20), isSpacer: true);
}

class _KeyButton extends StatelessWidget {
  const _KeyButton({
    required this.spec,
    required this.onText,
    required this.fontSize,
    required this.iconSize,
  });

  final _KeySpec spec;
  final void Function(String text) onText;
  final double fontSize;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final enabled = spec.onTap != null || spec.text != null;
    final isPrimary = spec.isPrimary;

    final bg = isPrimary
        ? kPrimaryColor.withValues(alpha: enabled ? 0.95 : 0.35)
        : (isDark
            ? cs.surfaceContainerHighest.withValues(alpha: enabled ? 0.95 : 0.55)
            : cs.surfaceContainerLow.withValues(alpha: enabled ? 0.95 : 0.65));
    final fg = isPrimary
        ? kWhiteColor
        : (isDark ? cs.onSurface : cs.onSurface);

    return SizedBox.expand(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        // Keep hardware-keyboard focus on the dialog; don't grab it on tap.
        canRequestFocus: false,
        onTap: !enabled
            ? null
            : () {
                if (spec.text != null) {
                  onText(spec.text!);
                  return;
                }
                spec.onTap?.call();
              },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isPrimary
                  ? [
                      bg,
                      kPrimaryColor.withValues(alpha: enabled ? 0.70 : 0.25),
                    ]
                  : [
                      bg,
                      bg.withValues(alpha: enabled ? 0.80 : 0.45),
                    ],
            ),
            border: Border.all(
              color: (isPrimary
                      ? kWhiteColor.withValues(alpha: 0.18)
                      : cs.outlineVariant.withValues(alpha: 0.35))
                  .withValues(alpha: enabled ? 1 : 0.55),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: kBlackColor.withValues(alpha: isDark ? 0.28 : 0.10),
                blurRadius: 12,
                offset: const Offset(0, 6),
                spreadRadius: -6,
              ),
            ],
          ),
          alignment: Alignment.center,
          child: spec.text != null
              ? Text(
                  spec.text!,
                  style: theme.textTheme.titleMedium?.copyWith(
                        fontSize: fontSize,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                        color: fg.withValues(alpha: enabled ? 1 : 0.55),
                      ) ??
                      TextStyle(
                        fontSize: fontSize,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                        color: fg.withValues(alpha: enabled ? 1 : 0.55),
                      ),
                )
              : Icon(
                  spec.icon,
                  size: iconSize,
                  color: fg.withValues(alpha: enabled ? 0.95 : 0.45),
                ),
        ),
      ),
    );
  }
}
