import 'package:isar/isar.dart';
part 'item_entity.g.dart';

@collection
class ItemEntity {
  Id? isarId;

  @Index(unique: true, replace: true)
  late String itemId; // item_id (GUID as text)

  @Index(caseSensitive: false)
  String? name;

  // Codes / search
  @Index() String? barcode;
  @Index() String? upcSku; // upc_sku
  @Index() String? plu;

  // Prices / costs / tax
  double? price;
  double? priceWithTax;
  double? cost;
  double? costWithTax;
  double? vat;
  /// FK to tax row (`/tax/GetAll`); optional.
  String? taxId;
  /// WMS / inventory position id when applicable; optional.
  String? wmsPositionId;

  // Status / flags
  bool? isActive;
  bool? isMenuProduct;
  bool? requiresQuantity;
  bool? priceChangeAtSale;
  bool? isFavorite;

  // Relations / names
  @Index() String? menuCategoryId;
  String? categoryName;

  // Measures
  String? sellMeasure;
  String? buyMeasure;
  String? inventoryMeasure;
  String? sellMeasureName;
  String? buyMeasureName;
  String? inventoryMeasureName;

  // Misc you used
  double? stockmin;
  double? stockmax;
  double? quantity;
  double? totalQuantity;
  int? validDays;
  bool? usePercentage;
  double? profitPercentage;
  bool? useMatrixInventory;
  String? rItemMatrixId;
  String? matrixAtributes;
  String? matrixAtributesName;
  String? matrixBarcode;
  double? matrixPrice;
  bool? useWms;
  bool? useSerial;
  double? maximumCredit;
  String? groupName;
  String? manufacturer;
  String? manufactory;     // you had both manufacturer/manufactory in sample
  String? externalNote;
  String? description;

  // Modifiers / matrix collections from light & paginated endpoints
  bool? hasModifiers;          // hasModifiers
  int? modifiersNumber;        // modifiers_number
  String? modifiersJson;       // JSON-encoded list from "modifiers"
  String? matrixesJson;        // JSON-encoded list from "matrixes"

  // Audit
  String? updatedBy;
  String? createdBy;
  @Index() DateTime? updatedOn;
  DateTime? createdOn;
}
