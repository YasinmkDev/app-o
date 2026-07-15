import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/repositories/tables_repository.dart';
import '../../global/global_vars.dart';

class PositionTypesNotifier extends AsyncNotifier<List> {

  @override
  FutureOr<List> build() async {
    final repo = TablesRepository();
    if(positionTypes.isEmpty)
    positionTypes = await repo.getAllPositionTypes();
    // if (filterMixMatchId == null) return positionTypes;
    return positionTypes;
  }
  void refreshWithoutFetch() {
    state = AsyncValue.data(positionTypes);
  }
  void refresh() {
    ref.invalidateSelf();
  }
}

final positionTypesProvider = AsyncNotifierProvider<PositionTypesNotifier, List>(() {
  return PositionTypesNotifier();
});

