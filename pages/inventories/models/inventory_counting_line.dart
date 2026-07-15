class InventoryCountingLine {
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
  String? comments;
  String? sku;
  String? actualQuantity;
  String? inventoryCountingId;
  String? reason;
  String? orderStatusId;
  String? lineId;

  InventoryCountingLine({
    this.name,
    this.lineId,
    this.priceWTax,
    this.price,
    this.barcode,
    this.itemId,
    this.sku,
    this.actualQuantity,
    this.inventoryCountingId,
    this.orderStatusId,
    this.tax,this.matrixCode,this.rItemMatrixId,this.matrixCodeName,
    this.lotNO,
    this.comments,
    this.reason
  });

  InventoryCountingLine.fromMap(Map<String, dynamic> map) {
    itemId = map['item_id'];
    name = map['name'];
    price = map['price'];
    sku = map['sku'] ;
    inventoryCountingId = map['inventory_counting_line_id'] ;
    barcode = map['barcode'];
  }
  Map<String,dynamic> toMap(){
    Map<String,dynamic> map = {
      'inventory_movement_lines_id': lineId,
      'inventory_movement_id': inventoryCountingId,
      'item_name': name,
      'item_barcode': barcode,
      'item_id': itemId,
      'sku': sku,
      'price': price,
      'pricewTax': priceWTax,
      'tax': tax,
      'matrixCode': matrixCode,
      'r_item_matrix_id': rItemMatrixId,
      'matrixCodeName': matrixCodeName,
      'lotNO': lotNO,
      'comments': comments,
      'reason_quantity_not_arrived': reason,
      'actual_quantity': actualQuantity,
      'order_status_id': orderStatusId,
    };
    return map;
  }

}
