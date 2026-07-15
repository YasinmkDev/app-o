// To parse this JSON data, do
//
//     final itemCategory = itemCategoryFromJson(jsonString);

import 'dart:convert';

ItemCategory itemCategoryFromJson(String str) => ItemCategory.fromJson(json.decode(str));

String itemCategoryToJson(ItemCategory data) => json.encode(data.toJson());

/// Backend often uses the nil UUID for "no parent"; the UI uses [null] instead.
String? normalizeCategoryParentId(dynamic value) {
  if (value == null) return null;
  final s = value.toString().trim();
  if (s.isEmpty) return null;
  const nilUuid = '00000000-0000-0000-0000-000000000000';
  if (s.toLowerCase() == nilUuid) return null;
  return s;
}

class ItemCategory {
  String ?categoryId;
  String ?categoryName;
  String ?parentCategoryId;
  int ?color;
  String ?image;
  bool ?isActive;
  String ?description;
  bool ?isMenu;
  String ?skuCode;
  String ?inventoryListId;
  int ?sort;
  bool ?showGrid;
  String ?employeeId;
  String ?companyId;
  String ?branchId;
  String ?transactionEmployeeId;
  // List<ItemCategory> ?childCategories;

  ItemCategory({
    this.categoryId,
    this.categoryName,
    this.parentCategoryId,
    this.color,
    this.image,
    this.isActive,
    this.description,
    this.isMenu,
    this.skuCode,
    this.inventoryListId,
    this.sort,
    this.showGrid,
    this.employeeId,
    this.companyId,
    this.branchId,
    this.transactionEmployeeId,
    // this.childCategories
  });

  factory ItemCategory.fromJson(Map<String, dynamic> json) => ItemCategory(
    categoryId: json["category_id"],
    categoryName: json["category_name"],
    parentCategoryId: normalizeCategoryParentId(
        json["parent_category_id"] ?? json["parentCategoryId"]),
    color: json["color"],
    image: json["image"],
    isActive: json["is_active"],
    description: json["description"],
    isMenu: json["is_menu"],
    skuCode: json["skuCode"],
    inventoryListId: json["inventory_list_id"],
    sort: json["sort"],
    showGrid: json["showGrid"],
    employeeId: json["employeeId"],
    companyId: json["companyId"],
    branchId: json["branchId"],
    transactionEmployeeId: json["transactionEmployeeId"],
    // childCategories: [],
  );

  Map<String, dynamic> toJson() => {
    "category_id": categoryId,
    "category_name": categoryName,
    "parent_category_id": normalizeCategoryParentId(parentCategoryId),
    "color": color ?? 0,
    "image": image,
    "is_active": isActive ?? true,
    "description": description,
    "is_menu": isMenu ?? true,
    "skuCode": skuCode,
    "inventory_list_id": inventoryListId,
    "sort": sort ?? 0,
    "showGrid": showGrid ?? true,
    "employeeId": employeeId,
    "companyId": companyId,
    "branchId": branchId,
    "transactionEmployeeId": transactionEmployeeId,
  };
  Map<String, dynamic> toJsonTest() => {
    "category_id": categoryId,
    "category_name": categoryName,
    "parent_category_id": normalizeCategoryParentId(parentCategoryId),
    "color": color,
    "image": image,
    // "child_categories": childCategories,
  };
}
