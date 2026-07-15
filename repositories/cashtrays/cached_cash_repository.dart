import '../../cache/entities/cash/cash_cache.dart';
import '../../global/global_functions.dart';
import '../../global/global_vars.dart';
import 'cashtray_repository.dart' as remote;

class CachedCashTrayRepository {
  bool _isCacheEnabled() {
    final admin = getLocalAdministrationByName(enableCacheLocalKey);

    // Bootstrap logic: On first load when administrations is empty,
    // we need to enable cache to allow initial caching
    if (administrations.isEmpty) {
      // First load: Enable cache for bootstrap
      print(
          "First load detected (administrations.isEmpty), cache will be ENABLED for bootstrap");
      return true;
    } else {
      // Subsequent loads: Check the administration value
      final enabled = admin?["administrationValue"] == "true";
      return admin == null ? false : enabled;
    }
  }

  final _cache = CashCache();

  Future<List<dynamic>> getAllCashTrays({bool forceRemote = false}) async {
    if (_isCacheEnabled() && (!forceRemote)) {
      final local = await _cache.readAllCashTrays();
      if (local.isNotEmpty) return local;
    }
    final list = await remote.CashTrayRepository().getAllCashTray();
    await _cache.writeAllCashTrays(list);
    return await _cache.readAllCashTrays();
  }

  Future<List<dynamic>> getAllMoneyCounts({bool forceRemote = false}) async {
    if (_isCacheEnabled() && !forceRemote) {
      final local = await _cache.readAllMoneyCounts();
      if (local.isNotEmpty) return local;
    }
    final list = await remote.CashTrayRepository().getAllMoneyCounts();
    await _cache.writeAllMoneyCounts(list);
    return await _cache.readAllMoneyCounts();
  }

  Future<List<dynamic>> getAllMoneyCountLists(
      {bool forceRemote = false}) async {
    if (_isCacheEnabled() && !forceRemote) {
      final local = await _cache.readAllMoneyCountLists();
      if (local.isNotEmpty) return local;
    }
    final list = await remote.CashTrayRepository().getAllMoneyCountList();
    await _cache.writeAllMoneyCountLists(list);
    return await _cache.readAllMoneyCountLists();
  }
}
