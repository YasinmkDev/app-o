import 'package:resturantpos/global/administration_value_normalizer.dart';
import 'package:resturantpos/global/global_functions.dart';
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/repositories/administrations/administrations_repository.dart'
    as remote;

import '../../cache/entities/administrations/administrations_cache.dart';

class CachedAdministrationsRepository {
  final _cache = AdministrationsCache();

  bool _isCacheEnabled() {
    // Check if cache is enabled from administrations
    final admin = getLocalAdministrationByName(enableCacheLocalKey);

    // Bootstrap logic: On first load when administrations is empty,
    // we need to enable cache to allow initial caching
    // This breaks the circular dependency where we need administrations to know
    // if cache is enabled, but we can't load administrations without knowing
    // if cache is enabled
    bool enabled;
    // if (administrations.isEmpty) {
    //   // First load: If we have cached data, cache is enabled
    //   // This allows us to read from cache on subsequent app starts
    //   print(
    //       "First load detected (administrations.isEmpty), cache will be ENABLED for bootstrap");
    //   enabled = true;
    // } else
    // {
      // Subsequent loads: Check the administration value
      enabled = admin?["administrationValue"] == "true";
    // }

    print(
        "Cache enabled check: ${enabled ? 'YES' : 'NO'} (admin: $admin, first load: ${administrations.isEmpty})");
    return enabled;
  }

  /// Check if error is retryable (timeouts, network errors, 500s)
  /// Returns false for client errors (400, 404, 403, etc.)
  bool _isRetryableError(dynamic error) {
    final errorStr = error.toString().toLowerCase();

    // DioException types that are retryable
    if (errorStr.contains('connection') ||
        errorStr.contains('timeout') ||
        errorStr.contains('network') ||
        errorStr.contains('socket')) {
      return true;
    }

    // Server errors (500s) are retryable
    if (errorStr.contains('500') ||
        errorStr.contains('502') ||
        errorStr.contains('503') ||
        errorStr.contains('504')) {
      return true;
    }

    // Client errors (400s) are NOT retryable
    if (errorStr.contains('400') ||
        errorStr.contains('401') ||
        errorStr.contains('403') ||
        errorStr.contains('404') ||
        errorStr.contains('422')) {
      return false;
    }

    // Default: retry for unknown errors
    return true;
  }

  /// Get human-readable error type for logging
  String _getErrorType(dynamic error) {
    final errorStr = error.toString().toLowerCase();
    if (errorStr.contains('timeout')) return 'timeout';
    if (errorStr.contains('connection')) return 'connection error';
    if (errorStr.contains('network')) return 'network error';
    if (errorStr.contains('500')) return 'server error (500)';
    if (errorStr.contains('502')) return 'bad gateway (502)';
    if (errorStr.contains('503')) return 'service unavailable (503)';
    return 'unknown error';
  }

  /// Local-first for GetAllByBranch
  Future<List<dynamic>> getAdministrationsByBranch(String branchId, ctx, {bool forceRemote = false}) async {
    print("Getting administrations for branch: $branchId");

    // Try to read from cache first
    if (_isCacheEnabled() && !forceRemote) {
      print("Cache is enabled, checking local cache...");
      final local = await _cache.readAllByBranchAsJson(branchId);
      print("Found ${local.length} administrations in cache");
      if (local.isNotEmpty) {
        print("Returning cached administrations");
        return local;
      }
      print("Cache is empty, will fetch from API");
    } else {
      print("Cache is disabled or forceRemote is true, fetching from API");
    }

    // Fetch from API with retry logic (only for timeouts and network errors)
    print("Fetching administrations from API...");
    List<dynamic> list = [];
    int retryCount = 0;
    const maxRetries = 3;
    while (retryCount < maxRetries) {
      try {
        list = await remote.AdministrationsRepository()
            .getAllAdministrationsByBranchAndNames();
        print(
            "Received ${list.length} administrations from API (attempt ${retryCount + 1})");

        // Validate the response and normalize boolean values to lowercase
        if (list.isNotEmpty) {
          normalizeAdministrationList(list);
          break; // Success, exit retry loop
        } else {
          print("API returned empty list, retrying...");
          retryCount++;
          if (retryCount < maxRetries) {
            await Future.delayed(
                Duration(seconds: 2 * retryCount)); // Exponential backoff
          }
        }
      } catch (e) {
        print("API call failed (attempt ${retryCount + 1}): $e");

        // Check if error is retryable (only timeout/network errors, not 404, 400, etc.)
        final isRetryable = _isRetryableError(e);

        if (!isRetryable) {
          // Client errors (404, 400, 403, etc.) - don't retry, throw immediately
          print(
              "❌ Non-retryable error (client error or bad request), not retrying");
          // Try fallback cache before throwing
          if (_isCacheEnabled()) {
            final fallbackCache = await _cache.readAllByBranchAsJson(branchId);
            if (fallbackCache.isNotEmpty) {
              print(
                  "Using fallback cached data: ${fallbackCache.length} administrations");
              normalizeAdministrationList(fallbackCache);
              return fallbackCache;
            }
          }
          rethrow; // Throw the error to be handled by caller
        }

        // Retryable error (timeout, network, 500s)
        retryCount++;
        if (retryCount < maxRetries) {
          print("Retrying due to ${_getErrorType(e)}...");
          await Future.delayed(
              Duration(seconds: 2 * retryCount)); // Exponential backoff
        } else {
          print("All retry attempts failed, trying fallback...");
          // Try to return cached data even if it's old
          if (_isCacheEnabled()) {
            final fallbackCache = await _cache.readAllByBranchAsJson(branchId);
            if (fallbackCache.isNotEmpty) {
              print(
                  "Using fallback cached data: ${fallbackCache.length} administrations");
              normalizeAdministrationList(fallbackCache);
              return fallbackCache;
            }
          }
          print("No fallback data available, rethrowing error");
          rethrow;
        }
      }
    }

    // Cache the results if cache is enabled and we have data
    if (_isCacheEnabled() && list.isNotEmpty) {
      print("Caching administrations...");
      await _cache.writeAllForBranch(branchId, list);
      final cached = await _cache.readAllByBranchAsJson(branchId);
      normalizeAdministrationList(cached);
      print("Successfully cached ${cached.length} administrations");
      return cached;
    }

    return list;
  }

  /// Deltas from /administation/getAllFromDateTime/
  Future<void> applyPatches(patches, {String? defaultBranchId}) async {
    if (!_isCacheEnabled()) return;
    await _cache.mergePatches(patches, defaultBranchId: defaultBranchId);
  }

  /// Convenience for your existing helper
  Future<Map<String, dynamic>?> getLocalByName(String branchId, String name,
      {String? roleId}) {
    return _cache.getByNameAsJson(
        branchId: branchId, name: name, roleId: roleId);
  }

  /// Update a specific administration in cache (or insert if not exists)
  Future<void> updateAdministrationInCache(
      String branchId, Map<String, dynamic> admin) async {
    try {
      print(
          "Upserting administration ${admin["administrationName"]} to cache...");

      final adminId = admin['administrationId']?.toString();
      if (adminId == null) {
        print("ERROR: No administrationId for ${admin["administrationName"]}");
        return;
      }

      // Use mergePatches which has proper upsert logic with unique index handling
      await _cache.mergePatches([admin], defaultBranchId: branchId);

      print(
          "✅ Successfully upserted administration ${admin["administrationName"]} in cache");
    } catch (e) {
      print("❌ Failed to update administration in cache: $e");
      print("Stack trace: ${StackTrace.current}");
    }
  }

  /// Force refresh from remote and persist to cache regardless of cache flag
  Future<List<dynamic>> forceRefreshAndCache(
      String branchId, dynamic ctx) async {
    print("Force refreshing administrations from API and writing cache...");
    final list = await remote.AdministrationsRepository()
        .getAllAdministrationsByBranchAndNames();
    try {
      await _cache.writeAllForBranch(branchId, list);
    } catch (e) {
      print("Failed writing administrations to cache: $e");
    }
    final cached = await _cache.readAllByBranchAsJson(branchId);
    print("Force refresh complete. Cached count: ${cached.length}");
    return cached;
  }
}
