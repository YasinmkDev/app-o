import 'package:flutter/material.dart';
import '../../../models/dashboard/today_takings_model.dart';
import '../../../utils.dart';
import 'package:resturantpos/constants.dart';

class TodayTakingsCard extends StatelessWidget {
  final TodayTakingsModel takings;
  final bool isDark;
  final String periodTitle;

  const TodayTakingsCard({
    super.key,
    required this.takings,
    required this.isDark,
    this.periodTitle = "Today's Takings",
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final isTablet = screenWidth >= 600 && screenWidth < 1024;
    final padding = isMobile ? 6.0 : (isTablet ? 8.0 : 10.0);
    final cardPadding = isMobile ? 4.0 : 6.0;
    final spacing = isMobile ? 4.0 : 6.0;
    final titleFontSize = isMobile ? 12.0 : (isTablet ? 13.0 : 14.0);
    final iconSize = isMobile ? 16.0 : 18.0;
    final valueFontSize = isMobile ? 10.0 : 11.0;
    final labelFontSize = isMobile ? 8.0 : 9.0;
    final quantityFontSize = isMobile ? 11.0 : 12.0;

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
          Text(
            '\$ $periodTitle',
            style: TextStyle(
              fontSize: titleFontSize,
              fontWeight: FontWeight.bold,
              color: isDark ? kWhiteColor : kBlackColor.withValues(alpha: 0.87),
            ),
          ),
          SizedBox(height: spacing * 0.5),
          LayoutBuilder(
            builder: (context, constraints) {
              return GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: spacing,
                mainAxisSpacing: spacing,
                childAspectRatio: constraints.maxWidth > 400 ? 2.2 : 2.0,
                children: [
                  _buildStatCard(
                    context: context,
                    icon: Icons.shopping_cart,
                    quantity: takings.salesCount.toString(),
                    value: '\$${Utils.formatPrice(takings.salesValue)}',
                    label: 'Sales',
                    trend: takings.salesTrend,
                    isDark: isDark,
                    cardPadding: cardPadding,
                    iconSize: iconSize,
                    valueFontSize: valueFontSize,
                    labelFontSize: labelFontSize,
                    quantityFontSize: quantityFontSize,
                  ),
                  _buildStatCard(
                    context: context,
                    icon: Icons.swap_horiz,
                    quantity: takings.refundsCount.toString(),
                    value: '\$${Utils.formatPrice(takings.refundsValue)}',
                    label: 'Refunds',
                    trend: takings.refundsTrend,
                    isDark: isDark,
                    isNegative: true,
                    cardPadding: cardPadding,
                    iconSize: iconSize,
                    valueFontSize: valueFontSize,
                    labelFontSize: labelFontSize,
                    quantityFontSize: quantityFontSize,
                  ),
                  _buildStatCard(
                    context: context,
                    icon: Icons.cancel_outlined,
                    quantity: takings.voidsCount.toString(),
                    value: '\$${Utils.formatPrice(takings.voidsValue)}',
                    label: 'Voids',
                    trend: takings.voidsTrend,
                    isDark: isDark,
                    isNegative: true,
                    cardPadding: cardPadding,
                    iconSize: iconSize,
                    valueFontSize: valueFontSize,
                    labelFontSize: labelFontSize,
                    quantityFontSize: quantityFontSize,
                  ),
                  _buildStatCard(
                    context: context,
                    icon: Icons.attach_money,
                    quantity: '',
                    value: '\$${Utils.formatPrice(takings.netSales)}',
                    label: 'Net Sales',
                    isDark: isDark,
                    cardPadding: cardPadding,
                    iconSize: iconSize,
                    valueFontSize: valueFontSize,
                    labelFontSize: labelFontSize,
                    quantityFontSize: quantityFontSize,
                  ),
                  _buildStatCard(
                    context: context,
                    icon: Icons.attach_money,
                    quantity: '',
                    value: '\$${Utils.formatPrice(takings.cost)}',
                    label: 'Cost',
                    isDark: isDark,
                    cardPadding: cardPadding,
                    iconSize: iconSize,
                    valueFontSize: valueFontSize,
                    labelFontSize: labelFontSize,
                    quantityFontSize: quantityFontSize,
                  ),
                  _buildStatCard(
                    context: context,
                    icon: Icons.attach_money,
                    quantity: '',
                    value: '\$${Utils.formatPrice(takings.profit)}',
                    label: 'Profit',
                    isDark: isDark,
                    isProfit: true,
                    cardPadding: cardPadding,
                    iconSize: iconSize,
                    valueFontSize: valueFontSize,
                    labelFontSize: labelFontSize,
                    quantityFontSize: quantityFontSize,
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required BuildContext context,
    required IconData icon,
    required String quantity,
    required String value,
    required String label,
    required bool isDark,
    required double cardPadding,
    required double iconSize,
    required double valueFontSize,
    required double labelFontSize,
    required double quantityFontSize,
    double? trend,
    bool isNegative = false,
    bool isProfit = false,
  }) {
    final isMobile = MediaQuery.of(context).size.width < 600;
    final trendIconSize = isMobile ? 12.0 : 14.0;
    final trendFontSize = isMobile ? 9.0 : 10.0;

    return Container(
      padding: EdgeInsets.all(cardPadding),
      constraints: const BoxConstraints(minHeight: 50),
      decoration: BoxDecoration(
        color: isDark ? kGreyColor.withValues(alpha: 0.8) : kGreyColor.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isProfit
              ? kGreenColor.withValues(alpha: 0.3)
              : kGreyColor.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                icon,
                size: iconSize,
                color: isProfit
                    ? kGreenColor
                    : (isDark ? kWhiteColor.withValues(alpha: 0.70) : kBlackColor.withValues(alpha: 0.54)),
              ),
              if (trend != null)
                Flexible(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        trend >= 0 ? Icons.arrow_upward : Icons.arrow_downward,
                        size: trendIconSize,
                        color: trend >= 0 ? kGreenColor : kRedColor,
                      ),
                      const SizedBox(width: 2),
                      Flexible(
                        child: Text(
                          '${trend.abs().toStringAsFixed(1)}%',
                          style: TextStyle(
                            fontSize: trendFontSize,
                            color: trend >= 0 ? kGreenColor : kRedColor,
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 2),
          if (quantity.isNotEmpty)
            Flexible(
              child: Text(
                quantity,
                style: TextStyle(
                  fontSize: quantityFontSize,
                  fontWeight: FontWeight.bold,
                  color: isDark ? kWhiteColor : kBlackColor.withValues(alpha: 0.87),
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          Flexible(
            child: Text(
              value,
              style: TextStyle(
                fontSize: valueFontSize,
                fontWeight: FontWeight.w600,
                color: isProfit
                    ? kGreenColor
                    : (isDark ? kWhiteColor.withValues(alpha: 0.70) : kBlackColor.withValues(alpha: 0.54)),
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 1),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: labelFontSize,
                color: isDark ? kWhiteColor.withValues(alpha: 0.60) : kBlackColor.withValues(alpha: 0.45),
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
