import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../services/api_services.dart';
import '../../../services/dio_services/server_exceptions.dart';

final giftCardRepositoryProvider = Provider<GiftCardsRepository>((ref) {
  return GiftCardsRepository();
});

class GiftCardsRepository {
  /// Get all gift card types
  Future<List<dynamic>> getAllGiftCards() async {
    const url = '/gift-card/GetAll';

    try {
      final response = await dio.get(url);
      final result = (response.data);
      print(result);
      print('is the giftcard');
      return (result?["isSuccessful"]) ? (result?["data"]) : [];
    } on ServerException catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    }
  }

  /// Get gift card type by ID
  Future<Map<String, dynamic>?> getGiftCardById(String id) async {
    final url = '/gift-card/GetById?id=$id';

    try {
      final response = await dio.get(url);
      final result = response.data as Map<String, dynamic>;
      if (result['isSuccessful'] == true) {
        return result['data'];
      }
      return null;
    } on ServerException catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> getGiftCardByBranchId(String id) async {

    final url = '/gift-card/GetAllByBranch?branchId=$id';
    try {
      final response = await dio.get(url);
      final result = response.data as Map<String, dynamic>;
      if (result['isSuccessful'] == true) {
        return result['data'];
      }
      return null;
    } on ServerException catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    }
  }

  Future<List<dynamic>> getAllGiftCardsByCustomerId(String customerId) async {
    final url = '/gift-card/getAllByCustomerId?customerId=$customerId';
    try {
      final response = await dio.get(url);
      final result = response.data as Map<String, dynamic>?;
      if (result == null) return [];
      if (result['isSuccessful'] == true) {
        final data = result['data'];
        return data is List<dynamic> ? data : [];
      }
      return [];
    } on ServerException catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> findGiftCardByNumber(String number) async {
    final trimmed = number.trim();
    if (trimmed.isEmpty) return null;

    final cards = await getAllGiftCards();
    return _matchByNumber(cards, trimmed);
  }

  Map<String, dynamic>? _matchByNumber(
      List<dynamic> cards, String targetNumber) {
    final normalizedTarget = targetNumber.toLowerCase();
    for (final card in cards) {
      if (card is! Map<String, dynamic>) continue;
      final values = [
        card['giftCardNumber'],
        card['gift_card_number'],
        card['cardNumber'],
        card['number'],
        card['code'],
        card['giftCardId'],
        card['id'],
      ];
      for (final value in values) {
        if (value == null) continue;
        if (value.toString().toLowerCase() == normalizedTarget) {
          return card;
        }
      }
    }
    return null;
  }

  /// Create new gift card type
  Future<Map<String, dynamic>> createGiftType(Map<String, dynamic> body) async {
    const url = '/gift-card/add';

    try {
      final response = await dio.post(url, data: body);
      final result = response.data as Map<String, dynamic>;
      return result;
    } on ServerException catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }

  /// Update existing gift card type
  Future<Map<String, dynamic>> updateGiftType(Map<String, dynamic> body) async {
    const url = '/gift-card/update';

    try {
      final response = await dio.put(url, data: body);
      final result = response.data as Map<String, dynamic>;
      return result;
    } on ServerException catch (e) {
      await saveLog('ERROR', 'PUT $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'PUT $url', e);
      rethrow;
    }
  }

  /// Delete gift card type
  Future<Map<String, dynamic>> deleteGiftCard(String paymentTypeId) async {
    const url = '/gift-card/delete';

    try {
      final response = await dio.post(url, data: {'id': paymentTypeId});
      final result = response.data as Map<String, dynamic>;
      return result;
    } on ServerException catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'POST $url', e);
      rethrow;
    }
  }
}
