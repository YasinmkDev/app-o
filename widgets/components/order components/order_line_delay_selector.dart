import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';

import '../../../constants.dart';

/// Preset delay options in minutes.
const List<int> _delayPresets = [5, 10, 15, 20, 30, 60, 90, 120];

/// Fallback labels when locale key is missing (English).
String _delayLabel(int minutes) {
  if (minutes == 60) return '1 hr';
  if (minutes == 90) return '1.5 hr';
  if (minutes == 120) return '2 hr';
  return '$minutes min';
}

/// Order line delay selector: card grid of presets (5min, 10min, … 2hr) and optional "No delay".
/// Shows selected delay clearly. Single selection.
class OrderLineDelaySelector extends StatelessWidget {
  const OrderLineDelaySelector({
    Key? key,
    required this.selectedMinutes,
    required this.onChanged,
  }) : super(key: key);

  /// Currently selected delay in minutes, or null for "no delay".
  final int? selectedMinutes;
  final void Function(int? minutes) onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final labelColor = isDark
        ? theme.colorScheme.onSurface.withValues(alpha: 0.95)
        : theme.colorScheme.onSurface;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            LocaleText(
              'delay',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: labelColor,
              ),
            ),
            const SizedBox(width: 8),
            if (selectedMinutes != null)
              Expanded(
                child: Text(
                  Locales.string(context, 'selected_delay') + ': ' + _delayLabel(selectedMinutes!),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: kPrimaryColor,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _DelayCard(
              label: Locales.string(context, 'no_delay').isNotEmpty
                  ? Locales.string(context, 'no_delay')
                  : 'No delay',
              minutes: null,
              isSelected: selectedMinutes == null,
              onTap: () => onChanged(null),
            ),
            ..._delayPresets.map((minutes) {
              return _DelayCard(
                label: _delayLabel(minutes),
                minutes: minutes,
                isSelected: selectedMinutes == minutes,
                onTap: () => onChanged(minutes),
              );
            }),
          ],
        ),
      ],
    );
  }
}

class _DelayCard extends StatelessWidget {
  const _DelayCard({
    Key? key,
    required this.label,
    required this.minutes,
    required this.isSelected,
    required this.onTap,
  }) : super(key: key);

  final String label;
  final int? minutes;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected
          ? kPrimaryColor
          : kGreyColor.withValues(alpha: 0.08),
      borderRadius: appButtonRadius,
      child: InkWell(
        onTap: onTap,
        borderRadius: appButtonRadius,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeInOut,
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: kPaddingSmall),
          decoration: BoxDecoration(
            borderRadius: appButtonRadius,
            border: Border.all(
              color: isSelected
                  ? kPrimaryColor.withValues(alpha: 0.8)
                  : kGreyColor.withValues(alpha: 0.3),
              width: isSelected ? 2 : 1,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: kPrimaryColor.withValues(alpha: 0.15),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
              color: isSelected
                  ? Colors.white
                  : (Theme.of(context).brightness == Brightness.dark
                      ? kGreyColor.withValues(alpha: 0.3)
                      : kGreyColor.withValues(alpha: 0.7)),
            ),
          ),
        ),
      ),
    );
  }
}
