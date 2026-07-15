import 'package:flutter/material.dart';
import '../../constants.dart';
import '../../global/global_vars.dart';

/// Shared POS numeric keypad (responsive, Square-style)
///
/// - Grid: 1-9, backspace, 0, decimal
/// - Backspace long-press clears all
/// - Fully constraint-driven: fits whatever space parent gives
class PosNumericKeypad extends StatelessWidget {
  const PosNumericKeypad({
    super.key,
    required this.controller,
    required this.onChanged,
    this.enabled = true,
    this.showDecimal = true,
    this.dense = false,
    this.margin,
    this.fontSize,
  });

  final TextEditingController controller;
  final VoidCallback onChanged;
  final bool enabled;
  final bool showDecimal;
  final bool dense;
  final EdgeInsets? margin;
  final double? fontSize;

  bool _hasDot(String s) => s.contains('.');

  void _appendDigit(int n) {
    final t = controller.text;
    if (t.trim() == '0') {
      controller.text = n.toString();
    } else {
      controller.text = '$t$n';
    }
    onChanged();
  }

  void _backspace() {
    final t = controller.text;
    if (t.isEmpty) return;
    controller.text = t.substring(0, t.length - 1);
    onChanged();
  }

  void _clearAll() {
    controller.text = '';
    onChanged();
  }

  void _appendDecimal() {
    final t = controller.text;
    if (_hasDot(t)) return;
    controller.text = t.isEmpty ? '0.' : '$t.';
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final outerMargin = margin ?? EdgeInsets.zero;
    final baseGap = dense ? 4.0 : 6.0; // tighter spacing

    // Match your existing intent:
    // - light mode: dark keys + white text
    // - dark mode: light keys + dark text
    final keyBg = isDarkMode ? kWhiteColor : kBlackColor;
    final keyFg = isDarkMode ? kBlackColor : kWhiteColor;

    return Container(
      margin: outerMargin,
      child: LayoutBuilder(
        builder: (context, constraints) {
          const rows = 4;
          const cols = 3;

          final maxW =
              constraints.maxWidth.isFinite ? constraints.maxWidth : 360.0;

          // If height is unbounded, derive a compact height from width
          // so we don't create a giant keypad that overflows in Columns.
          final hasBoundedHeight = constraints.maxHeight.isFinite;

          final gap = baseGap;
          final keyW = (maxW - gap * (cols - 1)) / cols;

          final keyH = hasBoundedHeight
              ? ((constraints.maxHeight - gap * (rows - 1)) / rows)
                  .clamp(34.0, 120.0)
              : (keyW * 0.70).clamp(34.0, 120.0);

          final totalH = (keyH * rows) + (gap * (rows - 1));

          Widget key({
            required String label,
            required VoidCallback onTap,
            VoidCallback? onLongPress,
            bool isAction = false,
            bool disabledVisual = false,
          }) {
            final bg = isAction ? kPrimaryColor : keyBg;
            final fg = isAction ? kWhiteColor : keyFg;
            final radius = BorderRadius.circular(dense ? 10 : 14);

            return SizedBox(
              height: keyH,
              child: Material(
                color: kTransparentColor,
                child: InkWell(
                  borderRadius: radius,
                  onTap: enabled ? onTap : null,
                  onLongPress: enabled ? onLongPress : null,
                  child: Ink(
                    decoration: BoxDecoration(
                      borderRadius: radius,
                      color: disabledVisual ? bg.withValues(alpha: 0.35) : bg,
                      boxShadow: dense
                          ? null
                          : [
                              BoxShadow(
                                color: kBlackColor.withValues(alpha: 0.10),
                                blurRadius: 10,
                                offset: const Offset(0, 6),
                              ),
                            ],
                      border: Border.all(
                        color: fg.withValues(alpha: 0.10),
                        width: 1,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize: fontSize ?? (dense ? 18 : 22),
                          fontWeight: FontWeight.w800,
                          color: fg,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }

          Widget row(List<Widget> children) {
            return Row(
              children: [
                for (int i = 0; i < children.length; i++) ...[
                  Expanded(child: children[i]),
                  if (i != children.length - 1) SizedBox(width: gap),
                ],
              ],
            );
          }

          final keypad = Column(
            children: [
              row([
                key(label: '1', onTap: () => _appendDigit(1)),
                key(label: '2', onTap: () => _appendDigit(2)),
                key(label: '3', onTap: () => _appendDigit(3)),
              ]),
              SizedBox(height: gap),
              row([
                key(label: '4', onTap: () => _appendDigit(4)),
                key(label: '5', onTap: () => _appendDigit(5)),
                key(label: '6', onTap: () => _appendDigit(6)),
              ]),
              SizedBox(height: gap),
              row([
                key(label: '7', onTap: () => _appendDigit(7)),
                key(label: '8', onTap: () => _appendDigit(8)),
                key(label: '9', onTap: () => _appendDigit(9)),
              ]),
              SizedBox(height: gap),
              row([
                key(
                  label: '⌫',
                  onTap: _backspace,
                  onLongPress: _clearAll,
                  isAction: true,
                ),
                key(label: '0', onTap: () => _appendDigit(0)),
                key(
                  label: '.',
                  onTap: showDecimal ? _appendDecimal : () {},
                  disabledVisual: !showDecimal,
                ),
              ]),
            ],
          );

          // If height is bounded, just expand to fill and compute keyH from it.
          // If height is unbounded, use the computed totalH to avoid overflow.
          return hasBoundedHeight ? keypad : SizedBox(height: totalH, child: keypad);
        },
      ),
    );
  }
}

