import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:resturantpos/constants.dart';

import '../../global/global_vars.dart';
import '../../services/api_services.dart';

final cashtrayRepositoryProvider = Provider<CashTrayRepository>((ref) {
  return CashTrayRepository();
});

class CashTrayRepository {
  // -----------------------------------------------------------------------------
// MONEY / CASH TRAY / DAY OPEN-CLOSE
// -----------------------------------------------------------------------------
  Future<List<dynamic>> getAllMoneyCounts() async {
    const url = '/money-count/getAll';
    try {
      final r = await dio.get(url);
      return (r.data is List) ? r.data : [];
    } catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    }
  }

  Future<List<dynamic>> getAllMoneyCountList() async {
    const url = '/money-count-list/getAll';
    try {
      final r = await dio.get(url);
      print(r.data);
      return (r.data is List) ? r.data : <dynamic>[];
    } catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    }
  }

  Future<List<dynamic>> getAllCashTray() async {
    const url = '/cash-tray/getAll';
    try {
      final r = await dio.get(url);
      final m = r.data;
      if (m?["isSuccessful"] ?? false) return m?["data"] ?? [];
      return [];
    } catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    }
  }

  Future<dynamic> getCashTrayById(String cashTrayId) async {
    final url = '/cash-tray/getById/$cashTrayId';
    try {
      final r = await dio.get(url);
      return r.data;
    } catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    }
  }

// -----------------------------------------------------------------------------
// HARDWARE / CASH TRAY
// -----------------------------------------------------------------------------
  Future<int> openCashTrayFunction(Map<String, dynamic> map) async {
    final url = '/hardware/OpenCashTray';
    try {
      final r = await dio.post(url, data: body(map));
      return r.statusCode ?? 200;
    } catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }

  Future<dynamic> closeDay(
      String cashTrayId, branchId, stationId, companyId) async {
    final url = '/cash-tray/CloseDay';
    try {
      final r = await dio.post(url,
          queryParameters: q({
            'branchId': branchId,
            'cashTrayId': cashTrayId,
            'stationId': stationId,
            'companyId': companyId,
          }));

      return r.data;
    } catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }

  Future<dynamic> openDay(
      String cashTrayId, branchId, stationId, startingAmount) async {
    final url = '/cash-tray/StartDay';
    try {
      final r = await dio.post(url,
          queryParameters: q({
            'cashTrayId': cashTrayId,
            'employeeId': signedUser?.employeeId ?? nullId,
            'branchId': branchId,
            'stationId': stationId,
            'startingAmount': startingAmount.toString(),
          }));
      return r.data;
    } catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }

  Future<dynamic> getCashTrayInfo(String cashTrayId) async {
    final url = '/cash-tray/LoadCashTrayInfo';
    try {
      final r = await dio.post(url,
          queryParameters: q({'accountsId': cashTrayId, 'branchId': branchId}));
      return r.data;
    } catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }

  /// Create a new cash tray
  Future<Map<String, dynamic>> createCashTray(
      Map<String, dynamic> cashTrayData) async {
    const url = '/cash-tray/create';
    try {
      final r = await dio.post(url, data: body(cashTrayData));
      var result = r.data;
      print(result);
      return result;
    } catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }

  /// Update an existing cash tray
  Future<Map<String, dynamic>> updateCashTray(
      Map<String, dynamic> cashTrayData) async {
    const url = '/cash-tray/update';
    try {
      final r = await dio.post(url, data: body(cashTrayData));
      var result = r.data;
      return result;
    } catch (e) {
      await saveLog('ERROR', 'PUT $url', e);
      rethrow;
    }
  }

  /// Delete a cash tray
  Future<Map<String, dynamic>> deleteCashTray(String cashTrayId) async {
    const url = '/cash-tray';
    try {
      final r = await dio.delete(url, data: body({'cashTrayId': cashTrayId}));
      var result = r.data;
      return result;
    } catch (e) {
      await saveLog('ERROR', 'DELETE $url', e);
      rethrow;
    }
  }
}
