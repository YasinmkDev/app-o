import 'package:resturantpos/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';

/// Read-only purchase order header + lines summary.
class PurchaseOrderInfoPage extends StatelessWidget {
  const PurchaseOrderInfoPage({super.key, required this.purchaseOrder});

  final Map<String, dynamic> purchaseOrder;

  @override
  Widget build(BuildContext context) {
    final lines = purchaseOrder['lines'] ;
    return Scaffold(
      appBar: AppBar(
        title: const LocaleText('purchase_order_info'),
      ),
      body: ListView(
        padding: EdgeInsets.all(kPaddingMedium),
        children: [
          _kv(context, 'purchase_order_no',
              '${purchaseOrder['orderSeries'] ?? purchaseOrder['order_series'] ?? ''} / ${purchaseOrder['orderNo'] ?? purchaseOrder['order_no'] ?? ''}'),
          _kv(context, 'comments',
              (purchaseOrder['comments'] ?? '').toString()),
          _kv(context, 'date', (purchaseOrder['date'] ?? '').toString()),
          _kv(context, 'due_date_label',
              (purchaseOrder['dueDate'] ?? purchaseOrder['due_date'] ?? '')
                  .toString()),
          _kv(context, 'paid_amount',
              (purchaseOrder['paidAmount'] ?? purchaseOrder['paid_amount'] ?? '')
                  .toString()),
          const Divider(height: 24),
          Text(
            Locales.string(context, 'item_purchase'),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (lines is List && lines.isNotEmpty)
            ...lines.map((e) {
              if (e is! Map) return const SizedBox.shrink();
              final m = Map<String, dynamic>.from(e);
              final name =
                  (m['itemName'] ?? m['item_name'] ?? m['name'] ?? '').toString();
              final qty = (m['quantity'] ?? '').toString();
              return ListTile(
                dense: true,
                title: Text(name),
                subtitle: Text('Qty: $qty'),
              );
            })
          else
            Text(Locales.string(context, 'no_purchase_orders')),
        ],
      ),
    );
  }

  Widget _kv(BuildContext context, String key, String value) {
    if (value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: Text(
              Locales.string(context, key),
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Theme.of(context).hintColor,
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: Text(value),
          ),
        ],
      ),
    );
  }
}
