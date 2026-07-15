class InventoryReceivingLine {
  String? name;
  String? itemId;
  String? price;
  String? priceWTax;
  String? tax;
  String? matrixCode;
  String? rItemMatrixId;
  String? matrixCodeName;
  String? barcode;
  String? lotNO;
  String? matrixBarcode;
  String? matrixSku;
  String? sku;
  int? quantity;
  String? receivingOrderId;
  String? orderStatusId;
  String? id;

  InventoryReceivingLine({
    this.name,
    this.id,
    this.priceWTax,
    this.price,
    this.barcode,
    this.itemId,
    this.sku,
    this.quantity,
    this.receivingOrderId,
    this.orderStatusId,
    this.tax,this.matrixCode,this.rItemMatrixId,this.matrixCodeName,
    this.lotNO,
    this.matrixSku,
    this.matrixBarcode
  });

  InventoryReceivingLine.fromMap(Map<String, dynamic> map) {
    itemId = map['item_id'];
    name = map['name'];
    price = map['price'];
    sku = map['sku'] ;
    receivingOrderId = map['inventory_counting_line_id'] ;
    barcode = map['barcode'];
  }
  Map<String,dynamic> toMap(){
    Map<String,dynamic> map = {
      'receiving_orderline_id': id,
      'receiving_order_id': receivingOrderId,
      'item_name': name,
      'item_barcode': barcode,
      'item_id': itemId,
      'item_sku': sku,
      'price': price,
      'pricewTax': priceWTax,
      'tax': tax,
      'matrixCode': matrixCode,
      'r_item_matrix_id': rItemMatrixId,
      'matrixCodeName': matrixCodeName,
      'lotNO': lotNO,
      'matrix_barcode': matrixBarcode,
      'matrix_sku': matrixSku,
      'quantity': quantity,
      'order_status_id': orderStatusId,
    };
    return map;
  }

}
