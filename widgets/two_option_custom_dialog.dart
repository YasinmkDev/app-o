import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants.dart';
import 'custom_button.dart';

class TwoOptionCustomDialog extends StatelessWidget {
  final VoidCallback leftButtonPressed;
  final VoidCallback rightButtonPressed;
  final String leftButtonText;
  final String rightButtonText;
  static const double _buttonHeight = 50;
  const TwoOptionCustomDialog(
      {super.key,
      required this.leftButtonPressed,
      required this.rightButtonPressed,
      required this.leftButtonText,
      required this.rightButtonText});
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final r = appButtonRadius;

    final dialogMaxWidth =
        MediaQuery.of(context).size.width < 420 ? 340.0 : 420.0;
    final surface = cs.surfaceContainerHighest;
    final border = cs.outline.withValues(alpha: 0.22);
    return Dialog(
      insetPadding: EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      shadowColor: kTransparentColor,
      backgroundColor: kTransparentColor,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: dialogMaxWidth),
        child: ClipRRect(
          borderRadius: r,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: surface.withValues(alpha: 0.88),
                borderRadius: r,
                border: Border.all(color: border, width: 1),
                boxShadow: [
                  BoxShadow(
                    color: cs.shadow.withValues(alpha: 0.18),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Padding(
                padding: EdgeInsets.fromLTRB(14, 14, 14, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: cs.onSurfaceVariant.withValues(alpha: 0.85),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: LocaleText(
                            "Please choose an option",
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: tt.titleMedium?.copyWith(
                              color: cs.onSurface,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.2,
                              fontSize: 16.h,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: _buttonHeight,
                            child: OutlinedButton(
                              onPressed: leftButtonPressed,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: cs.onSurface,
                                side: BorderSide(
                                  color: border,
                                  width: 1.5,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: r.topLeft == Radius.zero
                                      ? BorderRadius.circular(10)
                                      : BorderRadius.all(r.topLeft),
                                ),
                                padding: EdgeInsets.zero,
                              ),
                              child: LocaleText(
                                leftButtonText,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: tt.labelLarge?.copyWith(
                                  color: cs.onSurface,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: SizedBox(
                            height: _buttonHeight,
                            child: ElevatedButton(
                              onPressed: rightButtonPressed,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: cs.primary,
                                foregroundColor: cs.onPrimary,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: r.topLeft == Radius.zero
                                      ? BorderRadius.circular(10)
                                      : BorderRadius.all(r.topLeft),
                                ),
                                padding: EdgeInsets.zero,
                              ),
                              child: LocaleText(
                                rightButtonText,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: tt.labelLarge?.copyWith(
                                  color: cs.onPrimary,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
