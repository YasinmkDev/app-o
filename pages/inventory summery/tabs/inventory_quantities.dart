import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';

import 'package:resturantpos/constants.dart';
import '../inventory_themed_cards.dart';

class InventoryQuantities extends StatefulWidget {
  const InventoryQuantities({
    super.key,
    required this.itemKardexes,
    required this.selectedBranch,
    required this.selectedBalance,
    this.isLoading = false,
  });

  final List<dynamic> itemKardexes;
  final dynamic selectedBranch;
  final Map<dynamic, dynamic> selectedBalance;
  final bool isLoading;

  @override
  State<InventoryQuantities> createState() => _InventoryQuantitiesState();
}

class _InventoryQuantitiesState extends State<InventoryQuantities> {
  Map<int, double> _processSummary() {
    final grouped = groupBy(widget.itemKardexes, (item) {
      final t = item['entry_type'];
      if (t is int) return t;
      return int.tryParse(t?.toString() ?? '') ?? -1;
    });
    final Map<int, double> summary = {};
    grouped.forEach((key, value) {
      summary[key] = value.fold<double>(
        0.0,
        (sum, item) => sum + ((item['quantity'] as num?)?.toDouble() ?? 0),
      );
    });
    return summary;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isLoading) {
      return Center(
        child: CircularProgressIndicator(color: kPrimaryColor),
      );
    }

    if (widget.itemKardexes.isEmpty) {
      return Center(
        child: Text(
          Locales.string(context, 'no_item'),
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      );
    }

    final summary = _processSummary();
    final scheme = Theme.of(context).colorScheme;
    final br = widget.selectedBranch is Map
        ? Map<dynamic, dynamic>.from(widget.selectedBranch as Map)
        : <dynamic, dynamic>{};
    final name =
        (br['name'] ?? br['name'] ?? '').toString();
    final invQtyStr = (widget.selectedBalance['balance'] ?? '').toString();
    final invQtyN = double.tryParse(invQtyStr.replaceAll(',', '.')) ??
        (widget.selectedBalance['balance'] as num?)?.toDouble();

    return ListView(
      padding: EdgeInsets.fromLTRB(10, 8, 10, 16),
      children: [
        InventoryThemedPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                Locales.string(context, 'quantities'),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 12),
              inventoryKeyValueRow(
                context,
                Locales.string(context, 'branch'),
                name,
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 108,
                    child: Text(
                      Locales.string(context, 'inventory_quantity'),
                      style: TextStyle(
                        fontSize: textSmallStyle.fontSize,
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurfaceVariant,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                  Expanded(
                    child: invQtyN != null
                        ? inventoryQuantityPill(context, invQtyN)
                        : Text(
                            invQtyStr,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: scheme.onSurface,
                            ),
                          ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Divider(color: scheme.outlineVariant.withValues(alpha: 0.5)),
              const SizedBox(height: 8),
              Text(
                Locales.string(context, 'entry_type_totals'),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              ...summary.entries.map((e) {
                String label = e.key.toString();
                if (e.key >= 0 && e.key < EntryTypes.values.length) {
                  label = EntryTypes.values[e.key].name;
                } else if (e.key == -1) {
                  label = '?';
                }
                return Padding(
                  padding: EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          label,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: scheme.onSurface,
                          ),
                        ),
                      ),
                      inventoryQuantityPill(context, e.value),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }
}
