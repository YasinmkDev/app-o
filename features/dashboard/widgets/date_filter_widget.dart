import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:resturantpos/constants.dart';

enum DateFilterOption {
  today,
  yesterday,
  last7Days,
  last10Days,
  last30Days,
  thisMonth,
  lastMonth,
  custom,
}

class DateFilterWidget extends StatelessWidget {
  final DateFilterOption selectedOption;
  final DateTime? customStartDate;
  final DateTime? customEndDate;
  final Function(DateFilterOption) onOptionChanged;
  final Function(DateTime, DateTime)? onCustomDateSelected;
  final bool isDark;

  const DateFilterWidget({
    super.key,
    required this.selectedOption,
    required this.onOptionChanged,
    this.customStartDate,
    this.customEndDate,
    this.onCustomDateSelected,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final fontSize = isMobile ? 12.0 : 14.0;
    final padding = isMobile ? 8.0 : 12.0;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: padding, vertical: padding / 2),
      decoration: BoxDecoration(
        color: isDark ? kGreyColor.withValues(alpha: 0.8) : kGreyColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isDark ? kGreyColor.withValues(alpha: 0.7) : kGreyColor.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButton<DateFilterOption>(
            value: selectedOption,
            underline: const SizedBox.shrink(),
            icon: Icon(
              Icons.arrow_drop_down,
              color: isDark ? kWhiteColor.withValues(alpha: 0.70) : kBlackColor.withValues(alpha: 0.54),
              size: 20,
            ),
            style: TextStyle(
              fontSize: fontSize,
              color: isDark ? kWhiteColor.withValues(alpha: 0.70) : kBlackColor.withValues(alpha: 0.54),
            ),
            dropdownColor: isDark ? kGreyColor.withValues(alpha: 0.8) : kWhiteColor,
            items: [
              _buildDropdownItem('Today', DateFilterOption.today, isDark),
              _buildDropdownItem(
                  'Yesterday', DateFilterOption.yesterday, isDark),
              _buildDropdownItem(
                  'Last 7 Days', DateFilterOption.last7Days, isDark),
              _buildDropdownItem(
                  'Last 10 Days', DateFilterOption.last10Days, isDark),
              _buildDropdownItem(
                  'Last 30 Days', DateFilterOption.last30Days, isDark),
              _buildDropdownItem(
                  'This Month', DateFilterOption.thisMonth, isDark),
              _buildDropdownItem(
                  'Last Month', DateFilterOption.lastMonth, isDark),
              _buildDropdownItem(
                  'Custom Range', DateFilterOption.custom, isDark),
            ],
            onChanged: (value) {
              if (value != null) {
                onOptionChanged(value);
                if (value == DateFilterOption.custom &&
                    onCustomDateSelected != null) {
                  _showCustomDatePicker(context);
                }
              }
            },
          ),
          if (selectedOption == DateFilterOption.custom &&
              customStartDate != null &&
              customEndDate != null)
            Padding(
              padding: EdgeInsets.only(left: 8),
              child: GestureDetector(
                onTap: () => _showCustomDatePicker(context),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.calendar_today,
                      size: 14,
                      color: isDark ? kWhiteColor.withValues(alpha: 0.70) : kBlackColor.withValues(alpha: 0.54),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${_formatDate(customStartDate!)} - ${_formatDate(customEndDate!)}',
                      style: TextStyle(
                        fontSize: fontSize - 1,
                        color: isDark ? kWhiteColor.withValues(alpha: 0.70) : kBlackColor.withValues(alpha: 0.54),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  DropdownMenuItem<DateFilterOption> _buildDropdownItem(
      String label, DateFilterOption value, bool isDark) {
    return DropdownMenuItem(
      value: value,
      child: Text(
        label,
        style: TextStyle(
          color: isDark ? kWhiteColor.withValues(alpha: 0.70) : kBlackColor.withValues(alpha: 0.54),
        ),
      ),
    );
  }

  void _showCustomDatePicker(BuildContext context) async {
    final now = DateTime.now();
    DateTime? startDate =
        customStartDate ?? now.subtract(const Duration(days: 7));
    DateTime? endDate = customEndDate ?? now;

    // Show date range picker (select start date first, then end date)
    final pickedStartDate = await showDatePicker(
      context: context,
      initialDate: startDate,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: isDark ? kBlueColor : kBlueColor,
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedStartDate != null) {
      final pickedEndDate = await showDatePicker(
        context: context,
        initialDate:
            endDate.isBefore(pickedStartDate) ? pickedStartDate : endDate,
        firstDate: pickedStartDate,
        lastDate: now,
        builder: (context, child) {
          return Theme(
            data: Theme.of(context).copyWith(
              colorScheme: ColorScheme.light(
                primary: isDark ? kBlueColor : kBlueColor,
              ),
            ),
            child: child!,
          );
        },
      );

      if (pickedEndDate != null && onCustomDateSelected != null) {
        onCustomDateSelected!(pickedStartDate, pickedEndDate);
      }
    }
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  // Helper method to get date range from option
  static Map<String, DateTime> getDateRange(DateFilterOption option) {
    final now = DateTime.now();
    DateTime startDate;
    DateTime endDate = DateTime(now.year, now.month, now.day, 23, 59, 59);

    switch (option) {
      case DateFilterOption.today:
        startDate = DateTime(now.year, now.month, now.day, 0, 0, 0);
        break;
      case DateFilterOption.yesterday:
        final yesterday = now.subtract(const Duration(days: 1));
        startDate =
            DateTime(yesterday.year, yesterday.month, yesterday.day, 0, 0, 0);
        endDate = DateTime(
            yesterday.year, yesterday.month, yesterday.day, 23, 59, 59);
        break;
      case DateFilterOption.last7Days:
        startDate = now.subtract(const Duration(days: 7));
        startDate =
            DateTime(startDate.year, startDate.month, startDate.day, 0, 0, 0);
        break;
      case DateFilterOption.last10Days:
        startDate = now.subtract(const Duration(days: 10));
        startDate =
            DateTime(startDate.year, startDate.month, startDate.day, 0, 0, 0);
        break;
      case DateFilterOption.last30Days:
        startDate = now.subtract(const Duration(days: 30));
        startDate =
            DateTime(startDate.year, startDate.month, startDate.day, 0, 0, 0);
        break;
      case DateFilterOption.thisMonth:
        startDate = DateTime(now.year, now.month, 1, 0, 0, 0);
        break;
      case DateFilterOption.lastMonth:
        final lastMonth = DateTime(now.year, now.month - 1, 1);
        startDate = DateTime(lastMonth.year, lastMonth.month, 1, 0, 0, 0);
        endDate = DateTime(lastMonth.year, lastMonth.month + 1, 0, 23, 59, 59);
        break;
      case DateFilterOption.custom:
        // Custom dates should be passed separately
        startDate = now.subtract(const Duration(days: 7));
        break;
    }

    return {
      'start': startDate,
      'end': endDate,
    };
  }
}
