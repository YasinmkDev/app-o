import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/repositories/branch_repository.dart';

final branchesProvider =
    AsyncNotifierProvider<BranchesNotifier, List>(BranchesNotifier.new);

class BranchesNotifier extends AsyncNotifier<List> {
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
      final repo = ref.read(branchesRepositoryProvider);
      final branches = await repo.getAllBranches();
      _loadingCompleter?.complete(branches ?? []);
      return branches ?? [];
    } catch (e) {
      _loadingCompleter?.completeError(e);
      rethrow;
    } finally {
      _isLoading = false;
      _loadingCompleter = null;
    }
  }

  Future<void> refreshBranches() async {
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
        final repo = ref.read(branchesRepositoryProvider);
        final branches = await repo.getAllBranches();
        _loadingCompleter?.complete(branches ?? []);
        return branches ?? [];
      });
    } catch (e) {
      _loadingCompleter?.completeError(e);
    } finally {
      _isLoading = false;
      _loadingCompleter = null;
    }
  }
}
