import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import '../../global/global_vars.dart';
import '../../models/dashboard/today_takings_model.dart';
import '../../models/dashboard/sales_graph_model.dart';
import '../../models/dashboard/stats_model.dart';
import '../../models/dashboard/pie_chart_model.dart';
import '../../repositories/dashboard stats/dashboard_stats_repository.dart';
import 'widgets/today_takings_card.dart';
import 'widgets/sales_graph_card.dart';
import 'widgets/stats_card.dart';
import 'widgets/sale_stats_pie_chart.dart';
import 'widgets/inventory_stats_pie_chart.dart';
import 'widgets/date_filter_widget.dart';
import 'package:resturantpos/constants.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final DashboardStatsRepository _repository = DashboardStatsRepository();
  bool _isLoading = true;
  bool _isRefreshing = false;

  TodayTakingsModel? _todayTakings;
  List<SalesGraphDataPoint> _salesGraphData = [];
  StatsModel? _stats;
  List<PieChartSegment> _saleStatsPieChart = [];
  List<PieChartSegment> _inventoryStatsPieChart = [];

  DateFilterOption _selectedDateFilter = DateFilterOption.today;
  DateTime? _customStartDate;
  DateTime? _customEndDate;
  String _selectedRank = 'Rank D';

  // Helper to get period string from date filter
  String _getPeriodString() {
    switch (_selectedDateFilter) {
      case DateFilterOption.today:
        return 'Today';
      case DateFilterOption.yesterday:
        return 'Yesterday';
      case DateFilterOption.last7Days:
        return 'Last 7 Days';
      case DateFilterOption.last10Days:
        return 'Last 10 Days';
      case DateFilterOption.last30Days:
        return 'Last 30 Days';
      case DateFilterOption.thisMonth:
        return 'This Month';
      case DateFilterOption.lastMonth:
        return 'Last Month';
      case DateFilterOption.custom:
        if (_customStartDate != null && _customEndDate != null) {
          return '${_formatDate(_customStartDate!)} - ${_formatDate(_customEndDate!)}';
        }
        return 'Custom Range';
    }
  }

  // Helper to get period title for takings card
  String _getPeriodTitle() {
    switch (_selectedDateFilter) {
      case DateFilterOption.today:
        return "Today's Takings";
      case DateFilterOption.yesterday:
        return "Yesterday's Takings";
      case DateFilterOption.last7Days:
        return "Last 7 Days Takings";
      case DateFilterOption.last10Days:
        return "Last 10 Days Takings";
      case DateFilterOption.last30Days:
        return "Last 30 Days Takings";
      case DateFilterOption.thisMonth:
        return "This Month's Takings";
      case DateFilterOption.lastMonth:
        return "Last Month's Takings";
      case DateFilterOption.custom:
        if (_customStartDate != null && _customEndDate != null) {
          return "Period Takings";
        }
        return "Takings";
    }
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  int _totalSales = 0;
  double _netSale = 0.0;
  int _totalUnits = 0;
  double _totalValue = 0.0;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    if (!_isRefreshing) {
      setState(() {
        _isLoading = true;
      });
    }

    try {
      // Get date range based on selected filter
      DateTime startDate;
      DateTime endDate;

      if (_selectedDateFilter == DateFilterOption.custom &&
          _customStartDate != null &&
          _customEndDate != null) {
        startDate = _customStartDate!;
        endDate = _customEndDate!;
      } else {
        final dateRange = DateFilterWidget.getDateRange(_selectedDateFilter);
        startDate = dateRange['start']!;
        endDate = dateRange['end']!;
      }

      // Execute API calls sequentially to avoid thread-safety issues
      // Each call waits for the previous one to completely finish
      final todayTakings =
          await _repository.getTodayTakingsByDateRange(startDate, endDate);
      await Future.delayed(const Duration(
          milliseconds: 100)); // Small delay to ensure thread release

      final salesGraphData =
          await _repository.getSalesGraphDataByDateRange(startDate, endDate);
      await Future.delayed(const Duration(milliseconds: 100));

      final stats = await _repository.getStatsByDateRange(startDate, endDate);
      await Future.delayed(const Duration(milliseconds: 100));

      final saleStatsPieChart = await _repository
          .getSaleStatsPieChartByDateRange(startDate, endDate, _selectedRank);
      await Future.delayed(const Duration(milliseconds: 100));

      final inventoryStatsPieChart =
          await _repository.getInventoryStatsPieChart(_selectedRank);

      setState(() {
        _todayTakings = todayTakings;
        _salesGraphData = salesGraphData;
        _stats = stats;
        _saleStatsPieChart = saleStatsPieChart;
        _inventoryStatsPieChart = inventoryStatsPieChart;

        // Calculate summary stats
        _totalSales = _saleStatsPieChart.fold<int>(
          0,
          (sum, segment) => sum + segment.value.toInt(),
        );
        _netSale = _saleStatsPieChart.fold<double>(
          0.0,
          (sum, segment) => sum + segment.value,
        );

        _totalUnits = _inventoryStatsPieChart.fold<int>(
          0,
          (sum, segment) => sum + segment.value.toInt(),
        );
        _totalValue = _inventoryStatsPieChart.fold<double>(
          0.0,
          (sum, segment) => sum + segment.value,
        );

        _isLoading = false;
        _isRefreshing = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _isRefreshing = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading dashboard: $e'),
            backgroundColor: kRedColor,
          ),
        );
      }
    }
  }

  Future<void> _refreshData() async {
    setState(() {
      _isRefreshing = true;
    });
    await _loadDashboardData();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = isDarkMode;
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final isTablet = screenWidth >= 600 && screenWidth < 1024;
    final padding = isMobile ? 6.0 : (isTablet ? 8.0 : 10.0);
    final spacing = isMobile ? 6.0 : 8.0;

    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF121212) : const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Row(
          children: [
            Flexible(
              child: Text(
                'Dashboard',
                style: TextStyle(
                  fontSize: isMobile ? 20.0 : 24.0,
                  fontWeight: FontWeight.bold,
                  color: isDark ? kWhiteColor : kBlackColor.withValues(alpha: 0.87),
                ),
              ),
            ),
            if (!isMobile) ...[
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  '» overview & stats',
                  style: TextStyle(
                    fontSize: isMobile ? 12.0 : 14.0,
                    color: isDark ? kWhiteColor.withValues(alpha: 0.70) : kBlackColor.withValues(alpha: 0.54),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ],
        ),
        backgroundColor: isDark ? kGreyColor.withValues(alpha: 0.9) : kWhiteColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: isDark ? kWhiteColor : kBlackColor.withValues(alpha: 0.87),
            size: isMobile ? 24.0 : 28.0,
          ),
          onPressed: () => Navigator.of(context).pop(),
          tooltip: 'Back',
        ),
        leadingWidth: isMobile ? 56.0 : 64.0,
        actions: [
          if (!isMobile)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: kPaddingSmall),
              child: DateFilterWidget(
                selectedOption: _selectedDateFilter,
                customStartDate: _customStartDate,
                customEndDate: _customEndDate,
                isDark: isDark,
                onOptionChanged: (option) {
                  setState(() {
                    _selectedDateFilter = option;
                  });
                  _loadDashboardData();
                },
                onCustomDateSelected: (start, end) {
                  setState(() {
                    _customStartDate = start;
                    _customEndDate = end;
                  });
                  _loadDashboardData();
                },
              ),
            ),
          IconButton(
            icon: Icon(
              Icons.refresh,
              color: isDark ? kWhiteColor : kBlackColor.withValues(alpha: 0.87),
            ),
            onPressed: _isRefreshing ? null : _refreshData,
          ),
        ],
        bottom: isMobile
            ? PreferredSize(
                preferredSize: const Size.fromHeight(60),
                child: Padding(
                  padding: EdgeInsets.all(kPaddingSmall),
                  child: DateFilterWidget(
                    selectedOption: _selectedDateFilter,
                    customStartDate: _customStartDate,
                    customEndDate: _customEndDate,
                    isDark: isDark,
                    onOptionChanged: (option) {
                      setState(() {
                        _selectedDateFilter = option;
                      });
                      _loadDashboardData();
                    },
                    onCustomDateSelected: (start, end) {
                      setState(() {
                        _customStartDate = start;
                        _customEndDate = end;
                      });
                      _loadDashboardData();
                    },
                  ),
                ),
              )
            : null,
      ),
      body: _isLoading
          ? Center(
              child: CupertinoActivityIndicator(
                radius: 20,
                color: isDark ? kWhiteColor : kBlueColor,
              ),
            )
          : RefreshIndicator(
              onRefresh: _refreshData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.all(padding),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    if (isMobile) {
                      // Stack vertically on mobile
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (_todayTakings != null)
                            TodayTakingsCard(
                              takings: _todayTakings!,
                              isDark: isDark,
                              periodTitle: _getPeriodTitle(),
                            ),
                          SizedBox(height: spacing),
                          if (_salesGraphData.isNotEmpty)
                            SalesGraphCard(
                              dataPoints: _salesGraphData,
                              isDark: isDark,
                              selectedPeriod: _getPeriodString(),
                            ),
                          SizedBox(height: spacing),
                          if (_stats != null)
                            StatsCard(
                              stats: _stats!,
                              isDark: isDark,
                            ),
                          SizedBox(height: spacing),
                          if (_saleStatsPieChart.isNotEmpty)
                            SaleStatsPieChart(
                              segments: _saleStatsPieChart,
                              isDark: isDark,
                              selectedPeriod: _getPeriodString(),
                              selectedRank: _selectedRank,
                              totalSales: _totalSales,
                              netSale: _netSale,
                            ),
                          SizedBox(height: spacing),
                          if (_inventoryStatsPieChart.isNotEmpty)
                            InventoryStatsPieChart(
                              segments: _inventoryStatsPieChart,
                              isDark: isDark,
                              selectedRank: _selectedRank,
                              totalUnits: _totalUnits,
                              totalValue: _totalValue,
                            ),
                        ],
                      );
                    } else {
                      // Two column layout for tablet and desktop
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Left Column
                          Expanded(
                            flex: 1,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (_todayTakings != null)
                                  TodayTakingsCard(
                                    takings: _todayTakings!,
                                    isDark: isDark,
                                    periodTitle: _getPeriodTitle(),
                                  ),
                                SizedBox(height: spacing),
                                // Top Rank Items placeholder
                                Container(
                                  padding: EdgeInsets.all(padding * 0.8),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? kGreyColor.withValues(alpha: 0.9)
                                        : kWhiteColor,
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [
                                      BoxShadow(
                                        color: kBlackColor.withValues(alpha: 0.1),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Flexible(
                                            child: Text(
                                              '★ Top Rank Items',
                                              style: TextStyle(
                                                fontSize:
                                                    isTablet ? 13.0 : 14.0,
                                                fontWeight: FontWeight.bold,
                                                color: isDark
                                                    ? kWhiteColor
                                                    : kBlackColor.withValues(alpha: 0.87),
                                              ),
                                            ),
                                          ),
                                          Container(
                                            padding: EdgeInsets.symmetric(
                                                horizontal: kPaddingSmall, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: isDark
                                                  ? kGreyColor.withValues(alpha: 0.8)
                                                  : kGreyColor.withValues(alpha: 0.1),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              _selectedRank,
                                              style: TextStyle(
                                                fontSize: isTablet ? 9.0 : 10.0,
                                                color: isDark
                                                    ? kWhiteColor.withValues(alpha: 0.70)
                                                    : kBlackColor.withValues(alpha: 0.54),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: 6),
                                      Center(
                                        child: Text(
                                          'To be implemented later',
                                          style: TextStyle(
                                            fontSize: isTablet ? 10.0 : 11.0,
                                            color: isDark
                                                ? kWhiteColor.withValues(alpha: 0.60)
                                                : kBlackColor.withValues(alpha: 0.45),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: spacing),
                          // Right Column
                          Expanded(
                            flex: 1,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (_salesGraphData.isNotEmpty)
                                  SalesGraphCard(
                                    dataPoints: _salesGraphData,
                                    isDark: isDark,
                                    selectedPeriod: _getPeriodString(),
                                  ),
                                SizedBox(height: spacing),
                                if (_stats != null)
                                  StatsCard(
                                    stats: _stats!,
                                    isDark: isDark,
                                  ),
                                SizedBox(height: spacing),
                                Row(
                                  children: [
                                    Expanded(
                                      child: SaleStatsPieChart(
                                        segments: _saleStatsPieChart,
                                        isDark: isDark,
                                        selectedPeriod: _getPeriodString(),
                                        selectedRank: _selectedRank,
                                        totalSales: _totalSales,
                                        netSale: _netSale,
                                      ),
                                    ),
                                    SizedBox(width: spacing),
                                    Expanded(
                                      child: InventoryStatsPieChart(
                                        segments: _inventoryStatsPieChart,
                                        isDark: isDark,
                                        selectedRank: _selectedRank,
                                        totalUnits: _totalUnits,
                                        totalValue: _totalValue,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    }
                  },
                ),
              ),
            ),
    );
  }
}
