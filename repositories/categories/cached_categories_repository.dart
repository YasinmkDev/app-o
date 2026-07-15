import 'package:resturantpos/global/global_functions.dart';

import '../../cache/entities/categories/categories_cache.dart';
import '../../global/global_vars.dart';
import 'category_repository.dart' as remote;

class CachedCategoriesRepository {
  final _cache = CategoriesCache();

  bool _isCacheEnabled() {
    // Check if cache is enabled from administrations
    final admin = getLocalAdministrationByName(enableCacheLocalKey);

    // Bootstrap logic: On first load when administrations is empty,
    // we need to enable cache to allow initial caching
    bool enabled;
    if (administrations.isEmpty) {
      // First load: Enable cache for bootstrap
      print(
          "First load detected (administrations.isEmpty), cache will be ENABLED for bootstrap");
      enabled = true;
    } else {
      // Subsequent loads: Check the administration value
      enabled = admin?["administrationValue"] == "true";
    }

    print(
        "Categories cache enabled check: ${enabled ? 'YES' : 'NO'} (admin: $admin)");
    return enabled;
  }

  /// First boot or empty cache: call getAllCategories() (has image), then cache.
  Future<List<dynamic>> getAllCategoriesSeed() async {
    if (_isCacheEnabled()) {
      final local = await _cache.readAllAsJson(hydrateImages: true);
      if (local.isNotEmpty) return local;
    }

    if (categories.isNotEmpty) {
      print('reading categories from global (seed, skip API)');
      return List<dynamic>.from(categories);
    }

    final list = await remote.CategoryRepository().getCategoriesByBranch(
      branchId,
      showOnlyAssigned: false,
      showPictures: true,
    );
    if (_isCacheEnabled()) {
      await _cache.writeAllFromApi(list);
    }
    return list;
  }

  /// Normal lightweight read (local-first). Hydrates images so UI can use categories and image.
  Future<List<dynamic>> getAllCategoriesLight(
      {bool forceRemote = false}) async {
    if (_isCacheEnabled() && !forceRemote) {
      final local = await _cache.readAllAsJson(hydrateImages: true);
      if (local.isNotEmpty) {
        print("reading categories from cache");
        return local;
      }
    }

    if (!forceRemote && categories.isNotEmpty) {
      print('reading categories from global (skip API until forceRemote)');
      return List<dynamic>.from(categories);
    }

    final list = await remote.CategoryRepository().getCategoriesByBranch(
      branchId,
      showOnlyAssigned: false,
      showPictures: true,
    );
    if (_isCacheEnabled()) {
      print("caching all categories");
      await _cache.writeAllFromApi(list);
      // return hydrated from local so every record has image when possible
      return await _cache.readAllAsJson(hydrateImages: true);
    }
    return list;
  }

  Future<void> applyPatches(patches) async {
    if (!_isCacheEnabled()) return;
    print("applying category patches");
    await _cache.mergePatches(patches);
  }

  /// Helper to hydrate a single map (if UI ever needs lazy image)
  Future<Map<String, dynamic>> hydrateImageFor(
      Map<String, dynamic> category) async {
    if (!category.containsKey('image') || category['image'] == null) {
      final s = await _cache.getBase64ImageById('${category['category_id']}');
      if (s != null) category['image'] = s;
    }
    return category;
  }
}
