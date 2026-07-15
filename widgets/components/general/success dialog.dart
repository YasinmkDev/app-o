// global_functions.dart
import 'package:flutter/material.dart';
import 'package:resturantpos/constants.dart';

void showSuccess(String message, BuildContext context, {Duration duration = const Duration(seconds: 2)}) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  // High contrast: green in light mode, dark grey in dark mode — text always bright white
  const textColor = Color(0xFFFFFFFF);
  final backgroundColor = isDark
      ? const Color(0xFF2E7D32)
      : kGreenColor;

  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Material(
        type: MaterialType.transparency,
        child: Row(
          children: [
            Icon(Icons.check_circle_rounded, color: textColor, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  color: textColor,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
      behavior: SnackBarBehavior.floating,
      backgroundColor: backgroundColor,
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      duration: duration,
      margin: EdgeInsets.all(12),
    ),
  );
}