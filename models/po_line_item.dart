import '../constants.dart';
import 'item.dart';

/// Local state for one PO line in the line editor (not necessarily persisted).
class PoLineItem {
  String purchaseOrderLineId;
  String? itemId;
  String? itemName;
  String? itemBarcode;
  double quantity;
  double price;
  double priceWithTax;
  double taxPercent;
  String taxId;
  String lotNo;
  String? position;
  String wmsPositionId;
  bool isUpdate;

  PoLineItem({
    required this.purchaseOrderLineId,
    this.itemId,
    this.itemName,
    this.itemBarcode,
    this.quantity = 1,
    this.price = 0,
    this.priceWithTax = 0,
    this.taxPercent = 0,
    this.taxId = nullId,
    this.lotNo = '',
    this.position,
    this.wmsPositionId = nullId,
    this.isUpdate = false,
  });

  factory PoLineItem.fromApiMap(Map<String, dynamic> m) {
    double d(dynamic v) {
      if (v == null) return 0;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString()) ?? 0;
    }

    final lid = (m['purchaseOrderLineId'] ??
            m['purchase_order_line_id'] ??
            m['lineId'] ??
            '')
        .toString();

    return PoLineItem(
      purchaseOrderLineId: lid.isNotEmpty ? lid : nullId,
      itemId: (m['itemId'] ?? m['item_id'])?.toString(),
      itemName: (m['itemName'] ?? m['item_name'] ?? m['name'])?.toString(),
      itemBarcode: (m['itemBarcode'] ?? m['item_barcode'] ?? m['barcode'])
          ?.toString(),
      quantity: d(m['quantity']),
      price: d(m['price']),
      priceWithTax: d(m['priceWithTax'] ?? m['price_with_tax'] ?? m['pricewithTax']),
      taxPercent: d(m['tax']),
      taxId: (m['taxId'] ?? m['tax_id'] ?? nullId).toString(),
      lotNo: (m['lotNo'] ?? m['lot_no'] ?? '').toString(),
      position: (m['position'] ?? m['wmsPosition'] ?? m['wms_position'])
          ?.toString(),
      wmsPositionId:
          (m['wmsPositionId'] ?? m['wms_position_id'] ?? m['inventoryWmsId'] ?? nullId)
              .toString(),
      isUpdate: true,
    );
  }

  factory PoLineItem.fromProduct(Product p, {required String newLineId}) {
    final tax = p.tax ?? 0;
    final price = p.price ?? 0;
    final pwt = p.pricewithTax ?? price;
    return PoLineItem(
      purchaseOrderLineId: newLineId,
      itemId: p.itemId,
      itemName: p.name,
      itemBarcode: p.barcode,
      quantity: 1,
      price: price,
      priceWithTax: pwt,
      taxPercent: tax,
      taxId: p.taxId ?? nullId,
      lotNo: '',
      position: null,
      wmsPositionId: p.wmsPositionId ?? nullId,
      isUpdate: false,
    );
  }

  void recomputePriceWithTax() {
    priceWithTax = price * (1 + taxPercent / 100.0);
  }

  Map<String, dynamic> toFlatLinePayload({
    required String purchaseOrderId,
    required String inventoryListId,
    required String measureUnitId,
    required String createdCompanyId,
  }) {
    final total = price * quantity * (1 + taxPercent / 100.0);
    return <String, dynamic>{
      'purchaseOrderLineId': purchaseOrderLineId,
      'purchaseOrderId': purchaseOrderId,
      'itemId': (itemId?.trim().isEmpty ?? true) ? nullId : itemId,
      'itemName': itemName ?? '',
      'itemBarcode': itemBarcode ?? '',
      'inventoryListId': inventoryListId,
      'measureUnitId': measureUnitId,
      'measureQuantity': 1,
      'quantity': quantity,
      'price': price,
      'priceWithTax': priceWithTax,
      'tax': taxPercent,
      'taxId': taxId.isEmpty ? nullId : taxId,
      'total': total,
      'lotNo': lotNo,
      'createdCompanyId': createdCompanyId,
      'wmsPositionId': wmsPositionId.isEmpty ? nullId : wmsPositionId,
    };
  }
}
