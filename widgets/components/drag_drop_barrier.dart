import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../constants.dart';
import '../../controllers/order/orderline_ui_providers.dart';
import 'order components/drag_payloads.dart';

/// Animated barrier overlay that appears when dragging products
/// Shows a semi-transparent overlay that serves as a drop zone
class DragDropBarrier extends ConsumerStatefulWidget {
  final Widget child;
  final void Function(DragPayloadProduct) onDrop;
  final bool enabled;
  final bool animationsEnabled;

  const DragDropBarrier({
    super.key,
    required this.child,
    required this.onDrop,
    this.enabled = true,
    this.animationsEnabled = true,
  });

  @override
  ConsumerState<DragDropBarrier> createState() => _DragDropBarrierState();
}

class _DragDropBarrierState extends ConsumerState<DragDropBarrier> {
  OverlayEntry? _overlayEntry;
  bool _previousDragState = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _removeOverlay();
    super.dispose();
  }

  void _showOverlay() {
    if (_overlayEntry != null) return; // Already showing
    _overlayEntry = OverlayEntry(
      builder: (context) => _AnimatedBarrierOverlay(
        onDrop: widget.onDrop,
        animationsEnabled: widget.animationsEnabled,
      ),
    );
    Overlay.of(context).insert(_overlayEntry!);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  @override
  Widget build(BuildContext context) {
    // Watch the provider to trigger rebuilds when it changes
    final isDragging = ref.watch(isDraggingFromSearchProvider);
    
    // Only manage overlay when drag state actually changes
    if (isDragging != _previousDragState) {
      _previousDragState = isDragging;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        
        if (isDragging && widget.enabled && _overlayEntry == null) {
          _showOverlay();
        } else if (!isDragging && _overlayEntry != null) {
          _removeOverlay();
        }
      });
    }
    
    return widget.child;
  }
}

class _AnimatedBarrierOverlay extends ConsumerStatefulWidget {
  final void Function(DragPayloadProduct) onDrop;
  final bool animationsEnabled;

  const _AnimatedBarrierOverlay({
    required this.onDrop,
    required this.animationsEnabled,
  });

  @override
  ConsumerState<_AnimatedBarrierOverlay> createState() => _AnimatedBarrierOverlayState();
}

class _AnimatedBarrierOverlayState extends ConsumerState<_AnimatedBarrierOverlay>
    with SingleTickerProviderStateMixin {

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final screenWidth = screenSize.width;
    final screenHeight = screenSize.height;
    
    // Calculate dialog area (typically centered, max 600x700 for desktop)
    final isMobile = screenWidth < 600;
    final dialogWidth = isMobile ? screenWidth : 600.0;
    final dialogHeight = isMobile ? screenHeight * 0.7 : 700.0;
    final dialogLeft = (screenWidth - dialogWidth) / 2;
    final dialogTop = isMobile ? screenHeight * 0.3 : (screenHeight - dialogHeight) / 2;
    final dialogRight = dialogLeft + dialogWidth;
    final dialogBottom = dialogTop + dialogHeight;

    return DragTarget<DragPayload>(
      onWillAcceptWithDetails: (details) {
        if (details.data is! DragPayloadProduct) {
          return false;
        }
        // Check if drop is over dialog area - reject if so (allows canceling)
        final dropX = details.offset.dx;
        final dropY = details.offset.dy;
        
        // Reject if drop is over dialog area
        if (dropX >= dialogLeft && dropX <= dialogRight &&
            dropY >= dialogTop && dropY <= dialogBottom) {
          // Reset drag state when dropped on dialog (cancel)
          ref.read(isDraggingFromSearchProvider.notifier).state = false;
          return false;
        }
        return true;
      },
      onLeave: (data) {
        // Drag left the barrier area - reset state if not accepted
        ref.read(isDraggingFromSearchProvider.notifier).state = false;
      },
      onAcceptWithDetails: (details) {
        // Reset drag state before calling onDrop
        ref.read(isDraggingFromSearchProvider.notifier).state = false;
        if (details.data is DragPayloadProduct) {
          widget.onDrop(details.data as DragPayloadProduct);
        }
      },
      builder: (context, candidateData, rejectedData) {
        final isOver = candidateData.isNotEmpty;

        return TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 1.0),
          duration: widget.animationsEnabled
              ? const Duration(milliseconds: 200)
              : Duration.zero,
          builder: (context, opacityValue, child) {
            final opacity = opacityValue.clamp(0.0, 1.0);
            final barrierColor = kPrimaryColor.withOpacity(
              (isOver ? 0.4 : 0.3) * opacity,
            );

            // Create barrier with hole for dialog using Stack
            return Stack(
              children: [
                // Top barrier
                if (dialogTop > 0)
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: dialogTop,
                    child: Container(color: barrierColor),
                  ),
                // Left barrier
                if (dialogLeft > 0)
                  Positioned(
                    top: dialogTop,
                    left: 0,
                    width: dialogLeft,
                    height: dialogHeight,
                    child: Container(color: barrierColor),
                  ),
                // Right barrier
                if (dialogRight < screenWidth)
                  Positioned(
                    top: dialogTop,
                    left: dialogRight,
                    right: 0,
                    height: dialogHeight,
                    child: Container(color: barrierColor),
                  ),
                // Bottom barrier
                if (dialogBottom < screenHeight)
                  Positioned(
                    top: dialogBottom,
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(color: barrierColor),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}

