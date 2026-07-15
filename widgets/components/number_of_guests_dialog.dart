import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../constants.dart';

/// Centered “number of guests” picker (matches New Order / Tables flow).
///
/// - **Title**: black in light theme, white in dark theme.
/// - **Actions**: Cancel (left), OK (right). Filled buttons: black/white in light
///   theme, white/black in dark theme.
/// - Returns the chosen count on OK, or `null` on Cancel.
Future<int?> showNumberOfGuestsDialog({
  required BuildContext context,
  required int initialCount,
  int minCount = 1,
}) {
  return showDialog<int>(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) {
      return _NumberOfGuestsDialog(
        initialCount: initialCount,
        minCount: minCount,
      );
    },
  );
}

class _NumberOfGuestsDialog extends StatefulWidget {
  final int initialCount;
  final int minCount;

  const _NumberOfGuestsDialog({
    required this.initialCount,
    required this.minCount,
  });

  @override
  State<_NumberOfGuestsDialog> createState() => _NumberOfGuestsDialogState();
}

class _NumberOfGuestsDialogState extends State<_NumberOfGuestsDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    final start = widget.initialCount < widget.minCount
        ? widget.minCount
        : widget.initialCount;
    _controller = TextEditingController(text: start.toString());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  int _parsed() {
    return int.tryParse(_controller.text.trim()) ?? widget.minCount;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final titleColor = isDark ? kWhiteColor : kBlackColor;
    final iconColor = isDark ? kWhiteColor : kBlackColor.withValues(alpha: 0.87);
    final fieldBorder = isDark ? kGreyColor.withValues(alpha: 0.4) : kGreyColor.withValues(alpha: 0.6);
    final btnBg = isDark ? kWhiteColor : kBlackColor;
    final btnFg = isDark ? kBlackColor : kWhiteColor;

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      backgroundColor: theme.colorScheme.surface,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LocaleText(
                'Number of guests',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: () {
                      final v = _parsed();
                      if (v > widget.minCount) {
                        setState(() => _controller.text = (v - 1).toString());
                      }
                    },
                    icon: FaIcon(
                      FontAwesomeIcons.minus,
                      color: iconColor,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 110,
                    height: 48,
                    child: TextField(
                      controller: _controller,
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurface,
                      ),
                      decoration: InputDecoration(
                        contentPadding: EdgeInsets.zero,
                        border: OutlineInputBorder(
                          borderRadius: appSurfaceRadius,
                          borderSide: BorderSide(
                            color: fieldBorder.withValues(alpha: 0.55),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: appSurfaceRadius,
                          borderSide: BorderSide(
                            color: fieldBorder.withValues(alpha: 0.55),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: appSurfaceRadius,
                          borderSide: BorderSide(
                            color: fieldBorder,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () {
                      final v = _parsed();
                      setState(() => _controller.text = (v + 1).toString());
                    },
                    icon: FaIcon(
                      FontAwesomeIcons.plus,
                      color: iconColor,
                      size: 18,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: theme.colorScheme.onSurface,
                        side: BorderSide(
                          color: isDark
                              ? kGreyColor.withValues(alpha: 0.5)
                              : kGreyColor.withValues(alpha: 0.4),
                          width: 1.5,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: appSurfaceRadius,
                        ),
                      ),
                      onPressed: () => Navigator.of(context).pop(null),
                      child: LocaleText(
                        'Cancel',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.colorScheme.primary,
                        foregroundColor: theme.colorScheme.onPrimary,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: appSurfaceRadius,
                        ),
                      ),
                      onPressed: () {
                        var v = _parsed();
                        if (v < widget.minCount) v = widget.minCount;
                        Navigator.of(context).pop(v);
                      },
                      child: LocaleText(
                        'ok',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: theme.colorScheme.onPrimary,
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
    );
  }
}
