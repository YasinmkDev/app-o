import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/repositories/combo_repository.dart';

import '../../global/global_vars.dart';

class ComboNotifier extends AsyncNotifier<List> {
  String _search = '';

  void setSearch(String value) {
    _search = value;
    state = AsyncValue.data(_filterCombos());
  }
  List _filterCombos() {
    if (_search.isEmpty) return combos;
    return combos.where((c) {
      final name = (c['name'] ?? '').toString().toLowerCase();
      return name.contains(_search.toLowerCase());
    }).toList();
  }
  @override
  FutureOr<List> build() async {
    final comboRepo = ref.watch(comboRepositoryProvider);
    combos = await comboRepo.getAllCombo();
    return _filterCombos();
  }

  Future<void> refreshData() async {
    state = const AsyncValue.loading();
    try {
      final comboRepo = ref.read(comboRepositoryProvider);
      combos = await comboRepo.getAllCombo();
      state = AsyncValue.data(_filterCombos());
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final comboProvider = AsyncNotifierProvider<ComboNotifier, List>(() {
  return ComboNotifier();
});
