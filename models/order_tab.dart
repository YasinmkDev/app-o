import 'package:flutter/material.dart';
import 'package:resturantpos/constants.dart';

/// Represents the high-level status of an order tab.
enum OrderTabStatus {
  newOrder,
  active,
  held,
  paid,
  error,
}

/// Lightweight model for a single order tab in the POS UI.
///
/// NOTE: This is UI/meta state only. The actual order lines, totals, etc.
/// are still managed by the existing order / PosOrderStateData logic.
class OrderTab {
  final String id; // Internal tab id (can be different from backend orderId)
  final String? orderId; // Backend order id (nullable for unsaved orders)
  final String? orderNo; // Human-readable order number
  final String label; // e.g. "#867", "Mesa 14", "Nueva orden"
  final String? positionId; // Table position_id (for table-bound tabs)
  final String? positionEntryId; // Position entry id from check-in
  final OrderTabStatus status;
  final double total;
  final int itemCount;
  final DateTime lastModified;
  final bool isDirty;
  final bool isLoading;
  final int?
      orderStatusId; // Backend order status ID (17=OnHold, 0=Opened, 18=Quote, etc.)

  const OrderTab({
    required this.id,
    this.orderId,
    this.orderNo,
    required this.label,
    this.positionId,
    this.positionEntryId,
    this.status = OrderTabStatus.newOrder,
    this.total = 0.0,
    this.itemCount = 0,
    required this.lastModified,
    this.isDirty = false,
    this.isLoading = false,
    this.orderStatusId,
  });

  OrderTab copyWith({
    String? id,
    String? orderId,
    String? orderNo,
    String? label,
    String? positionId,
    String? positionEntryId,
    OrderTabStatus? status,
    double? total,
    int? itemCount,
    DateTime? lastModified,
    bool? isDirty,
    bool? isLoading,
    int? orderStatusId,
  }) {
    return OrderTab(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      orderNo: orderNo ?? this.orderNo,
      label: label ?? this.label,
      positionId: positionId ?? this.positionId,
      positionEntryId: positionEntryId ?? this.positionEntryId,
      status: status ?? this.status,
      total: total ?? this.total,
      itemCount: itemCount ?? this.itemCount,
      lastModified: lastModified ?? this.lastModified,
      isDirty: isDirty ?? this.isDirty,
      isLoading: isLoading ?? this.isLoading,
      orderStatusId: orderStatusId ?? this.orderStatusId,
    );
  }

  Color statusColor(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    // Use backend orderStatusId if available for more accurate colors
    if (orderStatusId != null) {
      // OnHold = 17
      if (orderStatusId == 17) {
        return kOrangeColor;
      }
      // Quote = 18 (neutral / grey)
      if (orderStatusId == 18) {
        return colorScheme.onSurfaceVariant;
      }
      // Opened = 0 — use theme neutral (no blue)
      if (orderStatusId == 0) {
        return colorScheme.onSurface;
      }
    }

    // Fallback to UI status — neutral for active, semantic for others
    switch (status) {
      case OrderTabStatus.newOrder:
      case OrderTabStatus.active:
        return colorScheme.onSurface;
      case OrderTabStatus.held:
        return kOrangeColor;
      case OrderTabStatus.paid:
        return kGreenColor;
      case OrderTabStatus.error:
        return kRedColor;
    }
  }

  /// Get icon based on order status
  IconData get statusIcon {
    if (orderStatusId != null) {
      // OnHold = 17
      if (orderStatusId == 17) {
        return Icons.pause_circle_outline;
      }
      // Quote = 18
      if (orderStatusId == 18) {
        return Icons.description_outlined;
      }
      // Opened = 0
      if (orderStatusId == 0) {
        return Icons.receipt_long;
      }
    }

    // Fallback to UI status
    switch (status) {
      case OrderTabStatus.newOrder:
      case OrderTabStatus.active:
        return Icons.receipt_long;
      case OrderTabStatus.held:
        return Icons.pause_circle_outline;
      case OrderTabStatus.paid:
        return Icons.check_circle_outline;
      case OrderTabStatus.error:
        return Icons.error_outline;
    }
  }
}
