// ignore_for_file: curly_braces_in_flow_control_structures, use_build_context_synchronously

import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:provider/provider.dart';
import 'package:resturantpos/pages/home_page.dart';
import 'package:resturantpos/services/hive_services.dart';
import 'package:resturantpos/widgets/number_keyboard.dart';

import '../../constants.dart';
import '../../global/global_data.dart';
import '../../global/global_functions.dart';
import '../../global/global_vars.dart';
import '../../models/user.dart';
import '../../services/api_services.dart';
import '../../widgets/components/header_back_button.dart';
import '../../widgets/time_widget.dart';

class ChangeUserScreen extends StatefulWidget {
  const ChangeUserScreen({Key? key, required this.isLogging}) : super(key: key);
  final bool isLogging;

  @override
  State<ChangeUserScreen> createState() => _ChangeUserScreenState();
}

class _ChangeUserScreenState extends State<ChangeUserScreen> {
  late TextEditingController txtPassword = TextEditingController();
  int offset = 0;

  final scrollController = ScrollController();
  bool isLoadingMore = false;
  User? selectedUser;
  bool isLoading = false;
  bool isInitial = true;
  int selectedIndex = -1;
  String signedBranch = "";
  var posUsers = [];

  // Kiosk UI state
  String _searchQuery = '';
  String? _roleFilter;

  @override
  void initState() {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
        statusBarColor: kTransparentColor,
        statusBarIconBrightness: Brightness.light));
    fetchUsers();
    txtPassword.addListener(_onPinChanged);
    super.initState();
  }

  void _onPinChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    txtPassword.removeListener(_onPinChanged);
    txtPassword.dispose();
    scrollController.dispose();
    super.dispose();
  }

  Future<void> fetchUsers() async {
    signedBranch =
        Provider.of<GlobalData>(context, listen: false).branch["branchId"];
    posUsers.clear();
    for (final user in users) {
      if (user is! Map) continue;
      final userMap = Map<dynamic, dynamic>.from(user);
      if (!mapIndicatesActive(userMap)) continue;
      final branchesCsv = userMap["branches"]?.toString();
      if (branchesCsv != null &&
          branchesCsv.split(",").contains(signedBranch)) {
        final emp = employees.firstWhereOrNull(
          (e) => e["employeeId"] == userMap["employeeId"],
        );
        if (emp != null &&
            emp is Map &&
            !mapIndicatesActive(Map<dynamic, dynamic>.from(emp))) {
          continue;
        }
        final u = Map<String, dynamic>.from(userMap);
        u["employee_obj"] = emp;
        posUsers.add(u);
      }
    }
    setState(() {});
  }

  // ───────────────────────── Helpers (from Time Clock) ─────────────────────

  String _employeeName(int index) =>
      (posUsers[index]["firstName"] ?? posUsers[index]["username"] ?? "")
          .toString()
          .trim();

  String _initials(String name) {
    final parts =
        name.split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      final p = parts.first;
      return (p.length >= 2 ? p.substring(0, 2) : p).toUpperCase();
    }
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  Color _avatarColor(String seed) {
    var hash = 0;
    for (final c in seed.codeUnits) {
      hash = c + ((hash << 5) - hash);
    }
    final hue = (hash % 360).abs().toDouble();
    return HSLColor.fromAHSL(1, hue, 0.45, 0.5).toColor();
  }

  String? _roleNameForUser(Map u) {
    final rid = (u['roleId'] ?? u['role_id'])?.toString();
    if (rid == null || rid.isEmpty) return null;
    final r = roles.firstWhereOrNull(
        (e) => ((e['roleId'] ?? e['role_id'])?.toString() ?? '') == rid);
    final name = r?['roleName']?.toString().trim();
    return (name == null || name.isEmpty) ? null : name;
  }

  List<String> _roleChips() {
    final set = <String>{};
    for (final u in posUsers) {
      final rn = _roleNameForUser(u as Map);
      if (rn != null) set.add(rn);
    }
    final list = set.toList()..sort();
    return list;
  }

  List _filteredUsers() {
    final q = _searchQuery.trim().toLowerCase();
    return posUsers.where((u) {
      final m = u as Map;
      if (_roleFilter != null) {
        final rn = _roleNameForUser(m);
        if (rn == null || rn.toLowerCase() != _roleFilter!.toLowerCase()) {
          return false;
        }
      }
      if (q.isEmpty) return true;
      final name =
          (m['firstName'] ?? m['username'] ?? '').toString().toLowerCase();
      final uname = (m['username'] ?? '').toString().toLowerCase();
      return name.contains(q) || uname.contains(q);
    }).toList();
  }

  String _formattedDate() {
    const days = [
      'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday',
      'Sunday'
    ];
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June', 'July',
      'August', 'September', 'October', 'November', 'December'
    ];
    final now = DateTime.now();
    return '${days[now.weekday - 1]}, ${months[now.month - 1]} ${now.day}';
  }

  ColorScheme _kioskScheme(bool isDark) {
    if (isDark) {
      return const ColorScheme.dark().copyWith(
        primary: kPrimaryColor,
        onPrimary: kWhiteColor,
        surface: const Color(0xFF1E1E1E),
        onSurface: kWhiteColor,
        surfaceContainerHighest: const Color(0xFF2D2D2D),
        onSurfaceVariant: const Color(0xFFADB5C2),
        outlineVariant: const Color(0xFF3A3D45),
      );
    }
    return const ColorScheme.light().copyWith(
      primary: kPrimaryColor,
      onPrimary: kWhiteColor,
      surface: kWhiteColor,
      onSurface: const Color(0xFF1A1D29),
      surfaceContainerHighest: const Color(0xFFEFF1F6),
      onSurfaceVariant: const Color(0xFF6B7280),
      outlineVariant: const Color(0xFFE3E6EE),
    );
  }

  void _clearSelection() {
    txtPassword.clear();
    setState(() {
      selectedIndex = -1;
      selectedUser = null;
    });
  }

  /// Red failure snackbar.
  void _showFailure(Object error) {
    if (!mounted) return;
    var msg = error is String ? error : error.toString();
    msg = msg.split('\n').first.trim();
    if (msg.startsWith('Exception: ')) msg = msg.substring(11).trim();
    if (msg.isEmpty) msg = 'Something went wrong. Please try again.';
    if (msg.length > 160) msg = '${msg.substring(0, 160).trim()}…';

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error_outline, color: kWhiteColor, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(msg,
                    style: const TextStyle(
                        color: kWhiteColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 15)),
              ),
            ],
          ),
          backgroundColor: kRedColor,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 4),
          showCloseIcon: true,
        ),
      );
  }

  // ───────────────────────── Build ─────────────────────────

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color bgColor =
        isDark ? const Color(0xFF121212) : const Color(0xFFF6F7FB);
    final cs = _kioskScheme(isDark);
    return Theme(
      data: Theme.of(context).copyWith(
        colorScheme: cs,
        scaffoldBackgroundColor: bgColor,
      ),
      child: Scaffold(
        backgroundColor: bgColor,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final double w = constraints.maxWidth;
              final bool wide = w >= 820;
              final bool compact = w < 600;
              final double pad = compact ? 10 : 16;

              return Padding(
                padding: EdgeInsets.fromLTRB(
                    pad, compact ? 8 : 12, pad, compact ? 8 : 12),
                child:
                    wide ? _kioskWide(cs, compact) : _kioskNarrow(cs, compact),
              );
            },
          ),
        ),
      ),
    );
  }

  // ───────────────── Kiosk Header (matches Time Clock) ─────────────────

  Widget _buildKioskHeader(ColorScheme cs, {bool compact = false}) {
    final gd = Provider.of<GlobalData>(context, listen: false);
    final company =
        (defaultCompany?["companyName"] ?? gd.branch["name"] ?? "POS")
            .toString();
    final branchName = (gd.branch["name"] ?? "").toString();
    final stationName = (gd.station["name"] ?? "").toString();
    final subtitleParts = [branchName, if (!compact) stationName]
        .where((e) => e.trim().isNotEmpty)
        .toList();
    final initial =
        company.trim().isNotEmpty ? company.trim()[0].toUpperCase() : "P";
    final double avatarSize = compact ? 40 : 48;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Back button
        const HeaderBackButton(),
        SizedBox(width: compact ? 8 : 12),
        // Company avatar
        Container(
          width: avatarSize,
          height: avatarSize,
          decoration: BoxDecoration(
            color: cs.primary,
            borderRadius: BorderRadius.circular(compact ? 12 : 14),
          ),
          alignment: Alignment.center,
          child: Text(initial,
              style: TextStyle(
                  color: cs.onPrimary,
                  fontWeight: FontWeight.w800,
                  fontSize: compact ? 18 : 22)),
        ),
        SizedBox(width: compact ? 10 : 14),
        // Company name + branch/station
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(company,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      color: cs.onSurface,
                      fontWeight: FontWeight.w800,
                      fontSize: compact ? 16 : 19)),
              if (subtitleParts.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Text(subtitleParts.join('  ·  '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          color: cs.onSurfaceVariant,
                          fontSize: compact ? 11.5 : 13)),
                ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        // Right: time and date
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            TimeWidget(color: cs.onSurface),
            const SizedBox(height: 2),
            Text(_formattedDate(),
                style: TextStyle(
                    color: cs.onSurfaceVariant,
                    fontSize: compact ? 11.5 : 13,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      ],
    );
  }

  // ───────────────── Title Row ─────────────────

  Widget _buildTitleRow(ColorScheme cs, {bool compact = false}) {
    final title = widget.isLogging
        ? Locales.string(context, "Login")
        : Locales.string(context, "Change user");
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title,
                  style: TextStyle(
                      color: cs.onSurface,
                      fontWeight: FontWeight.w800,
                      fontSize: compact ? 22 : 30)),
              if (!compact) ...[
                const SizedBox(height: 2),
                Text('Tap your photo, then enter your PIN',
                    style:
                        TextStyle(color: cs.onSurfaceVariant, fontSize: 14)),
              ],
            ],
          ),
        ),
        // Staff count pill
        _buildStaffCountPill(cs),
      ],
    );
  }

  Widget _buildStaffCountPill(ColorScheme cs) {
    final count = posUsers.length;
    return Container(
      padding:
          EdgeInsets.symmetric(horizontal: 14, vertical: kPaddingSmall),
      decoration: BoxDecoration(
        color: cs.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: cs.primary.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.people_outline, color: cs.primary, size: 16),
          const SizedBox(width: 8),
          Text(
            '$count staff',
            style: TextStyle(
                color: cs.primary,
                fontWeight: FontWeight.w700,
                fontSize: 13),
          ),
        ],
      ),
    );
  }

  // ───────────────── Search + Filter ─────────────────

  Widget _buildSearchFilters(ColorScheme cs, {bool narrow = false}) {
    final chips = ['All', ..._roleChips()];

    final Widget searchBox = Container(
      height: 46,
      padding: EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Row(
        children: [
          Icon(Icons.search, color: cs.onSurfaceVariant, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              onChanged: (v) => setState(() => _searchQuery = v),
              style: TextStyle(color: cs.onSurface, fontSize: 14),
              cursorColor: cs.primary,
              decoration: InputDecoration(
                isCollapsed: true,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                hintText: 'Search staff…',
                hintStyle:
                    TextStyle(color: cs.onSurfaceVariant, fontSize: 14),
              ),
            ),
          ),
        ],
      ),
    );

    final Widget chipBar = SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: chips.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) => _filterChip(chips[i], cs),
      ),
    );

    if (narrow) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          searchBox,
          const SizedBox(height: 10),
          chipBar,
        ],
      );
    }
    return Row(
      children: [
        Expanded(flex: 2, child: searchBox),
        const SizedBox(width: 12),
        Expanded(flex: 3, child: SizedBox(height: 46, child: chipBar)),
      ],
    );
  }

  Widget _filterChip(String label, ColorScheme cs) {
    final selected =
        (label == 'All' && _roleFilter == null) || _roleFilter == label;
    return GestureDetector(
      onTap: () =>
          setState(() => _roleFilter = label == 'All' ? null : label),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: EdgeInsets.symmetric(horizontal: 18),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? cs.primary : cs.surface,
          borderRadius: BorderRadius.circular(10),
          border:
              Border.all(color: selected ? cs.primary : cs.outlineVariant),
        ),
        child: Text(label,
            style: TextStyle(
                color: selected ? cs.onPrimary : cs.onSurface,
                fontWeight: FontWeight.w600,
                fontSize: 13)),
      ),
    );
  }

  // ───────────────── Employee Grid ─────────────────

  Widget _buildGrid(ColorScheme cs, {bool narrow = false}) {
    final list = _filteredUsers();
    if (list.isEmpty) {
      final noStaffAtAll = posUsers.isEmpty;
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
                noStaffAtAll
                    ? Icons.groups_outlined
                    : Icons.person_search_outlined,
                size: 46,
                color: cs.onSurfaceVariant),
            const SizedBox(height: 12),
            Text(
                noStaffAtAll
                    ? 'No staff found for this branch'
                    : 'No staff match your search',
                style: TextStyle(
                    color: cs.onSurface,
                    fontSize: 15,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Text(
                noStaffAtAll
                    ? 'Pull in employees from management, or refresh.'
                    : 'Try a different name or clear the filter.',
                style:
                    TextStyle(color: cs.onSurfaceVariant, fontSize: 13)),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: () {
                if (noStaffAtAll) {
                  fetchUsers();
                } else {
                  setState(() {
                    _searchQuery = '';
                    _roleFilter = null;
                  });
                }
              },
              icon: Icon(noStaffAtAll ? Icons.refresh : Icons.clear_all,
                  size: 18),
              label: Text(noStaffAtAll ? 'Refresh' : 'Clear filters'),
              style: OutlinedButton.styleFrom(
                foregroundColor: cs.primary,
                side:
                    BorderSide(color: cs.primary.withValues(alpha: 0.5)),
              ),
            ),
          ],
        ),
      );
    }
    return GridView.builder(
      controller: scrollController,
      padding: EdgeInsets.only(bottom: 8),
      itemCount: list.length,
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: narrow ? 130 : 160,
        childAspectRatio: narrow ? 0.78 : 0.84,
        crossAxisSpacing: narrow ? 6 : 10,
        mainAxisSpacing: narrow ? 6 : 10,
      ),
      itemBuilder: (ctx, i) {
        final origIndex = posUsers.indexOf(list[i]);
        return _employeeCard(origIndex, cs);
      },
    );
  }

  // ───────────────── Employee Card (matches Time Clock kiosk style) ───────

  Widget _employeeCard(int index, ColorScheme cs) {
    final selected = selectedIndex == index;
    final u = posUsers[index] as Map;
    final emp = u['employee_obj'] as Map?;
    final photoB64 = emp?['photo'] as String?;
    final name = _employeeName(index);
    final role = _roleNameForUser(u) ?? '';
    final avColor = _avatarColor(name.isEmpty ? '$index' : name);

    return GestureDetector(
      onTap: () => _onEmployeeTap(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: selected
                  ? cs.primary.withValues(alpha: 0.30)
                  : kBlackColor.withValues(alpha: 0.10),
              blurRadius: selected ? 20 : 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Photo or initials background
              (photoB64 != null && photoB64.isNotEmpty)
                  ? Image.memory(base64Decode(photoB64),
                      fit: BoxFit.cover, gaplessPlayback: true)
                  : Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            avColor.withValues(alpha: 0.85),
                            avColor.withValues(alpha: 0.55),
                          ],
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        _initials(name),
                        style: const TextStyle(
                            color: kWhiteColor,
                            fontWeight: FontWeight.w800,
                            fontSize: 34),
                      ),
                    ),

              // Bottom gradient + name overlay
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        kBlackColor.withValues(alpha: 0.72),
                        kBlackColor.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                  padding: const EdgeInsets.fromLTRB(8, 20, 8, 8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name.isEmpty ? '—' : name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: kWhiteColor,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            shadows: [
                              Shadow(
                                  blurRadius: 4, color: Colors.black54)
                            ]),
                      ),
                      if (role.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          role,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              color: kWhiteColor.withValues(alpha: 0.75),
                              fontSize: 11,
                              fontWeight: FontWeight.w500),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              // Selected glow border
              if (selected)
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: cs.primary, width: 3),
                    ),
                  ),
                ),

              // Selected checkmark
              if (selected)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: cs.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: cs.onPrimary, width: 1.5),
                    ),
                    child:
                        Icon(Icons.check, size: 13, color: cs.onPrimary),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ───────────────── Side Panel (PIN entry) ─────────────────

  Widget _buildPanel(ColorScheme cs) {
    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cs.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: kBlackColor.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildPanelSelection(cs),
          const SizedBox(height: 16),
          NumberKeyboard(
            height: 340,
            maxLength: 4,
            textEditingController: txtPassword,
            isLogin: true,
            isLoading: isLoading,
            actionLabel: widget.isLogging ? 'Login' : 'Enter',
            onLoginTapped: _onPanelSubmit,
          ),
          const SizedBox(height: 12),
          Text(
            'Tap your name, enter your PIN, then press Enter',
            textAlign: TextAlign.center,
            style: TextStyle(color: cs.onSurfaceVariant, fontSize: 10.5),
          ),
        ],
      ),
    );
  }

  Widget _buildPanelSelection(ColorScheme cs) {
    final hasSel = selectedIndex >= 0 && selectedIndex < posUsers.length;
    if (!hasSel) {
      return Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
                vertical: kPaddingMedium, horizontal: 14),
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Text('Select your name to continue',
                style: TextStyle(
                    color: cs.onSurfaceVariant,
                    fontSize: 14,
                    fontWeight: FontWeight.w600)),
          ),
          const SizedBox(height: 14),
          Text('WAITING FOR SELECTION',
              style: TextStyle(
                  color: cs.onSurfaceVariant,
                  fontSize: 10.5,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          _buildPinDots(cs),
        ],
      );
    }

    final name = _employeeName(selectedIndex);
    final emp = posUsers[selectedIndex]['employee_obj'] as Map?;
    final photoB64 = emp?['photo'] as String?;
    final role =
        _roleNameForUser(posUsers[selectedIndex] as Map) ?? '';
    final avColor =
        _avatarColor(name.isEmpty ? '$selectedIndex' : name);
    final avatar = (photoB64 != null && photoB64.isNotEmpty)
        ? ClipOval(
            child: Image.memory(base64Decode(photoB64),
                width: 44,
                height: 44,
                fit: BoxFit.cover,
                gaplessPlayback: true))
        : Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
                color: avColor.withValues(alpha: 0.16),
                shape: BoxShape.circle),
            alignment: Alignment.center,
            child: Text(_initials(name),
                style: TextStyle(
                    color: avColor,
                    fontWeight: FontWeight.w800,
                    fontSize: 16)),
          );

    return Column(
      children: [
        Container(
          padding: EdgeInsets.symmetric(
              horizontal: 12, vertical: kPaddingSmall),
          decoration: BoxDecoration(
            color: cs.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
            border:
                Border.all(color: cs.primary.withValues(alpha: 0.35)),
          ),
          child: Row(
            children: [
              avatar,
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(name.isEmpty ? '—' : name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            color: cs.onSurface,
                            fontWeight: FontWeight.w800,
                            fontSize: 15)),
                    if (role.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(role,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              color: cs.onSurfaceVariant,
                              fontSize: 12)),
                    ],
                  ],
                ),
              ),
              Icon(Icons.check_circle, color: cs.primary, size: 22),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _buildPinDots(cs),
      ],
    );
  }

  Widget _buildPinDots(ColorScheme cs) {
    final len = txtPassword.text.length;
    final total = len > 4 ? len : 4;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(total, (i) {
        final filled = i < len;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          margin: EdgeInsets.symmetric(horizontal: 5),
          width: filled ? 11 : 9,
          height: filled ? 11 : 9,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: filled ? cs.primary : cs.outlineVariant,
          ),
        );
      }),
    );
  }

  // ───────────────── Layouts ─────────────────

  /// Wide layout (≥ 820px): Grid + Panel side by side.
  Widget _kioskWide(ColorScheme cs, bool compact) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildKioskHeader(cs, compact: false),
        const SizedBox(height: 18),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTitleRow(cs, compact: false),
                    const SizedBox(height: 16),
                    _buildSearchFilters(cs, narrow: false),
                    const SizedBox(height: 16),
                    Expanded(child: _buildGrid(cs, narrow: false)),
                  ],
                ),
              ),
              const SizedBox(width: 22),
              SizedBox(width: 360, child: _buildPanel(cs)),
            ],
          ),
        ),
      ],
    );
  }

  /// Narrow layout (< 820px): Two phases — pick a user, then PIN panel.
  Widget _kioskNarrow(ColorScheme cs, bool compact) {
    final bool showPanel =
        selectedIndex >= 0 && selectedIndex < posUsers.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildKioskHeader(cs, compact: compact),
        SizedBox(height: compact ? 12 : 16),
        if (!showPanel) ...[
          _buildTitleRow(cs, compact: compact),
          SizedBox(height: compact ? 12 : 16),
          _buildSearchFilters(cs, narrow: true),
          SizedBox(height: compact ? 12 : 16),
          Expanded(child: _buildGrid(cs, narrow: true)),
        ] else
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Back to the staff grid
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: _clearSelection,
                    icon:
                        const Icon(Icons.arrow_back_rounded, size: 18),
                    label: const Text('Change employee'),
                    style: TextButton.styleFrom(
                      foregroundColor: cs.primary,
                      padding: EdgeInsets.symmetric(
                          horizontal: kPaddingSmall),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: SingleChildScrollView(
                      child: _buildPanel(cs),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  // ───────────────── Employee Selection Logic ─────────────────

  Future<void> _onEmployeeTap(int index) async {
    txtPassword.clear();
    setState(() {
      selectedIndex = index;
      selectedUser = User.fromMap(posUsers[index]);
    });
  }

  Future<void> _onPanelSubmit() async {
    if (selectedUser == null) {
      _showFailure(Locales.string(context, "please_select_employee"));
      return;
    }
    if (txtPassword.text.isEmpty) {
      _showFailure("Please enter your password");
      return;
    }

    setState(() => isLoading = true);

    // Show loading dialog
    final cs =
        _kioskScheme(Theme.of(context).brightness == Brightness.dark);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext loadingContext) {
        return PopScope(
          canPop: false,
          child: Dialog(
            backgroundColor: cs.surface,
            insetPadding:
                const EdgeInsets.symmetric(horizontal: 48, vertical: 24),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20)),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(28, 28, 28, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: cs.primary.withValues(alpha: 0.10),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: SizedBox(
                      width: 30,
                      height: 30,
                      child: CircularProgressIndicator(
                        strokeWidth: 3,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(cs.primary),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  LocaleText(
                    "Logging in",
                    style: TextStyle(
                      color: cs.onSurface,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  LocaleText(
                    "Please wait",
                    style: TextStyle(
                      color: cs.onSurfaceVariant,
                      fontSize: 13,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    try {
      if (await login()) {
        HiveService service = HiveService();
        Provider.of<GlobalData>(context, listen: false)
            .setSignedUser(selectedUser!);
        await service.updateSignedUserId(selectedUser!.userId!);

        // Apply user language
        if (mounted) {
          await applyUserLanguage(context, selectedUser);
        }

        if (mounted) {
          Navigator.pop(context); // Close loading
        }

        if (widget.isLogging) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const HomePage()),
          );
        } else {
          // Return `true` so callers awaiting this push (e.g. the dine-in
          // table-login gate) can tell a successful login from a back-out.
          Navigator.pop(context, true); // Go back to previous screen
        }
      } else {
        if (mounted) {
          Navigator.pop(context); // Close loading
          _showFailure("Incorrect password");
        }
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context); // Close loading
        _showFailure("Error: $e");
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  bool isValidate() {
    if (selectedUser == null) {
      showErrorSnackBar(context, "please_select_employee");
      return false;
    }
    if (txtPassword.text.isEmpty) {
      showErrorSnackBar(context, "please_enter_password");
      return false;
    }
    if (selectedUser!.posPassword != txtPassword.text) {
      showErrorSnackBar(context, "Incorrect password");
      return false;
    }
    return true;
  }

  Future login() async {
    bool canLogin =
        await loginUser(selectedUser!.username!, txtPassword.text.trim())
            .catchError((error) {
      _showFailure("Check your internet connection and try again.");
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
      return false;
    });
    return canLogin;
  }
}
