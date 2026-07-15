import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';

import '../constants.dart';

/// A reusable widget that displays localized text with an optional tooltip
class ReusableLocaleTextWithToolTip extends StatelessWidget {
  const ReusableLocaleTextWithToolTip({
    Key? key,
    required this.textKey,
    this.tooltip,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.textDirection,
  }) : super(key: key);

  /// The localization key for the text
  final String textKey;

  /// Optional tooltip message. If null, no tooltip will be shown.
  /// Can be a localization key or plain text
  final String? tooltip;

  /// Text style. Defaults to textNormalBlackStyle if not provided
  final TextStyle? style;

  /// Text alignment
  final TextAlign? textAlign;

  /// Maximum number of lines
  final int? maxLines;

  /// Text overflow behavior
  final TextOverflow? overflow;

  /// Text direction
  final TextDirection? textDirection;

  @override
  Widget build(BuildContext context) {
    final textWidget = LocaleText(
      textKey,
      style: style ?? textNormalBlackStyle,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      textDirection: textDirection,
    );

    // If tooltip is provided, wrap with Tooltip
    if (tooltip != null && tooltip!.isNotEmpty) {
      // Try to get localized tooltip, fallback to plain text
      final tooltipMessage = Locales.string(context, tooltip!) ?? tooltip!;
      
      return Tooltip(
        message: tooltipMessage,
        preferBelow: false,
        verticalOffset: 20,
        decoration: BoxDecoration(
          color: kBlackColor.withValues(alpha: 0.87),
          borderRadius: BorderRadius.circular(8),
        ),
        textStyle: const TextStyle(
          color: kWhiteColor,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
        child: textWidget,
      );
    }

    // Return text without tooltip
    return textWidget;
  }
}

