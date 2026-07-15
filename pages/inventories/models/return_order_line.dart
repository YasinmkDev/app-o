class ReturningOrderLine {
  String? name;
  String? itemId;
  String? price;
  String? priceWTax;
  String? tax;
  String? matrixCode;
  String? matrixBarcode;
  String? matrixSku;
  String? rItemMatrixId;
  String? matrixCodeName;
  String? barcode;
  String? lotNO;
  String? sku;
  String? quantity;
  String? returningOrderId;
  String? reason;

  String? orderStatusId;
  String? id;

  ReturningOrderLine({
    this.name,
    this.id,
    this.priceWTax,
    this.price,
    this.barcode,
    this.itemId,
    this.sku,
    this.quantity,
    this.returningOrderId,
    this.orderStatusId,
    this.tax,this.matrixCode,this.rItemMatrixId,this.matrixCodeName,
    this.lotNO,
    this.reason,
    this.matrixBarcode,
    this.matrixSku
  });

  ReturningOrderLine.fromMap(Map<String, dynamic> map) {
    itemId = map['item_id'];
    name = map['name'];
    price = map['price'];
    sku = map['sku'] ;
    returningOrderId = map['inventory_counting_line_id'] ;
    barcode = map['barcode'];
  }
  Map<String,dynamic> toMap(){
    Map<String,dynamic> map = {
      'return_orderline_id': id,
      'return_order_id': returningOrderId,
      'item_name': name,
      'item_barcode': barcode,
      'item_id': itemId,
      'item_sku': sku,
      'price': price,
      'pricewTax': priceWTax,
      'tax': tax,
      'matrix_barcode': matrixBarcode,
      'matrix_sku': matrixSku,
      'matrixCode': matrixCode,
      'r_item_matrix_id': rItemMatrixId,
      'matrixCodeName': matrixCodeName,
      'lotNO': lotNO,
      'return_reason': reason,
      'quantity': quantity,
      'order_status_id': orderStatusId,
    };
    return map;
  }

}
