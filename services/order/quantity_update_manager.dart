import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Manages quantity updates with debouncing and request cancellation
/// to prevent race conditions and excessive API calls
class QuantityUpdateManager {
  // Track pending updates per order line
  final Map<String, _PendingUpdate> _pendingUpdates = {};

  // Debounce duration (300ms)
  static const Duration _debounceDuration = Duration(milliseconds: 300);

  /// Update quantity with debouncing and cancellation
  ///
  /// [orderLineId] - ID of the order line to update
  /// [newQuantity] - New quantity value
  /// [onUpdate] - Callback to execute the actual API update
  ///
  /// Returns a CancelToken that can be used to cancel the request
  CancelToken updateQuantity({
    required String orderLineId,
    required double newQuantity,
    required Future<int> Function(double quantity, CancelToken cancelToken)
        onUpdate,
  }) {
    // Cancel any existing pending update for this order line
    _cancelPendingUpdate(orderLineId);

    // Create new cancel token for this update
    final cancelToken = CancelToken();

    // Store pending update
    _pendingUpdates[orderLineId] = _PendingUpdate(
      cancelToken: cancelToken,
      quantity: newQuantity,
      timer: Timer(_debounceDuration, () async {
        // Remove from pending before executing
        _pendingUpdates.remove(orderLineId);

        // Execute the update if not cancelled
        if (!cancelToken.isCancelled) {
          try {
            await onUpdate(newQuantity, cancelToken);
          } catch (e) {
            debugPrint('Quantity update error: $e');
            // Re-throw to allow error handling in the caller
            rethrow;
          }
        }
      }),
    );

    return cancelToken;
  }

  /// Cancel any pending update for an order line
  void cancelUpdate(String orderLineId) {
    _cancelPendingUpdate(orderLineId);
  }

  /// Cancel all pending updates
  void cancelAll() {
    for (final orderLineId in _pendingUpdates.keys.toList()) {
      _cancelPendingUpdate(orderLineId);
    }
  }

  /// Check if there's a pending update for an order line
  bool hasPendingUpdate(String orderLineId) {
    return _pendingUpdates.containsKey(orderLineId);
  }

  void _cancelPendingUpdate(String orderLineId) {
    final pending = _pendingUpdates.remove(orderLineId);
    if (pending != null) {
      pending.timer.cancel();
      if (!pending.cancelToken.isCancelled) {
        pending.cancelToken.cancel('Replaced by new update');
      }
    }
  }

  /// Dispose and clean up all pending updates
  void dispose() {
    cancelAll();
  }
}

/// Internal class to track pending updates
class _PendingUpdate {
  final CancelToken cancelToken;
  final double quantity;
  final Timer timer;

  _PendingUpdate({
    required this.cancelToken,
    required this.quantity,
    required this.timer,
  });
}
