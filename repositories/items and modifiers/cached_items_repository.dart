import 'package:resturantpos/global/global_functions.dart';
import 'package:resturantpos/global/global_vars.dart';

import '../../cache/entities/items/items_cache.dart';
import 'items_repository.dart' as remote;

class CachedItemsRepository {
  final _cache = ItemsCache();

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

    print("Cache enabled check: ${enabled ? 'YES' : 'NO'} (admin: $admin)");
    return enabled;
  }

  /// First boot or empty cache: call getAllItems() (has image), then cache.
  Future<List<dynamic>> getAllItemsSeed() async {
    if (_isCacheEnabled()) {
      final local = await _cache.readAllAsJson(hydrateImages: true);
      if (local.isNotEmpty) return local;
    }

    final list =
        await remote.ItemRepository().getAllItems(); // ShowPicture=true
    if (_isCacheEnabled()) {
      await _cache.writeAllFromApi(list);
    }
    return list;
  }

  /// Normal lightweight read (local-first). Hydrates images so UI can use items and modifiers[i]["item_image"].
  Future<List<dynamic>> getAllItemsLight({bool forceRemote = false}) async {
    if (_isCacheEnabled() && !forceRemote) {
      final local = await _cache.readAllAsJson(hydrateImages: true);
      if (local.isNotEmpty) {
        print("reading items and modifiers from cache");
        return local;
      }
    }

    final list = await remote.ItemRepository().getAllItemsLight();
    if (_isCacheEnabled()) {
      print("caching all items and modifiers");
      await _cache.writeAllFromApi(list);
      // return hydrated from local so every record has item_image when possible
      return await _cache.readAllAsJson(hydrateImages: true);
    }
    return list;
  }

  /// Load all items using pagination (200 items per page)
  /// [onProgress] - callback with (currentCount, pageNumber) for progress updates
  /// [forceRemote] - force remote fetch even if cache exists
  Future<List<dynamic>> getAllItemsLightPaginated({
    Function(int currentCount, int pageNumber)? onProgress,
    void Function(List<dynamic> page, int skip, int pageNumber)? onPageLoaded,
    int startSkip = 0,
    bool forceRemote = false,
  }) async {
    // Check cache first if not forcing remote
    if (_isCacheEnabled() && !forceRemote) {
      final local = await _cache.readAllAsJson(hydrateImages: true);
      if (local.isNotEmpty) {
        print("reading items and modifiers from cache");
        return local;
      }
    }

    const pageSize = 150; // Items per page
    final List<dynamic> allItems = [];
    int skip = startSkip;
    int pageNumber = (startSkip ~/ pageSize) + 1;
    bool hasMore = true;

    print("Starting paginated item loading (pageSize: $pageSize)");

    while (hasMore) {
      try {
        final page = await remote.ItemRepository().getAllItemsLightPaginated(
          skip: skip,
          take: pageSize,
          showPicture: true,
        );

        print(
            "Page $pageNumber: Received ${page.length} items at skip $skip");

        // If page is empty, we've reached the end
        if (page.isEmpty) {
          hasMore = false;
          print("No more items to load at skip $skip (empty page)");
        } else {
          // Add items to our collection
          allItems.addAll(page);
          onPageLoaded?.call(page, skip, pageNumber);
          onProgress?.call(startSkip + allItems.length, pageNumber);
          print(
              "Loaded page $pageNumber: ${page.length} items (total: ${startSkip + allItems.length})");

          // Check if we've reached the last page
          // If we got fewer items than page size, this is the last page
          if (page.length < pageSize) {
            hasMore = false;
            print(
                "Reached last page (got ${page.length} items, expected up to $pageSize)");
          } else {
            // If we got exactly pageSize items, there might be more
            // Prepare for next page
            print("Got exactly $pageSize items, continuing to next page...");
          }

          // Always increment for next iteration (if we continue)
          if (hasMore) {
            skip += pageSize;
            pageNumber++;
            // Small delay to prevent overwhelming server
            await Future.delayed(const Duration(milliseconds: 100));
          }
        }
      } catch (e) {
        print("ERROR loading items at skip $skip: $e");
        rethrow;
      }
    }

    print(
        "Finished paginated loading: ${allItems.length} total items loaded in ${pageNumber - 1} page(s)");

    // Cache the results if enabled
    if (_isCacheEnabled()) {
      print("caching all items and modifiers from pagination");
      if (startSkip > 0) {
        // If caller is resuming, we must re-cache the full list.
        // Caller is expected to pass previously loaded items via onPageLoaded.
        // Best-effort: cache only the newly fetched tail.
        await _cache.writeAllFromApi(allItems);
      } else {
        await _cache.writeAllFromApi(allItems);
      }
      // return hydrated from local so every record has item_image when possible
      return await _cache.readAllAsJson(hydrateImages: true);
    }

    return allItems;
  }

  /// Deltas for scheduler
  Future<void> applyPatches(patches) async {
    if (!_isCacheEnabled()) return;
    print("applying patches");
    await _cache.mergePatches(patches);
  }

  /// Helper to hydrate a single map (if UI ever needs lazy image)
  Future<Map<String, dynamic>> hydrateImageFor(
      Map<String, dynamic> item) async {
    if (!item.containsKey('item_image') || item['item_image'] == null) {
      final s = await _cache.getBase64ImageById('${item['item_id']}');
      if (s != null) item['item_image'] = s;
    }
    return item;
  }
}
