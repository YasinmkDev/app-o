// lib/widgets/restaurant/table_order_bottom_sheet.dart
// A pretty, mobile-only draggable bottom sheet for Table Order Lines.

import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_locales/flutter_locales.dart';

import '../../../constants.dart';
import '../../../global/global_vars.dart';
import '../../../models/order_line.dart';
import '../../../services/api_services.dart';
import '../../../utils.dart';


Future<void> showTableOrderBottomSheet({
  required BuildContext context,
  required Map position,
  VoidCallback? onAddItems,
}) async {
  // Nice modal bottom sheet with rounded top + drag handle
  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: kTransparentColor,
    builder: (ctx) => _TableOrderBottomSheet(
      position: position,
      onAddItems: onAddItems,
    ),
  );
}

class _TableOrderBottomSheet extends StatefulWidget {
  final Map position;
  final VoidCallback? onAddItems;

  const _TableOrderBottomSheet({
    Key? key,
    required this.position,
    this.onAddItems,
  }) : super(key: key);

  @override
  State<_TableOrderBottomSheet> createState() => _TableOrderBottomSheetState();
}

class _TableOrderBottomSheetState extends State<_TableOrderBottomSheet> {
  bool _loading = true;
  String _error = '';
  final List<OrderLine> _orderLines = [];
  final List _rawModifiers = [];

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    _orderLines.clear();
    _rawModifiers.clear();
    try {
      final positionEntryId =widget.position["positionEntry"]?["position_entry_id"]??nullId;
      final lastOrder = await getLastOrderOfPosition(positionEntryId, 0, context);
      if (lastOrder != null && lastOrder["lines"] != null) {
        final seenLineIds = <String>{};
        for (final raw in (lastOrder['lines'] as List)) {
          final line = raw as Map<dynamic, dynamic>;
          if (isApiModifierOrChildOrderLineRow(line)) {
            _rawModifiers.add(line);
            continue;
          }
          final rowId = apiOrderLineRowId(line);
          if (rowId != null && seenLineIds.contains(rowId)) {
            continue;
          }
          if (rowId != null) seenLineIds.add(rowId);

          final matrix = matrixes.firstWhere(
                (e) => e["r_item_matrix_id"] == line["r_item_matrix_id"],
            orElse: () => null,
          );
          final ol = OrderLine.fromMap(Map<String, dynamic>.from(line));
          ol.matrix = matrix;
          _orderLines.add(ol);
        }
        for (final ol in _orderLines) {
          for (final m in _rawModifiers) {
            if (m["parent_order_line_id"] != nullId &&
                ol.orderLineId == m["parent_order_line_id"]) {
              ol.modifiers.add(m);
            }
          }
        }
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.82,
      minChildSize: 0.45,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        final cs = Theme.of(context).colorScheme;
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: BorderRadius.vertical(top: appSurfaceRadius.topLeft),
            boxShadow: [
              BoxShadow(
                color: cs.shadow.withValues(alpha: 0.18),
                blurRadius: 16,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: Column(
            children: [
              // Handle
              const SizedBox(height: 10),
              Container(
                width: 48,
                height: 5,
                decoration: BoxDecoration(
                  color: cs.onSurfaceVariant.withValues(alpha: 0.35),
                  borderRadius: appSurfaceRadius,
                ),
              ),
              const SizedBox(height: 8),

              // Header
              _HeaderBar(position: widget.position, onAddItems: widget.onAddItems),

              // Image banner if the zone has one (optional, looks nice)
              _ZoneBanner(position: widget.position).animate().fadeIn(duration: 300.ms),

              // Body
              Expanded(
                child: _loading
                    ? const Center(
                  child: CupertinoActivityIndicator(
                    radius: 14,
                    color: kPrimaryColor,
                  ),
                )
                    : _error.isNotEmpty
                    ? Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: kPaddingMedium),
                    child: Text(
                      _error,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: cs.onSurfaceVariant, fontSize: 14),
                    ),
                  ),
                )
                    : _orderLines.isEmpty
                    ? Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: kPaddingMedium),
                    child: LocaleText(
                      "This table has no product yet",
                      style: TextStyle(color: cs.onSurfaceVariant, fontSize: 14),
                    ),
                  ),
                )
                    : ListView.separated(
                  controller: scrollController,
                  padding: EdgeInsets.fromLTRB(12, 12, 12, 100),
                  itemCount: _orderLines.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) => _OrderLineTileMobile(orderLine: _orderLines[i]),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HeaderBar extends StatelessWidget {
  final Map position;
  final VoidCallback? onAddItems;

  const _HeaderBar({required this.position, this.onAddItems});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final tableNo = position["number"]?.toString() ?? "";
    final guestNo = position["positionType"]?["guest_no"]?.toString() ?? "0";
    // Green when there is no active entry, or the table is in a turnover state
    // (Waiting_Kitchen / Need_Cleaning); other active states are red.
    final statusColor = (position["positionEntry"] == null ||
            position["positionEntry"]["reservation_status"] ==
                ReservationStatus.WaitingKitchen.value ||
            position["positionEntry"]["reservation_status"] ==
                ReservationStatus.NeedCleaning.value)
        ? kGreenColor
        : kRedColor;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Row(
        children: [
          // Left: circle icon with table number
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: kPrimaryColor.withValues(alpha: 0.12),
              shape: BoxShape.circle,
              border: Border.all(color: kPrimaryColor, width: 2),
            ),
            alignment: Alignment.center,
            child: Text(
              _compactNumber(tableNo),
              style: tt.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: kPrimaryColor,
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Middle: title + sub
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LocaleText(
                  "Table Products",
                  style: tt.titleLarge?.copyWith(
                    fontSize: 18,
                    color: cs.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.groups_rounded, size: 16, color: cs.onSurfaceVariant),
                    const SizedBox(width: 6),
                    Text(
                      guestNo,
                      style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      position["status"]?.toString() ?? "—",
                      style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Right: Add items button
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: kPrimaryColor,
              foregroundColor: kWhiteColor,
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: kPaddingSmall),
              shape: RoundedRectangleBorder(borderRadius: appSurfaceRadius),
              elevation: 2,
            ),
            onPressed: onAddItems,
            icon: const Icon(Icons.add_shopping_cart_rounded, size: 18),
            label: LocaleText(
              "add_items_and_modifiers",
              style: TextStyle(fontSize: 12, color: kWhiteColor),
            ),
          ),
        ],
      ),
    );
  }
}

class _ZoneBanner extends StatelessWidget {
  final Map position;
  const _ZoneBanner({required this.position});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final zoneId = position["positionZoneId"];
    final zone = zones.firstWhere((z) => z["positionZoneId"] == zoneId, orElse: () => null);
    final banner = zone?["imageData"];
    if (banner == null) return const SizedBox.shrink();

    return ClipRRect(
      borderRadius: appSurfaceRadius,
      child: Container(
        margin: EdgeInsets.fromLTRB(16, 0, 16, 8),
        height: 100,
        width: double.infinity,
        decoration: BoxDecoration(color: cs.surfaceContainerHighest),
        child: Image.memory(
          base64Decode(banner),
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}

class _OrderLineTileMobile extends StatelessWidget {
  final OrderLine orderLine;
  const _OrderLineTileMobile({required this.orderLine});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final qty = orderLine.quantity ?? 0;
    final price = orderLine.price ?? 0;
    final total = orderLine.total ?? (qty * price);

    return Container(
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: appSurfaceRadius,
        border: Border.all(color: cs.outline.withValues(alpha: 0.22)),
      ),
      child: Material(
        color: kTransparentColor,
        borderRadius: appSurfaceRadius,
        child: InkWell(
          borderRadius: appSurfaceRadius,
          onTap: () {}, // (optional) open details if needed
          child: Padding(
            padding: EdgeInsets.fromLTRB(12, 12, 12, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top row: name + qty + total
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Bullet number style avatar
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: kPrimaryColor, width: 2),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        qty.toString(),
                        style: tt.labelLarge?.copyWith(
                          color: kPrimaryColor,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    // Name + price + total
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            orderLine.name ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: tt.titleMedium?.copyWith(
                              color: cs.onSurface,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              _Tag(label: LocaleText("Price"), value: Utils.formatPrice(price)),
                              const SizedBox(width: 6),
                              _Tag(label: LocaleText("Total"), value: Utils.formatPrice(total)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Modifiers
                if (orderLine.modifiers.isNotEmpty) ...[
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: orderLine.modifiers.map((m) {
                      final name = (m["product_name"] ?? m["name"] ?? "").toString();
                      return Chip(
                        label: Text(
                          name,
                          style: tt.labelMedium?.copyWith(
                            fontSize: 12,
                            color: cs.onSurface,
                          ),
                        ),
                        backgroundColor: kPrimaryColor.withValues(alpha: 0.10),
                        side: BorderSide(color: kPrimaryColor.withValues(alpha: 0.35)),
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.symmetric(horizontal: 6),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 6),
                ],
              ],
            ),
          ),
        ),
      ),
    ).animate().fadeIn(duration: 200.ms).slideY(begin: .05, curve: Curves.easeOut);
  }
}

class _Tag extends StatelessWidget {
  final Widget label;
  final String value;
  const _Tag({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 4),
      decoration: BoxDecoration(
        color: kPrimaryColor.withValues(alpha: 0.08),
        borderRadius: appSurfaceRadius,
        border: Border.all(color: kPrimaryColor.withValues(alpha: 0.25)),
      ),
      child: DefaultTextStyle(
        style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant) ??
            TextStyle(color: cs.onSurfaceVariant, fontSize: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            label,
            const SizedBox(width: 4),
            Text(
              ":",
              style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant) ??
                  TextStyle(color: cs.onSurfaceVariant, fontSize: 12),
            ),
            const SizedBox(width: 4),
            Text(
              value,
              style: tt.bodySmall?.copyWith(
                    color: cs.onSurface,
                    fontWeight: FontWeight.w700,
                  ) ??
                  TextStyle(
                    color: cs.onSurface,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Utilities

String _compactNumber(String raw) {
  // If your table number is "Mesa 01.2", show a short form in the avatar.
  // You can customize this logic freely.
  if (raw.isEmpty) return '–';
  final parts = raw.split(' ');
  return parts.length > 1 ? parts.last : raw;
}
