import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:intl/intl.dart';
import '../../../models/dashboard/sales_graph_model.dart';
import 'package:resturantpos/constants.dart';

class SalesGraphCard extends StatelessWidget {
  final List<SalesGraphDataPoint> dataPoints;
  final bool isDark;
  final String selectedPeriod;

  const SalesGraphCard({
    super.key,
    required this.dataPoints,
    required this.isDark,
    this.selectedPeriod = 'Last 7 Days',
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final isTablet = screenWidth >= 600 && screenWidth < 1024;
    final padding = isMobile ? 6.0 : (isTablet ? 8.0 : 10.0);
    final titleFontSize = isMobile ? 12.0 : (isTablet ? 13.0 : 14.0);
    final chartHeight = isMobile ? 140.0 : (isTablet ? 160.0 : 180.0);
    final periodFontSize = isMobile ? 8.0 : 9.0;

    return Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: isDark ? kGreyColor.withValues(alpha: 0.9) : kWhiteColor,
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
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  'Sales Graph',
                  style: TextStyle(
                    fontFamily: appFontFamily,
                    fontSize: titleFontSize,
                    fontWeight: FontWeight.bold,
                    color: isDark ? kWhiteColor : kBlackColor.withValues(alpha: 0.87),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Flexible(
                child: Container(
                  padding: EdgeInsets.symmetric(
                      horizontal: isMobile ? 8.0 : 12.0,
                      vertical: isMobile ? 4.0 : 6.0),
                  decoration: BoxDecoration(
                    color: isDark ? kGreyColor.withValues(alpha: 0.8) : kGreyColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    selectedPeriod,
                    style: TextStyle(
                      fontFamily: appFontFamily,
                      fontSize: periodFontSize,
                      color: isDark ? kWhiteColor.withValues(alpha: 0.70) : kBlackColor.withValues(alpha: 0.54),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: isMobile ? 6.0 : 8.0),
          SizedBox(
            height: chartHeight,
            child: SfCartesianChart(
              plotAreaBorderWidth: 0,
              backgroundColor: kTransparentColor,
              margin: EdgeInsets.only(
                left: isMobile ? 4.0 : 6.0,
                right: isMobile ? 2.0 : 4.0,
                top: 4.0,
                bottom: isMobile ? 4.0 : 6.0,
              ),
              primaryXAxis: CategoryAxis(
                majorGridLines: const MajorGridLines(width: 0),
                axisLine: AxisLine(
                  width: 1.5,
                  color: isDark ? kWhiteColor.withValues(alpha: 0.30) : kGreyColor.withValues(alpha: 0.4),
                ),
                labelStyle: TextStyle(
                  fontFamily: appFontFamily,
                  color: isDark ? kWhiteColor.withValues(alpha: 0.70) : kBlackColor.withValues(alpha: 0.54),
                  fontSize: isMobile ? 8.0 : 10.0,
                  fontWeight: FontWeight.w500,
                ),
                labelRotation: isMobile ? -45 : -30,
                labelIntersectAction: AxisLabelIntersectAction.multipleRows,
              ),
              primaryYAxis: NumericAxis(
                minimum: 0,
                maximum: null,
                interval: null,
                numberFormat: NumberFormat.compactCurrency(
                  symbol: '\$',
                  decimalDigits: 0,
                ),
                majorGridLines: MajorGridLines(
                  width: 1,
                  color: isDark ? kWhiteColor.withValues(alpha: 0.10) : kGreyColor.withValues(alpha: 0.2),
                  dashArray: [5, 5],
                ),
                axisLine: AxisLine(
                  width: 1.5,
                  color: isDark ? kWhiteColor.withValues(alpha: 0.30) : kGreyColor.withValues(alpha: 0.4),
                ),
                labelStyle: TextStyle(
                  fontFamily: appFontFamily,
                  color: isDark ? kWhiteColor.withValues(alpha: 0.70) : kBlackColor.withValues(alpha: 0.54),
                  fontSize: isMobile ? 8.0 : 10.0,
                  fontWeight: FontWeight.w500,
                ),
                majorTickLines: MajorTickLines(
                  size: 4,
                  width: 1,
                  color: isDark ? kWhiteColor.withValues(alpha: 0.30) : kGreyColor.withValues(alpha: 0.4),
                ),
              ),
              legend: Legend(
                isVisible: true,
                position:
                    isMobile ? LegendPosition.bottom : LegendPosition.right,
                orientation: isMobile
                    ? LegendItemOrientation.horizontal
                    : LegendItemOrientation.vertical,
                textStyle: TextStyle(
                  fontFamily: appFontFamily,
                  color: isDark ? kWhiteColor.withValues(alpha: 0.70) : kBlackColor.withValues(alpha: 0.54),
                  fontSize: isMobile ? 9.0 : 10.0,
                  fontWeight: FontWeight.w500,
                ),
                overflowMode: LegendItemOverflowMode.wrap,
                itemPadding: isMobile ? 4.0 : 8.0,
                iconHeight: 12,
                iconWidth: 12,
              ),
              tooltipBehavior: TooltipBehavior(
                enable: true,
                color: isDark ? kGreyColor.withValues(alpha: 0.8) : kWhiteColor,
                textStyle: TextStyle(
                  fontFamily: appFontFamily,
                  color: isDark ? kWhiteColor : kBlackColor.withValues(alpha: 0.87),
                  fontSize: textSmallStyle.fontSize,
                  fontWeight: FontWeight.w500,
                ),
                borderColor: isDark ? kGreyColor.withValues(alpha: 0.6) : kGreyColor.withValues(alpha: 0.3),
                borderWidth: 1,
                format: 'point.y',
              ),
              series: <CartesianSeries>[
                LineSeries<SalesGraphDataPoint, String>(
                  name: 'Profit',
                  dataSource: dataPoints,
                  xValueMapper: (SalesGraphDataPoint point, _) =>
                      DateFormat('MM/dd').format(point.date),
                  yValueMapper: (SalesGraphDataPoint point, _) => point.profit,
                  color: const Color(0xFF10B981), // Green
                  width: 3,
                  animationDuration: 800,
                  markerSettings: MarkerSettings(
                    isVisible: true,
                    color: const Color(0xFF10B981),
                    height: 8,
                    width: 8,
                    borderColor: isDark ? kGreyColor.withValues(alpha: 0.9) : kWhiteColor,
                    borderWidth: 2,
                  ),
                  dataLabelSettings: DataLabelSettings(
                    isVisible: false,
                  ),
                ),
                LineSeries<SalesGraphDataPoint, String>(
                  name: 'Cost',
                  dataSource: dataPoints,
                  xValueMapper: (SalesGraphDataPoint point, _) =>
                      DateFormat('MM/dd').format(point.date),
                  yValueMapper: (SalesGraphDataPoint point, _) => point.cost,
                  color: const Color(0xFFEF4444), // Red
                  width: 3,
                  animationDuration: 800,
                  markerSettings: MarkerSettings(
                    isVisible: true,
                    color: const Color(0xFFEF4444),
                    height: 8,
                    width: 8,
                    borderColor: isDark ? kGreyColor.withValues(alpha: 0.9) : kWhiteColor,
                    borderWidth: 2,
                  ),
                  dataLabelSettings: DataLabelSettings(
                    isVisible: false,
                  ),
                ),
                LineSeries<SalesGraphDataPoint, String>(
                  name: 'Sales',
                  dataSource: dataPoints,
                  xValueMapper: (SalesGraphDataPoint point, _) =>
                      DateFormat('MM/dd').format(point.date),
                  yValueMapper: (SalesGraphDataPoint point, _) => point.sales,
                  color: const Color(0xFFF59E0B), // Amber
                  width: 3,
                  animationDuration: 800,
                  markerSettings: MarkerSettings(
                    isVisible: true,
                    color: const Color(0xFFF59E0B),
                    height: 8,
                    width: 8,
                    borderColor: isDark ? kGreyColor.withValues(alpha: 0.9) : kWhiteColor,
                    borderWidth: 2,
                  ),
                  dataLabelSettings: DataLabelSettings(
                    isVisible: false,
                  ),
                ),
                LineSeries<SalesGraphDataPoint, String>(
                  name: 'Refunds',
                  dataSource: dataPoints,
                  xValueMapper: (SalesGraphDataPoint point, _) =>
                      DateFormat('MM/dd').format(point.date),
                  yValueMapper: (SalesGraphDataPoint point, _) => point.refunds,
                  color: const Color(0xFF3B82F6), // Blue
                  width: 3,
                  animationDuration: 800,
                  markerSettings: MarkerSettings(
                    isVisible: true,
                    color: const Color(0xFF3B82F6),
                    height: 8,
                    width: 8,
                    borderColor: isDark ? kGreyColor.withValues(alpha: 0.9) : kWhiteColor,
                    borderWidth: 2,
                  ),
                  dataLabelSettings: DataLabelSettings(
                    isVisible: false,
                  ),
                ),
                LineSeries<SalesGraphDataPoint, String>(
                  name: 'Net Sales',
                  dataSource: dataPoints,
                  xValueMapper: (SalesGraphDataPoint point, _) =>
                      DateFormat('MM/dd').format(point.date),
                  yValueMapper: (SalesGraphDataPoint point, _) =>
                      point.netSales,
                  color: const Color(0xFF8B5CF6), // Purple
                  width: 3,
                  animationDuration: 800,
                  markerSettings: MarkerSettings(
                    isVisible: true,
                    color: const Color(0xFF8B5CF6),
                    height: 8,
                    width: 8,
                    borderColor: isDark ? kGreyColor.withValues(alpha: 0.9) : kWhiteColor,
                    borderWidth: 2,
                  ),
                  dataLabelSettings: DataLabelSettings(
                    isVisible: false,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
