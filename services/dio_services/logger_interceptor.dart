import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

class LoggerInterceptor extends Interceptor {
  final Logger logger =
      Logger(printer: PrettyPrinter(methodCount: 0, printTime: true));

  /// Polling endpoints under `/last-update/` (timer poller) — skip noisy request/header logs.
  static bool _isLastUpdatePoll(RequestOptions options) =>
      options.path.contains('/last-update/');

  static String _bodyPreview(dynamic data) {
    if (data == null) return '(null)';
    final s = data is String ? data : data.toString();
    const max = 240;
    if (s.length <= max) return s;
    return '${s.substring(0, max)}…';
  }

  /// Plain value only (no path/status) — matches typical API body: ISO string or `{ "date": "..." }`.
  static String _lastUpdateValueOnly(dynamic data) {
    if (data == null) return '(null)';
    if (data is Map && data['date'] != null) {
      return data['date'].toString().trim();
    }
    if (data is String) {
      final t = data.trim();
      if (t.startsWith('{') && t.endsWith('}')) {
        try {
          final m = jsonDecode(t);
          if (m is Map && m['date'] != null) {
            return m['date'].toString().trim();
          }
        } catch (_) {}
      }
      if (t.length <= 280) return t;
      return '${t.substring(0, 280)}…';
    }
    return _bodyPreview(data);
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (_isLastUpdatePoll(options)) {
      handler.next(options);
      return;
    }
    final requestPath = '${options.baseUrl}${options.path}';
    logger.i('${options.method} ==> $requestPath');
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (_isLastUpdatePoll(response.requestOptions)) {
      // Plain line only — avoid package `logger` boxes/timestamps for high-frequency poller.
      debugPrint(_lastUpdateValueOnly(response.data));
      handler.next(response);
      return;
    }
    logger.d('STATUS: ${response.statusCode}\nHEADERS: ${response.headers}');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final options = err.requestOptions;
    if (_isLastUpdatePoll(options)) {
      debugPrint('last-update ${options.path}: ${err.message ?? err.type}');
      handler.next(err);
      return;
    }
    final requestPath = '${options.baseUrl}${options.path}';
    logger.e('${options.method} ==> $requestPath');
    logger.d('Type: ${err.type}\nMessage: ${err.message}');
    handler.next(err);
  }
}
  