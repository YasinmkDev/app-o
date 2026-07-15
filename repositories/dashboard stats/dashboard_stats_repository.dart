import 'dart:convert';
import 'package:flutter/material.dart';
import '../../models/category.dart';
import '../../models/dashboard/today_takings_model.dart';
import '../../models/dashboard/sales_graph_model.dart';
import '../../models/dashboard/stats_model.dart';
import '../../models/dashboard/pie_chart_model.dart';
import '../../services/api_services.dart';
import '../../services/dio_services/server_exceptions.dart';
import '../../utils.dart';
import '../../global/global_vars.dart';

class DashboardStatsRepository {
  // Get orders by date range using dynamic filter
  Future<List<dynamic>> getOrdersByDateRange(String start, String end) async{
    const url = '/sale-orders/GetByDateRange';
    try {
      final r = await dio.get(url,
          queryParameters: q({
            'dateFrom': start,
            'dateTo': end,
          }));
      print(r.data);
      print("is the orders by date range");
      return (r.data["isSuccessful"] == true) ? (r.data?["data"] ?? []) : [];
    } catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    }
  }
  Future<List<dynamic>> getOrderDateRangeByDynamicFilter(String start, String end) async {
    print("called orders by date Range $start => $end");
    final url = '/sale-orders/GetByDynamicFilter';
    try {
      final r = await dio.post(
        url,
        queryParameters: q({
          'showLines': true,
          'offSet': 0,
        }),
        data: body({
          "conditions": [
            {
              "fieldname": "order_date",
              "operator": ">",
              "value": start,
              "logicaloperator": "AND"
            },
            {
              "fieldname": "order_date",
              "operator": "<",
              "value": end,
              "logicaloperator": ""
            },
          ],
        }),
      );
      final m = _asJson<Map<String, dynamic>>(r.data);
      print(m);
      print("is the orders by dynamic filter");
      return (m['isSuccessful'] ?? false) ? (m['data'] ?? []) : <dynamic>[];
    } catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }


  Future<List<dynamic>> getInventoriesByDateRange(
      String start, String end) async {
    const url = '/inventory/GetByDateRange';
    try {
      final r = await dio.get(url,
          queryParameters: q({
            'dateFrom': start,
            'dateTo': end,
          }));
      print(r.data);
      print("is the inventories by date range");
      return (r.data["isSuccessful"] == true) ? (r.data?["data"] ?? []) : [];
    } catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    }
  }

  Future<List<dynamic>> getInventoriesByDynamicFilter(
      String fieldName, fieldValue) async {
    print("is calling the inventories by date range");
    final url = '/inventory/GetByDynamicFilter';
    try {
      final r = await dio.post(
        url,
        data: body({
          "conditions": [
            {
              "fieldname": fieldName,
              "operator": "equals",
              "value": fieldValue,
              "logicaloperator": ""
            },
          ],
        }),
      );
      final m = (r.data);
      return (m['isSuccessful'] ?? false) ? (m['data'] ?? []) : <dynamic>[];
    } catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }

  // Helper to format date for API (without milliseconds and Z)
  String _formatDateForAPI(DateTime dateTime) {
    return '${dateTime.year.toString().padLeft(4, '0')}-'
        '${dateTime.month.toString().padLeft(2, '0')}-'
        '${dateTime.day.toString().padLeft(2, '0')}T'
        '${dateTime.hour.toString().padLeft(2, '0')}:'
        '${dateTime.minute.toString().padLeft(2, '0')}:'
        '${dateTime.second.toString().padLeft(2, '0')}';
  }

  // Get takings by date range
  Future<TodayTakingsModel> getTodayTakingsByDateRange(
      DateTime startDate, DateTime endDate) async {
    final start = DateTime(startDate.year, startDate.month, startDate.day, 0, 0, 0);
    final end = DateTime(endDate.year, endDate.month, endDate.day, 23, 59, 59);
    
    // Calculate previous period for comparison (same duration before start date)
    final duration = end.difference(start);
    final previousStart = start.subtract(duration).subtract(const Duration(days: 1));
    final previousEnd = start.subtract(const Duration(days: 1));

    final startStr = _formatDateForAPI(start);
    final endStr = _formatDateForAPI(end);
    final previousStartStr = _formatDateForAPI(previousStart);
    final previousEndStr = _formatDateForAPI(previousEnd);

    final periodOrders = await getOrdersByDateRange(startStr, endStr);
    
    // Small delay to ensure thread release between API calls
    await Future.delayed(const Duration(milliseconds: 50));
    
    final previousOrders = await getOrdersByDateRange(previousStartStr, previousEndStr);

    // Calculate period metrics
    int salesCount = 0;
    double salesValue = 0.0;
    int refundsCount = 0;
    double refundsValue = 0.0;
    int voidsCount = 0;
    double voidsValue = 0.0;
    double totalCost = 0.0;

    for (var order in periodOrders) {
      final orderType = order['order_type_id'] ?? -1;
      final isVoid = order['voidReason'] != null &&
          order['voidReason'].toString().isNotEmpty;
      final total = (order['total'] ?? 0.0) as num;
      final totalValue = total.toDouble();

      if (orderType == 8) {
        refundsCount++;
        refundsValue += totalValue.abs();
      } else if (isVoid) {
        voidsCount++;
        voidsValue += totalValue.abs();
      } else {
        salesCount++;
        salesValue += totalValue;
      }

      final lines = order['lines'] as List?;
      if (lines != null) {
        for (var line in lines) {
          final cost = (line['cost'] ?? 0.0) as num;
          final qty = (line['quantity'] ?? 0.0) as num;
          totalCost += cost.toDouble() * qty.toDouble();
        }
      }
    }

    final netSales = salesValue - refundsValue - voidsValue;
    final profit = netSales - totalCost;

    // Calculate previous period metrics for trends
    int previousSalesCount = 0;
    double previousSalesValue = 0.0;
    int previousRefundsCount = 0;
    double previousRefundsValue = 0.0;
    int previousVoidsCount = 0;
    double previousVoidsValue = 0.0;

    for (var order in previousOrders) {
      final orderType = order['order_type_id'] ?? -1;
      final isVoid = order['voidReason'] != null &&
          order['voidReason'].toString().isNotEmpty;
      final total = (order['total'] ?? 0.0) as num;
      final totalValue = total.toDouble();

      if (orderType == 8) {
        previousRefundsCount++;
        previousRefundsValue += totalValue.abs();
      } else if (isVoid) {
        previousVoidsCount++;
        previousVoidsValue += totalValue.abs();
      } else {
        previousSalesCount++;
        previousSalesValue += totalValue;
      }
    }

    // Calculate trends
    final salesTrend = previousSalesValue > 0
        ? ((salesValue - previousSalesValue) / previousSalesValue) * 100
        : 0.0;
    final refundsTrend = previousRefundsValue > 0
        ? ((refundsValue - previousRefundsValue) / previousRefundsValue) * 100
        : 0.0;
    final voidsTrend = previousVoidsValue > 0
        ? ((voidsValue - previousVoidsValue) / previousVoidsValue) * 100
        : 0.0;

    return TodayTakingsModel(
      salesCount: salesCount,
      salesValue: salesValue,
      refundsCount: refundsCount,
      refundsValue: refundsValue,
      voidsCount: voidsCount,
      voidsValue: voidsValue,
      netSales: netSales,
      cost: totalCost,
      profit: profit,
      salesTrend: salesTrend,
      refundsTrend: refundsTrend,
      voidsTrend: voidsTrend,
    );
  }

  // Get today's takings (kept for backward compatibility)
  Future<TodayTakingsModel> getTodayTakings() async {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day, 0, 0, 0);
    final todayEnd = DateTime(now.year, now.month, now.day, 23, 59, 59);
    final yesterdayStart = todayStart.subtract(const Duration(days: 1));
    final yesterdayEnd = todayEnd.subtract(const Duration(days: 1));

    final todayStartStr = _formatDateForAPI(todayStart);
    final todayEndStr = _formatDateForAPI(todayEnd);
    final yesterdayStartStr = _formatDateForAPI(yesterdayStart);
    final yesterdayEndStr = _formatDateForAPI(yesterdayEnd);

    final todayOrders = await getOrdersByDateRange(todayStartStr, todayEndStr);

    // Small delay to ensure thread release between API calls
    await Future.delayed(const Duration(milliseconds: 50));

    final yesterdayOrders =
        await getOrdersByDateRange(yesterdayStartStr, yesterdayEndStr);

    // Calculate today's metrics
    int salesCount = 0;
    double salesValue = 0.0;
    int refundsCount = 0;
    double refundsValue = 0.0;
    int voidsCount = 0;
    double voidsValue = 0.0;
    double totalCost = 0.0;

    for (var order in todayOrders) {
      final orderType = order['order_type_id'] ?? -1;
      final isVoid = order['voidReason'] != null &&
          order['voidReason'].toString().isNotEmpty;
      final total = (order['total'] ?? 0.0) as num;
      final totalValue = total.toDouble();

      if (orderType == 8) {
        // Refund
        refundsCount++;
        refundsValue += totalValue.abs();
      } else if (isVoid) {
        // Void
        voidsCount++;
        voidsValue += totalValue.abs();
      } else {
        // Regular sale
        salesCount++;
        salesValue += totalValue;
      }

      // Calculate cost from order lines
      final lines = order['lines'] as List?;
      if (lines != null) {
        for (var line in lines) {
          final cost = (line['cost'] ?? 0.0) as num;
          final qty = (line['quantity'] ?? 0.0) as num;
          totalCost += cost.toDouble() * qty.toDouble();
        }
      }
    }

    final netSales = salesValue - refundsValue - voidsValue;
    final profit = netSales - totalCost;

    // Calculate yesterday's metrics for trends
    int yesterdaySalesCount = 0;
    double yesterdaySalesValue = 0.0;
    int yesterdayRefundsCount = 0;
    double yesterdayRefundsValue = 0.0;
    int yesterdayVoidsCount = 0;
    double yesterdayVoidsValue = 0.0;

    for (var order in yesterdayOrders) {
      final orderType = order['order_type_id'] ?? -1;
      final isVoid = order['voidReason'] != null &&
          order['voidReason'].toString().isNotEmpty;
      final total = (order['total'] ?? 0.0) as num;
      final totalValue = total.toDouble();

      if (orderType == 8) {
        yesterdayRefundsCount++;
        yesterdayRefundsValue += totalValue.abs();
      } else if (isVoid) {
        yesterdayVoidsCount++;
        yesterdayVoidsValue += totalValue.abs();
      } else {
        yesterdaySalesCount++;
        yesterdaySalesValue += totalValue;
      }
    }

    // Calculate trends
    final salesTrend = yesterdaySalesValue > 0
        ? ((salesValue - yesterdaySalesValue) / yesterdaySalesValue) * 100
        : 0.0;
    final refundsTrend = yesterdayRefundsValue > 0
        ? ((refundsValue - yesterdayRefundsValue) / yesterdayRefundsValue) * 100
        : 0.0;
    final voidsTrend = yesterdayVoidsValue > 0
        ? ((voidsValue - yesterdayVoidsValue) / yesterdayVoidsValue) * 100
        : 0.0;

    return TodayTakingsModel(
      salesCount: salesCount,
      salesValue: salesValue,
      refundsCount: refundsCount,
      refundsValue: refundsValue,
      voidsCount: voidsCount,
      voidsValue: voidsValue,
      netSales: netSales,
      cost: totalCost,
      profit: profit,
      salesTrend: salesTrend,
      refundsTrend: refundsTrend,
      voidsTrend: voidsTrend,
    );
  }

  // Get sales graph data by date range
  Future<List<SalesGraphDataPoint>> getSalesGraphDataByDateRange(
      DateTime startDate, DateTime endDate) async {
    final List<SalesGraphDataPoint> dataPoints = [];
    
    // Calculate number of days in range
    final daysDifference = endDate.difference(startDate).inDays;
    final maxDays = daysDifference > 30 ? 30 : daysDifference; // Limit to 30 days for performance
    
    // If range is more than 30 days, group by weeks, otherwise by days
    if (maxDays > 30) {
      // Group by weeks
      final weeks = (maxDays / 7).ceil();
      for (int i = 0; i < weeks; i++) {
        final weekStart = startDate.add(Duration(days: i * 7));
        final weekEnd = weekStart.add(const Duration(days: 6));
        final actualEnd = weekEnd.isAfter(endDate) ? endDate : weekEnd;
        
        final weekStartStr = _formatDateForAPI(weekStart);
        final weekEndStr = _formatDateForAPI(actualEnd);

        final orders = await getOrdersByDateRange(weekStartStr, weekEndStr);
        
        if (i > 0) {
          await Future.delayed(const Duration(milliseconds: 50));
        }

        double profit = 0.0;
        double cost = 0.0;
        double sales = 0.0;
        double refunds = 0.0;
        double netSales = 0.0;

        for (var order in orders) {
          final orderType = order['order_type_id'] ?? -1;
          final isVoid = order['voidReason'] != null &&
              order['voidReason'].toString().isNotEmpty;
          final total = (order['total'] ?? 0.0) as num;
          final totalValue = total.toDouble();

          if (orderType == 8) {
            refunds += totalValue.abs();
          } else if (!isVoid) {
            sales += totalValue;
          }

          final lines = order['lines'] as List?;
          if (lines != null) {
            for (var line in lines) {
              final lineCost = (line['cost'] ?? 0.0) as num;
              final qty = (line['quantity'] ?? 0.0) as num;
              cost += lineCost.toDouble() * qty.toDouble();
            }
          }
        }

        netSales = sales - refunds;
        profit = netSales - cost;

        dataPoints.add(SalesGraphDataPoint(
          date: weekStart,
          profit: profit,
          cost: cost,
          sales: sales,
          refunds: refunds,
          netSales: netSales,
        ));
      }
    } else {
      // Group by days
      for (int i = 0; i <= maxDays; i++) {
        final date = startDate.add(Duration(days: i));
        final dateStart = DateTime(date.year, date.month, date.day, 0, 0, 0);
        final dateEnd = DateTime(date.year, date.month, date.day, 23, 59, 59);
        final actualEnd = dateEnd.isAfter(endDate) ? endDate : dateEnd;

        final dateStartStr = _formatDateForAPI(dateStart);
        final dateEndStr = _formatDateForAPI(actualEnd);

        final orders = await getOrdersByDateRange(dateStartStr, dateEndStr);
        
        if (i > 0) {
          await Future.delayed(const Duration(milliseconds: 50));
        }

      double profit = 0.0;
      double cost = 0.0;
      double sales = 0.0;
      double refunds = 0.0;
      double netSales = 0.0;

      for (var order in orders) {
        final orderType = order['order_type_id'] ?? -1;
        final isVoid = order['voidReason'] != null &&
            order['voidReason'].toString().isNotEmpty;
        final total = (order['total'] ?? 0.0) as num;
        final totalValue = total.toDouble();

        if (orderType == 8) {
          refunds += totalValue.abs();
        } else if (!isVoid) {
          sales += totalValue;
        }

        // Calculate cost from order lines
        final lines = order['lines'] as List?;
        if (lines != null) {
          for (var line in lines) {
            final lineCost = (line['cost'] ?? 0.0) as num;
            final qty = (line['quantity'] ?? 0.0) as num;
            cost += lineCost.toDouble() * qty.toDouble();
          }
        }
      }

      netSales = sales - refunds;
      profit = netSales - cost;

      dataPoints.add(SalesGraphDataPoint(
        date: date,
        profit: profit,
        cost: cost,
        sales: sales,
        refunds: refunds,
        netSales: netSales,
      ));
    }}

    return dataPoints;
  }

  // Get sales graph data for last 7 days (kept for backward compatibility)
  Future<List<SalesGraphDataPoint>> getSalesGraphData() async {
    final now = DateTime.now();
    final endDate = DateTime(now.year, now.month, now.day, 23, 59, 59);
    final startDate = endDate.subtract(const Duration(days: 6));
    return getSalesGraphDataByDateRange(startDate, endDate);
  }

  // Get stats by date range
  Future<StatsModel> getStatsByDateRange(
      DateTime startDate, DateTime endDate) async {
    final start = DateTime(startDate.year, startDate.month, startDate.day, 0, 0, 0);
    final end = DateTime(endDate.year, endDate.month, endDate.day, 23, 59, 59);

    final startStr = _formatDateForAPI(start);
    final endStr = _formatDateForAPI(end);

    final orders = await getOrdersByDateRange(startStr, endStr);
    
    // Small delay to ensure thread release between API calls
    await Future.delayed(const Duration(milliseconds: 50));
    
    final inventories = await getInventoriesByDateRange(startStr, endStr);

    // Calculate inventory grade (percentage of items with positive balance)
    int positiveBalanceCount = 0;
    int totalInventoryCount = inventories.length;
    double totalInventoryValue = 0.0;
    double totalInventoryCost = 0.0;

    for (var inv in inventories) {
      final balance = (inv['balance'] ?? 0.0) as num;
      final amount = (inv['amount'] ?? 0.0) as num;
      if (balance.toDouble() > 0) {
        positiveBalanceCount++;
      }
      totalInventoryValue += amount.toDouble().abs();
      final cost = (inv['cost'] ?? 0.0) as num;
      totalInventoryCost += cost.toDouble().abs();
    }

    final inventoryGrade = totalInventoryCount > 0
        ? (positiveBalanceCount / totalInventoryCount) * 100
        : 0.0;

    // Calculate period sales
    double periodSales = 0.0;
    double totalCost = 0.0;
    int orderCount = 0;

    for (var order in orders) {
      final orderType = order['order_type_id'] ?? -1;
      final isVoid = order['voidReason'] != null &&
          order['voidReason'].toString().isNotEmpty;
      if (orderType != 8 && !isVoid) {
        final total = (order['total'] ?? 0.0) as num;
        periodSales += total.toDouble();
        orderCount++;

        final lines = order['lines'] as List?;
        if (lines != null) {
          for (var line in lines) {
            final cost = (line['cost'] ?? 0.0) as num;
            final qty = (line['quantity'] ?? 0.0) as num;
            totalCost += cost.toDouble() * qty.toDouble();
          }
        }
      }
    }

    // Project monthly sales based on period
    final daysInPeriod = end.difference(start).inDays + 1;
    final daysInMonth = DateTime(end.year, end.month + 1, 0).day;
    final monthlyProjectedSales = daysInPeriod > 0
        ? (periodSales / daysInPeriod) * daysInMonth
        : periodSales;

    // Calculate average margin
    final averageMargin = periodSales > 0
        ? ((periodSales - totalCost) / periodSales) * 100
        : 0.0;

    // Calculate average ticket amount
    final averageTicketAmount = orderCount > 0 ? periodSales / orderCount : 0.0;

    // Calculate average customers per day
    final averageCustomers = daysInPeriod > 0 ? orderCount / daysInPeriod : 0.0;

    return StatsModel(
      inventoryGrade: inventoryGrade,
      monthlyProjectedSales: monthlyProjectedSales,
      averageMargin: averageMargin,
      averageTicketAmount: averageTicketAmount,
      averageCustomers: averageCustomers,
      averageRating: 0.0, // This would need rating data
    );
  }

  // Get stats (kept for backward compatibility)
  Future<StatsModel> getStats() async {
    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month, 1, 0, 0, 0);
    final monthEnd = DateTime(now.year, now.month + 1, 0, 23, 59, 59);

    final monthStartStr = _formatDateForAPI(monthStart);
    final monthEndStr = _formatDateForAPI(monthEnd);

    final orders = await getOrdersByDateRange(monthStartStr, monthEndStr);

    // Small delay to ensure thread release between API calls
    await Future.delayed(const Duration(milliseconds: 50));

    final inventories =
        await getInventoriesByDateRange(monthStartStr, monthEndStr);

    // Calculate inventory grade (percentage of items with positive balance)
    int positiveBalanceCount = 0;
    int totalInventoryCount = inventories.length;
    double totalInventoryValue = 0.0;
    double totalInventoryCost = 0.0;

    for (var inv in inventories) {
      final balance = (inv['balance'] ?? 0.0) as num;
      final amount = (inv['amount'] ?? 0.0) as num;
      if (balance.toDouble() > 0) {
        positiveBalanceCount++;
      }
      totalInventoryValue += amount.toDouble().abs();
      final cost = (inv['cost'] ?? 0.0) as num;
      totalInventoryCost += cost.toDouble().abs();
    }

    final inventoryGrade = totalInventoryCount > 0
        ? (positiveBalanceCount / totalInventoryCount) * 100
        : 0.0;

    // Calculate monthly sales
    double monthlySales = 0.0;
    double totalCost = 0.0;
    int orderCount = 0;

    for (var order in orders) {
      final orderType = order['order_type_id'] ?? -1;
      final isVoid = order['voidReason'] != null &&
          order['voidReason'].toString().isNotEmpty;
      if (orderType != 8 && !isVoid) {
        final total = (order['total'] ?? 0.0) as num;
        monthlySales += total.toDouble();
        orderCount++;

        final lines = order['lines'] as List?;
        if (lines != null) {
          for (var line in lines) {
            final cost = (line['cost'] ?? 0.0) as num;
            final qty = (line['quantity'] ?? 0.0) as num;
            totalCost += cost.toDouble() * qty.toDouble();
          }
        }
      }
    }

    // Project monthly sales (assuming we're partway through the month)
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final daysPassed = now.day;
    final monthlyProjectedSales = daysPassed > 0
        ? (monthlySales / daysPassed) * daysInMonth
        : monthlySales;

    // Calculate average margin
    final averageMargin = monthlySales > 0
        ? ((monthlySales - totalCost) / monthlySales) * 100
        : 0.0;

    // Calculate average ticket amount
    final averageTicketAmount =
        orderCount > 0 ? monthlySales / orderCount : 0.0;

    // Calculate average customers (assuming 1 customer per order)
    final averageCustomers = orderCount > 0 ? orderCount / daysPassed : 0.0;

    return StatsModel(
      inventoryGrade: inventoryGrade,
      monthlyProjectedSales: monthlyProjectedSales,
      averageMargin: averageMargin,
      averageTicketAmount: averageTicketAmount,
      averageCustomers: averageCustomers,
      averageRating: 0.0, // This would need rating data
    );
  }

  // Get sale stats pie chart data by date range
  Future<List<PieChartSegment>> getSaleStatsPieChartByDateRange(
      DateTime startDate, DateTime endDate, String rank) async {
    final start = DateTime(startDate.year, startDate.month, startDate.day, 0, 0, 0);
    final end = DateTime(endDate.year, endDate.month, endDate.day, 23, 59, 59);

    final startStr = _formatDateForAPI(start);
    final endStr = _formatDateForAPI(end);

    final orders = await getOrdersByDateRange(startStr, endStr);

    // Count orders by rank
    // TODO: Update this logic when actual rank field is available in order data
    // Example: final rank = order['rank'] ?? order['item_rank'] ?? 'A';
    final Map<String, double> categoryCounts = {
      'None': 0.0,
      'A': 0.0,
      'B': 0.0,
      'C': 0.0,
      'D': 0.0,
    };

    for (var order in orders) {
      // Placeholder: categorize by order type until rank field is available
      // Replace with: final category = order['rank'] ?? 'A';
      final category =
          'A'; // Default category - update when rank field is confirmed
      categoryCounts[category] = (categoryCounts[category] ?? 0.0) + 1.0;
    }

    final colors = [
      const Color(0xFF9E9E9E), // None - Grey
      const Color(0xFF4CAF50), // A - Green
      const Color(0xFF2196F3), // B - Blue
      const Color(0xFFF44336), // C - Red
      const Color(0xFFFFEB3B), // D - Yellow
    ];

    final segments = <PieChartSegment>[];
    int colorIndex = 0;
    for (var entry in categoryCounts.entries) {
      if (entry.value > 0) {
        segments.add(PieChartSegment(
          category: entry.key,
          value: entry.value,
          color: colors[colorIndex % colors.length],
        ));
      }
      colorIndex++;
    }

    return segments;
  }

  // Get inventory stats pie chart data
  Future<List<PieChartSegment>> getInventoryStatsPieChart(String rank) async {
    final inventories =
        await getInventoriesByDynamicFilter('is_active', 'true');

    final Map<String, double> categoryCounts = {
      'NONE': 0.0,
      'A': 0.0,
      'B': 0.0,
      'C': 0.0,
      'D': 0.0,
    };

    for (var inv in inventories) {
      // TODO: Update this logic when actual rank field is available in inventory data
      // Example: final rank = inv['rank'] ?? inv['item_rank'] ?? 'B';
      // Replace with: final category = inv['rank'] ?? 'B';
      final category =
          'B'; // Default category - update when rank field is confirmed
      final balance = (inv['balance'] ?? 0.0) as num;
      categoryCounts[category] =
          (categoryCounts[category] ?? 0.0) + balance.toDouble().abs();
    }

    final colors = [
      const Color(0xFFFFEB3B), // B - Yellow
      const Color(0xFFF44336), // D - Red
      const Color(0xFF2196F3), // A - Blue
      const Color(0xFF4CAF50), // C - Green
      const Color(0xFF9E9E9E), // NONE - Grey
    ];

    final segments = <PieChartSegment>[];
    int colorIndex = 0;
    for (var entry in categoryCounts.entries) {
      if (entry.value > 0) {
        segments.add(PieChartSegment(
          category: entry.key,
          value: entry.value,
          color: colors[colorIndex % colors.length],
        ));
      }
      colorIndex++;
    }

    return segments;
  }

  // Helper method
  T _asJson<T>(dynamic data) {
    if (data is T) return data;
    if (data is String && data.isNotEmpty) {
      return jsonDecode(data) as T;
    }
    return data as T;
  }
}
