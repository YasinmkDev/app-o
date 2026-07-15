import 'package:resturantpos/global/global_functions.dart';
import 'package:resturantpos/global/global_vars.dart';

import '../../cache/entities/employees/employees_cache.dart';
import 'employees_repository.dart' as remote;

class CachedEmployeesRepository {
  final _cache = EmployeesCache();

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

  /// Normal lightweight read (local-first).
  Future<List<dynamic>> getAllEmployeesLight({bool forceRemote = false}) async {
    if (_isCacheEnabled() && !forceRemote) {
      final local = await _cache.readAllAsJson();
      if (local.isNotEmpty) {
        print("reading employees from cache");
        return local;
      }
    }

    final list =
        await remote.EmployeesRepository().getEmployeesByBranch(branchId, 0);
    if (_isCacheEnabled()) {
      print("caching all employees");
      await _cache.writeAllFromApi(list);
      // return from local cache
      return await _cache.readAllAsJson();
    }
    return list;
  }

  /// Deltas for scheduler
  Future<void> applyPatches(patches) async {
    if (!_isCacheEnabled()) return;
    print("applying employee patches");
    await _cache.mergePatches(patches);
  }
}
