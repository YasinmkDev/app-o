import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/repositories/combo_repository.dart';

class ComboListGroupNotifier extends AsyncNotifier<List> {
  List allGroups = [];

  @override
  FutureOr<List> build() async {
    final repo = ComboRepository();
     allGroups = await repo.getAllComboListGroup();
    // if (filterMixMatchId == null) return allGroups;
    return allGroups;
  }
  void refreshWithoutFetch() {
    state = AsyncValue.data(allGroups);
  }  void refresh() {
    ref.invalidateSelf();
  }
}

final comboListGroupProvider = AsyncNotifierProvider<ComboListGroupNotifier, List>(() {
  return ComboListGroupNotifier();
});
final selectedListGroupIdProvider = StateProvider<String?>((ref) => null);
final listIndexProvider = StateProvider<int>((ref) => 0);

final selectedListGroupItems = StateProvider<List>((ref)=>[]);