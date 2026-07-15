import 'dart:convert';
import 'package:resturantpos/constants.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/controllers/cashtray_provider.dart';
import 'package:resturantpos/global/cashtray_state.dart';
import 'package:resturantpos/data/close_day_data_source.dart';
import 'package:resturantpos/data/money_count_data_source.dart';
import 'package:resturantpos/widgets/components/data_grid_component.dart';
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/services/api_services.dart';
import 'package:resturantpos/utils.dart';
import 'package:syncfusion_flutter_core/theme.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';

import '../../../global/global_functions.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/components/header_back_button.dart';
import '../../widgets/keyboards/number_keyboard_with_buttons.dart';
import '../../widgets/reusable_input.dart';

class CashTrayPage extends ConsumerStatefulWidget {
  const CashTrayPage({Key? key}) : super(key: key);

  @override
  ConsumerState<CashTrayPage> createState() => _CashTrayPageState();
}

class _CashTrayPageState extends ConsumerState<CashTrayPage> {
  var txtSearch = TextEditingController();
  List posMoneyCounts = [];
  List posCurrencyTypes = [];
  List posMoneyCountLists = [];
  DataGridController dataGridController = DataGridController();
  ScrollController scrollController = ScrollController();
  DataGridController moneyCountListDataGridController = DataGridController();
  DataGridController closeDayDataGridController = DataGridController();
  ScrollController closeDayScrollController = ScrollController();
  var selectedMoneyCount;
  Map<String, dynamic>? selectedCashTray;
  var txtOpenDay = TextEditingController(text: "0");
  var txtReasonPerAllDay = TextEditingController();
  List rows = [];
  List paymentRows = [];

  late final FocusNode _countFocusNode;
  late final FocusNode _paymentAmountFocusNode;
  late final FocusNode _paymentReasonFocusNode;

  @override
  void initState() {
    super.initState();
    _countFocusNode = FocusNode();
    _paymentAmountFocusNode = FocusNode();
    _paymentReasonFocusNode = FocusNode();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      fetchMoneyCounts();
    });
    checkDayIsOpen();
  }

  /// When false the list only shows today's / the open station money count.
  /// When true (default, matches classic cash-tray summary) the full history
  /// is shown in the left sessions table.
  bool _showHistory = true;

  /// Highlighted row in the right-hand Payment Summary list.
  int _selectedSummaryIndex = 0;

  bool _exportSummaryBusy = false;

  bool _isMoneyCountOpen(Map<dynamic, dynamic> e) {
    final s = e["status"];
    return s == 0 || s == 1;
  }

  bool _isToday(Map<dynamic, dynamic> e) {
    try {
      final d = DateTime.parse(e["date"].toString()).toLocal();
      final now = DateTime.now();
      return d.year == now.year && d.month == now.month && d.day == now.day;
    } catch (_) {
      return false;
    }
  }

  /// The money counts to render. By default (history off) this is limited to
  /// the open day(s) and anything dated today — i.e. "today's station money".
  /// While searching, or with history on, the full list is shown.
  List<dynamic> get _displayedMoneyCounts {
    if (_showHistory || txtSearch.text.isNotEmpty) return posMoneyCounts;
    return posMoneyCounts
        .where((e) => _isMoneyCountOpen(e as Map) || _isToday(e))
        .toList();
  }

  /// Open-day rows first; within each group, newest date first.
  void _sortMoneyCountsOpenFirst(List<dynamic> list) {
    if (list.isEmpty) return;
    list.sort((a, b) {
      final ma = a as Map;
      final mb = b as Map;
      final aOpen = _isMoneyCountOpen(ma);
      final bOpen = _isMoneyCountOpen(mb);
      if (aOpen != bOpen) return aOpen ? -1 : 1;
      try {
        final da = DateTime.parse(ma["date"].toString());
        final db = DateTime.parse(mb["date"].toString());
        return db.compareTo(da);
      } catch (_) {
        return 0;
      }
    });
  }

  /// Selects today's session by default:
  /// 1. Today's OPEN session (ideal)
  /// 2. Any OPEN session (still live, different day)
  /// 3. Today's CLOSED session (day already ended)
  /// 4. Most recent session (fallback)
  void _applyOpenDayDefaultSelection() {
    Map<String, dynamic>? todayOpen;
    Map<String, dynamic>? anyOpen;
    Map<String, dynamic>? todayClosed;
    for (final e in posMoneyCounts) {
      final m = Map<String, dynamic>.from(e as Map);
      if (_isMoneyCountOpen(m)) {
        anyOpen ??= m;
        if (_isToday(m)) {
          todayOpen = m;
        }
      } else if (_isToday(m)) {
        todayClosed ??= m;
      }
    }
    // Pick best candidate; fall back to first entry if nothing matches
    final toSelect = todayOpen ?? anyOpen ?? todayClosed ??
        (posMoneyCounts.isNotEmpty
            ? Map<String, dynamic>.from(posMoneyCounts.first as Map)
            : null);
    if (toSelect == null) return;
    selectedMoneyCount = toSelect;
    ref.read(moneyCountListsProvider.notifier).setSelectedMoneyCountId(
        toSelect["moneyCountId"]);
    setPaymentRows();
  }

  void _scheduleMoneyCountListsSync() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await ref.read(moneyCountListsProvider.notifier).refreshFromRemote();
      if (!mounted) return;
      final listsAsync = ref.read(moneyCountListsProvider);
      if (listsAsync.hasValue) {
        posMoneyCountLists.clear();
        posMoneyCountLists.addAll(listsAsync.value!);
      }
      if (mounted) setState(() {});
    });
  }

  void checkDayIsOpen() {
    if (getLocalAdministrationByName(
            enableBlindCashtrayKey)?["administrationValue"] ==
        "true") {
      // Filter locally — do NOT overwrite the global moneyCounts list
      final filtered = moneyCounts
          .where((element) => element["cashTray"] == cashTrayId)
          .toList();
      final Map? moneyCount = filtered.lastWhere(
          (element) => (element["status"] == 0 || element["status"] == 1),
          orElse: () => null);
      if (moneyCount != null) {
        selectedMoneyCount = moneyCount;
        setState(() {});
      }
    }
  }

  Future<void> fetchMoneyCounts() async {
    ref.read(cashTrayProvider.notifier).clearRows();
    await ref.read(moneyCountsProvider.notifier).refreshMoneyCounts();
    final moneyCountsAsync = ref.read(moneyCountsProvider);
    if (moneyCountsAsync.hasValue) {
      posMoneyCounts = List<dynamic>.from(moneyCountsAsync.value!);
      _sortMoneyCountsOpenFirst(posMoneyCounts);
      _applyOpenDayDefaultSelection();
      if (selectedMoneyCount != null) {
        ref.read(moneyCountListsProvider.notifier).setSelectedMoneyCountId(
            selectedMoneyCount["moneyCountId"]);
      }
      await ref.read(moneyCountListsProvider.notifier).refreshFromRemote();
      final listsAsync = ref.read(moneyCountListsProvider);
      if (listsAsync.hasValue) {
        posMoneyCountLists.clear();
        posMoneyCountLists.addAll(listsAsync.value!);
      }
    }

    setMoneyCountRows();

    // Auto-show history when there are no open/today entries but history exists
    if (posMoneyCounts.isNotEmpty) {
      final hasToday = posMoneyCounts
          .any((e) => _isMoneyCountOpen(e as Map) || _isToday(e));
      if (!hasToday) _showHistory = true;
    }

    if (mounted) {
      setState(() {});
    }
  }

  void closeDayFunction() async {
    if (isClosingDay) return;

    setState(() {
      isClosingDay = true;
    });

    try {
      if (getLocalAdministrationByName(
              moneyCountingEndDayKey)?["administrationValue"] ==
          "true") {
        setState(() {
          isClosingDay = false;
        });
        await _ensureCurrencyTypesAndRows();
        if (!mounted) return;
        showMoneyCountingForm();
      } else if (getLocalAdministrationByName(
              paymentsCountingEndDayKey)?["administrationValue"] ==
          "true") {
        setState(() {
          isClosingDay = false;
        });
        _ensurePaymentRowsAndShowForm();
      } else {
        showLoadingProgress(context);
        final dynamic result = await ref
            .read(moneyCountsProvider.notifier)
            .closeDay()
            .catchError((error) {
          setState(() {
            isClosingDay = false;
          });
          showError(error.toString(), context);
          Navigator.pop(context);
          return -1; // indicate error for old int-style responses
        });

        setState(() {
          isClosingDay = false;
        });

        Navigator.pop(context); // close loading

        // Handle new API response shape: { isSuccessful, message, data: [moneyCount] }
        if (result is Map) {
          final bool ok = result['isSuccessful'] == true;
          final String msg = (result['message'] ?? '').toString();
          if (ok) {
            final List data = (result['data'] as List?) ?? [];
            if (data.isNotEmpty) {
              final Map<String, dynamic> newMoneyCount =
                  Map<String, dynamic>.from(data.first);
              // Update local caches lightly without full refresh
              // Update global moneyCounts list if present
              try {
                final String id =
                    newMoneyCount['moneyCountId']?.toString() ?? '';
                final int idxGlobal = moneyCounts.indexWhere(
                    (e) => (e['moneyCountId']?.toString() ?? '') == id);
                if (idxGlobal >= 0) {
                  moneyCounts[idxGlobal] = newMoneyCount;
                } else {
                  moneyCounts.add(newMoneyCount);
                }
                // Update page-local list
                final int idxLocal = posMoneyCounts.indexWhere(
                    (e) => (e['moneyCountId']?.toString() ?? '') == id);
                if (idxLocal >= 0) {
                  posMoneyCounts[idxLocal] = newMoneyCount;
                } else {
                  posMoneyCounts.add(newMoneyCount);
                }
                // keep sort by date desc if present
                try {
                  _sortMoneyCountsOpenFirst(posMoneyCounts);
                  _applyOpenDayDefaultSelection();
                } catch (_) {}
              } catch (_) {}
            }
            isDayOpen = false;
            selectedMoneyCount = null;
            showAlert(context, msg.isEmpty ? 'Day closed successfully' : msg);
            if (mounted) setState(() {});
          } else {
            showError(msg.isEmpty ? 'Close day failed' : msg, context);
          }
        } else if (result is int) {
          // Backward compatibility with old int status
          if (result == 200) {
            isDayOpen = false;
            showAlert(context, "Day closed successfully");
            selectedMoneyCount = null;
            await refreshMoneyCountData();
          } else {
            showError("Error closing day $result", context);
          }
        } else {
          showError("Unexpected response from close day", context);
        }
      }
    } catch (e) {
      setState(() {
        isClosingDay = false;
      });
      showError("Error closing day: ${e.toString()}", context);
    }
  }

  Future<void> refreshMoneyCountData() async {
    if (_refreshMoneyCountDataBusy) return;
    setState(() => _refreshMoneyCountDataBusy = true);
    try {
      await ref.read(moneyCountsProvider.notifier).refreshMoneyCounts();
      final moneyCountsAsync = ref.read(moneyCountsProvider);
      if (moneyCountsAsync.hasValue) {
        posMoneyCounts.clear();
        posMoneyCounts.addAll(moneyCountsAsync.value!);
        _sortMoneyCountsOpenFirst(posMoneyCounts);
        _applyOpenDayDefaultSelection();
      }
      ref.read(moneyCountListsProvider.notifier).setSelectedMoneyCountId(
          selectedMoneyCount != null
              ? selectedMoneyCount["moneyCountId"]
              : null);
      await ref.read(moneyCountListsProvider.notifier).refreshFromRemote();

      final listsAsync = ref.read(moneyCountListsProvider);
      if (listsAsync.hasValue) {
        posMoneyCountLists.clear();
        posMoneyCountLists.addAll(listsAsync.value!);
      }

      if (mounted) {
        setState(() {});
      }
    } finally {
      if (mounted) {
        setState(() => _refreshMoneyCountDataBusy = false);
      }
    }
  }

  /// Ensures [currencyTypes] is loaded (from API if empty) and rebuilds money count rows.
  /// Call before showing the money counting form so currency types and rows are ready.
  Future<void> _ensureCurrencyTypesAndRows() async {
    if (currencyTypes.isEmpty) {
      try {
        final loaded = await getCurrencyTypes();
        if (loaded.isNotEmpty) {
          currencyTypes = loaded;
          sortCurrencyTypesByDenomination(currencyTypes);
        }
      } catch (_) {
        // Keep empty; form may show no rows
      }
    }
    ref.read(cashTrayProvider.notifier).clearRows();
    setMoneyCountRows();
    if (mounted) setState(() {});
  }

  void setMoneyCountRows() {
    // Align with pos_payment_panel / new_order: filter by isActive (camelCase), fallback to is_active
    posCurrencyTypes = currencyTypes
        .where((element) =>
            element["isActive"] == true || element["is_active"] == true)
        .toList();
    sortCurrencyTypesByDenomination(posCurrencyTypes);
    for (var currency in posCurrencyTypes) {
      // Support both actual_value and exchangeRate (payment panel uses exchangeRate)
      final value = (currency["actual_value"] as num?)?.toDouble() ??
          (currency["exchangeRate"] as num?)?.toDouble() ??
          0.0;
      ref.read(cashTrayProvider.notifier).addRow({
        "image": currency["image"],
        "actual_value": value,
        "count": 0,
        "total": 0.0,
      });
    }
  }

  /// Align with PaymentType model / API: support both camelCase and snake_case.
  bool _paymentTypeIncludedInEndDay(Map paymentType) {
    final active = paymentType["isActive"] == true || paymentType["is_active"] == true;
    final visible = paymentType["visible"] == true;
    final endDay = paymentType["endDay"] == true || paymentType["end_day"] == true;
    return active && visible && endDay;
  }

  void setPaymentRows() {
    paymentRows.clear();
    final startedAmount = selectedMoneyCount != null
        ? ((selectedMoneyCount!["totalStarted"] as num?)?.toDouble() ?? 0.0)
        : 0.0;
    for (var paymentType in paymentTypes) {
      if (!_paymentTypeIncludedInEndDay(paymentType)) continue;
      final typeValue = (paymentType["paymentType"] as num?)?.toInt() ??
          (paymentType["payment_type"] as num?)?.toInt() ??
          0;
      final name = paymentType["name"]?.toString() ??
          paymentType["payments_type_name"]?.toString() ??
          '';
      if (typeValue == 0) {
        paymentRows.add({
          "currency_name": name,
          "started_amount": startedAmount,
          "physical_amount": physicalMoneyCounting,
          "theoretical_amount": 0.0,
          "reason": "No reason"
        });
      } else {
        paymentRows.add({
          "currency_name": name,
          "started_amount": 0.0,
          "physical_amount": 0.0,
          "theoretical_amount": 0.0,
          "reason": "No reason"
        });
      }
    }
  }

  /// Call before showing the payment counting form so rows are populated.
  void _ensurePaymentRowsAndShowForm() {
    if (selectedMoneyCount == null && posMoneyCounts.isNotEmpty) {
      _applyOpenDayDefaultSelection();
    }
    setPaymentRows();
    showPaymentsCountingForm();
  }

  @override
  void dispose() {
    _countFocusNode.dispose();
    _paymentAmountFocusNode.dispose();
    _paymentReasonFocusNode.dispose();
    // Controllers must be disposed BEFORE super.dispose()
    scrollController.dispose();
    closeDayScrollController.dispose();
    txtSearch.dispose();
    txtOpenDay.dispose();
    txtReasonPerAllDay.dispose();
    _controller.dispose();
    txtPhysicalAmount.dispose();
    txtInLineReason.dispose();
    txtPaymentCountingReason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Watch the providers to ensure data is loaded
    final moneyCountsAsync = ref.watch(moneyCountsProvider);
    final moneyCountListsAsync = ref.watch(moneyCountListsProvider);

    // Passively sync local lists from provider data — no fetches here.
    if (moneyCountsAsync.hasValue && posMoneyCounts.isEmpty) {
      posMoneyCounts = List<dynamic>.from(moneyCountsAsync.value!);
      _sortMoneyCountsOpenFirst(posMoneyCounts);
      _applyOpenDayDefaultSelection();
    }

    if (moneyCountListsAsync.hasValue && posMoneyCountLists.isEmpty) {
      posMoneyCountLists.addAll(moneyCountListsAsync.value!);
    }

    rows = ref.watch(cashTrayProvider).currencyRow;

    final screenWidth = MediaQuery.of(context).size.width;
    final compactHeader = screenWidth < 1000;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF12141C) : const Color(0xFFF4F6F9),
      body: Column(
        children: [
          _buildHeader(context, isCompact: compactHeader),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                final isPhoneLayout = w < 600;
                final isDesktop = w >= 1000;
    return _buildResponsiveLayout(
                  isPhone: isPhoneLayout,
                  isDesktop: isDesktop,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Screen header: back + title + History/Today toggle.
  Widget _buildHeader(BuildContext context, {required bool isCompact}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF12141C) : const Color(0xFFF4F6F9);
    final titleColor = isDark ? kWhiteColor : kTextColor;
    final headerFont = isCompact ? 18.0 : 22.0;

    final title = LocaleText(
      'Cash tray',
      style: textLargeStyle.copyWith(
        color: titleColor,
        fontSize: headerFont,
        fontWeight: FontWeight.w700,
      ),
    );

    return Container(
      padding: EdgeInsets.only(
        right: isCompact ? 12 : 20,
        left: isCompact ? 12 : 20,
        bottom: isCompact ? 10 : 14,
        top: isCompact ? 10 : 14,
      ),
      decoration: BoxDecoration(
        color: bg,
        boxShadow: [
          BoxShadow(
            color: kBlackColor.withValues(alpha: isDark ? 0.25 : 0.06),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            HeaderBackButton(isPhone: isCompact),
            const SizedBox(width: 12),
            Expanded(child: title),
            _buildHistoryToggle(),
          ],
        ),
      ),
    );
  }

  /// Toggle between "today's station money" and the full history.
  Widget _buildHistoryToggle() {
    final active = _showHistory;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      child: TextButton.icon(
        onPressed: () => setState(() => _showHistory = !_showHistory),
        style: TextButton.styleFrom(
          backgroundColor: active
              ? kPrimaryColor.withValues(alpha: 0.14)
              : kPrimaryColor.withValues(alpha: 0.10),
          foregroundColor: active
              ? kPrimaryColor
              : Theme.of(context).colorScheme.onSurface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
                color: kPrimaryColor.withValues(alpha: active ? 0.5 : 0.3)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
          minimumSize: const Size(0, 36),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        icon: Icon(active ? Icons.today_rounded : Icons.history_rounded, size: 18),
        label: Text(
          active ? 'Today' : 'History',
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  /// Filter money counts by number / station / cash tray / branch display names.
  void _runSearch(String v) {
    final q = v.trim().toLowerCase();
    if (q.isEmpty) {
      posMoneyCounts = List<dynamic>.from(moneyCounts);
      _sortMoneyCountsOpenFirst(posMoneyCounts);
      _applyOpenDayDefaultSelection();
      setState(() {});
      return;
    }
    final filtered = moneyCounts.where((item) {
      final m = item as Map;
      final no = m["moneyCountNO"]?.toString().toLowerCase() ?? '';
      final station =
          resolveStationDisplayName(m['stationId']).toLowerCase();
      final tray = resolveCashTrayDisplayName(m['cashTray']).toLowerCase();
      final branch = resolveBranchDisplayName(m['branchId']).toLowerCase();
      return no.contains(q) ||
          station.contains(q) ||
          tray.contains(q) ||
          branch.contains(q);
    }).toList();
    _sortMoneyCountsOpenFirst(filtered);
    setState(() {
      posMoneyCounts = filtered;
      _applyOpenDayDefaultSelection();
    });
  }

  static const Color _kNavy = Color(0xFF1F4E79);

  /// Top navy action bar: export / print reports / refresh.
  Widget _buildTopActionBar() {
    final buttons = <({String label, IconData icon, VoidCallback? onTap, bool loading})>[
      (
        label: 'Export Cash Tray Summary',
        icon: Icons.file_download_outlined,
        onTap: _exportSummaryBusy ? null : () => _exportCashTraySummary(),
        loading: _exportSummaryBusy,
      ),
      (
        label: 'Print Sales Report',
        icon: Icons.point_of_sale_outlined,
        onTap: isPrintingSalesReport ? null : () => _printSalesReport(),
        loading: isPrintingSalesReport,
      ),
      (
        label: 'Print Z Report',
        icon: Icons.receipt_long_outlined,
        onTap: isPrintingZReport ? null : () => _printZReport(),
        loading: isPrintingZReport,
      ),
      (
        label: 'Print X Report',
        icon: Icons.description_outlined,
        onTap: isPrintingXReport ? null : () => _printXReport(),
        loading: isPrintingXReport,
      ),
      (
        label: 'Refresh',
        icon: Icons.refresh_rounded,
        onTap: _refreshMoneyCountDataBusy ? null : () => refreshMoneyCountData(),
        loading: _refreshMoneyCountDataBusy,
      ),
    ];

    return Material(
      color: _kNavy,
      elevation: 2,
      child: SizedBox(
        width: double.infinity,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 900;
            if (compact) {
              return Padding(
                padding: const EdgeInsets.all(8),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final b in buttons)
                      _buildToolbarButton(
                        b.label,
                        b.icon,
                        b.onTap,
                        isLoading: b.loading,
                      ),
                  ],
                ),
              );
            }
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: Row(
                children: [
                  for (var i = 0; i < buttons.length; i++) ...[
                    if (i > 0)
                      Container(
                        width: 1,
                        height: 26,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        color: kWhiteColor.withValues(alpha: 0.22),
                      ),
                    Expanded(
                      child: _buildToolbarButton(
                        buttons[i].label,
                        buttons[i].icon,
                        buttons[i].onTap,
                        isLoading: buttons[i].loading,
                        expanded: true,
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildToolbarButton(
    String label,
    IconData icon,
    VoidCallback? onTap, {
    bool isLoading = false,
    bool expanded = false,
  }) {
    final child = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
        children: [
          if (isLoading)
            const SizedBox(
              width: 14,
              height: 14,
              child:
                  CupertinoActivityIndicator(color: kWhiteColor, radius: 7),
            )
          else
            Icon(icon, size: 15, color: kWhiteColor),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              Locales.string(context, label),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: kWhiteColor,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );

    return Material(
      color: kTransparentColor,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: child,
      ),
    );
  }

  Future<void> _exportCashTraySummary() async {
    if (_exportSummaryBusy) return;
    setState(() => _exportSummaryBusy = true);
    try {
      final rows = _displayedMoneyCounts;
      final buf = StringBuffer();
      buf.writeln([
        'Date',
        'Starting Time',
        'End Time',
        'Status',
        'Station ID',
        'Total Starting Amount',
        'Total Actual Amount',
        'Difference',
        'Cash Tray',
        'Branch ID',
      ].join(','));
      for (final raw in rows) {
        final m = raw as Map;
        String dateStr = '';
        try {
          dateStr = Utils.formatDate(DateTime.parse(m['date'].toString()));
        } catch (_) {}
        final status = (m['status'] is int)
            ? m['status'] as int
            : int.tryParse(m['status']?.toString() ?? '') ?? -1;
        String statusText;
        switch (status) {
          case 0:
          case 1:
            statusText = 'Open';
            break;
          case 2:
            statusText = 'Closed';
            break;
          case 3:
            statusText = 'Settled';
            break;
          default:
            statusText = 'Status $status';
        }
        String csv(Object? v) {
          final s = v?.toString() ?? '';
          if (s.contains(',') || s.contains('"') || s.contains('\n')) {
            return '"${s.replaceAll('"', '""')}"';
          }
          return s;
        }
        buf.writeln([
          csv(dateStr),
          csv(m['startingTime']),
          csv(m['endTime']),
          csv(statusText),
          csv(resolveStationDisplayName(m['stationId'])),
          csv(m['totalStarted']),
          csv(m['totalAmount']),
          csv(m['difference']),
          csv(resolveCashTrayDisplayName(m['cashTray'])),
          csv(resolveBranchDisplayName(m['branchId'])),
        ].join(','));
      }
      await Clipboard.setData(ClipboardData(text: buf.toString()));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: LocaleText(
            'cash_tray_summary_copied_to_clipboard',
            style: const TextStyle(color: kWhiteColor),
          ),
          backgroundColor: kGreenColor,
        ),
      );
    } catch (e) {
      if (mounted) showError(e.toString(), context);
    } finally {
      if (mounted) setState(() => _exportSummaryBusy = false);
    }
  }

  /// Classic body: navy toolbar + left cash trays list (~70%) + right money counts/payment summary (~30%).
  /// On phone, cash trays stack above money counts panel.
  Widget _buildResponsiveLayout({
    required bool isPhone,
    required bool isDesktop,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final showAmounts = getLocalAdministrationByName(
            enableBlindCashtrayKey)?["administrationValue"] ==
        "false" || isDayOpen;

    final padding = isPhone ? 12.0 : (isDesktop ? 16.0 : 14.0);
    final cashTraysPanel = _buildCashTrayListPanel(isDark); // Left big section: cash trays
    final rightPanel = _buildRightPanel(isDark,
        isCompact: isPhone, showAmounts: showAmounts); // Right section: money counts or details

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildTopActionBar(),
        Expanded(
          child: Padding(
            padding: EdgeInsets.all(padding),
            child: isPhone
                ? Column(
                    children: [
                      Expanded(flex: 55, child: cashTraysPanel),
                      const SizedBox(height: 12),
                      Expanded(flex: 45, child: rightPanel),
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(flex: 7, child: cashTraysPanel),
                      const SizedBox(width: 12),
                      Expanded(flex: 3, child: rightPanel),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildCashTrayListPanel(bool isDark) {
    final borderColor = isDark
        ? kWhiteColor.withValues(alpha: 0.12)
        : kGreyColor.withValues(alpha: 0.3);
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1E28) : kWhiteColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LocaleText(
            'Cash Trays',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: isDark ? kWhiteColor : kTextColor,
            ),
          ),
          const SizedBox(height: 10),
          Expanded(child: _buildCashTrayList(isDark)),
        ],
      ),
    );
  }

  Widget _buildSessionsPanel(bool isDark) {
    final borderColor = isDark
        ? kWhiteColor.withValues(alpha: 0.12)
        : kGreyColor.withValues(alpha: 0.3);
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1E28) : kWhiteColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: _buildBossSearchField(expand: true)),
              const SizedBox(width: 8),
              SizedBox(
                height: 40,
                child: ElevatedButton(
                  onPressed: () => _runSearch(txtSearch.text),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _kNavy,
                    foregroundColor: kWhiteColor,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: LocaleText(
                    'Find',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(child: _buildSessionsTable()),
        ],
      ),
    );
  }

  /// Search field for the sessions panel.
  Widget _buildBossSearchField({bool expand = false}) {
    final w = MediaQuery.of(context).size.width;
    final searchWidth = w < 600 ? w * 0.5 : (w < 1000 ? 200.0 : 260.0);
    return SizedBox(
      width: expand ? double.infinity : searchWidth,
      height: 40,
      child: TextField(
        controller: txtSearch,
        onSubmitted: _runSearch,
        onChanged: (String v) {
          if (v.isEmpty) _runSearch('');
        },
        style: TextStyle(
          color: Theme.of(context).colorScheme.onSurface,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          hintText: Locales.string(context, 'enter_text_to_search'),
          hintStyle: TextStyle(
            color: Theme.of(context)
                .colorScheme
                .onSurface
                .withValues(alpha: 0.5),
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
          filled: true,
          fillColor: Theme.of(context)
              .colorScheme
              .onSurface
              .withValues(alpha: 0.06),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.2)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.2)),
          ),
          contentPadding: EdgeInsets.symmetric(
              horizontal: kPaddingMedium, vertical: kPaddingSmall),
          prefixIcon: Icon(Icons.search_rounded,
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.7),
              size: 22),
          suffixIcon: txtSearch.text.isNotEmpty
              ? IconButton(
                  icon: Icon(Icons.close_rounded,
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.7),
                      size: 20),
                  onPressed: () {
                    txtSearch.clear();
                    _runSearch('');
                  },
                  padding: EdgeInsets.zero,
                  constraints:
                      const BoxConstraints(minWidth: 36, minHeight: 36),
                )
              : null,
        ),
      ),
    );
  }

  /// Right-hand cash tray panel: Open/Close/OK + Payment Summary + totals OR Cash Trays List.
  Widget _buildCashTrayPanel(bool isDark,
      {required bool isCompact, required bool showAmounts}) {
    final hasOpenSelected = selectedMoneyCount != null &&
        (selectedMoneyCount["status"] == 0 ||
            selectedMoneyCount["status"] == 1);

    final borderColor = isDark
        ? kWhiteColor.withValues(alpha: 0.12)
        : kGreyColor.withValues(alpha: 0.3);

    // If no money count is selected, show cash tray list
    if (selectedMoneyCount == null) {
      return Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1C1E28) : kWhiteColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: borderColor),
        ),
        clipBehavior: Clip.antiAlias,
        padding: EdgeInsets.all(isCompact ? 10 : 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!isDayOpen) ...[
              _buildPanelButton(
                'Open Day',
                kGreenColor,
                () => showOpenDayDialog(),
                height: 48,
                fontSize: 16,
              ),
              const SizedBox(height: 8),
            ],
            _buildPanelButton(
              'Ok',
              _kNavy,
              () => Navigator.pop(context),
              height: 42,
            ),
            const SizedBox(height: 12),
            LocaleText(
              'Cash Trays',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: isDark ? kWhiteColor : kTextColor,
              ),
            ),
            const SizedBox(height: 6),
            Expanded(child: _buildCashTrayList(isDark)),
          ],
        ),
      );
    }

    // Otherwise show payment summary for selected money count
    final summaryRows = _buildPaymentSummaryRows();
    final creditNote =
        _summaryAmountWhereNameContains(summaryRows, 'credit note');
    final customerAccount =
        _summaryAmountWhereNameContains(summaryRows, 'customer account');
    double total = 0;
    for (final row in summaryRows) {
      total += (row['amount'] as num).toDouble();
    }

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1E28) : kWhiteColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      padding: EdgeInsets.all(isCompact ? 10 : 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!isDayOpen) ...[
            _buildPanelButton(
              'Open Day',
              kGreenColor,
              () => showOpenDayDialog(),
              height: 48,
              fontSize: 16,
            ),
            const SizedBox(height: 8),
          ],
          if (hasOpenSelected) ...[
            _buildPanelButton(
              'Close Day',
              kRedColor,
              () => closeDayFunction(),
              height: 48,
              fontSize: 16,
              isLoading: isClosingDay,
            ),
            const SizedBox(height: 8),
          ],
          _buildPanelButton(
            'Back to Cash Trays',
            _kNavy,
            () {
              setState(() {
                selectedMoneyCount = null;
              });
            },
            height: 42,
          ),
          const SizedBox(height: 12),
          LocaleText(
            'payment_summary',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: isDark ? kWhiteColor : kTextColor,
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: showAmounts
                ? _buildPaymentSummaryList(summaryRows, isDark)
                : _detailPlaceholder('Blind cash tray is enabled', isDark),
          ),
          if (showAmounts) ...[
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: _buildLabeledAmountBox(
                      'Credit Note Amount', creditNote, isDark),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildLabeledAmountBox(
                      'Customer Account', customerAccount, isDark),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _buildLabeledAmountBox('Total', total, isDark,
                boxHeight: 48, fontSize: 18),
          ],
        ],
      ),
    );
  }

  /// Rows for the Payment Summary list: "Starting day" first, then payment types.
  List<Map<String, dynamic>> _buildPaymentSummaryRows() {
    final started = selectedMoneyCount != null
        ? ((selectedMoneyCount["totalStarted"] as num?)?.toDouble() ?? 0.0)
        : 0.0;
    final rows = <Map<String, dynamic>>[
      {'name': 'Starting day', 'amount': started, 'localize': true},
    ];

    final id = selectedMoneyCount != null
        ? selectedMoneyCount["moneyCountId"]?.toString() ?? ''
        : '';
    final lineAmounts = <String, double>{};
    if (id.isNotEmpty) {
      for (final line in _getInlinePaymentRows(id)) {
        final name = line['Name'].toString();
        final amount = (line['Amount'] as num?)?.toDouble() ?? 0.0;
        lineAmounts[name] = (lineAmounts[name] ?? 0.0) + amount;
      }
    }

    final seen = <String>{};
    for (final e in paymentTypes) {
      final pt = Map<String, dynamic>.from(e as Map);
      final active = pt["isActive"] == true || pt["is_active"] == true;
      final visible = pt["visible"] == true;
      if (!active || !visible) continue;
      final name = _paymentTypeLabel(pt, '');
      if (name == 'Unknown' || !seen.add(name)) continue;
      rows.add({'name': name, 'amount': lineAmounts.remove(name) ?? 0.0});
    }
    lineAmounts.forEach((name, amount) {
      rows.add({'name': name, 'amount': amount});
    });
    return rows;
  }

  double _summaryAmountWhereNameContains(
      List<Map<String, dynamic>> rows, String needle) {
    for (final row in rows) {
      if (row['name'].toString().toLowerCase().contains(needle)) {
        return (row['amount'] as num).toDouble();
      }
    }
    return 0.0;
  }

  /// Numbered NO | Name | Amount list with selectable navy highlight.
  Widget _buildPaymentSummaryList(
      List<Map<String, dynamic>> summaryRows, bool isDark) {
    final listsAsync = ref.watch(moneyCountListsProvider);
    final borderColor = isDark
        ? kWhiteColor.withValues(alpha: 0.12)
        : kGreyColor.withValues(alpha: 0.3);
    final onSurface = isDark ? kWhiteColor : kTextColor;
    final headerStyle = TextStyle(
      fontSize: 11.5,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.3,
      color: isDark
          ? kWhiteColor.withValues(alpha: 0.7)
          : kGreyColor.withValues(alpha: 0.75),
    );

    Widget body;
    if (listsAsync.isLoading) {
      body = const Center(child: CupertinoActivityIndicator(radius: 12));
    } else {
      body = ListView.builder(
        padding: EdgeInsets.zero,
        itemCount: summaryRows.length,
        itemBuilder: (context, index) {
          final row = summaryRows[index];
          final amount = (row['amount'] as num).toDouble();
          final name = row['name'].toString();
          final selected = index == _selectedSummaryIndex;
          final nameStyle = TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? kWhiteColor : onSurface,
          );
          return Material(
            color: selected
                ? _kNavy
                : (index.isOdd
                    ? (isDark ? kWhiteColor : kGreyColor).withValues(alpha: 0.04)
                    : kTransparentColor),
            child: InkWell(
              onTap: () => setState(() => _selectedSummaryIndex = index),
              child: Container(
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                        color: borderColor.withValues(alpha: 0.5), width: 0.6),
                  ),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                child: Row(
                  children: [
                    SizedBox(
                      width: 30,
                      child: Text(
                        '${index + 1}',
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: selected
                              ? kWhiteColor.withValues(alpha: 0.85)
                              : onSurface.withValues(alpha: 0.55),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: row['localize'] == true
                          ? LocaleText(name,
                              style: nameStyle,
                              overflow: TextOverflow.ellipsis)
                          : Text(name,
                              style: nameStyle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                    ),
                    if (amount != 0)
                      Text(
                        Utils.formatCurrency('c', amount),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: selected ? kWhiteColor : kGreenColor,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF252538) : kWhiteColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: isDark
                  ? kWhiteColor.withValues(alpha: 0.04)
                  : kGreyColor.withValues(alpha: 0.08),
              border: Border(bottom: BorderSide(color: borderColor)),
            ),
            child: Row(
              children: [
                SizedBox(
                    width: 30,
                    child: Text('NO',
                        textAlign: TextAlign.right, style: headerStyle)),
                const SizedBox(width: 12),
                Expanded(child: LocaleText('Name', style: headerStyle)),
                LocaleText('Amount', style: headerStyle),
              ],
            ),
          ),
          Expanded(child: body),
        ],
      ),
    );
  }

  /// Solid full-width panel button (legacy style: filled, centered label).
  Widget _buildPanelButton(
    String label,
    Color color,
    VoidCallback onTap, {
    double height = 44,
    double fontSize = 14,
    bool isLoading = false,
  }) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: isLoading ? null : onTap,
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          height: height,
          child: Center(
            child: isLoading
                ? const CupertinoActivityIndicator(color: kWhiteColor)
                : Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: LocaleText(
                      label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: kWhiteColor,
                        fontSize: fontSize,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  /// Label above a black display box showing an amount (legacy style).
  Widget _buildLabeledAmountBox(
    String label,
    double value,
    bool isDark, {
    double boxHeight = 46,
    double fontSize = 16,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LocaleText(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isDark ? kWhiteColor.withValues(alpha: 0.8) : kTextColor,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          height: boxHeight,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFF15151E),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: kWhiteColor.withValues(alpha: 0.10)),
          ),
          child: Text(
            Utils.formatCurrency('c', value),
            style: TextStyle(
              color: kWhiteColor,
              fontSize: fontSize,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.3,
            ),
          ),
        ),
      ],
    );
  }

  /// Sessions DataGrid (classic cash-tray summary columns).
  Widget _buildSessionsTable() {
    final displayed = _displayedMoneyCounts;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (displayed.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long,
                size: 32,
                color: isDark
                    ? kWhiteColor.withValues(alpha: 0.3)
                    : kGreyColor.withValues(alpha: 0.4)),
            const SizedBox(height: 8),
            Text(
              'No money counts found',
              style: TextStyle(
                fontSize: 14,
                color: isDark
                    ? kWhiteColor.withValues(alpha: 0.5)
                    : kGreyColor.withValues(alpha: 0.6),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }
    return ReusableDataGrid(
      columnNames: const [
        'Date',
        'Starting Time',
        'End Time',
        'Status',
        'Station ID',
        'Total Starting Amount',
        'Total Actual Amount',
        'Difference',
        'Cash Tray',
        'Branch ID',
      ],
      dataSource: MoneyCountSessionsDataSource(
        moneyCounts: displayed,
        context: context,
      ),
      controller: dataGridController,
      verticalScrollController: scrollController,
      fillHeight: true,
      allowFiltering: true,
      allowSort: true,
      selectionMode: SelectionMode.single,
      gridPadding: EdgeInsets.zero,
      onCellTap: (details) {
        if (details.rowColumnIndex.rowIndex < 1) return;
        final index = details.rowColumnIndex.rowIndex - 1;
        if (index < 0 || index >= displayed.length) return;
        _selectSession(displayed[index] as Map);
      },
    );
  }

  Future<void> _selectSession(Map moneyCount) async {
    setState(() {
      selectedMoneyCount = moneyCount;
      posMoneyCountLists.clear();
      ref
          .read(moneyCountListsProvider.notifier)
          .setSelectedMoneyCountId(moneyCount["moneyCountId"]);
      setPaymentRows();
    });
    await ref.read(moneyCountListsProvider.notifier).refreshFromRemote();
    final listsAsync = ref.read(moneyCountListsProvider);
    if (listsAsync.hasValue) {
      posMoneyCountLists
        ..clear()
        ..addAll(listsAsync.value!);
    } else if (listsAsync.hasError) {
      posMoneyCountLists.clear();
    }
    if (mounted) setState(() {});
  }

  Widget _detailPlaceholder(String message, bool isDark) {
    final fg = isDark
        ? kWhiteColor.withValues(alpha: 0.5)
        : kGreyColor.withValues(alpha: 0.6);
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF252538) : kWhiteColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: isDark
                ? kWhiteColor.withValues(alpha: 0.12)
                : kGreyColor.withValues(alpha: 0.3)),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.list_alt, size: 24, color: fg),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 12, color: fg, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCashTrayList(bool isDark) {
    final cashTraysAsync = ref.watch(cashTraysProvider);
    final borderColor = isDark
        ? kWhiteColor.withValues(alpha: 0.12)
        : kGreyColor.withValues(alpha: 0.3);

    if (cashTraysAsync.isLoading) {
      return const Center(child: CupertinoActivityIndicator(radius: 12));
    }

    if (cashTraysAsync.hasError) {
      return _detailPlaceholder('Error loading cash trays', isDark);
    }

    final cashTrays = cashTraysAsync.value ?? [];

    if (cashTrays.isEmpty) {
      return _detailPlaceholder('No cash trays found', isDark);
    }

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF252538) : kWhiteColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: ListView.builder(
        padding: EdgeInsets.zero,
        itemCount: cashTrays.length,
        itemBuilder: (context, index) {
          final cashTray = cashTrays[index];
          final isSelected = selectedCashTray?['cashTrayId'] == cashTray['cashTrayId'];
          return Material(
            color: isSelected ? _kNavy : (index.isOdd
                ? (isDark ? kWhiteColor : kGreyColor).withValues(alpha: 0.04)
                : kTransparentColor),
            child: InkWell(
              onTap: () {
                setState(() {
                  selectedCashTray = cashTray;
                  selectedMoneyCount = null; // Reset selected money count when new cash tray selected
                  cashTrayId = cashTray['cashTrayId']?.toString() ?? '';
                });
                refreshMoneyCountData();
              },
              child: Container(
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                        color: borderColor.withValues(alpha: 0.5), width: 0.6),
                  ),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            cashTray['name']?.toString() ?? 'Unnamed Cash Tray',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: isSelected ? kWhiteColor : (isDark ? kWhiteColor : kTextColor),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'ID: ${cashTray['cashTrayId']}',
                            style: TextStyle(
                              fontSize: 12,
                              color: (isSelected ? kWhiteColor : (isDark ? kWhiteColor : kGreyColor)).withValues(alpha: 0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isSelected)
                      Icon(Icons.check_circle, color: kWhiteColor, size: 20),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildRightPanel(bool isDark,
      {required bool isCompact, required bool showAmounts}) {
    final borderColor = isDark
        ? kWhiteColor.withValues(alpha: 0.12)
        : kGreyColor.withValues(alpha: 0.3);

    // If no cash tray is selected, show placeholder
    if (selectedCashTray == null) {
      return Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1C1E28) : kWhiteColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: borderColor),
        ),
        clipBehavior: Clip.antiAlias,
        padding: EdgeInsets.all(isCompact ? 10 : 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!isDayOpen) ...[
              _buildPanelButton(
                'open_day',
                kGreenColor,
                () => showOpenDayDialog(),
                height: 48,
                fontSize: 16,
              ),
              const SizedBox(height: 8),
            ],
            _buildPanelButton(
              'ok',
              _kNavy,
              () => Navigator.pop(context),
              height: 42,
            ),
            const SizedBox(height: 12),
            Expanded(child: _detailPlaceholder('Select a cash tray to view sessions', isDark)),
          ],
        ),
      );
    }

    // If cash tray selected but no money count selected, show money count list
    if (selectedMoneyCount == null) {
      // Build compact money count list for the right panel
      final moneyCountsAsync = ref.watch(moneyCountsProvider);
      final moneyCounts = moneyCountsAsync.value ?? [];

      return Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1C1E28) : kWhiteColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: borderColor),
        ),
        clipBehavior: Clip.antiAlias,
        padding: EdgeInsets.all(isCompact ? 10 : 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!isDayOpen) ...[
              _buildPanelButton(
                'open_day',
                kGreenColor,
                () => showOpenDayDialog(),
                height: 48,
                fontSize: 16,
              ),
              const SizedBox(height: 8),
            ],
            _buildPanelButton(
              'ok',
              _kNavy,
              () => Navigator.pop(context),
              height: 42,
            ),
            const SizedBox(height: 12),
            LocaleText(
              'money_count_number',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: isDark ? kWhiteColor : kTextColor,
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: moneyCountsAsync.isLoading
                  ? const Center(child: CupertinoActivityIndicator(radius: 12))
                  : moneyCountsAsync.hasError
                      ? _detailPlaceholder('Error loading money counts', isDark)
                      : moneyCounts.isEmpty
                          ? _detailPlaceholder('No money counts found', isDark)
                          : ListView.builder(
                              padding: EdgeInsets.zero,
                              itemCount: moneyCounts.length,
                              itemBuilder: (context, index) {
                                final mc = moneyCounts[index];
                                final isSelected = selectedMoneyCount?['moneyCountId'] == mc['moneyCountId'];
                                return Material(
                                  color: isSelected
                                      ? _kNavy
                                      : (index.isOdd
                                          ? (isDark ? kWhiteColor : kGreyColor).withValues(alpha: 0.04)
                                          : kTransparentColor),
                                  child: InkWell(
                                    onTap: () {
                                      setState(() {
                                        selectedMoneyCount = mc;
                                      });
                                    },
                                    child: Container(
                                      decoration: BoxDecoration(
                                        border: Border(
                                          bottom: BorderSide(
                                            color: borderColor.withValues(alpha: 0.5), width: 0.6),
                                        ),
                                      ),
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'ID: ${mc['moneyCountId']}',
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              color: isSelected ? kWhiteColor : (isDark ? kWhiteColor : kTextColor),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'Status: ${mc['status']}',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: (isSelected ? kWhiteColor : (isDark ? kWhiteColor : kGreyColor)).withValues(alpha: 0.7),
                                            ),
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

    // If money count selected, show payment summary (original cash tray panel)
    final hasOpenSelected = selectedMoneyCount != null &&
        (selectedMoneyCount["status"] == 0 ||
            selectedMoneyCount["status"] == 1);

    final summaryRows = _buildPaymentSummaryRows();
    final creditNote =
        _summaryAmountWhereNameContains(summaryRows, 'credit note');
    final customerAccount =
        _summaryAmountWhereNameContains(summaryRows, 'customer account');
    double total = 0;
    for (final row in summaryRows) {
      total += (row['amount'] as num).toDouble();
    }

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1E28) : kWhiteColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      padding: EdgeInsets.all(isCompact ? 10 : 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!isDayOpen) ...[
            _buildPanelButton(
              'open_day',
              kGreenColor,
              () => showOpenDayDialog(),
              height: 48,
              fontSize: 16,
            ),
            const SizedBox(height: 8),
          ],
          if (hasOpenSelected) ...[
            _buildPanelButton(
              'close_day',
              kRedColor,
              () => closeDayFunction(),
              height: 48,
              fontSize: 16,
              isLoading: isClosingDay,
            ),
            const SizedBox(height: 8),
          ],
          _buildPanelButton(
            'back',
            _kNavy,
            () {
              setState(() {
                selectedMoneyCount = null;
              });
            },
            height: 42,
          ),
          const SizedBox(height: 12),
          LocaleText(
            'payment_summary',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: isDark ? kWhiteColor : kTextColor,
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: showAmounts
                ? _buildPaymentSummaryList(summaryRows, isDark)
                : _detailPlaceholder('Blind cash tray is enabled', isDark),
          ),
          if (showAmounts) ...[
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: _buildLabeledAmountBox(
                      'credit_note_amount', creditNote, isDark),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildLabeledAmountBox(
                      'customer_account', customerAccount, isDark),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _buildLabeledAmountBox('total', total, isDark,
                boxHeight: 48, fontSize: 18),
          ],
        ],
      ),
    );
  }
  /// Returns inline payment rows for a given money count by filtering the global cache.
  List<Map<String, dynamic>> _getInlinePaymentRows(String moneyCountId) {
    final result = <Map<String, dynamic>>[];
    for (final raw in moneyCountLists) {
      final line = Map<dynamic, dynamic>.from(raw as Map);
      final lineId =
          (line['moneyCountId'] ?? line['money_count_id'])?.toString() ?? '';
      if (lineId != moneyCountId) continue;
      final amount = _theoreticalAmountFromLine(line);
      final typeId = _paymentTypeIdFromLine(line);
      final pt = _paymentTypeForMoneyCountLine(typeId);
      final name = _paymentTypeLabel(pt, typeId);
      result.add({'Name': name, 'Amount': amount});
    }
    return result;
  }
  Future<void> _printXReport() async {
    if (selectedMoneyCount == null) {
      showError("please select a money count!", context);
      return;
    }
    if (isPrintingXReport) return;
    setState(() => isPrintingXReport = true);
    try {
      final pdfResult = await printXReport(
        selectedMoneyCount["moneyCountId"],
        signedBranch?["companyId"] ?? nullId,
        signedBranch?["branchId"] ?? nullId,
      );
      if (!mounted) return;
      if (pdfResult != null) {
        await printInvoiceReceipt(pdfResult, context);
      }
    } catch (e) {
      if (mounted) showError(e.toString(), context);
    } finally {
      if (mounted) setState(() => isPrintingXReport = false);
    }
  }

  Future<void> _printZReport() async {
    if (selectedMoneyCount == null) {
      showError("please select a money count!", context);
      return;
    }
    if (isPrintingZReport) return;
    setState(() => isPrintingZReport = true);
    try {
      final pdfResult = await printZReport(
        selectedMoneyCount["moneyCountId"],
        signedBranch?["companyId"] ?? nullId,
        signedBranch?["branchId"] ?? nullId,
      );
      if (!mounted) return;
      if (pdfResult != null) {
        await printInvoiceReceipt(pdfResult, context);
      }
    } catch (e) {
      if (mounted) showError(e.toString(), context);
    } finally {
      if (mounted) setState(() => isPrintingZReport = false);
    }
  }

  Future<void> _printSalesReport() async {
    if (selectedMoneyCount == null) {
      showError("please select a money count!", context);
      return;
    }
    if (isPrintingSalesReport) return;
    setState(() => isPrintingSalesReport = true);
    try {
      final pdfResult = await printSalesReport(
        selectedMoneyCount["moneyCountId"],
        signedBranch?["companyId"] ?? nullId,
        signedBranch?["branchId"] ?? nullId,
      );
      if (!mounted) return;
      if (pdfResult != null) {
        await printInvoiceReceipt(pdfResult, context);
      }
    } catch (e) {
      if (mounted) showError(e.toString(), context);
    } finally {
      if (mounted) setState(() => isPrintingSalesReport = false);
    }
  }

  String _cashTrayPaymentTypeIdStr(dynamic v) => v?.toString() ?? '';

  double _theoreticalAmountFromLine(Map<dynamic, dynamic> line) {
    final v = line['theoreticalAmount'] ?? line['theoretical_amount'];
    if (v is num) return v.toDouble();
    return double.tryParse(v?.toString() ?? '0') ?? 0.0;
  }

  String _paymentTypeIdFromLine(Map<dynamic, dynamic> line) {
    return _cashTrayPaymentTypeIdStr(
      line['paymentsTypeId'] ??
          line['payments_type_id'] ??
          line['paymentTypeId'] ??
          line['payment_type_id'],
    );
  }

  Map<String, dynamic> _paymentTypeForMoneyCountLine(String typeId) {
    if (typeId.isEmpty) return {};
    for (final e in paymentTypes) {
      final pt = Map<String, dynamic>.from(e as Map);
      final ids = [
        _cashTrayPaymentTypeIdStr(pt['payments_type_id']),
        _cashTrayPaymentTypeIdStr(pt['paymentTypeId']),
        _cashTrayPaymentTypeIdStr(pt['payment_type_id']),
      ];
      if (ids.contains(typeId)) return pt;
    }
    return {};
  }

  String _paymentTypeLabel(Map<String, dynamic> pt, String fallbackTypeId) {
    if (pt.isEmpty) {
      return fallbackTypeId.isEmpty ? 'Unknown' : 'Payment #$fallbackTypeId';
    }
    final n = pt['payments_type_name'] ??
        pt['name'] ??
        pt['paymentTypeName'] ??
        pt['payment_type_name'];
    final s = n?.toString();
    if (s != null && s.isNotEmpty) return s;
    return fallbackTypeId.isEmpty ? 'Unknown' : 'Payment #$fallbackTypeId';
  }

  /// One row per money-count line for the selected day (includes zero amounts).
  void showOpenDayDialog() {
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext dialogContext) {
        final isMobile = getWidth(context) < 600;

        return AlertDialog(
          scrollable: true,
          shape: RoundedRectangleBorder(borderRadius: roundedRadiusBy15),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              LocaleText(
                'Press Enter the amount',
                style: textNormalBlackStyle.copyWith(
                    color: kTextColor,
                    fontWeight: FontWeight.w800,
                    fontSize: isMobile ? 16 : 18),
              ),
            ],
          ),
          content: StatefulBuilder(builder: (context, setModalState) {
            txtOpenDay.text = getLocalAdministrationByName(
                    startingDayAmountKey)?["administrationValue"] ??
                    "0";
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: isMobile
                      ? getWidth(context) * 0.7
                      : getWidth(context) / 3,
                  child: ReusableInput(
                    controller: txtOpenDay,
                    labelText: "Amount",
                  ),
                ),
              ],
            );
          }),
          actions: <Widget>[
            Padding(
              padding: EdgeInsets.only(
                left: 16.0,
                right: 16.0,
                bottom: 16.0,
                top: 8.0,
              ),
              child: isMobile
                  ? Column(
                      children: [
                        // Mobile: Stack buttons vertically
                        StatefulBuilder(
                          builder: (context, setOpenDayState) {
                            return SizedBox(
                              width: double.infinity,
                              child: CustomButton(
                                padding: 12,
                                widget: isOpeningDay
                                    ? Center(
                                        child: CupertinoActivityIndicator(
                                          color: kWhiteColor,
                                        ),
                                      )
                                    : LocaleText(
                                        "Start Day",
                                        style: textNormalWhiteStyle,
                                      ),
                                onTap: () async {
                                  if (isOpeningDay) return;

                                  if (txtOpenDay.text.isEmpty) {
                                    showErrorSnackBar(
                                        context, "Please enter a value");
                                    return;
                                  } else {
                                    setOpenDayState(() {
                                      isOpeningDay = true;
                                    });

                                    try {
                                      Map body = await ref
                                          .read(moneyCountsProvider.notifier)
                                          .openDay(txtOpenDay.text);

                                      setOpenDayState(() {
                                        isOpeningDay = false;
                                      });

                                      if (body["isSuccessful"]) {
                                        isDayOpen = true;
                                        showAlert(context, "Successful");
                                        refreshMoneyCountData();
                                        txtOpenDay.clear();
                                      } else {
                                        showError(body["message"], context);
                                        txtOpenDay.clear();
                                      }
                                      Navigator.pop(context);
                                    } catch (e) {
                                      setOpenDayState(() {
                                        isOpeningDay = false;
                                      });
                                      showError(
                                          "Error opening day: ${e.toString()}",
                                          context);
                                    }
                                  }
                                },
                              ),
                            );
                          },
                        ),
                        SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: CustomButton(
                            padding: 12,
                            color: kGreyColor.withValues(alpha: 0.6),
                            widget: LocaleText(
                              'Cancel',
                              style: textNormalWhiteStyle,
                            ),
                            onTap: () async {
                              Navigator.pop(context);
                            },
                          ),
                        ),
                      ],
                    )
                  : Row(
                      // Desktop: Keep horizontal layout
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        StatefulBuilder(
                          builder: (context, setOpenDayState) {
                            return SizedBox(
                              width: getWidth(context) / 6,
                              child: CustomButton(
                                padding: 10,
                                widget: isOpeningDay
                                    ? Center(
                                        child: CupertinoActivityIndicator(
                                          color: kWhiteColor,
                                        ),
                                      )
                                    : LocaleText(
                                        "Start Day",
                                        style: textNormalWhiteStyle,
                                      ),
                                onTap: () async {
                                  if (isOpeningDay) return;

                                  if (txtOpenDay.text.isEmpty) {
                                    showErrorSnackBar(
                                        context, "Please enter a value");
                                    return;
                                  } else {
                                    setOpenDayState(() {
                                      isOpeningDay = true;
                                    });

                                    try {
                                      Map body = await ref
                                          .read(moneyCountsProvider.notifier)
                                          .openDay(txtOpenDay.text);

                                      setOpenDayState(() {
                                        isOpeningDay = false;
                                      });

                                      if (body["isSuccessful"]) {
                                        isDayOpen = true;
                                        showAlert(context, "Successful");
                                        refreshMoneyCountData();
                                        txtOpenDay.clear();
                                      } else {
                                        showError(body["message"], context);
                                        txtOpenDay.clear();
                                      }
                                      Navigator.pop(context);
                                    } catch (e) {
                                      setOpenDayState(() {
                                        isOpeningDay = false;
                                      });
                                      showError(
                                          "Error opening day: ${e.toString()}",
                                          context);
                                    }
                                  }
                                },
                              ),
                            );
                          },
                        ),
                        SizedBox(width: 16),
                        SizedBox(
                          width: getWidth(context) / 6,
                          child: CustomButton(
                            padding: 10,
                            color: kGreyColor.withValues(alpha: 0.6),
                            widget: LocaleText(
                              'Cancel',
                              style: textNormalWhiteStyle,
                            ),
                            onTap: () async {
                              Navigator.pop(context);
                            },
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        );
      },
    );
  }

  int? _selectedRow;
  int? paymentSelectedRow;
  int? _selectedColumn;
  int? paymentSelectedColumn;

  TextEditingController _controller = TextEditingController();
  TextEditingController txtPhysicalAmount = TextEditingController();
  TextEditingController txtInLineReason = TextEditingController();
  TextEditingController txtPaymentCountingReason = TextEditingController();
  var closeDayGlobalKey = GlobalKey();
  var paymentCountingGlobalKey = GlobalKey();
  var totalGlobalKey = GlobalKey();

  double physicalMoneyCounting = 0;

  bool isPrintingXReport = false;
  bool isPrintingZReport = false;
  bool isPrintingSalesReport = false;
  bool isOpeningDay = false;
  bool isClosingDay = false;
  bool _refreshMoneyCountDataBusy = false;

  void _onCellTap(int row, int column, int count) {
    final setCloseDayState = closeDayGlobalKey.currentState!.setState;
    // Commit current row to provider before switching, so the previous quantity is not lost
    if (_selectedRow != null && _selectedRow != row) {
      final countVal = (double.tryParse(_controller.text) ?? 0).round().clamp(0, 999999);
      ref.read(cashTrayProvider.notifier).updateRow(_selectedRow!, countVal);
      rows = ref.read(cashTrayProvider).currencyRow;
      physicalMoneyCounting = calculateTotal();
      totalGlobalKey.currentState?.setState(() {});
    }
    setCloseDayState(() {
      _selectedRow = row;
      _selectedColumn = column;
      _controller.text = count.toString();
      _controller.selection = TextSelection.collapsed(offset: _controller.text.length);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _countFocusNode.requestFocus();
    });
  }

  String _formatPaymentAmount(dynamic value) {
    if (value == null) return '0.00';
    if (value is num) return value.toDouble().toStringAsFixed(2);
    final n = double.tryParse(value.toString());
    return n != null ? n.toStringAsFixed(2) : '0.00';
  }

  void onPaymentCellTap(int row, int column, String value) {
    final setPaymentState = paymentCountingGlobalKey.currentState!.setState;
    // Commit current cell to paymentRows before switching so the previous value is not lost
    if (paymentSelectedRow != null &&
        paymentSelectedRow! < paymentRows.length) {
      if (paymentSelectedColumn == 2) {
        paymentRows[paymentSelectedRow!]["physical_amount"] =
            txtPhysicalAmount.text.trim().isEmpty
                ? 0.0
                : (double.tryParse(txtPhysicalAmount.text) ?? 0.0);
      } else if (paymentSelectedColumn == 4) {
        paymentRows[paymentSelectedRow!]["reason"] = txtInLineReason.text;
      }
    }
    setPaymentState(() {
      paymentSelectedRow = row;
      paymentSelectedColumn = column;
      if (column == 2) {
        txtPhysicalAmount.text = value;
        txtPhysicalAmount.selection =
            TextSelection.collapsed(offset: txtPhysicalAmount.text.length);
      } else {
        txtInLineReason.text = value;
        txtInLineReason.selection =
            TextSelection.collapsed(offset: txtInLineReason.text.length);
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (column == 2) {
        _paymentAmountFocusNode.requestFocus();
      } else {
        _paymentReasonFocusNode.requestFocus();
      }
    });
  }

  double calculateTotal() {
    double total = 0;
    for (var row in rows) {
      total += (row["total"] as num?)?.toDouble() ?? 0.0;
    }
    final rounded = total;
    txtPhysicalAmount.text = rounded.toStringAsFixed(2);
    return rounded;
  }

  void showMoneyCountingForm() {
    physicalMoneyCounting = calculateTotal();
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: roundedRadiusBy15),
          content: StatefulBuilder(
              key: closeDayGlobalKey,
              builder: (context, setCloseDayState) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    SingleChildScrollView(
                      child: DataTable(
                        showCheckboxColumn: false,
                        columns: [
                          DataColumn(label: LocaleText('Image')),
                          DataColumn(label: LocaleText('amount')),
                          DataColumn(label: LocaleText('Count')),
                          DataColumn(label: LocaleText('Total')),
                        ],
                        rows: List<DataRow>.generate(
                          rows.length,
                          (rowIndex) {
                            bool isSelected = false;
                            final count = (rows[rowIndex]["count"] as num?)?.toInt() ?? 0;
                            final rowValue = (rows[rowIndex]["actual_value"] as num?)?.toDouble() ?? 0.0;
                            final total = rowValue * count;
                            return DataRow(
                              selected: isSelected,
                              onSelectChanged: (e) {
                                if (e == true) {
                                  _onCellTap(rowIndex, 2, count);
                                }
                              },
                              cells: List<DataCell>.generate(
                                4,
                                (columnIndex) {
                                  isSelected = _selectedRow == rowIndex &&
                                      _selectedColumn == columnIndex;
                                  final currency = rowIndex < posCurrencyTypes.length
                                      ? posCurrencyTypes[rowIndex]
                                      : null;
                                  final hasImg = currency != null && currency["image"] != null;
                                  return DataCell(
                                    columnIndex == 0
                                        ? InkWell(
                                            onTap: () => _onCellTap(rowIndex, 2, count),
                                            child: Container(
                                              width: 100,
                                              child: Row(
                                                children: [
                                                  if (hasImg)
                                                    ClipRRect(
                                                      borderRadius:
                                                          const BorderRadius.vertical(
                                                              top: Radius.circular(10)),
                                                      child: Image(
                                                        image: MemoryImage(
                                                            base64Decode(currency!["image"])),
                                                      ),
                                                    )
                                                  else
                                                    Icon(Icons.money, color: kGreyColor.withValues(alpha: 0.6), size: 32),
                                                ],
                                              ),
                                            ),
                                          )
                                        : isSelected && columnIndex == 2
                                            ? TextField(
                                                controller: _controller,
                                                focusNode: _countFocusNode,
                                                keyboardType: TextInputType.number,
                                                onChanged: (_) {
                                                  if (_selectedRow == null) return;
                                                  final c = (double.tryParse(_controller.text) ?? 0).round().clamp(0, 999999);
                                                  ref.read(cashTrayProvider.notifier).updateRow(_selectedRow!, c);
                                                  rows = ref.read(cashTrayProvider).currencyRow;
                                                  physicalMoneyCounting = calculateTotal();
                                                  totalGlobalKey.currentState?.setState(() {});
                                                  closeDayGlobalKey.currentState?.setState(() {});
                                                },
                                              )
                                            : columnIndex == 2
                                                ? InkWell(
                                                    onTap: () {
                                                      _onCellTap(
                                                          rowIndex, 2, count);
                                                    },
                                                    child: Container(
                                                      padding:
                                                          EdgeInsets.all(kPaddingSmall),
                                                      child: Text(count.toString()),
                                                    ),
                                                  )
                                                : columnIndex == 3
                                                    ? InkWell(
                                                        onTap: () => _onCellTap(rowIndex, 2, count),
                                                        child: Container(
                                                          padding: EdgeInsets.all(kPaddingSmall),
                                                          child: Text(
                                                              total.toStringAsFixed(2)),
                                                        ),
                                                      )
                                                    : InkWell(
                                                        onTap: () => _onCellTap(rowIndex, 2, count),
                                                        child: Container(
                                                          padding: EdgeInsets.all(kPaddingSmall),
                                                          child: Text(
                                                            (posCurrencyTypes[
                                                                        rowIndex][
                                                                    "shortname"] ??
                                                                posCurrencyTypes[
                                                                        rowIndex][
                                                                    "code"] ??
                                                                "")
                                                                .toString()),
                                                        ),
                                                      ),
                                  );
                                },
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    sizedBoxWidth(10),
                    Container(
                        width: 200,
                        height: 300,
                        child: NumberKeyboardWithButton(
                          margin: 0,
                          textEditingController: _controller,
                          onChanged: () {
                            if (_selectedRow == null) return;
                            // Parse count safely (keyboard may give "" or "12." etc.)
                            final count = (double.tryParse(_controller.text) ?? 0).round().clamp(0, 999999);
                            ref.read(cashTrayProvider.notifier).updateRow(_selectedRow!, count);
                            rows = ref.read(cashTrayProvider).currencyRow;
                            physicalMoneyCounting = calculateTotal();
                            totalGlobalKey.currentState!.setState(() {});
                            closeDayGlobalKey.currentState!.setState(() {});
                          },
                        ))
                  ],
                );
              }),
          actions: <Widget>[
            Padding(
              padding: EdgeInsets.only(left: 10.0, right: 10, bottom: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  StatefulBuilder(
                      key: totalGlobalKey,
                      builder: (context, setTotalButtonState) {
                        return SizedBox(
                          width: !(getWidth(context) < 600)
                              ? getWidth(context) / 6
                              : getWidth(context) / 3,
                          child: CustomButton(
                            padding: 10,
                            widget: Text(
                              physicalMoneyCounting.toStringAsFixed(2),
                              style: textNormalWhiteStyle,
                            ),
                            onTap: () async {
                              if (txtOpenDay.text.isEmpty) {
                                showErrorSnackBar(
                                    context, "Please enter a value");
                                return;
                              } else {}
                            },
                          ),
                        );
                      }),
                  sizedBoxWidth(10),
                  SizedBox(
                    width: !(getWidth(context) < 600)
                        ? getWidth(context) / 6
                        : getWidth(context) / 3,
                    child: CustomButton(
                      padding: 10,
                      widget: LocaleText(
                        "Ok",
                        style: textNormalWhiteStyle,
                      ),
                      onTap: () async {
                        if (getLocalAdministrationByName(
                                    paymentsCountingEndDayKey)?[
                                "administrationValue"] ==
                            "true") {
                          _ensurePaymentRowsAndShowForm();
                        } else {
                          setState(() {
                            isClosingDay = true;
                          });

                          try {
                            showLoadingProgress(context);
                            final dynamic result = await ref
                                .read(moneyCountsProvider.notifier)
                                .closeDay();

                            setState(() {
                              isClosingDay = false;
                            });

                            Navigator.pop(context); // Close loading

                            if (result is Map) {
                              final bool ok = result['isSuccessful'] == true;
                              final String msg = (result['message'] ?? '').toString();
                              if (ok) {
                                isDayOpen = false;
                                showAlert(context, msg.isEmpty ? 'Day closed successfully' : msg);
                                selectedMoneyCount = null;
                                Navigator.pop(context); // Close dialog
                                refreshMoneyCountData();
                              } else {
                                showError(msg.isEmpty ? 'Close day failed' : msg, context);
                                Navigator.pop(context); // Close dialog
                              }
                            } else if (result is int) {
                              if (result == 200) {
                                isDayOpen = false;
                                showAlert(context, "Day closed successfully");
                                selectedMoneyCount = null;
                                Navigator.pop(context); // Close dialog
                                refreshMoneyCountData();
                              } else {
                                showError("Error closing day $result", context);
                                Navigator.pop(context); // Close dialog
                              }
                            } else {
                              showError("Unexpected response from close day", context);
                              Navigator.pop(context); // Close dialog
                            }
                          } catch (e) {
                            setState(() {
                              isClosingDay = false;
                            });
                            Navigator.pop(context); // Close loading
                            showError(
                                "Error closing day: ${e.toString()}", context);
                          }
                        }
                      },
                    ),
                  ),
                  sizedBoxWidth10,
                  SizedBox(
                    width: !(getWidth(context) < 600)
                        ? getWidth(context) / 6
                        : getWidth(context) / 3,
                    child: CustomButton(
                      padding: 10,
                      color: kRedColor,
                      widget: LocaleText(
                        'Cancel',
                        style: textNormalWhiteStyle,
                      ),
                      onTap: () async {
                        Navigator.pop(context);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  void showPaymentsCountingForm() {
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: roundedRadiusBy15),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  LocaleText(
                    'Enter money to close day',
                    style: textNormalBlackStyle.copyWith(
                        color: kTextColor,
                        fontWeight: FontWeight.w800,
                        fontSize: 18),
                  ),
                  Text("  "),
                  Text(Utils.formatDate(DateTime.now()))
                ],
              ),
            ],
          ),
          content: StatefulBuilder(
              key: paymentCountingGlobalKey,
              builder: (context, setPaymentState) {
                if (paymentRows.isEmpty) {
                  return Padding(
                    padding: EdgeInsets.symmetric(vertical: 24.0),
                    child: Center(
                      child: Text(
                        'No payment types configured for end of day.',
                        style: TextStyle(color: kGreyColor.withValues(alpha: 0.6), fontSize: 14),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        SingleChildScrollView(
                          child: DataTable(
                            showCheckboxColumn: false,
                            columns: [
                              DataColumn(label: LocaleText('Currency Name')),
                              DataColumn(label: LocaleText('Started amount')),
                              DataColumn(label: LocaleText('Physical amount')),
                              DataColumn(
                                  label: LocaleText('Theoretical amount')),
                              DataColumn(label: LocaleText('Reason')),
                            ],
                            rows: List<DataRow>.generate(
                              paymentRows.length,
                              (rowIndex) {
                                bool isSelected = false;
                                return DataRow(
                                  selected: isSelected,
                                  onSelectChanged: (e) {
                                    // setCloseDayState((){});
                                  },
                                  cells: List<DataCell>.generate(
                                    5,
                                    (columnIndex) {
                                      isSelected = paymentSelectedRow ==
                                              rowIndex &&
                                          paymentSelectedColumn == columnIndex;
                                      return DataCell(
                                        columnIndex == 0
                                            ? InkWell(
                                                onTap: () => onPaymentCellTap(
                                                    rowIndex,
                                                    2,
                                                    _formatPaymentAmount(
                                                        paymentRows[rowIndex]["physical_amount"])),
                                                child: Container(
                                                  padding: EdgeInsets.all(kPaddingSmall),
                                                  child: Text(
                                                      paymentRows[rowIndex]
                                                              ["currency_name"]
                                                          .toString()),
                                                ),
                                              )
                                            : isSelected && columnIndex == 2
                                                ? TextField(
                                                    controller:
                                                        txtPhysicalAmount,
                                                    focusNode: _paymentAmountFocusNode,
                                                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                                    onChanged: (value) {
                                                      setPaymentState(() {
                                                        paymentRows[rowIndex][
                                                                "physical_amount"] =
                                                            value.trim().isEmpty
                                                                ? 0.0
                                                                : (double.tryParse(value) ?? 0.0);
                                                      });
                                                    },
                                                  )
                                                : columnIndex == 2
                                                    ? InkWell(
                                                        onTap: () {
                                                          onPaymentCellTap(
                                                              rowIndex,
                                                              2,
                                                              paymentRows[rowIndex]
                                                                      [
                                                                      "physical_amount"]
                                                                  .toString());
                                                        },
                                                        child: Container(
                                                          padding:
                                                              EdgeInsets.all(kPaddingSmall),
                                                          child: Text(_formatPaymentAmount(
                                                                  paymentRows[rowIndex]["physical_amount"])),
                                                        ),
                                                      )
                                                    : isSelected &&
                                                            columnIndex == 4
                                                        ? TextField(
                                                            controller:
                                                                txtInLineReason,
                                                            focusNode: _paymentReasonFocusNode,
                                                            onChanged: (value) {
                                                              setPaymentState(
                                                                  () {
                                                                paymentRows[
                                                                        rowIndex][
                                                                    "reason"] = value;
                                                              });
                                                            },
                                                          )
                                                        : columnIndex == 4
                                                            ? InkWell(
                                                                onTap: () {
                                                                  onPaymentCellTap(
                                                                      rowIndex,
                                                                      4,
                                                                      paymentRows[rowIndex]
                                                                              [
                                                                              "reason"]
                                                                          .toString());
                                                                },
                                                                child:
                                                                    Container(
                                                                  padding:
                                                                      EdgeInsets
                                                                          .all(
                                                                              8.0),
                                                                  child: Text(paymentRows[
                                                                              rowIndex]
                                                                          [
                                                                          "reason"]
                                                                      .toString()),
                                                                ),
                                                              )
                                                            : columnIndex == 3
                                                                ? InkWell(
                                                                    onTap: () => onPaymentCellTap(
                                                                        rowIndex,
                                                                        2,
                                                                        _formatPaymentAmount(
                                                                            paymentRows[rowIndex]["physical_amount"])),
                                                                    child: Container(
                                                                      padding: EdgeInsets.all(kPaddingSmall),
                                                                      child: Text(_formatPaymentAmount(
                                                                              paymentRows[rowIndex]["theoretical_amount"])),
                                                                    ),
                                                                  )
                                                                : InkWell(
                                                                    onTap: () => onPaymentCellTap(
                                                                        rowIndex,
                                                                        2,
                                                                        _formatPaymentAmount(
                                                                            paymentRows[rowIndex]["physical_amount"])),
                                                                    child: Container(
                                                                      padding: EdgeInsets.all(kPaddingSmall),
                                                                      child: Text(_formatPaymentAmount(
                                                                              paymentRows[rowIndex]["started_amount"])),
                                                                    ),
                                                                  ),
                                      );
                                    },
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              }),
          actions: <Widget>[
            Padding(
              padding: EdgeInsets.only(left: 10.0, right: 10, bottom: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: !(getWidth(context) < 600)
                        ? getWidth(context) / 6
                        : getWidth(context) / 3,
                    child: CustomButton(
                      padding: 10,
                      widget: LocaleText(
                        "Ok",
                        style: textNormalWhiteStyle,
                      ),
                      onTap: () async {
                        setState(() {
                          isClosingDay = true;
                        });

                        try {
                          showLoadingProgress(context);
                          final dynamic result = await ref
                              .read(moneyCountsProvider.notifier)
                              .closeDay();

                          setState(() {
                            isClosingDay = false;
                          });

                          Navigator.pop(context); // Close loading

                          if (result is Map) {
                            final bool ok = result['isSuccessful'] == true;
                            final String msg =
                                (result['message'] ?? '').toString();
                            if (ok) {
                              final List data = (result['data'] as List?) ?? [];
                              if (data.isNotEmpty) {
                                final Map<String, dynamic> newMoneyCount =
                                    Map<String, dynamic>.from(data.first);
                                try {
                                  final String id =
                                      newMoneyCount['moneyCountId']
                                              ?.toString() ??
                                          '';
                                  final int idxGlobal = moneyCounts.indexWhere(
                                      (e) =>
                                          (e['moneyCountId']?.toString() ??
                                              '') ==
                                          id);
                                  if (idxGlobal >= 0) {
                                    moneyCounts[idxGlobal] = newMoneyCount;
                                  } else {
                                    moneyCounts.add(newMoneyCount);
                                  }
                                  final int idxLocal =
                                      posMoneyCounts.indexWhere((e) =>
                                          (e['moneyCountId']?.toString() ??
                                              '') ==
                                          id);
                                  if (idxLocal >= 0) {
                                    posMoneyCounts[idxLocal] = newMoneyCount;
                                  } else {
                                    posMoneyCounts.add(newMoneyCount);
                                  }
                                  try {
                                    _sortMoneyCountsOpenFirst(posMoneyCounts);
                                    _applyOpenDayDefaultSelection();
                                  } catch (_) {}
                                } catch (_) {}
                              }
                              isDayOpen = false;
                              selectedMoneyCount = null;
                              showAlert(
                                  context,
                                  msg.isEmpty
                                      ? 'Day closed successfully'
                                      : msg);
                              Navigator.pop(context); // Close payment dialog
                              Navigator.pop(
                                  context); // Close counting dialog if exists
                              if (mounted) setState(() {});
                            } else {
                              showError(msg.isEmpty ? 'Close day failed' : msg,
                                  context);
                              Navigator.pop(context); // Close payment dialog
                              Navigator.pop(
                                  context); // Close counting dialog if exists
                            }
                          } else if (result is int) {
                            if (result == 200) {
                              isDayOpen = false;
                              showAlert(context, "Day closed successfully");
                              Navigator.pop(context); // Close payment dialog
                              Navigator.pop(
                                  context); // Close counting dialog if exists
                              selectedMoneyCount = null;
                              await refreshMoneyCountData();
                            } else {
                              Navigator.pop(context); // Close payment dialog
                              Navigator.pop(
                                  context); // Close counting dialog if exists
                              showError("Error closing day $result", context);
                            }
                          } else {
                            showError(
                                "Unexpected response from close day", context);
                            Navigator.pop(context); // Close payment dialog
                            Navigator.pop(
                                context); // Close counting dialog if exists
                          }
                        } catch (e) {
                          setState(() {
                            isClosingDay = false;
                          });
                          Navigator.pop(context); // Close loading
                          showError(
                              "Error closing day: ${e.toString()}", context);
                        }
                      },
                    ),
                  ),
                  sizedBoxWidth10,
                  SizedBox(
                    width: !(getWidth(context) < 600)
                        ? getWidth(context) / 6
                        : getWidth(context) / 3,
                    child: CustomButton(
                      padding: 10,
                      color: kRedColor,
                      widget: LocaleText(
                        'Cancel',
                        style: textNormalWhiteStyle,
                      ),
                      onTap: () async {
                        Navigator.pop(context);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  // ignore: unused_element — kept as dead code reference; remove when confirmed safe
  void _unusedOldDialog() {
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          scrollable: true,
          shape: RoundedRectangleBorder(borderRadius: roundedRadiusBy15),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  LocaleText(
                    'Enter money to close day',
                    style: textNormalBlackStyle.copyWith(
                        color: kTextColor,
                        fontWeight: FontWeight.w800,
                        fontSize: 18),
                  ),
                  Text("  "),
                  Text(Utils.formatDate(DateTime.now()))
                ],
              ),
            ],
          ),
          content: StatefulBuilder(builder: (context, setModalState) {
            var closeDayDataSource =
                CloseDayDataSource(moneyCounts: [], context: context);
            return Column(
              children: [
                sizedBoxHeight(8),
                SizedBox(
                  height: 400,
                  width: 500,
                  child: SfDataGridTheme(
                    data: SfDataGridThemeData(
                      headerColor: kBlackColor,
                      sortIconColor: kWhiteColor,
                    ),
                    child: SfDataGrid(
                      showColumnHeaderIconOnHover: true,
                      verticalScrollController: closeDayScrollController,
                      controller: closeDayDataGridController,
                      highlightRowOnHover: true,
                      allowEditing: true,
                      allowColumnsResizing: true,
                      headerGridLinesVisibility: GridLinesVisibility.vertical,
                      allowSorting: true,
                      showSortNumbers: true,
                      selectionMode: SelectionMode.single,
                      editingGestureType: EditingGestureType.tap,
                      navigationMode: GridNavigationMode.cell,
                      source: closeDayDataSource,
                      onCellTap: (CellDetail) {
                        if (CellDetail.rowColumnIndex.rowIndex > 0) {
                          // Handle cell tap for close day data grid
                          // Could add selection logic here if needed
                        }
                      },
                      columns: <GridColumn>[
                        GridColumn(
                            label: LocaleText(
                              'Currency Name',
                              style:
                                  TextStyle(fontSize: textSmallStyle.fontSize, color: kWhiteColor),
                            ),
                            columnName: 'currencyName'),
                        GridColumn(
                          label: LocaleText(
                            'Started amount',
                            style: TextStyle(fontSize: textSmallStyle.fontSize, color: kWhiteColor),
                          ),
                          columnName: 'startedAmount',
                        ),
                        GridColumn(
                          label: LocaleText(
                            'Physical amount',
                            style: TextStyle(fontSize: textSmallStyle.fontSize, color: kWhiteColor),
                          ),
                          columnName: 'physicalAmount',
                        ),
                        GridColumn(
                          label: LocaleText(
                            'Theoretical amount',
                            style: TextStyle(fontSize: textSmallStyle.fontSize, color: kWhiteColor),
                          ),
                          columnName: 'theoreticalAmount',
                        ),
                        GridColumn(
                          label: LocaleText(
                            'Reason',
                            style: TextStyle(fontSize: textSmallStyle.fontSize, color: kWhiteColor),
                          ),
                          columnName: 'reason',
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }),
          actions: <Widget>[
            Padding(
              padding: EdgeInsets.only(
                left: 10.0,
                right: 10,
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: getWidth(context) / 3,
                        child: ReusableInput(
                          controller: txtReasonPerAllDay,
                          labelText: "Reason",
                        ),
                      ),
                    ],
                  ),
                  sizedBoxHeight(10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: !(getWidth(context) < 600)
                            ? getWidth(context) / 6
                            : getWidth(context) / 3,
                        child: CustomButton(
                          padding: 10,
                          widget: LocaleText(
                            'Ok',
                            style: textNormalWhiteStyle,
                          ),
                          onTap: () async {
                            if (txtReasonPerAllDay.text.isEmpty) {
                              showErrorSnackBar(
                                  context, "Please enter your Reason");
                              return;
                            }
                          },
                        ),
                      ),
                      sizedBoxWidth10,
                      SizedBox(
                        width: !(getWidth(context) < 600)
                            ? getWidth(context) / 6
                            : getWidth(context) / 3,
                        child: CustomButton(
                          padding: 10,
                          widget: LocaleText(
                            'Cancel',
                            style: textNormalWhiteStyle,
                          ),
                          onTap: () async {
                            Navigator.pop(context);
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

