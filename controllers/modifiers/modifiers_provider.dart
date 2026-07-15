import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/repositories/modifiers_repository.dart';

import '../../../global/global_vars.dart';

class ModifiersNotifier extends AsyncNotifier<List> {
  String _search = '';

  void setSearch(String value) {
    _search = value;
    state = AsyncValue.data(_filterModifiers());
  }

  List _filterModifiers() {
    if (_search.isEmpty) return allModifiers;
    return allModifiers.where((c) {
      final name = (c['name'] ?? '').toString().toLowerCase();
      return name.contains(_search.toLowerCase());
    }).toList();
  }

  @override
  FutureOr<List> build() async {
    final modifierRepo = ModifiersRepository();
    allModifiers = await modifierRepo.getAllModifiers();
    return _filterModifiers();
  }

  Future<void> refreshData() async {
    state = const AsyncValue.loading();
    try {
      final modifierRepo = ModifiersRepository();
      allModifiers = await modifierRepo.getAllModifiers();
      state = AsyncValue.data(_filterModifiers());
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }
}

final modifiersProvider = AsyncNotifierProvider<ModifiersNotifier, List>(() {
  return ModifiersNotifier();
});
