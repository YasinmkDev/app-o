import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';

import '../../../constants.dart';
import '../../../models/item.dart';
import '../../custom_button.dart';
import '../../number_keyboard.dart';
import '../../reusable_input.dart';

/// ---------- small helpers (titles, sections, actions) ----------

class _DialogShell extends StatelessWidget {
  const _DialogShell({
    required this.title,
    required this.content,
    required this.actions,
    this.maxWidth = 600,
    this.maxHeightFactor = 0.82,
  });

  final Widget title;
  final Widget content;
  final List<Widget> actions;
  final double maxWidth;
  final double maxHeightFactor;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final maxH = size.height * maxHeightFactor;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: EdgeInsets.symmetric(horizontal: kPaddingMedium, vertical: 24),
      contentPadding: EdgeInsets.zero,
      titlePadding: EdgeInsets.zero,
      actionsPadding: EdgeInsets.only(left: 16, right: 16, bottom: 16),
      content: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxWidth,
          // let content scroll if it wants; we control inner heights
          maxHeight: maxH,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Title bar
            Container(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: DefaultTextStyle.merge(
                style: Theme.of(context).textTheme.titleMedium!.copyWith(
                  fontWeight: FontWeight.w700,
                  color: kTextColor,
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, size: 20),
                    const SizedBox(width: 8),
                    Expanded(child: title),
                  ],
                ),
              ),
            ),

            // Body
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: content,
              ),
            ),

            // Divider above actions
            const Divider(height: 1),
            const SizedBox(height: 10),
          ],
        ),
      ),
      actions: [
        Expanded(
          child: Row(
            children: actions
                .expand((w) => [Expanded(child: w), const SizedBox(width: 12)])
                .toList()
              ..removeLast(),
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;
  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Text(
        text,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w700,
          color: kTextColor,
        ),
      )
    ]);
  }
}

/// ---------- inset value field (pit look) ----------

class _InsetFieldBox extends StatelessWidget {
  const _InsetFieldBox({
    required this.value,
    this.baseColor,
  });

  final String value;
  final Color? baseColor;

  @override
  Widget build(BuildContext context) {
    const double radius = 12.0;
    const double height = 50.0;
    EdgeInsets padding = EdgeInsets.symmetric(horizontal: kPaddingMedium, vertical: kPaddingSmall);
    const TextStyle? textStyle = null;
    
    final r = Radius.circular(radius);
    final fill = baseColor ?? const Color(0xFF941227);

    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _InnerConcavePainter(
          radius: r,
          base: fill,
          lightColor: kWhiteColor.withValues(alpha: 0.35),
          darkColor: kBlackColor.withValues(alpha: 0.50),
          blur: 8,
          offset: const Offset(2, 2),
        ),
        child: Padding(
          padding: padding,
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textStyle ??
                  const TextStyle(
                    color: kWhiteColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    letterSpacing: .2,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InnerConcavePainter extends CustomPainter {
  _InnerConcavePainter({
    required this.radius,
    required this.base,
    required this.lightColor,
    required this.darkColor,
    required this.blur,
    required this.offset,
  });

  final Radius radius;
  final Color base;
  final Color lightColor;
  final Color darkColor;
  final double blur;
  final Offset offset;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, radius);

    final bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [_tint(base, 0.07), _tint(base, -0.07)],
      ).createShader(rect);
    canvas.drawRRect(rrect, bgPaint);

    _drawInnerShadow(canvas: canvas, rect: rect, rrect: rrect, color: darkColor, blurSigma: blur, shift: offset);
    _drawInnerShadow(canvas: canvas, rect: rect, rrect: rrect, color: lightColor, blurSigma: blur * 0.8, shift: -offset);

    final border = Paint()
      ..color = kWhiteColor.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawRRect(rrect.deflate(0.5), border);
  }

  void _drawInnerShadow({
    required Canvas canvas,
    required Rect rect,
    required RRect rrect,
    required Color color,
    required double blurSigma,
    required Offset shift,
  }) {
    canvas.saveLayer(rect, Paint());
    final shadowPaint = Paint()
      ..color = color
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, blurSigma);

    canvas.save();
    canvas.translate(shift.dx, shift.dy);
    canvas.drawRRect(rrect, shadowPaint);
    canvas.restore();

    final cutout = Paint()..blendMode = BlendMode.dstOut;
    canvas.drawRRect(rrect, cutout);
    canvas.restore();
  }

  Color _tint(Color c, double amount) {
    final hsl = HSLColor.fromColor(c);
    return hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0)).toColor();
  }

  @override
  bool shouldRepaint(covariant _InnerConcavePainter old) =>
      old.base != base ||
          old.lightColor != lightColor ||
          old.darkColor != darkColor ||
          old.blur != blur ||
          old.offset != offset ||
          old.radius != radius;
}

/// ===============================================================
/// 1) REQUIRE QUANTITY
/// ===============================================================

void showRequireQuantityDialog({
  required BuildContext context,
  required VoidCallback onTap,
  required TextEditingController txtQuantity,
}) {
  final size = MediaQuery.of(context).size;
  final isNarrow = size.width < 600;

  showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (_) {
      return _DialogShell(
        title: LocaleText('Enter quantity'),
        maxWidth: 520,
        maxHeightFactor: 0.9,
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _SectionTitle("Quantity"),
            const SizedBox(height: 8),
            ReusableInput(
              borderRadius: 12,
              controller: txtQuantity,
              labelText: "Quantity",
            ),
            const SizedBox(height: 16),
            const _SectionTitle("Keypad"),
            const SizedBox(height: 8),
            SizedBox(
              height: 280,
              width: isNarrow ? double.infinity : size.width / 3,
              child: NumberKeyboard(
                textEditingController: txtQuantity,
                isLogin: false,
                onLoginTapped: () {},
              ),
            ),
          ],
        ),
        actions: [
          CustomButton(
            padding: 12,
            widget: LocaleText('Ok', style: textNormalWhiteStyle),
            onTap: onTap,
          ),
          CustomButton(
            padding: 12,
            widget: LocaleText('Cancel', style: textNormalWhiteStyle),
            onTap: () => Navigator.pop(context),
          ),
        ],
      );
    },
  );
}

/// ===============================================================
/// 2) REQUEST PRICE CHANGE
/// ===============================================================

void showRequestPriceChangeDialog({
  required BuildContext context,
  required VoidCallback onTap,
  required TextEditingController txtPrice,
  required TextEditingController txtQuantity,
  required TextEditingController txtReason,
  required Product item,
  required int quantity,
}) {
  txtPrice.text = item.price.toString();
  txtQuantity.text = quantity.toString();

  final size = MediaQuery.of(context).size;
  final listHeight = (size.height * 0.18).clamp(90.0, 140.0);

  showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (_) {
      return _DialogShell(
        title: LocaleText('Request price change'),
        maxWidth: 720,
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _SectionTitle("Edit values"),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ReusableInput(
                    borderRadius: 12,
                    controller: txtPrice,
                    labelText: "Price",
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ReusableInput(
                    borderRadius: 12,
                    controller: txtQuantity,
                    labelText: "Quantity",
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            const _SectionTitle("Item"),
            const SizedBox(height: 8),
            SizedBox(
              height: listHeight,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _InsetFieldBox(
                    value:
                    "${item.barcode ?? ""} - ${item.upcSku ?? ""} - ${item.maxPrice} - ${item.minPrice}",
                    baseColor: const Color(0xFF334155), // slate
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),
            const _SectionTitle("Reason"),
            const SizedBox(height: 8),
            ReusableInput(
              borderRadius: 12,
              controller: txtReason,
              labelText: "Reason",
            ),
            const SizedBox(height: 16),

            if (item.image != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.memory(
                  base64Decode(item.image!),
                  fit: BoxFit.cover,
                  height: 160,
                ),
              ),
          ],
        ),
        actions: [
          CustomButton(
            padding: 12,
            widget: LocaleText('Ok', style: textNormalWhiteStyle),
            onTap: onTap,
          ),
          CustomButton(
            padding: 12,
            widget: LocaleText('Cancel', style: textNormalWhiteStyle),
            onTap: () => Navigator.pop(context),
          ),
        ],
      );
    },
  );
}

enum CardTypes { CreditCard, DebitCard }
