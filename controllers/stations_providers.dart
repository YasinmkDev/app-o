import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/repositories/station_repository.dart';

final stationsProvider = AsyncNotifierProvider<StationsNotifier, List>(
  StationsNotifier.new,
);

class StationsNotifier extends AsyncNotifier<List> {
  late final String branchId;

  // Guard against concurrent API calls
  bool _isLoading = false;
  Completer<List>? _loadingCompleter;

  @override
  FutureOr<List> build() async {
    // If already loading, wait for existing request
    if (_isLoading && _loadingCompleter != null) {
      return await _loadingCompleter!.future;
    }

    // If we have cached data and not refreshing, return it
    if (state.hasValue && !_isLoading) {
      return state.value!;
    }

    _isLoading = true;
    _loadingCompleter = Completer<List>();

    try {
      final repo = ref.read(stationsRepositoryProvider);
      final stations = await repo.getAllStations();
      final stationsList = stations ?? [];
      _loadingCompleter?.complete(stationsList);
      return stationsList;
    } catch (e) {
      _loadingCompleter?.completeError(e);
      rethrow;
    } finally {
      _isLoading = false;
      _loadingCompleter = null;
    }
  }

  Future<void> refresh() async {
    // Prevent concurrent refresh calls
    if (_isLoading) {
      // If already loading, wait for current request to complete
      if (_loadingCompleter != null) {
        try {
          await _loadingCompleter!.future;
        } catch (_) {
          // Ignore errors, will be handled by state
        }
      }
      return;
    }

    _isLoading = true;
    _loadingCompleter = Completer<List>();

    try {
      state = const AsyncLoading();
      state = await AsyncValue.guard(() async {
        final repo = ref.read(stationsRepositoryProvider);
        final data = await repo.getAllStations();
        final stationsList = List<Map<String, dynamic>>.from(data ?? []);
        _loadingCompleter?.complete(stationsList);
        return stationsList;
      });
    } catch (e) {
      _loadingCompleter?.completeError(e);
    } finally {
      _isLoading = false;
      _loadingCompleter = null;
    }
  }
}
