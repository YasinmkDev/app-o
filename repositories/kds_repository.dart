import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/dio_services/dio_client.dart';
import '../services/dio_services/server_exceptions.dart';

final kdsRepositoryProvider = Provider<KdsRepository>((ref) {
  return KdsRepository();
});
class KdsRepository{
  DioClient dio = DioClient();

  Future  getAllKdsOrders() async {
    String kdsZonesList = "cocina";
    String url = "/order-display-screen/loadSaleOrders?kdsZonesList=$kdsZonesList";
    try {
      final response = await dio.get(url);
      print("${response.statusCode} is the  status");
      var result = response.data;
      List branches = result as List;
      return branches;
    } on ServerException {
      rethrow;
    }
  }

}