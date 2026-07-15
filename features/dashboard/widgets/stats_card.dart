import 'package:flutter/material.dart';
import '../../../models/dashboard/stats_model.dart';
import '../../../utils.dart';
import 'package:resturantpos/constants.dart';

class StatsCard extends StatelessWidget {
  final StatsModel stats;
  final bool isDark;

  const StatsCard({
    super.key,
    required this.stats,
    required this.isDark,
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
    final valueFontSize = isMobile ? 11.0 : 12.0;
    final labelFontSize = isMobile ? 8.0 : 9.0;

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
            'Stats',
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
                  _buildStatItem(
                    context: context,
                    icon: Icons.lightbulb_outline,
                    value: '${stats.inventoryGrade.toStringAsFixed(2)} %',
                    label: 'Inventory Grade',
                    isDark: isDark,
                    cardPadding: cardPadding,
                    iconSize: iconSize,
                    valueFontSize: valueFontSize,
                    labelFontSize: labelFontSize,
                  ),
                  _buildStatItem(
                    context: context,
                    icon: Icons.attach_money,
                    value:
                        '\$${Utils.formatPrice(stats.monthlyProjectedSales)}',
                    label: 'Monthly Projected Sales',
                    isDark: isDark,
                    cardPadding: cardPadding,
                    iconSize: iconSize,
                    valueFontSize: valueFontSize,
                    labelFontSize: labelFontSize,
                  ),
                  _buildStatItem(
                    context: context,
                    icon: Icons.attach_money,
                    value: '${stats.averageMargin.toStringAsFixed(2)} %',
                    label: 'Average Margin',
                    isDark: isDark,
                    cardPadding: cardPadding,
                    iconSize: iconSize,
                    valueFontSize: valueFontSize,
                    labelFontSize: labelFontSize,
                  ),
                  _buildStatItem(
                    context: context,
                    icon: Icons.attach_money,
                    value: '\$${Utils.formatPrice(stats.averageTicketAmount)}',
                    label: 'Average Ticket Amount',
                    isDark: isDark,
                    cardPadding: cardPadding,
                    iconSize: iconSize,
                    valueFontSize: valueFontSize,
                    labelFontSize: labelFontSize,
                  ),
                  _buildStatItem(
                    context: context,
                    icon: Icons.person_outline,
                    value: stats.averageCustomers.toStringAsFixed(2),
                    label: 'Average Customers',
                    isDark: isDark,
                    cardPadding: cardPadding,
                    iconSize: iconSize,
                    valueFontSize: valueFontSize,
                    labelFontSize: labelFontSize,
                  ),
                  _buildStatItem(
                    context: context,
                    icon: Icons.star_outline,
                    value: stats.averageRating.toStringAsFixed(1),
                    label: 'Average Rating',
                    isDark: isDark,
                    cardPadding: cardPadding,
                    iconSize: iconSize,
                    valueFontSize: valueFontSize,
                    labelFontSize: labelFontSize,
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required BuildContext context,
    required IconData icon,
    required String value,
    required String label,
    required bool isDark,
    required double cardPadding,
    required double iconSize,
    required double valueFontSize,
    required double labelFontSize,
  }) {
    return Container(
      padding: EdgeInsets.all(cardPadding),
      constraints: const BoxConstraints(minHeight: 50),
      decoration: BoxDecoration(
        color: isDark ? kGreyColor.withValues(alpha: 0.8) : kGreyColor.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: iconSize,
            color: isDark ? kWhiteColor.withValues(alpha: 0.70) : kBlackColor.withValues(alpha: 0.54),
          ),
          const SizedBox(height: 2),
          Flexible(
            child: Text(
              value,
              style: TextStyle(
                fontSize: valueFontSize,
                fontWeight: FontWeight.bold,
                color: isDark ? kWhiteColor : kBlackColor.withValues(alpha: 0.87),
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
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
