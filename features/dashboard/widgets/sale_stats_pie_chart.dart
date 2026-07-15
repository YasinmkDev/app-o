import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import '../../../models/dashboard/pie_chart_model.dart';
import '../../../utils.dart';
import 'package:resturantpos/constants.dart';

class SaleStatsPieChart extends StatelessWidget {
  final List<PieChartSegment> segments;
  final bool isDark;
  final String selectedPeriod;
  final String selectedRank;
  final int totalSales;
  final double netSale;

  const SaleStatsPieChart({
    super.key,
    required this.segments,
    required this.isDark,
    this.selectedPeriod = 'Last 7 Days',
    this.selectedRank = 'Rank',
    required this.totalSales,
    required this.netSale,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final isTablet = screenWidth >= 600 && screenWidth < 1024;
    final padding = isMobile ? 6.0 : (isTablet ? 8.0 : 10.0);
    final titleFontSize = isMobile ? 12.0 : (isTablet ? 13.0 : 14.0);
    final labelFontSize = isMobile ? 8.0 : 9.0;
    final chartHeight = isMobile ? 120.0 : (isTablet ? 140.0 : 160.0);
    final periodFontSize = isMobile ? 7.0 : 8.0;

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
                  'Sale Stats',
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
                child: Wrap(
                  spacing: isMobile ? 4.0 : 8.0,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: isMobile ? 6.0 : 8.0,
                          vertical: isMobile ? 3.0 : 4.0),
                      decoration: BoxDecoration(
                        color: isDark ? kGreyColor.withValues(alpha: 0.8) : kGreyColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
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
                    Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: isMobile ? 6.0 : 8.0,
                          vertical: isMobile ? 3.0 : 4.0),
                      decoration: BoxDecoration(
                        color: isDark ? kGreyColor.withValues(alpha: 0.8) : kGreyColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        selectedRank,
                        style: TextStyle(
                          fontFamily: appFontFamily,
                          fontSize: periodFontSize,
                          color: isDark ? kWhiteColor.withValues(alpha: 0.70) : kBlackColor.withValues(alpha: 0.54),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: isMobile ? 6.0 : 8.0),
          SizedBox(
            height: chartHeight,
            child: SfCircularChart(
              backgroundColor: kTransparentColor,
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
                  fontSize: labelFontSize,
                ),
                overflowMode: LegendItemOverflowMode.wrap,
              ),
              series: <PieSeries<PieChartSegment, String>>[
                PieSeries<PieChartSegment, String>(
                  dataSource: segments,
                  xValueMapper: (PieChartSegment segment, _) =>
                      segment.category,
                  yValueMapper: (PieChartSegment segment, _) => segment.value,
                  pointColorMapper: (PieChartSegment segment, _) =>
                      segment.color,
                  dataLabelSettings: DataLabelSettings(
                    isVisible: !isMobile,
                    labelPosition: ChartDataLabelPosition.outside,
                    textStyle: TextStyle(
                      fontFamily: appFontFamily,
                      color: isDark ? kWhiteColor.withValues(alpha: 0.70) : kBlackColor.withValues(alpha: 0.54),
                      fontSize: isMobile ? 9.0 : 10.0,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: isMobile ? 6.0 : 8.0),
          Row(
            children: [
              Expanded(
                child: _buildSummaryItem(
                  context: context,
                  icon: Icons.shopping_cart,
                  label: 'Sales',
                  value: totalSales.toString(),
                  isDark: isDark,
                ),
              ),
              SizedBox(width: isMobile ? 4.0 : 6.0),
              Expanded(
                child: _buildSummaryItem(
                  context: context,
                  icon: Icons.attach_money,
                  label: 'Net Sale',
                  value: '\$${Utils.formatPrice(netSale)}',
                  isDark: isDark,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem({
    required BuildContext context,
    required IconData icon,
    required String label,
    required String value,
    required bool isDark,
  }) {
    final isMobile = MediaQuery.of(context).size.width < 600;
    final iconSize = isMobile ? 14.0 : 16.0;
    final labelFontSize = isMobile ? 8.0 : 9.0;
    final valueFontSize = isMobile ? 10.0 : 11.0;
    final padding = isMobile ? 5.0 : 6.0;

    return Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: isDark ? kGreyColor.withValues(alpha: 0.8) : kGreyColor.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: iconSize,
            color: isDark ? kWhiteColor.withValues(alpha: 0.70) : kBlackColor.withValues(alpha: 0.54),
          ),
          SizedBox(width: isMobile ? 4.0 : 6.0),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: appFontFamily,
                    fontSize: labelFontSize,
                    color: isDark ? kWhiteColor.withValues(alpha: 0.60) : kBlackColor.withValues(alpha: 0.45),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontFamily: appFontFamily,
                    fontSize: valueFontSize,
                    fontWeight: FontWeight.bold,
                    color: isDark ? kWhiteColor : kBlackColor.withValues(alpha: 0.87),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
