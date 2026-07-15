import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/api_services.dart';
import '../../../services/dio_services/server_exceptions.dart';

final creditNoteRepositoryProvider =
    Provider<CreditNoteRepository>((ref) => CreditNoteRepository());

class CreditNoteRepository {
  Future<List<dynamic>> getAllCreditNotes() async {
    const url = '/credit-note/GetAll';
    try {
      final response = await dio.get(url);
      final result = response.data as Map<String, dynamic>?;
      if (result == null) return [];
      print(result);
      return result['isSuccessful'] == true
          ? (result['data'] as List<dynamic>? ?? [])
          : [];
    } on ServerException catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'GET $url', e);
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> getCreditNoteById(String id) async {
    final url = '/credit-note/GetById?id=$id';
    try {
      final response = await dio.get(url);
      final result = response.data as Map<String, dynamic>?;
      if (result == null) return null;
      if (result['isSuccessful'] == true) {
        final data = result['data'];
        return data is Map<String, dynamic> ? data : null;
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

  Future<Map<String, dynamic>?> getCreditNotesByCustomerId(
      String customerId) async {
    final url = '/credit-note/GetAllByCustomer?customerId=$customerId';
    try {
      final response = await dio.get(url);
      final result = response.data as Map<String, dynamic>?;
      if (result == null) return null;
      if (result['isSuccessful'] == true) {
        final data = result['data'];
        return data is Map<String, dynamic> ? data : null;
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

  Future<List<dynamic>> getAllCreditNotesByCustomerId(String customerId) async {
    final url = '/credit-note/getAllByCustomerId?customerId=$customerId';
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

  Future<Map<String, dynamic>?> findCreditNoteByNumber(String number) async {
    final trimmed = number.trim();
    if (trimmed.isEmpty) return null;

    final notes = await getAllCreditNotes();
    return _matchByNumber(notes, trimmed);
  }

  Map<String, dynamic>? _matchByNumber(
      List<dynamic> notes, String targetNumber) {
    final normalizedTarget = targetNumber.toLowerCase();
    for (final note in notes) {
      if (note is! Map<String, dynamic>) continue;
      final values = [
        note['creditNoteNumber'],
        note['credit_note_number'],
        note['number'],
        note['documentNumber'],
        note['noteNumber'],
        note['creditNoteId'],
        note['id'],
      ];
      for (final value in values) {
        if (value == null) continue;
        if (value.toString().toLowerCase() == normalizedTarget) {
          return note;
        }
      }
    }
    return null;
  }
}
