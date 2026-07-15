import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/repositories/cashtrays/cashtray_repository.dart';

final cashTraysProvider =
    AsyncNotifierProvider<CashTraysNotifier, List<Map<String, dynamic>>>(() {
  return CashTraysNotifier();
});

final moneyCountsProvider =
    AsyncNotifierProvider<MoneyCountsNotifier, List<Map<String, dynamic>>>(() {
  return MoneyCountsNotifier();
});

final moneyCountListsProvider =
    AsyncNotifierProvider<MoneyCountListsNotifier, List<Map<String, dynamic>>>(
        () {
  return MoneyCountListsNotifier();
});

class MoneyCountsNotifier extends AsyncNotifier<List<Map<String, dynamic>>> {
  @override
  FutureOr<List<Map<String, dynamic>>> build() async {
    final newMoneyCounts = await moneyCounts;

    // Filter by cash tray ID if available
    if (cashTrayId.isNotEmpty) {
      return newMoneyCounts
          .where((element) => element["cashTray"] == cashTrayId)
          .toList()
          .cast<Map<String, dynamic>>();
    }

    return newMoneyCounts.cast<Map<String, dynamic>>();
  }

  Future<void> refreshMoneyCounts() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(cashtrayRepositoryProvider);
      moneyCounts = await repo.getAllMoneyCounts();

      // Filter by cash tray ID if available
      if (cashTrayId.isNotEmpty) {
        return moneyCounts
            .where((element) => element["cashTray"] == cashTrayId)
            .toList()
            .cast<Map<String, dynamic>>();
      }

      return moneyCounts.cast<Map<String, dynamic>>();
    });
  }

  Future<dynamic> closeDay() async {
    final repo = ref.read(cashtrayRepositoryProvider);
    final result = await repo.closeDay(
        cashTrayId, branchId, stationId, defaultCompany!["companyId"]);

    // Handle new API response format: { isSuccessful, message, data: [moneyCount] }
    if (result is Map<String, dynamic>) {
      if (result['isSuccessful'] == true) {
        // Update global state
        isDayOpen = false;
        // No need to refresh - the UI will handle the light update
      }
      return result;
    }

    return result;
  }

  Future<Map<String, dynamic>> openDay(String startingAmount) async {
    final repo = ref.read(cashtrayRepositoryProvider);
    final result =
        await repo.openDay(cashTrayId, branchId, stationId, startingAmount);

    if (result["isSuccessful"]) {
      // Update global state
      isDayOpen = true;
      // Refresh data after successful open
    }

    return result;
  }
}

class MoneyCountListsNotifier
    extends AsyncNotifier<List<Map<String, dynamic>>> {
  String? _selectedMoneyCountId;

  /// Splash (and other code) fills global [moneyCountLists]; we only filter in memory.
  String _rowMoneyCountId(Map<dynamic, dynamic> element) =>
      (element['moneyCountId'] ?? element['money_count_id'])?.toString() ?? '';

  List<Map<String, dynamic>> _filteredFromGlobal() {
    final mapped = moneyCountLists
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    if (_selectedMoneyCountId == null) {
      return mapped;
    }
    final sid = _selectedMoneyCountId!;
    return mapped.where((e) => _rowMoneyCountId(e) == sid).toList();
  }

  @override
  FutureOr<List<Map<String, dynamic>>> build() async {
    return _filteredFromGlobal();
  }

  /// Updates the filter id only. Call [refresh] so the provider state matches.
  void setSelectedMoneyCountId(Object? moneyCountId) {
    _selectedMoneyCountId = moneyCountId?.toString();
  }

  /// Re-applies filter to in-memory [moneyCountLists] (no network).
  Future<void> refresh() async {
    state = AsyncValue.data(_filteredFromGlobal());
  }

  /// Pulls fresh money-count lines from the API, updates the global
  /// [moneyCountLists] cache, then re-applies the current filter.
  ///
  /// The breakdown panel was previously filtering a one-time snapshot loaded
  /// at splash, so lines created/updated after launch (e.g. the open day, or a
  /// day just closed) never appeared. Fetching here keeps the selected day's
  /// breakdown in sync.
  Future<void> refreshFromRemote() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(cashtrayRepositoryProvider);
      moneyCountLists = await repo.getAllMoneyCountList();
      return _filteredFromGlobal();
    });
  }
}

class CashTraysNotifier extends AsyncNotifier<List<Map<String, dynamic>>> {
  @override
  FutureOr<List<Map<String, dynamic>>> build() async {
    final repo = ref.read(cashtrayRepositoryProvider);
    final cashTrays = await repo.getAllCashTray();
    return cashTrays.cast<Map<String, dynamic>>();
  }

  Future<void> refreshCashTrays() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(cashtrayRepositoryProvider);
      final cashTrays = await repo.getAllCashTray();
      return cashTrays.cast<Map<String, dynamic>>();
    });
  }
}
