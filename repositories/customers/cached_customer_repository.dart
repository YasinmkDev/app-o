import 'dart:convert';

import 'package:resturantpos/global/global_functions.dart';
import 'package:resturantpos/global/global_vars.dart';

import '../../services/hive_services.dart';
import '../customer_repository.dart';

/// Local-first wrapper around [CustomerRepository].
///
/// The remote `/customer/GetAllByBranch` endpoint can be very slow on large
/// branches (observed >2 minutes — see docs/backend/customers-endpoint-timeout.md).
/// To keep app startup snappy, customers are cached locally (branch-scoped, in
/// Hive) so they can be shown instantly while a fresh copy is fetched in the
/// background.
class CachedCustomerRepository {
  final HiveService _hive = HiveService();
  final CustomerRepository _remote = CustomerRepository();

  /// Mirrors the cache toggle used by the other cached repositories so the
  /// "disable cache" administration setting behaves consistently.
  bool _isCacheEnabled() {
    final admin = getLocalAdministrationByName(enableCacheLocalKey);
    // Bootstrap: on first load (no administrations yet) allow caching so the
    // initial list is persisted for the next launch.
    if (administrations.isEmpty) return true;
    return admin?["administrationValue"] == "true";
  }

  /// Read the cached customers for [branchId] without touching the network.
  /// Returns an empty list when nothing is cached (or cache is disabled).
  Future<List<dynamic>> getCached(String branchId) async {
    if (!_isCacheEnabled()) return <dynamic>[];
    try {
      final raw = await _hive.getCachedCustomers(branchId.trim());
      if (raw == null || raw.isEmpty) return <dynamic>[];
      final decoded = jsonDecode(raw);
      return decoded is List ? List<dynamic>.from(decoded) : <dynamic>[];
    } catch (_) {
      return <dynamic>[];
    }
  }

  /// Always hit the network, then update the cache. Returns the fresh list.
  Future<List<dynamic>> refreshFromRemote(String branchId) async {
    final list = await _remote.getAllCustomersByBranch(branchId);
    if (_isCacheEnabled()) {
      try {
        await _hive.cacheCustomers(branchId.trim(), jsonEncode(list));
      } catch (_) {
        // Caching is best-effort; never fail the fetch because of it.
      }
    }
    return list;
  }

  /// Cache-first read: returns the cached list when present, otherwise fetches
  /// from the network and caches it. Pass [forceRemote] to bypass the cache.
  Future<List<dynamic>> getAllCustomersByBranch(String branchId,
      {bool forceRemote = false}) async {
    if (!forceRemote) {
      final cached = await getCached(branchId);
      if (cached.isNotEmpty) return cached;
    }
    return refreshFromRemote(branchId);
  }
}
