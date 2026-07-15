import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:resturantpos/constants.dart';

class NumberKeyboard extends StatelessWidget {
  final TextEditingController textEditingController;
  final VoidCallback onLoginTapped;
  final bool isLogin;

  /// Optional UI tuning
  final double? fontSize;        // default auto
  final bool? isLoading;         // for the Login button spinner
  final double? height;          // set fixed height when you want a smaller keypad (e.g. 160–220)
  final String? actionLabel;     // label for the action key (defaults to 'Login', e.g. 'Enter')
  final int? maxLength;          // maximum number of characters allowed

  const NumberKeyboard({
    super.key,
    required this.textEditingController,
    required this.onLoginTapped,
    required this.isLogin,
    this.isLoading,
    this.fontSize,
    this.height,
    this.actionLabel,
    this.maxLength,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height, // if null it expands to parent constraints
      child: LayoutBuilder(
        builder: (context, c) {
          // derive compact sizes that look good on any screen
          final h = (height ?? c.maxHeight).isFinite ? (height ?? c.maxHeight) : 220.0;
          final gap = 8.0;
          final rows = 4;
          final keyHeight = (h - (rows - 1) * gap) / rows;

          final cs = Theme.of(context).colorScheme;
          return Column(
            children: [
              _row(cs, ['1','2','3'], keyHeight, gap),
              SizedBox(height: gap),
              _row(cs, ['4','5','6'], keyHeight, gap),
              SizedBox(height: gap),
              _row(cs, ['7','8','9'], keyHeight, gap),
              SizedBox(height: gap),
              isLogin
                  ? _row(cs, ['⌫','0','Login'], keyHeight, gap)
                  : _row(cs, ['⌫','0'], keyHeight, gap),
            ],
          );
        },
      ),
    );
  }

  Widget _row(ColorScheme cs, List<String> labels, double keyHeight, double gap) {
    return Row(
      children: [
        for (int i = 0; i < labels.length; i++) ...[
          Expanded(child: _key(cs, labels[i], keyHeight)),
          if (i != labels.length - 1) SizedBox(width: gap),
        ]
      ],
    );
  }

  Widget _key(ColorScheme cs, String label, double keyHeight) {
    final isLoginKey = label == 'Login';
    final isBack = label == '⌫';

    // Three visual roles, all derived from the theme:
    // - Login  : filled primary (the affirmative action)
    // - ⌫      : muted/destructive-neutral
    // - digits : elevated surface
    final Color bg;
    final Color fg;
    final Color borderColor;
    if (isLoginKey) {
      bg = cs.primary;
      fg = cs.onPrimary;
      borderColor = cs.primary;
    } else if (isBack) {
      bg = cs.surfaceContainerHighest;
      fg = cs.onSurfaceVariant;
      borderColor = cs.outlineVariant.withValues(alpha: 0.6);
    } else {
      bg = cs.surface;
      fg = cs.onSurface;
      borderColor = cs.outlineVariant.withValues(alpha: 0.6);
    }

    return SizedBox(
      height: keyHeight,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        elevation: isLoginKey ? 2 : 1,
        shadowColor: kBlackColor.withValues(alpha: 0.18),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          splashColor: (isLoginKey ? cs.onPrimary : cs.primary).withValues(alpha: 0.12),
          highlightColor:
              (isLoginKey ? cs.onPrimary : cs.primary).withValues(alpha: 0.06),
          onLongPress: isBack ? () => textEditingController.clear() : null,
          onTap: () {
            if (label == 'Login') {
              if (isLogin) onLoginTapped();
              return;
            }
            if (label == '⌫') {
              final t = textEditingController.text;
              if (t.isNotEmpty) {
                textEditingController.text = t.substring(0, t.length - 1);
              }
              return;
            }
            if (label.isNotEmpty && int.tryParse(label) != null) {
              if (maxLength != null && textEditingController.text.length >= maxLength!) {
                return;
              }
              textEditingController.text += label;
            }
          },
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: borderColor, width: 1),
            ),
            alignment: Alignment.center,
            child: _keyChild(label, fg),
          ),
        ),
      ),
    );
  }

  Widget _keyChild(String label, Color fg) {
    final numStyle = TextStyle(
      fontWeight: FontWeight.w700,
      fontSize: fontSize ?? 22,
      color: fg,
      letterSpacing: .5,
    );

    if (label == 'Login') {
      return isLoading == true
          ? CupertinoActivityIndicator(radius: 12, color: fg)
          : Text(actionLabel ?? 'Login',
              style: numStyle.copyWith(
                  fontSize: (fontSize ?? 18), fontWeight: FontWeight.w800));
    }
    if (label == '⌫') {
      return Icon(Icons.backspace_outlined, color: fg, size: (fontSize ?? 22) + 2);
    }
    return Text(label, style: numStyle);
  }
}
