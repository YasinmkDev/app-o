import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../global/global_vars.dart';
import '../repositories/tax_repository.dart';

class MeasureNotifier extends AsyncNotifier<List> {

  @override
  FutureOr<List> build() async {
    final repo = TaxMeasureRepository();
    if(measures.isEmpty)
    measures = await repo.getAllMeasures();
    // if (filterMixMatchId == null) return measures;
    return measures;
  }
  void refreshWithoutFetch() {
    state = AsyncValue.data(measures);
  }
  void refresh() {
    ref.invalidateSelf();
  }
}

final measuresProvider = AsyncNotifierProvider<MeasureNotifier, List>(() {
  return MeasureNotifier();
});

