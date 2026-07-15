import 'package:flutter/material.dart';
import 'drag_payloads.dart';
import 'package:resturantpos/constants.dart';

class DragFeedbackContainer extends StatelessWidget {
  const DragFeedbackContainer({
    super.key,
    required this.child,
    this.scale = 1.06,
    this.elevation = 18,
    this.borderRadius = const BorderRadius.all(Radius.circular(8)),
    this.opacity = 0.95,
  });

  final Widget child;
  final double scale;
  final double elevation;
  final BorderRadius borderRadius;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Transform.scale(
      scale: scale,
      child: Opacity(
        opacity: opacity,
        child: Material(
          elevation: elevation,
          borderRadius: borderRadius,
          color: kTransparentColor,
          child: ClipRRect(
            borderRadius: borderRadius,
            child: child,
          ),
        ),
      ),
    );
  }
}

class DragGhost extends StatelessWidget {
  const DragGhost({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(8)),
  });

  final Widget child;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: 0.25,
      child: Stack(
        children: [
          child,
          Positioned.fill(
            child: IgnorePointer(
              child: DashedBorder(
                borderRadius: borderRadius,
                color: Theme.of(context).colorScheme.outline,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DropZone extends StatelessWidget {
  const DropZone({
    super.key,
    required this.child,
    required this.onAccept,
    this.canAccept,
    this.enabled = true,
    this.animationsEnabled = true,
    this.borderRadius = const BorderRadius.all(Radius.circular(6)),
    this.highlightColor,
  });

  final Widget child;
  final void Function(DragPayload payload) onAccept;
  final bool Function(DragPayload payload)? canAccept;
  final bool enabled;
  final bool animationsEnabled;
  final BorderRadius borderRadius;
  final Color? highlightColor;

  bool _isAcceptable(DragPayload payload) {
    if (!enabled) return false;
    if (canAccept == null) return true;
    return canAccept!(payload);
  }

  @override
  Widget build(BuildContext context) {
    final effectiveHighlight =
        highlightColor ?? Theme.of(context).colorScheme.primary;

    return DragTarget<DragPayload>(
      onWillAcceptWithDetails: (details) => _isAcceptable(details.data),
      onAcceptWithDetails: (details) {
        if (_isAcceptable(details.data)) {
          onAccept(details.data);
        }
      },
      builder: (context, candidateData, rejectedData) {
        final isHovered = candidateData.any(
            (payload) => payload != null && _isAcceptable(payload));
        final duration = animationsEnabled
            ? const Duration(milliseconds: 200)
            : Duration.zero;

        return AnimatedContainer(
          duration: duration,
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            borderRadius: borderRadius,
            border: isHovered
                ? Border.all(color: effectiveHighlight, width: 1.5)
                : null,
            boxShadow: isHovered
                ? [
                    BoxShadow(
                      color: effectiveHighlight.withValues(alpha: 0.18),
                      blurRadius: 16,
                      spreadRadius: 2,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: child,
        );
      },
    );
  }
}

class DashedBorder extends StatelessWidget {
  const DashedBorder({
    super.key,
    this.color = kBlackColor,
    this.strokeWidth = 1,
    this.dashLength = 6,
    this.gapLength = 4,
    this.borderRadius = const BorderRadius.all(Radius.circular(6)),
  });

  final Color color;
  final double strokeWidth;
  final double dashLength;
  final double gapLength;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashedRRectPainter(
        color: color,
        strokeWidth: strokeWidth,
        dashLength: dashLength,
        gapLength: gapLength,
        borderRadius: borderRadius,
      ),
    );
  }
}

class _DashedRRectPainter extends CustomPainter {
  _DashedRRectPainter({
    required this.color,
    required this.strokeWidth,
    required this.dashLength,
    required this.gapLength,
    required this.borderRadius,
  });

  final Color color;
  final double strokeWidth;
  final double dashLength;
  final double gapLength;
  final BorderRadius borderRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = borderRadius.toRRect(rect);
    final path = Path()..addRRect(rrect);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final double next = distance + dashLength;
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashLength + gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRRectPainter oldDelegate) {
    return color != oldDelegate.color ||
        strokeWidth != oldDelegate.strokeWidth ||
        dashLength != oldDelegate.dashLength ||
        gapLength != oldDelegate.gapLength ||
        borderRadius != oldDelegate.borderRadius;
  }
}
