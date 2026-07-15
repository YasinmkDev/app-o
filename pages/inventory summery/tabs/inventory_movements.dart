import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';

import '../../../constants.dart';
import '../../../global/global_vars.dart';
import '../../../utils.dart';
import '../inventory_themed_cards.dart';

class InventoryMovements extends StatefulWidget {
  const InventoryMovements({
    super.key,
    required this.itemKardexes,
    required this.itemId,
    this.isLoading = false,
  });

  final List<dynamic> itemKardexes;
  final String itemId;
  final bool isLoading;

  @override
  State<InventoryMovements> createState() => _InventoryMovementsState();
}

class _InventoryMovementsState extends State<InventoryMovements> {
  String _formatDate(dynamic raw) {
    if (raw == null) return '';
    try {
      return Utils.formatDate(DateTime.parse(raw.toString()));
    } catch (_) {
      return raw.toString();
    }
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

    final itemMap = items.firstWhere(
      (e) => e['item_id'].toString() == widget.itemId.toString(),
      orElse: () => <String, dynamic>{},
    );

    const pad = EdgeInsets.fromLTRB(10, 8, 10, 16);
    return ListView.builder(
      padding: pad,
      itemCount: widget.itemKardexes.length,
      itemBuilder: (context, index) {
        final inv = widget.itemKardexes[index] as Map;
        return Padding(
          padding: EdgeInsets.only(bottom: 10),
          child: _movementCard(context, inv, itemMap),
        );
      },
    );
  }

  Widget _movementCard(
    BuildContext context,
    Map inv,
    Map itemMap,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final entryType = inv['entry_type'];
    String entryLabel = '';
    try {
      if (entryType is int &&
          entryType >= 0 &&
          entryType < EntryTypes.values.length) {
        entryLabel = EntryTypes.values[entryType].name;
      }
    } catch (_) {
      entryLabel = entryType?.toString() ?? '';
    }

    final matrixMap = matrixes.firstWhere(
      (e) => e['item_id'].toString() == (inv['item_id'] ?? widget.itemId).toString(),
      orElse: () => <String, dynamic>{},
    );
    final matrixName = matrixMap.isNotEmpty
        ? (matrixMap['matrix_atributes_name'] ?? '').toString()
        : '';

    final barcode = (itemMap['barcode'] ?? '').toString();
    final name = (itemMap['name'] ?? '').toString();
    final dateStr = _formatDate(inv['transaction_date']);
    final orderNo = (inv['order_no'] ?? '').toString();
    final qty = (inv['quantity'] ?? '').toString();
    final balance = (inv['balance'] ?? '').toString();
    final balN = (inv['balance'] as num?)?.toDouble();
    final qN = (inv['quantity'] as num?)?.toDouble();
    final invBefore =
        (balN != null && qN != null) ? (balN - qN).toString() : '';

    final invName =
        selectedInventory != null ? (selectedInventory!['name'] ?? '').toString() : '';

    final inner = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Flexible(
              child: Container(
                padding:
                    EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 4),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: scheme.outlineVariant.withValues(alpha: 0.55),
                  ),
                ),
                child: Text(
                  entryLabel,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: scheme.onSurface,
                  ),
                ),
              ),
            ),
            const Spacer(),
            Text(
              dateStr,
              style: TextStyle(
                fontSize: 12,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        inventoryKeyValueRow(
          context,
          Locales.string(context, 'Barcode'),
          barcode,
        ),
        inventoryKeyValueRow(
          context,
          Locales.string(context, 'Name'),
          name,
          maxLines: 2,
        ),
        if (matrixName.isNotEmpty)
          inventoryKeyValueRow(
            context,
            Locales.string(context, 'matrix'),
            matrixName,
          ),
        if (invName.isNotEmpty)
          inventoryKeyValueRow(
            context,
            Locales.string(context, 'Inventories'),
            invName,
          ),
        inventoryKeyValueRow(
          context,
          Locales.string(context, 'order_no'),
          orderNo,
        ),
        inventoryKeyValueRow(
          context,
          Locales.string(context, 'inventory_before'),
          invBefore,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${Locales.string(context, 'quantity')}: ',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                if (qN != null)
                  inventoryQuantityPill(context, qN)
                else
                  Text(
                    qty,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: scheme.onSurface,
                    ),
                  ),
              ],
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${Locales.string(context, 'balance')}: ',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                if (balN != null)
                  inventoryQuantityPill(context, balN)
                else
                  Text(
                    balance,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: scheme.onSurface,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ],
    );

    return InventoryThemedPanel(
      margin: EdgeInsets.zero,
      padding: EdgeInsets.all(14),
      child: inner,
    );
  }
}
