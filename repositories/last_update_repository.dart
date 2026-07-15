// lib/repositories/last_update_repository.dart
import 'dart:convert';

import 'package:resturantpos/services/api_services.dart';
import 'package:resturantpos/services/dio_services/server_exceptions.dart';

class LastUpdateRepository {
  Future<DateTime?> getLastItemDate() =>
      _getDate('/last-update/getLastItemDate');
  Future<DateTime?> getLastUpdateAdministrations() =>
      _getDate('/last-update/getLastAdministrationDate');
  Future<DateTime?> getLastPositionEntryDate() =>
      _getDate('/last-update/getLastPositionEntryDate');
  Future<DateTime?> getLastModifierDate() =>
      _getDate('/last-update/getLastModifierDate');
  Future<DateTime?> getLastMatrixDate() =>
      _getDate('/last-update/getLastMatrixDate');
  Future<DateTime?> getLastMenuCategoryDate() =>
      _getDate('/last-update/getLastMenuCategoryDate');
  Future<DateTime?> getLastUserDate() =>
      _getDate('/last-update/getLastUserDate');
  Future<DateTime?> getLastEmployeeDate() =>
      _getDate('/last-update/getLastEmployeeDate');
  Future<DateTime?> getLastPriceDate() =>
      _getDate('/last-update/getLastPriceDate');

  Future<DateTime?> _getDate(String path) async {
    try {
      final res = await dio.get(path);
      // 304 or empty payload: nothing changed
      if (res.statusCode == 304) return null;
      final data = res.data;
      if (data == null) return null;
      if (data is String && data.trim().isEmpty) return null;
      // Some endpoints return a plain ISO datetime string (not JSON),
      // others return JSON like { "date": "..." }.
      dynamic body = data;
      if (data is String) {
        final s = data.trim();
        final looksLikeJson = (s.startsWith('{') && s.endsWith('}')) ||
            (s.startsWith('[') && s.endsWith(']')) ||
            s.startsWith('"');
        if (looksLikeJson) {
          body = jsonDecode(s);
        } else {
          body = s;
        }
      }

      final dynamic raw =
          (body is Map && body.containsKey('date')) ? body['date'] : body;
      if (raw == null) return null;

      // Normalize to UTC so comparisons are correct
      final dt = DateTime.tryParse(raw.toString());
      return dt?.toUtc();
    } on ServerException catch (e) {
      await saveLog('ERROR', 'GET $path', e);
      rethrow;
    } catch (e) {
      await saveLog('ERROR', 'GET $path', e);
      rethrow;
    }
  }
}
