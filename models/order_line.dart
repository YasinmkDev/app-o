import 'dart:convert';

import 'package:hive/hive.dart';

import '../constants.dart';
part 'order_line.g.dart';
List<OrderLine> orderItemsFromJson(String str) =>
    List<OrderLine>.from(json.decode(str).map((x) => OrderLine.fromMap(x)));


String orderItemsToJson(List<OrderLine> data) =>
    json.encode(List<dynamic>.from(data.map((e) => e.toMap())));

@HiveType(typeId: 1)
class OrderLine {
  @HiveField(0)
  String? orderLineId;
  @HiveField(1)
  String? orderId;
  @HiveField(2)
  String? itemId;
  @HiveField(3)
  double? quantity;
  @HiveField(4)
  double? total;
  @HiveField(5)
  double? price;
  @HiveField(6)
  List  modifiers = [];
  @HiveField(7)
  Map ?matrix ;
  @HiveField(8)
  String? name;
  @HiveField(9)
  String  note;
  @HiveField(10)
  String? barcode;
  @HiveField(11)
  String? sku;
  @HiveField(12)
  String? parentOrderLineId;
  @HiveField(13)
  String? tax;
  @HiveField(14)
  String? customerSplit;
  @HiveField(15)
  String? printTime;
  @HiveField(16)
  bool isPrintToKitchen ;
  bool ?isCombo;
  String ?mixMatchId;

  /// In-memory only (not Hive). Ingredients the customer wants "within" the item.
  List<String>? ingredientsWithin;
  /// In-memory only (not Hive). Ingredients the customer wants "without".
  List<String>? ingredientsWithout;
  /// In-memory only (not Hive). Ingredients the customer wants "aside" (on the side).
  List<String>? ingredientsAside;
  /// In-memory only (not Hive). Serve after this many minutes (e.g. 10 = "in 10 min").
  int? delayMinutes;

  /// Note text for display only (strips __ING__ ingredients/delay payload so UI shows just the user note).
  String get displayNote {
    if (note.isEmpty) return note;
    if (note.contains("__ING__")) {
      final parts = note.split("__ING__");
      return parts[0].trim();
    }
    return note;
  }

  /// Whether this line references a catalog item (opens product info dialog).
  bool get hasProductCatalogReference {
    if (itemId == null) return false;
    final id = itemId.toString().trim();
    return id.isNotEmpty && id != nullId;
  }

  /// Minimal map for product info dialog / inventory hooks (uses [itemId], name, note, sku).
  Map<String, dynamic> toProductInfoItemMap() {
    final taxVal = double.tryParse(tax?.toString().trim() ?? '') ?? 0.0;
    final map = <String, dynamic>{
      'item_id': itemId,
      'name': name ?? '',
      'price': price ?? 0.0,
      'tax': taxVal,
      if (displayNote.isNotEmpty) 'description': displayNote,
      if (barcode != null && barcode!.trim().isNotEmpty) 'barcode': barcode,
      if (sku != null && sku!.trim().isNotEmpty) 'upc_sku': sku,
    };
    if (matrix != null) {
      final mn = matrix!['matrix_atributes_name'];
      if (mn != null && mn.toString().trim().isNotEmpty) {
        map['matrix_variant'] = mn.toString();
      }
    }
    return map;
  }

  OrderLine({this.orderLineId,this.note = "", this.orderId, this.itemId, this.parentOrderLineId,this.tax,
    this.quantity, this.price,this.name,this.matrix,this.barcode,this.sku,this.total,
    List modifiers = const [],
    this.customerSplit,
    this.printTime,
    this.isPrintToKitchen = false,
    this.isCombo,
    this.mixMatchId
  });

  factory OrderLine.fromMap(Map<String, dynamic> json) => OrderLine(
    orderLineId: json['order_lines_id'],
    orderId:json['order_id'],
    itemId: json['item_id'],
    quantity: double.parse(json['quantity'].toString()),
    price: double.parse(json['price'].toString()),
    name: json['product_name'],
    note: json['product_description']??"",
    parentOrderLineId: json['parent_order_line_id'],
    total: json['total'],
    tax: json['tax'].toString(),
    customerSplit: json['customer_split'],
    printTime: json['print_time'],
    modifiers: json["modifiers"]??[],
    isCombo: json["isMixMatch"]??false,
    mixMatchId: json["mixMatchId"]??false
  );
  Map<String, dynamic> toMap() {
    return {
  'order_lines_id': "$orderLineId",
  'order_id': orderId,
  'item_id': "$itemId",
  'quantity': quantity.toString(),
  'price': price.toString(),
  'product_description': "${note + ""}",
  'product_name': name.toString(),
  'tax': tax != null?tax.toString():"0",
  'total': price!*quantity!,
  'matrixCode': matrix !=null? matrix!["codeMatrix"]:nullId,
  'r_item_matrix_id':matrix !=null? matrix!["r_item_matrix_id"] :nullId,
  'matrixCodeName':matrix !=null? matrix!["matrix_atributes_name"]:" ",
  'matrix_sku':matrix !=null? matrix!["matrix_sku"]:"",
  'customer_split':customerSplit,
  'print_time':printTime,
  'modifiers':modifiers,
    'isMixMatch':isCombo,
    'mixMatchId':mixMatchId
  };
  // 'parent_order_line_id':parentOrderLineId??nullId
}
}
