import '../services/api_services.dart';
import '../services/dio_services/server_exceptions.dart';

class PromotionsRepository {
  Future<List<dynamic>> getAllPromotions(String branchId) async {
    const url = '/promotion/GetByDynamicFilter';
    try {
      return await fetchAllPaginated(url);
    } on ServerException {
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }

  Future<List<dynamic>> getAllPromotionLines() async {
    const url = '/promotion-line/GetByDynamicFilter';
    try {
      return await fetchAllPaginated(url);
    } on ServerException {
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }
}
