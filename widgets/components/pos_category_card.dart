import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import '../../constants.dart';
import '../../models/category.dart';

/// Horizontal strip tiles (tight corners).
const double _kCategoryCornerRadius = 2;

/// Vertical grid tiles — same magazine layout as [PosItemCard].
const double _kCategoryVerticalCornerRadius = 10;

class PosCategoryCard extends StatelessWidget {
  const PosCategoryCard({
    super.key,
    required this.category,
    this.horizontal = false,
  });

  final ItemCategory category;
  final bool horizontal;

  static const double _horizontalThumb = 40;

  Widget _buildCategoryImage(String imageBase64,
      [BoxConstraints? constraints, ColorScheme? cs]) {
    Uint8List? imgBytes;
    try {
      final cleaned = imageBase64.contains(',')
          ? imageBase64.split(',').last
          : imageBase64;
      if (cleaned.isNotEmpty) {
        imgBytes = base64Decode(cleaned);
      }
    } catch (e) {
      return _buildPlaceholder(constraints, cs);
    }

    if (imgBytes == null || imgBytes.isEmpty) {
      return _buildPlaceholder(constraints, cs);
    }

    return Image.memory(
      imgBytes,
      fit: BoxFit.cover,
      filterQuality: FilterQuality.low,
      gaplessPlayback: true,
      errorBuilder: (context, error, stackTrace) =>
          _buildPlaceholder(constraints, cs),
    );
  }

  Widget _buildPlaceholder([BoxConstraints? constraints, ColorScheme? cs]) {
    // Horizontal pill — compact, small icon
    if (constraints != null) {
      final iconColor = cs?.onSurfaceVariant ?? const Color(0xFF9090B0);
      return Container(
        constraints: constraints,
        color: cs?.surfaceContainerHighest ?? const Color(0xFF2A2A3E),
        child: Center(
          child: Icon(
            Icons.category_rounded,
            color: iconColor,
            size: _horizontalThumb * 0.55,
          ),
        ),
      );
    }

    // Vertical grid tile — clearly visible gradient placeholder
    final bool isDark = (cs?.brightness ?? Brightness.light) == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [const Color(0xFF1E1B2E), const Color(0xFF2A2440)]
              : [const Color(0xFFEDE7F6), const Color(0xFFD1C4E9)],
        ),
      ),
      child: Stack(
        children: [
          // Subtle diagonal pattern lines for texture
          Positioned.fill(
            child: CustomPaint(painter: _DashedGridPainter(
              color: isDark
                  ? const Color(0xFFFFFFFF).withValues(alpha: 0.04)
                  : kPrimaryColor.withValues(alpha: 0.06),
            )),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark
                        ? kPrimaryColor.withValues(alpha: 0.18)
                        : kPrimaryColor.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.image_outlined,
                    size: 32,
                    color: isDark
                        ? const Color(0xFFB39DDB)
                        : kPrimaryColor.withValues(alpha: 0.55),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    if (horizontal) {
      const double cardHeight = 48;
      final textScaler = MediaQuery.textScalerOf(context);
      final nameFont = textScaler.scale(11.75).clamp(10.25, 13.25);

      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 3, vertical: 2),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(_kCategoryCornerRadius),
            boxShadow: [
              BoxShadow(
                color: colorScheme.shadow.withValues(alpha: isDark ? 0.55 : 0.08),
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
            borderRadius: BorderRadius.circular(_kCategoryCornerRadius),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              fit: StackFit.passthrough,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius:
                        BorderRadius.circular(_kCategoryCornerRadius),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: isDark
                          ? [
                              colorScheme.surfaceContainerHigh,
                              Color.lerp(
                                    colorScheme.surfaceContainerHigh,
                                    colorScheme.surfaceContainerHighest,
                                    0.55,
                                  ) ??
                                  colorScheme.surfaceContainerHigh,
                            ]
                          : [
                              colorScheme.surfaceContainerLow,
                              colorScheme.surfaceContainerHigh,
                            ],
                    ),
                  ),
                  child: SizedBox(
                    height: cardHeight,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(5, 4, 8, 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: _horizontalThumb,
                            height: _horizontalThumb,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(
                                    _kCategoryCornerRadius),
                                border: Border.all(
                                  color: colorScheme.outlineVariant.withValues(
                                      alpha: isDark ? 0.45 : 0.5),
                                  width: 1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: kBlackColor.withValues(
                                        alpha: isDark ? 0.35 : 0.12),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(
                                    (_kCategoryCornerRadius - 1)
                                        .clamp(0.0, 999.0)),
                                child: category.image != null &&
                                        category.image!.isNotEmpty
                                    ? _buildCategoryImage(
                                        category.image!, null, colorScheme)
                                    : _buildPlaceholder(
                                        const BoxConstraints.expand(),
                                        colorScheme,
                                      ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 1,
                            height: _horizontalThumb * 0.55,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(1),
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  colorScheme.outlineVariant
                                      .withValues(alpha: 0.0),
                                  kPrimaryColor.withValues(
                                      alpha: isDark ? 0.4 : 0.28),
                                  colorScheme.outlineVariant
                                      .withValues(alpha: 0.0),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                category.categoryName ?? '',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.start,
                                style: theme.textTheme.bodyLarge?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: colorScheme.onSurface,
                                      fontSize: nameFont,
                                      height: 1.18,
                                      letterSpacing: 0.2,
                                    ) ??
                                    TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: nameFont,
                                      height: 1.18,
                                      letterSpacing: 0.2,
                                      color: colorScheme.onSurface,
                                    ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _CategoryAccentBorderPainter(
                        color: kPrimaryColor.withValues(
                            alpha: isDark ? 0.45 : 0.32),
                        radius: _kCategoryCornerRadius,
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

    return Padding(
      padding: const EdgeInsets.all(4),
      child: Card(
        elevation: isDark ? 6 : 3,
        shadowColor: colorScheme.shadow.withValues(alpha: isDark ? 0.5 : 0.18),
        surfaceTintColor: kTransparentColor,
        color: const Color(0xFF1A1A2E),
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_kCategoryVerticalCornerRadius),
          side: BorderSide(
            color: colorScheme.outlineVariant
                .withValues(alpha: isDark ? 0.25 : 0.18),
            width: 0.75,
          ),
        ),
        child: _CategoryVerticalTile(
          categoryName: category.categoryName ?? '',
          imageBase64: category.image,
          buildImage: (img) => _buildCategoryImage(img, null, colorScheme),
          buildPlaceholder: () => _buildPlaceholder(null, colorScheme),
        ),
      ),
    );
  }
}

class _CategoryVerticalTile extends StatelessWidget {
  const _CategoryVerticalTile({
    required this.categoryName,
    required this.imageBase64,
    required this.buildImage,
    required this.buildPlaceholder,
  });

  final String categoryName;
  final String? imageBase64;
  final Widget Function(String imageBase64) buildImage;
  final Widget Function() buildPlaceholder;

  @override
  Widget build(BuildContext context) {
    final textScaler = MediaQuery.textScalerOf(context);
    final nameFont = textScaler.scale(13.0).clamp(11.5, 14.5);

    return Stack(
      fit: StackFit.expand,
      children: [
        // Full-bleed image or placeholder
        Positioned.fill(
          child: imageBase64 != null && imageBase64!.isNotEmpty
              ? buildImage(imageBase64!)
              : buildPlaceholder(),
        ),

        // Bottom scrim — fades from transparent to deep black so text is always readable
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 80,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0.0, 0.55, 1.0],
                colors: [
                  kTransparentColor,
                  kBlackColor.withValues(alpha: 0.55),
                  kBlackColor.withValues(alpha: 0.82),
                ],
              ),
            ),
          ),
        ),

        // Category name overlaid on the scrim
        Positioned(
          left: 10,
          right: 10,
          bottom: 10,
          child: Text(
            categoryName,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: kWhiteColor,
              fontSize: nameFont,
              fontWeight: FontWeight.w700,
              height: 1.2,
              letterSpacing: 0.1,
              shadows: const [
                Shadow(
                  color: Color(0x88000000),
                  blurRadius: 6,
                  offset: Offset(0, 1),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _DashedGridPainter extends CustomPainter {
  const _DashedGridPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    const double spacing = 18;
    for (double d = -size.height; d < size.width + size.height; d += spacing) {
      canvas.drawLine(
        Offset(d, 0),
        Offset(d + size.height, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DashedGridPainter old) => old.color != color;
}

class _CategoryAccentBorderPainter extends CustomPainter {
  _CategoryAccentBorderPainter({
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
          color.withValues(alpha: 0.12),
        ],
      ).createShader(Offset.zero & size)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawRRect(r.deflate(0.5), paint);
  }

  @override
  bool shouldRepaint(covariant _CategoryAccentBorderPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}
