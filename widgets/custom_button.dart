import 'dart:ui';

import 'package:flutter/material.dart';

import '../constants.dart';
import '../global/global_functions.dart';
import '../global/global_vars.dart';

/// Style for [CustomButton]. Order screens use [neutral] or [glass] for a
/// professional black/white/glass look; rest of app keeps [primary] (blue).
enum CustomButtonStyle {
  primary,
  neutral,
  glass,
}

class CustomButton extends StatelessWidget {
  const CustomButton({
    Key? key,
    this.padding,
    this.margin,
    required this.onTap,
    required this.widget,
    this.borderRadius,
    this.color,
    this.borderColor,
    this.tooltip,
    this.width,
    this.style = CustomButtonStyle.primary,
  }) : super(key: key);
  final double? padding;
  final double? margin;
  final double? borderRadius;
  final Widget? widget;
  final VoidCallback onTap;
  final Color? color;
  final Color? borderColor;
  final String? tooltip;
  /// When null, uses half screen width. Use [double.infinity] to fill parent (e.g. inside [Expanded]).
  final double? width;
  final CustomButtonStyle style;

  @override
  Widget build(BuildContext context) {
    final adminRadius = double.tryParse(
          getLocalAdministrationByName(buttonBorderRadiusKey)?[
                  "administrationValue"]
              ?.toString()
              .trim() ??
              '',
        ) ??
        5;
    final effectiveRadius =
        (borderRadius ?? adminRadius).clamp(0.0, 60.0).toDouble();
    final radius = BorderRadius.circular(effectiveRadius);

    final Widget buttonWidget = _buildButtonChild(
      context,
      radius,
      effectiveRadius,
    );

    if (tooltip != null && tooltip!.isNotEmpty) {
      return Tooltip(
        message: tooltip!,
        preferBelow: false,
        verticalOffset: 20,
        decoration: BoxDecoration(
          color: kBlackColor.withValues(alpha: 0.87),
          borderRadius: BorderRadius.circular(5),
        ),
        textStyle: const TextStyle(
          color: kWhiteColor,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
        child: buttonWidget,
      );
    }
    return buttonWidget;
  }

  Widget _buildButtonChild(
    BuildContext context,
    BorderRadius radius,
    double effectiveRadius,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    if (style == CustomButtonStyle.glass) {
      return _buildGlassButton(context, radius, effectiveRadius, isDark);
    }

    if (style == CustomButtonStyle.neutral) {
      final bg = color ?? colorScheme.surfaceContainerHighest;
      final border = borderColor ?? colorScheme.outline.withValues(alpha: 0.3);
      return GestureDetector(
        onTap: onTap,
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: margin ?? 0),
          padding: EdgeInsets.symmetric(vertical: padding ?? 15),
          width: width ?? getWidth(context) / 2,
          decoration: BoxDecoration(
            border: Border.all(width: 1, color: border),
            color: bg,
            borderRadius: radius,
          ),
          child: Center(child: widget),
        ),
      );
    }

    // primary (default)
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: margin ?? 0),
        padding: EdgeInsets.symmetric(vertical: padding ?? 15),
        width: width ?? getWidth(context) / 2,
        decoration: BoxDecoration(
          border: Border.all(
            width: 1,
            color: borderColor ?? kTransparentColor,
          ),
          color: color ?? kPrimaryColor,
          borderRadius: radius,
        ),
        child: Center(child: widget),
      ),
    );
  }

  Widget _buildGlassButton(
    BuildContext context,
    BorderRadius radius,
    double effectiveRadius,
    bool isDark,
  ) {
    final borderColor = isDark
        ? kWhiteColor.withValues(alpha: 0.18)
        : kWhiteColor.withValues(alpha: 0.45);
    final fillTop = isDark
        ? kWhiteColor.withValues(alpha: 0.12)
        : kWhiteColor.withValues(alpha: 0.28);
    final fillBottom = isDark
        ? kWhiteColor.withValues(alpha: 0.04)
        : kWhiteColor.withValues(alpha: 0.12);

    return Container(
      margin: EdgeInsets.symmetric(horizontal: margin ?? 0),
      width: width ?? getWidth(context) / 2,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: kBlackColor.withValues(alpha: isDark ? 0.28 : 0.10),
            blurRadius: isDark ? 24 : 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Material(
            color: kTransparentColor,
            child: InkWell(
              borderRadius: radius,
              onTap: onTap,
              splashColor: kWhiteColor.withValues(alpha: isDark ? 0.08 : 0.12),
              highlightColor:
                  kWhiteColor.withValues(alpha: isDark ? 0.04 : 0.06),
              child: Container(
                padding: EdgeInsets.symmetric(vertical: padding ?? 15),
                decoration: BoxDecoration(
                  borderRadius: radius,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [fillTop, fillBottom],
                  ),
                  border: Border.all(color: borderColor, width: 1.0),
                ),
                child: Center(child: widget),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
