import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/order_line.dart';

/// Selected order line in the orderline component
/// Auto-dispose ensures state is cleared when component is disposed
final selectedOrderLineProvider =
    StateProvider.autoDispose<OrderLine?>((ref) => null);

/// Selected guest/split group index
/// Auto-dispose ensures state is cleared when component is disposed
final selectedGuestIndexProvider = StateProvider.autoDispose<int>((ref) => 0);

/// Show keyboard/numpad state in orderline component
/// Auto-dispose ensures state is cleared when component is disposed
final orderLineShowKeyboardProvider =
    StateProvider.autoDispose<bool>((ref) => false);

/// Toggle values for numpad (QTY, Price, Discount)
/// Auto-dispose ensures state is cleared when component is disposed
final numPadToggleValuesProvider = StateProvider.autoDispose<List<bool>>(
  (ref) => List.generate(3, (_) => false),
);

/// Selected order line index (for tracking position)
/// Auto-dispose ensures state is cleared when component is disposed
final selectedOrderLineIndexProvider =
    StateProvider.autoDispose<int>((ref) => 0);

/// Set of order line IDs that are currently being updated
/// Used to show loading indicators on quantity buttons
final updatingOrderLineIdsProvider =
    StateProvider.autoDispose<Set<String>>((ref) => {});

/// Tracks if a product is currently being dragged from positemlist
/// Used to show cart overlay animation when dragging starts
final isDraggingProductProvider =
    StateProvider.autoDispose<bool>((ref) => false);

/// Tracks if an order line is currently being dragged (between guests or for removal)
/// Used to show removal drop zones when dragging order lines
final isDraggingOrderLineProvider =
    StateProvider.autoDispose<bool>((ref) => false);

/// Tracks if a product is currently being dragged from search dialog
/// Used to show barrier overlay when dragging from search popup
final isDraggingFromSearchProvider =
    StateProvider.autoDispose<bool>((ref) => false);