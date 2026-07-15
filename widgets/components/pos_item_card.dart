import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:resturantpos/utils.dart';

import '../../constants.dart';
import '../../global/global_functions.dart';

/// Horizontal strip tiles (tight corners).
const double _kPosCornerRadius = 2;

/// Vertical grid tiles — magazine-style cards (reference UI).
const double _kVerticalCornerRadius = 10;

class PosItemCard extends StatelessWidget {
  const PosItemCard({
    super.key,
    required this.item,
    this.horizontal = false,
  });

  final Map item;
  final bool horizontal;

  @override
  Widget build(BuildContext context) {
    final String name = (item["name"] ?? "").toString();
    final double displayPrice =
        getDisplayPriceForItem(Map<String, dynamic>.from(item));
    final String priceStr = "\$" + Utils.formatPrice(displayPrice);

    final String? b64 = item["item_image"]?.toString();
    Uint8List? imgBytes;
    if (b64 != null && b64.isNotEmpty) {
      try {
        final cleaned = b64.contains(',') ? b64.split(',').last : b64;
        imgBytes = base64Decode(cleaned);
      } catch (_) {}
    }

    final Widget content = horizontal
        ? _HorizontalTile(
            name: name,
            priceStr: priceStr,
            imgBytes: imgBytes,
          )
        : _VerticalTile(
            name: name,
            priceStr: priceStr,
            imgBytes: imgBytes,
          );

    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    if (horizontal) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 3, vertical: 2),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(_kPosCornerRadius),
            boxShadow: [
              BoxShadow(
                color: cs.shadow.withValues(alpha: isDark ? 0.55 : 0.08),
                blurRadius: isDark ? 20 : 14,
                offset: const Offset(0, 6),
                spreadRadius: -4,
              ),
              BoxShadow(
                color: kPrimaryColor.withValues(alpha: isDark ? 0.14 : 0.07),
                blurRadius: 16,
                offset: const Offset(0, 2),
                spreadRadius: -6,
              ),
            ],
          ),
          child: Material(
            color: kTransparentColor,
            elevation: 0,
            borderRadius: BorderRadius.circular(_kPosCornerRadius),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              fit: StackFit.passthrough,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius:
                        BorderRadius.circular(_kPosCornerRadius),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: isDark
                          ? [
                              cs.surfaceContainerHigh,
                              Color.lerp(
                                    cs.surfaceContainerHigh,
                                    cs.surfaceContainerHighest,
                                    0.55,
                                  ) ??
                                  cs.surfaceContainerHigh,
                            ]
                          : [
                              cs.surfaceContainerLow,
                              cs.surfaceContainerHigh,
                            ],
                    ),
                  ),
                  child: content,
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _PosCardAccentBorderPainter(
                        color:
                            kPrimaryColor.withValues(alpha: isDark ? 0.45 : 0.32),
                        radius: _kPosCornerRadius,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Card(
      elevation: isDark ? 4 : 2,
      shadowColor: cs.shadow.withValues(alpha: isDark ? 0.45 : 0.2),
      surfaceTintColor: kTransparentColor,
      color: cs.surfaceContainerHigh,
      margin: EdgeInsets.all(5),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_kVerticalCornerRadius),
        side: BorderSide(
          color: cs.outlineVariant.withValues(alpha: isDark ? 0.35 : 0.28),
        ),
      ),
      child: content,
    );
  }
}

/// Thin primary edge glow for a subtle “tech” frame (horizontal cards).
class _PosCardAccentBorderPainter extends CustomPainter {
  _PosCardAccentBorderPainter({
    required this.color,
    required this.radius,
  });

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          color,
          color.withValues(alpha: 0.15),
        ],
      ).createShader(Offset.zero & size)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawRRect(r.deflate(0.5), paint);
  }

  @override
  bool shouldRepaint(covariant _PosCardAccentBorderPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}

class _HorizontalTile extends StatelessWidget {
  const _HorizontalTile({
    required this.name,
    required this.priceStr,
    this.imgBytes,
  });

  final String name;
  final String priceStr;
  final Uint8List? imgBytes;

  /// Used only when parent height is unbounded (should be rare).
  static const double _fallbackTileHeight = 56;

  static const double _minImageWidth = 44;
  /// Leave enough width for name + price on small / scaled-down screens.
  static const double _imageWidthFractionNormal = 0.34;
  static const double _imageWidthFractionWide = 0.30;
  static const double _maxImageWidthComfortable = 80;
  static const double _maxImageWidthTight = 64;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth.isFinite ? constraints.maxWidth : 0.0;
        final maxH = constraints.maxHeight;
        final bool hasBoundedHeight =
            maxH.isFinite && maxH > 0 && maxH < double.infinity;
        final double tileHeight =
            hasBoundedHeight ? maxH : _fallbackTileHeight;

        // Width tiers: wide POS cells (high aspect ratio) vs narrow / high DPI.
        final bool ultraTight = maxW > 0 && maxW < 150;
        final bool tight = maxW > 0 && maxW < 220;
        final bool veryWide = maxW > 280;

        final frac = veryWide ? _imageWidthFractionWide : _imageWidthFractionNormal;
        final maxImg = ultraTight ? _maxImageWidthTight : _maxImageWidthComfortable;
        final imageWidth = maxW > 0
            ? (maxW * frac).clamp(_minImageWidth, tight ? maxImg - 4 : maxImg)
            : maxImg;

        final double inset = ultraTight ? 3 : (tight ? 4 : 5);
        final double hPad = ultraTight ? 2 : (tight ? 3 : 4);
        final double vPad = ultraTight ? 3 : (tight ? 4 : 5);

        // Professional scale: readable on large displays, not dominant on scaled Windows.
        double nameByWidth = ultraTight ? 10.5 : (tight ? 11.25 : 12.0);
        double priceByWidth = ultraTight ? 9.5 : (tight ? 10.0 : 10.5);
        if (hasBoundedHeight) {
          final capName = (tileHeight * 0.24).clamp(9.75, 12.25);
          final capPrice = (tileHeight * 0.20).clamp(9.0, 11.0);
          nameByWidth = math.min(nameByWidth, capName);
          priceByWidth = math.min(priceByWidth, capPrice);
        }

        final textScaler = MediaQuery.textScalerOf(context);
        double scaleFont(double logical) =>
            textScaler.scale(logical).clamp(9.0, 13.5);

        final nameFont = scaleFont(nameByWidth);
        final priceFont = scaleFont(priceByWidth);

        final imgH = (tileHeight - inset * 2).clamp(34.0, tileHeight);
        final isDark = theme.brightness == Brightness.dark;

        return SizedBox(
          width: maxW > 0 ? maxW : null,
          height: tileHeight,
          child: Padding(
            padding: EdgeInsets.all(inset),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  width: imageWidth,
                  height: imgH,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius:
                          BorderRadius.circular(_kPosCornerRadius),
                      border: Border.all(
                        color: colorScheme.outlineVariant
                            .withValues(alpha: isDark ? 0.45 : 0.5),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: kBlackColor
                              .withValues(alpha: isDark ? 0.35 : 0.12),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius:
                          BorderRadius.circular(
                              (_kPosCornerRadius - 1).clamp(0.0, 999.0)),
                      child: imgBytes != null
                          ? Image.memory(
                              imgBytes!,
                              fit: BoxFit.cover,
                              filterQuality: FilterQuality.low,
                              gaplessPlayback: true,
                            )
                          : Container(
                              color: colorScheme.surfaceContainerHighest,
                              child: Icon(
                                Icons.inventory_2_outlined,
                                color: colorScheme.onSurfaceVariant,
                                size: ultraTight ? 18 : (tight ? 20 : 22),
                              ),
                            ),
                    ),
                  ),
                ),
                SizedBox(width: ultraTight ? 6 : 8),
                Container(
                  width: 1,
                  height: imgH * 0.58,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(1),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        colorScheme.outlineVariant.withValues(alpha: 0.0),
                        kPrimaryColor.withValues(alpha: isDark ? 0.4 : 0.28),
                        colorScheme.outlineVariant.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: ultraTight ? 6 : 8),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(0, vPad, hPad, vPad),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: colorScheme.onSurface,
                                    fontSize: nameFont,
                                    height: 1.2,
                                    letterSpacing: 0.15,
                                  ) ??
                                  TextStyle(
                                    fontSize: nameFont,
                                    fontWeight: FontWeight.w600,
                                    color: colorScheme.onSurface,
                                    height: 1.2,
                                    letterSpacing: 0.15,
                                  ),
                            ),
                          ),
                        ),
                        Align(
                          alignment: Alignment.bottomRight,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: ultraTight ? 8 : 10,
                              vertical: ultraTight ? 3 : 4,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(2),
                              color: colorScheme.primary
                                  .withValues(alpha: isDark ? 0.14 : 0.10),
                              border: Border.all(
                                color: colorScheme.primary
                                    .withValues(alpha: isDark ? 0.45 : 0.38),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              priceStr,
                              style: TextStyle(
                                fontSize: priceFont,
                                fontWeight: FontWeight.w700,
                                color: colorScheme.primary,
                                letterSpacing: 0.35,
                                height: 1.05,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _VerticalTile extends StatelessWidget {
  const _VerticalTile({
    required this.name,
    required this.priceStr,
    required this.imgBytes,
  });

  final String name;
  final String priceStr;
  final Uint8List? imgBytes;

  static const int _nameMaxLines = 2;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textScaler = MediaQuery.textScalerOf(context);
    final nameFont = textScaler.scale(13.5).clamp(11.5, 15.5);

    final nameStyle = theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
          color: colorScheme.onSurface,
          fontSize: nameFont,
          height: 1.2,
          letterSpacing: 0.2,
        ) ??
        TextStyle(
          fontWeight: FontWeight.w600,
          color: colorScheme.onSurface,
          fontSize: nameFont,
          height: 1.2,
          letterSpacing: 0.2,
        );

    /// ~70% image / ~30% title (reference layout).
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 7,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fill(
                child: imgBytes != null
                    ? Image.memory(
                        imgBytes!,
                        fit: BoxFit.cover,
                        filterQuality: FilterQuality.low,
                        gaplessPlayback: true,
                      )
                    : Container(
                        color: colorScheme.surfaceContainerHighest,
                        child: Icon(
                          Icons.inventory_2_outlined,
                          color: colorScheme.onSurfaceVariant,
                          size: 36,
                        ),
                      ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 48,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        kTransparentColor,
                        kBlackColor.withValues(alpha: 0.35),
                      ],
                    ),
                  ),
                ),
              ),
              _VerticalPriceBadge(priceStr: priceStr),
            ],
          ),
        ),
        Expanded(
          flex: 2,
          child: Padding(
            padding: EdgeInsets.all(2),
            child: Center(
              child: Text(
                name,
                maxLines: _nameMaxLines,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: nameStyle,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Top-left semi-opaque badge, rounded bottom-right (reference UI).
class _VerticalPriceBadge extends StatelessWidget {
  const _VerticalPriceBadge({required this.priceStr});

  final String priceStr;

  static const double _badgeRadius = 10;

  @override
  Widget build(BuildContext context) {
    final textScaler = MediaQuery.textScalerOf(context);
    final fontSize = textScaler.scale(12.0).clamp(10.5, 13.5);
    return Positioned(
      left: 8,
      top: 8,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 6),
        decoration: BoxDecoration(
          color: kBlackColor.withValues(alpha: 0.72),
          borderRadius: const BorderRadius.only(
            bottomRight: Radius.circular(_badgeRadius),
          ),
        ),
        child: Text(
          priceStr,
          style: TextStyle(
            color: kWhiteColor,
            fontWeight: FontWeight.w700,
            fontSize: fontSize,
            letterSpacing: 0.3,
            height: 1.1,
          ),
        ),
      ),
    );
  }
}
