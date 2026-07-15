
class ItemHistory{
  int ? id;
  String ? itemId;
  String ? name;
  String ? barcode;
  String ? price;
  String ? quantity;
  String ? page;
  String ? inventoryLines;
  ItemHistory({this.id, this.itemId, this.name, this.page,this.barcode, this.price,
      this.quantity,this.inventoryLines});

  Map<String, dynamic> toMap() {
    Map<String, dynamic> map = {
      'id': id,
      'item_id': itemId,
      'page': page,
      'name': name,
      'barcode': barcode,
      'price': price,
      'quantity': quantity,
      'inventory_lines': inventoryLines,
    };
    return map;
  }

  ItemHistory.fromMap(Map<String, dynamic> map){
    id = map['id'];
    itemId = map['item_id'];
    name = map['name'];
    barcode = map['barcode'];
    page = map['page'];
    price = map['price'];
    quantity = map['quantity'];
    inventoryLines = map['inventory_lines'];
  }
}
