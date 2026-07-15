import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/repositories/combo_repository.dart';

class MixMatchGroupNotifier extends AsyncNotifier<List> {

  @override
  FutureOr<List> build() async {
    final repo = ComboRepository();
    final allGroups = await repo.getAllComboGroup();
    return allGroups;
  }
  Future<void> refreshData() async {
    ref.invalidateSelf();
  }
}

final mixMatchGroupProvider = AsyncNotifierProvider<MixMatchGroupNotifier, List>(() {
  return MixMatchGroupNotifier();
});
final selectedGroupIdProvider = StateProvider<String?>((ref) => null);
