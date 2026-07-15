import 'package:resturantpos/global/global_functions.dart';
import 'package:resturantpos/global/global_vars.dart';

import '../../cache/entities/users/users_cache.dart';
import 'users_repository.dart' as remote;

class CachedUsersRepository {
  final _cache = UsersCache();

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

  /// First boot or empty cache: call getAllUsers(), then cache.
  Future<List<dynamic>> getAllUsersSeed() async {
    if (_isCacheEnabled()) {
      final local = await _cache.readAllAsJson();
      if (local.isNotEmpty) return local;
    }

    final list = await remote.UsersRepository().getAllUsersByBranchId();
    if (_isCacheEnabled()) {
      await _cache.writeAllFromApi(list);
    }
    return list;
  }

  /// Normal lightweight read (local-first).
  Future<List<dynamic>> getAllUsersLight({bool forceRemote = false}) async {
    if (_isCacheEnabled() && !forceRemote) {
      final local = await _cache.readAllAsJson();
      if (local.isNotEmpty) {
        print("reading users from cache");
        return local;
      }
    }

    final list = await remote.UsersRepository().getAllUsersByBranchId();
    if (_isCacheEnabled()) {
      print("caching all users");
      await _cache.writeAllFromApi(list);
      // return from local cache
      return await _cache.readAllAsJson();
    }
    return list;
  }

  /// Deltas for scheduler
  Future<void> applyPatches(patches) async {
    if (!_isCacheEnabled()) return;
    print("applying user patches");
    await _cache.mergePatches(patches);
  }
}
