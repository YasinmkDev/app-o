import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../repositories/kds_repository.dart';

final kdsProvider = AsyncNotifierProvider<KdsNotifier,List>(
  KdsNotifier.new
);
  class KdsNotifier extends AsyncNotifier<List>{
  @override
  FutureOr<List> build() async{
    final repo = ref.read(kdsRepositoryProvider);
    return await repo.getAllKdsOrders();
  }
  Future<void> refreshKds()async{

  }
}