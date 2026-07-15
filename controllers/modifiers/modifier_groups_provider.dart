import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/repositories/modifiers_repository.dart';
import '../../global/global_vars.dart';

class ModifierGroupsNotifier extends AutoDisposeAsyncNotifier<List> {

  @override
  FutureOr<List> build() async {
    final repo = ModifiersRepository();
    if(modifierGroups.isEmpty)
    modifierGroups = await repo.getAllModifierGroups();
    // if (filterMixMatchId == null) return modifierGroups;
    return modifierGroups;
  }
  void refreshWithoutFetch() {
    state = AsyncValue.data(modifierGroups);
  }
  void refresh() {
    ref.invalidateSelf();
  }
}

final modifierGroupsProvider = AutoDisposeAsyncNotifierProvider<ModifierGroupsNotifier, List>(() {
  return ModifierGroupsNotifier();
});

