import 'dart:convert';
import 'package:isar/isar.dart';
import 'item_entity.dart';
import 'item_image_entity.dart';
import '../../../services/isar_services/isar_services.dart';

class ItemsCache {
  // -------- SEED & READ --------

  Future<void> writeAllFromApi(List<dynamic> list) async {
    final items = <ItemEntity>[];
    final images = <ItemImageEntity>[];

    ItemEntity _itemFrom(Map m) {
      double? _num(n) => (n is num) ? n.toDouble() : double.tryParse('$n');
      DateTime? _dt(v) => v == null ? null : DateTime.tryParse('$v');
      bool? _bool(v) => (v is bool) ? v : (v == 1 || v == '1' || v == 'true');

      return ItemEntity()
        ..itemId               = '${m['item_id']}'
        ..name                 = m['name'] as String?
        ..barcode              = m['barcode']?.toString()
        ..upcSku               = m['upc_sku']?.toString()
        ..plu                  = m['plu']?.toString()
        ..price                = _num(m['price'])
        ..priceWithTax         = _num(m['pricewithTax'])
        ..cost                 = _num(m['cost'])
        ..costWithTax          = _num(m['costwithTax'])
        ..vat                  = _num(m['vat'] ?? m['tax'])
        ..taxId                = m['taxId']?.toString() ?? m['tax_id']?.toString()
        ..wmsPositionId        = m['wmsPositionId']?.toString() ??
            m['wms_position_id']?.toString()
        ..isActive             = _bool(m['is_active']) ?? true
        ..isMenuProduct        = _bool(m['is_menu_product'])
        ..requiresQuantity     = _bool(m['requires_quantity'])
        ..priceChangeAtSale    = _bool(m['price_change_at_sale'])
        ..isFavorite           = _bool(m['is_favorite'])
        ..menuCategoryId       = m['menu_category_id']?.toString()
        ..categoryName         = m['category_name'] as String?
        ..sellMeasure          = m['sell_measure']?.toString()
        ..buyMeasure           = m['buy_measure']?.toString()
        ..inventoryMeasure     = m['inventory_measure']?.toString()
        ..sellMeasureName      = m['sell_measure_name'] as String?
        ..buyMeasureName       = m['buy_measure_name'] as String?
        ..inventoryMeasureName = m['inventory_measure_name'] as String?
        ..stockmin             = _num(m['stockmin'])
        ..stockmax             = _num(m['stockmax'])
        ..quantity             = _num(m['quantity'])
        ..totalQuantity        = _num(m['total_quantity'])
        ..validDays            = (m['valid_days'] is num)
            ? (m['valid_days'] as num).toInt()
            : int.tryParse('${m['valid_days'] ?? ''}')
        ..usePercentage        = _bool(m['use_percentage'])
        ..profitPercentage     = _num(m['profit_percentage'])
        ..useMatrixInventory   = _bool(m['use_matrixInventory'])
        ..rItemMatrixId        = m['r_item_matrix_id']?.toString()
        ..matrixAtributes      = m['matrix_atributes'] as String?
        ..matrixAtributesName  = m['matrix_atributes_name'] as String?
        ..matrixBarcode        = m['matrix_barcode']?.toString()
        ..matrixPrice          = _num(m['matrix_price'])
        ..useWms               = _bool(m['use_wms'])
        ..useSerial            = _bool(m['use_serial'])
        ..maximumCredit        = _num(m['maximum_credit'])
        ..groupName            = m['group_name'] as String?
        ..manufacturer         = m['manufacturer'] as String?
        ..manufactory          = m['manufactory'] as String?
        ..externalNote         = m['external_note'] as String?
        ..description          = m['description'] as String?
        // Modifiers & matrix collections
        ..hasModifiers         = _bool(m['hasModifiers'])
        ..modifiersNumber      = (m['modifiers_number'] is num)
            ? (m['modifiers_number'] as num).toInt()
            : int.tryParse('${m['modifiers_number'] ?? ''}')
        ..modifiersJson        =
            m['modifiers'] != null ? jsonEncode(m['modifiers']) : null
        ..matrixesJson         =
            m['matrixes'] != null ? jsonEncode(m['matrixes']) : null
        // Audit
        ..updatedBy            = m['updated_by']?.toString()
        ..createdBy            = m['created_by']?.toString()
        ..updatedOn            = _dt(m['updated_on'])
        ..createdOn            = _dt(m['created_on']);
    }

    ItemImageEntity? _imageFrom(Map m) {
      final img = m['item_image'];
      if (img == null) return null;
      try {
        final bytes = base64Decode(img is String ? img : '$img');
        return ItemImageEntity()
          ..itemId   = '${m['item_id']}'
          ..bytes    = bytes
          ..mime     = 'image/png' // adjust if you know formats vary
          ..updatedOn= DateTime.tryParse('${m['updated_on'] ?? ''}');
      } catch (_) {
        return null;
      }
    }

    for (final it in list) {
      if (it is! Map) continue;
      items.add(_itemFrom(it));
      final im = _imageFrom(it);
      if (im != null) images.add(im);
    }

    await isar.writeTxn(() async {
      await isar.itemEntitys.putAll(items);
      if (images.isNotEmpty) await isar.itemImageEntitys.putAll(images);
    });
  }

  Future<List<Map<String, dynamic>>> readAllAsJson({bool hydrateImages = false}) async {
    final ents = await isar.itemEntitys.where().filter().isActiveEqualTo(true).findAll();
    final result = <Map<String, dynamic>>[];

    for (final e in ents) {
      final m = {
        'item_id'            : e.itemId,
        'name'               : e.name,
        'barcode'            : e.barcode,
        'upc_sku'            : e.upcSku,
        'plu'                : e.plu,
        'price'              : e.price,
        'pricewithTax'       : e.priceWithTax,
        'cost'               : e.cost,
        'costwithTax'        : e.costWithTax,
        'vat'                : e.vat,
        'tax'                : e.vat,
        'tax_id'             : e.taxId,
        'taxId'              : e.taxId,
        'wms_position_id'    : e.wmsPositionId,
        'wmsPositionId'      : e.wmsPositionId,
        'is_active'          : e.isActive ?? true,
        'is_menu_product'    : e.isMenuProduct,
        'requires_quantity'  : e.requiresQuantity,
        'price_change_at_sale': e.priceChangeAtSale,
        'is_favorite'        : e.isFavorite,
        'menu_category_id'   : e.menuCategoryId,
        'category_name'      : e.categoryName,
        'sell_measure'       : e.sellMeasure,
        'buy_measure'        : e.buyMeasure,
        'inventory_measure'  : e.inventoryMeasure,
        'sell_measure_name'  : e.sellMeasureName,
        'buy_measure_name'   : e.buyMeasureName,
        'inventory_measure_name': e.inventoryMeasureName,
        'stockmin'           : e.stockmin,
        'stockmax'           : e.stockmax,
        'quantity'           : e.quantity,
        'total_quantity'     : e.totalQuantity,
        'valid_days'         : e.validDays,
        'use_percentage'     : e.usePercentage,
        'profit_percentage'  : e.profitPercentage,
        'use_matrixInventory': e.useMatrixInventory,
        'r_item_matrix_id'   : e.rItemMatrixId,
        'matrix_atributes'   : e.matrixAtributes,
        'matrix_atributes_name': e.matrixAtributesName,
        'matrix_barcode'     : e.matrixBarcode,
        'matrix_price'       : e.matrixPrice,
        'use_wms'            : e.useWms,
        'use_serial'         : e.useSerial,
        'maximum_credit'     : e.maximumCredit,
        'group_name'         : e.groupName,
        'manufacturer'       : e.manufacturer,
        'manufactory'        : e.manufactory,
        'external_note'      : e.externalNote,
        'description'        : e.description,
        'updated_by'         : e.updatedBy,
        'created_by'         : e.createdBy,
        'updated_on'         : e.updatedOn?.toIso8601String(),
        'created_on'         : e.createdOn?.toIso8601String(),
        'hasModifiers'       : e.hasModifiers,
        'modifiers_number'   : e.modifiersNumber,
        'modifiers'          : e.modifiersJson != null
            ? jsonDecode(e.modifiersJson!)
            : null,
        'matrixes'           : e.matrixesJson != null
            ? jsonDecode(e.matrixesJson!)
            : null,
        // 'item_image' will be added below if hydrateImages=true
      };

      if (hydrateImages) {
        final img = await isar.itemImageEntitys.filter().itemIdEqualTo(e.itemId).findFirst();
        if (img?.bytes != null) {
          m['item_image'] = base64Encode(img!.bytes);
        }
      }
      result.add(m);
    }
    return result;
  }

  // -------- DELTAS --------

  Future<void> mergePatches(List<dynamic> patches) async {
    if (patches.isEmpty) return;

    await isar.writeTxn(() async {
      for (final p in patches) {
        if (p is! Map) continue;
        // map to item
        final list = [p];
        await writeAllFromApi(list); // reuses the mapper & upserts both item and image
      }
    });
  }

  // -------- IMAGE HELPERS (on-demand UI) --------

  Future<String?> getBase64ImageById(String itemId) async {
    final img = await isar.itemImageEntitys.filter().itemIdEqualTo(itemId).findFirst();
    if (img?.bytes == null) return null;
    return base64Encode(img!.bytes);
  }
}
