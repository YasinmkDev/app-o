import 'dart:convert';
import 'package:isar/isar.dart';
import '../../../services/isar_services/isar_services.dart';
import 'category_entity.dart';
import 'category_image_entity.dart';

class CategoriesCache {
  Future<void> writeAllFromApi(List<dynamic> list) async {
    print("CategoriesCache.writeAllFromApi: Processing ${list.length} items");
    final cats = <CategoryEntity>[];
    final images = <CategoryImageEntity>[];

    CategoryEntity _categoryFrom(Map m) {
      DateTime? _dt(v) => v == null ? null : DateTime.tryParse('$v');
      bool? _bool(v) => (v is bool) ? v : (v == 1 || v == '1' || v == 'true');
      int? _int(v) => (v is num) ? v.toInt() : int.tryParse('$v');

      return CategoryEntity()
        ..categoryId = '${m['category_id']}'
        ..categoryName = m['category_name'] as String?
        ..parentCategoryId = m['parent_category_id']?.toString()
        ..color = _int(m['color'])
        ..isActive = _bool(m['is_active']) ?? true
        ..isMenu = _bool(m['is_menu']) ?? false
        ..branchId = m['branchId']?.toString()
        ..companyId = m['companyId']?.toString()
        ..employeeId = m['employeeId']?.toString()
        ..customFields =
            m['custom_fields'] != null ? jsonEncode(m['custom_fields']) : null
        ..updatedBy = m['updated_by']?.toString()
        ..createdBy = m['created_by']?.toString()
        ..updatedOn = _dt(m['updated_on'])
        ..createdOn = _dt(m['created_on']);
    }

    CategoryImageEntity? _imageFrom(Map m) {
      final img = m['image'];
      if (img == null) return null;
      try {
        final bytes = base64Decode(img is String ? img : '$img');
        return CategoryImageEntity()
          ..categoryId = '${m['category_id']}'
          ..bytes = bytes
          ..mime = 'image/png' // adjust if you know formats vary
          ..updatedOn = DateTime.tryParse('${m['updated_on'] ?? ''}');
      } catch (_) {
        return null;
      }
    }

    for (final it in list) {
      if (it is! Map) continue;
      cats.add(_categoryFrom(it));
      final im = _imageFrom(it);
      if (im != null) images.add(im);
    }

    await isar.writeTxn(() async {
      await isar.categoryEntitys.putAll(cats);
      if (images.isNotEmpty) await isar.categoryImageEntitys.putAll(images);
    });
    print(
        "CategoriesCache.writeAllFromApi: Wrote ${cats.length} categories to Isar");
  }

  Future<List<Map<String, dynamic>>> readAllAsJson(
      {bool hydrateImages = false}) async {
    final ents = await isar.categoryEntitys
        .where()
        .filter()
        .isActiveEqualTo(true)
        .findAll();
    print(
        "CategoriesCache.readAllAsJson: Found ${ents.length} active categories in Isar");
    final result = <Map<String, dynamic>>[];
    for (final e in ents) {
      final m = <String, dynamic>{
        'category_id': e.categoryId,
        'category_name': e.categoryName,
        'parent_category_id': e.parentCategoryId,
        'color': e.color,
        'is_active': e.isActive ?? true,
        'is_menu': e.isMenu ?? false,
        'branchId': e.branchId,
        'companyId': e.companyId,
        'employeeId': e.employeeId,
        'custom_fields':
            e.customFields != null ? jsonDecode(e.customFields!) : {},
        'updated_on': e.updatedOn?.toIso8601String(),
        'created_on': e.createdOn?.toIso8601String(),
      };
      if (hydrateImages) {
        final img = await isar.categoryImageEntitys
            .filter()
            .categoryIdEqualTo(e.categoryId)
            .findFirst();
        if (img?.bytes != null) {
          m['image'] = base64Encode(img!.bytes);
        }
      }
      result.add(m);
    }
    return result;
  }

  Future<void> mergePatches(List<dynamic> patches) async {
    if (patches.isEmpty) return;

    await isar.writeTxn(() async {
      for (final p in patches) {
        if (p is! Map) continue;
        // map to category
        final list = [p];
        await writeAllFromApi(
            list); // reuses the mapper & upserts both category and image
      }
    });
  }

  // -------- IMAGE HELPERS (on-demand UI) --------

  Future<String?> getBase64ImageById(String categoryId) async {
    final img = await isar.categoryImageEntitys
        .filter()
        .categoryIdEqualTo(categoryId)
        .findFirst();
    if (img?.bytes == null) return null;
    return base64Encode(img!.bytes);
  }
}
