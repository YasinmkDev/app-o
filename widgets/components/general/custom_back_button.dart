import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';

import '../../../constants.dart';
import '../../animations/pop_out_in_widget_amination.dart';

class BackButtonWide extends StatelessWidget {
  const BackButtonWide({
    super.key,
    this.width,
    required this.onPressed,
    this.padding = 10,
    this.buttonHeight,
  });

  final double? width;
  final VoidCallback onPressed;
  final double padding;
  final double? buttonHeight;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;

    // Compact height; app button radius from constants
    const double kButtonHeight = 44.0;
    final double resolvedHeight = buttonHeight ?? kButtonHeight;
    final BorderRadius radius = appButtonRadius;

    final Color borderColor = isDark
        ? kWhiteColor.withValues(alpha: 0.12)
        : kBlackColor.withValues(alpha: 0.1);

    final Color glassFill = isDark
        ? kWhiteColor.withValues(alpha: 0.08)
        : kWhiteColor.withValues(alpha: 0.18);

    final Color glassHighlight = isDark
        ? kWhiteColor.withValues(alpha: 0.06)
        : kWhiteColor.withValues(alpha: 0.12);

    final Color textColor = theme.colorScheme.onSurface;
    final Color iconColor = theme.colorScheme.onSurface;

    final Color shadowColor = isDark
        ? kBlackColor.withValues(alpha: 0.35)
        : kBlackColor.withValues(alpha: 0.08);

    final Widget content = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: 14,
        vertical: padding.clamp(4.0, 8.0),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(
            Icons.arrow_back_rounded,
            color: iconColor,
            size: 20,
          ),
          const SizedBox(width: 8),
          LocaleText(
            "Back",
            maxLines: 1,
            overflow: TextOverflow.visible,
            style: theme.textTheme.labelLarge?.copyWith(
              color: textColor,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.2,
            ) ?? TextStyle(
              color: textColor,
              fontWeight: FontWeight.w600,
              fontSize: 14,
              letterSpacing: -0.2,
            ),
          ),
        ],
      ),
    );

    return PopOutWidget(
      child: Container(
        width: width,
        height: resolvedHeight,
        constraints: BoxConstraints(minWidth: resolvedHeight * 1.2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          color: theme.colorScheme.surfaceContainerHighest,
          border: Border.all(
            color: theme.colorScheme.outline.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Material(
          color: kTransparentColor,
          child: InkWell(
            borderRadius: BorderRadius.circular(6),
            onTap: onPressed,
            splashColor: theme.colorScheme.onSurface.withValues(alpha: 0.06),
            highlightColor: theme.colorScheme.onSurface.withValues(alpha: 0.04),
            child: content,
          ),
        ),
      ),
    );
  }
}