class Item {
  String? name;
  String? category;
  String? itemId;
  double? price;
  double? priceWithTask;
  String? barcode;
  String? sku;
  int? quantity;
  String? lineId;
  String? plu;
  String? matrixId;
  /// Display label of the selected matrix/variant (e.g. "Yellow, M").
  String? matrixName;
  String? measureName;
  String? reason;
  String? lotNo;
  String? position;
  String? serialNo;
  bool? useLotNo;
  bool? useWms;
  bool? useSerialNo;
  bool? matrix;
  /// Current balance from inventory (optional)
  num? balance;
  /// Base64 image string (optional)
  String? image;
  String? description;
  /// WMS position (used when wmsInventory is enabled)
  String? wmpPosition;

  Item({
    this.category,
    this.name,
    this.priceWithTask,
    this.price,
    this.barcode,
    this.itemId,
    this.sku,
    this.quantity,
    this.plu,
    this.lineId,
    this.matrixId,
    this.matrixName,
    this.measureName,
    this.reason,
    this.position,
    this.lotNo,
    this.serialNo,
    this.useLotNo,
    this.useWms,
    this.useSerialNo,
    this.balance,
    this.image,
    this.description,
    this.wmpPosition,
  });

  Item.fromMap(Map<String, dynamic> map) {
    category = map['category'];
    itemId = map['item_id'];
    name = map['name'] ?? "";
    plu = map['plu'];
    price = map['price'];
    sku = map['sku'];
    quantity = 1;
    lineId = map['inventory_counting_line_id'] ?? "";
    barcode = map['barcode'];
    measureName = map['inventoryMeasureName'] ?? "";
    useLotNo = map['use_lotNO'] ?? false;
    useSerialNo = map['use_serials_inventory'] ?? false;
    useWms = map['use_wms'] ?? false;
    balance = map['balance'];
    image = map['image'];
    description = map['description'];
    wmpPosition = map['wms_position'] ?? map['position'];
  }
}
