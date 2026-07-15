import 'dart:convert';

Product itemFromJson(String str) => Product.fromJson(json.decode(str));

String itemToJson(Product data) => json.encode(data.toJson());

class Product {
  String? itemId;
  String? name;
  double? price;
  String? description;
  double? pricewithTax;
  double? costwithTax;
  double? cost;
  String? upcSku;
  String? barcode;
  String? menuCategoryId;
  String? itemImage;
  String? quantityInaBox;
  double? tax;
  bool? useModifier;
  bool? useMatrix;
  bool requiresQuantity;
  bool? priceChangeAtSale;
  double? maxPrice;
  double? minPrice;
  String? measure;
  String? image;
  bool? isCombo;
  String? mixMatchId;
  bool? hasModifiers;
  bool inventoryControl;
  List? modifiers;
  /// Optional; used by purchase order line editor / barcode mapping.
  String? taxId;
  String? wmsPositionId;

  Product({
    this.itemId,
    this.name,
    this.price,
    this.description,
    this.pricewithTax,
    this.costwithTax,
    this.cost,
    this.upcSku,
    this.barcode,
    this.menuCategoryId,
    this.itemImage,
    this.quantityInaBox,
    this.tax,
    this.useMatrix,
    this.useModifier,
    this.requiresQuantity = false,
    this.priceChangeAtSale,
    this.minPrice,
    this.maxPrice,
    this.image,
    this.isCombo,
    this.mixMatchId,
    this.hasModifiers,
    this.inventoryControl = false,
    this.modifiers,
    this.taxId,
    this.wmsPositionId,
  });

  factory Product.fromJson(Map<dynamic, dynamic> json) {
    // Helper function to safely convert to double
    double? _toDouble(dynamic value) {
      if (value == null) return null;
      if (value is num) return value.toDouble();
      return double.tryParse(value.toString());
    }

    final itemId = json["item_id"]?.toString() ?? json["id"]?.toString();
    final imageStr = json["item_image"]?.toString() ?? json["photo"]?.toString();
    final priceWithTax = _toDouble(json["pricewithTax"]) ?? _toDouble(json["price"]);
    // Combo: explicit flag, or API sends combo as {id: <comboId>, name, ...} with no item_id (id IS the combo/mixMatchId).
    final hasExplicitItemId = json["item_id"] != null && json["item_id"].toString().trim().isNotEmpty;
    final isComboByStructure = !hasExplicitItemId && (json["id"] != null && json["id"].toString().trim().isNotEmpty);
    final isCombo = json["isCombo"] == true || json["is_combo"] == true || json["isMixMatch"] == true || isComboByStructure;
    final mixMatchIdRaw = json["mixMatchId"]?.toString() ?? json["mix_match_id"]?.toString();
    // For combos: mixMatchId must be the combo id. Use itemId when API didn't send mix_match_id (e.g. combo payload uses "id" as combo id).
    final mixMatchId = mixMatchIdRaw?.isNotEmpty == true
        ? mixMatchIdRaw
        : (isCombo && itemId != null && itemId.isNotEmpty ? itemId : null);
    return Product(
      itemId: itemId,
      name: json["name"]?.toString(),
      price: _toDouble(json["price"]),
      description: json["description"]?.toString(),
      pricewithTax: priceWithTax,
      costwithTax: _toDouble(json["costwithTax"]),
      cost: _toDouble(json["cost"]),
      upcSku: json["upc_sku"]?.toString(),
      barcode: json["barcode"]?.toString(),
      menuCategoryId: json["menu_category_id"]?.toString() ?? json["menuCategoryId"]?.toString(),
      itemImage: imageStr,
      quantityInaBox: json["quantity_in_a_box"]?.toString(),
      tax: _toDouble(json["tax"]),
      useModifier: json["use_modifiers"] ?? false,
      useMatrix: json["use_matrix"] ?? false,
      priceChangeAtSale: json["price_change_at_sale"] ?? false,
      requiresQuantity: json["requires_quantity"] ?? false,
      minPrice: _toDouble(json["minimumPrice"]),
      maxPrice: _toDouble(json["maximumPrice"]),
      image: imageStr,
      isCombo: isCombo,
      mixMatchId: mixMatchId,
      hasModifiers: json["hasModifiers"] ??
          json["has_modifiers"] ??
          json["use_modifiers"] ??
          false,
      inventoryControl: json["inventory_control"] == true ||
          json["inventoryControl"] == true,
      modifiers: json["modifiers"] is List
          ? List.from(json["modifiers"])
          : <dynamic>[],
      taxId: json["taxId"]?.toString() ?? json["tax_id"]?.toString(),
      wmsPositionId: json["wmsPositionId"]?.toString() ??
          json["wms_position_id"]?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        "item_id": itemId,
        "name": name,
        "price": price,
        "description": description,
        "pricewithTax": pricewithTax,
        "costwithTax": costwithTax,
        "cost": cost,
        "upc_sku": upcSku,
        "barcode": barcode,
        "menu_category_id": menuCategoryId,
        "item_image": itemImage,
        "quantity_in_a_box": quantityInaBox,
        "tax": tax,
        "hasModifiers": hasModifiers,
        "inventory_control": inventoryControl,
        "modifiers": modifiers,
        if (taxId != null) "taxId": taxId,
        if (wmsPositionId != null) "wmsPositionId": wmsPositionId,
      };
}
