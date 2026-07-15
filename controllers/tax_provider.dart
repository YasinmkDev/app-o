import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../global/global_vars.dart';
import '../repositories/tax_repository.dart';

class TaxNotifier extends AsyncNotifier<List> {

  @override
  FutureOr<List> build() async {
    final repo = TaxMeasureRepository();
    if(allTaxes.isEmpty)
    allTaxes = await repo.getAllTaxes();
    // if (filterMixMatchId == null) return allTaxes;
    return allTaxes;
  }
  void refreshWithoutFetch() {
    state = AsyncValue.data(allTaxes);
  }
  void refresh() {
    ref.invalidateSelf();
  }
}

final taxProvider = AsyncNotifierProvider<TaxNotifier, List>(() {
  return TaxNotifier();
});

