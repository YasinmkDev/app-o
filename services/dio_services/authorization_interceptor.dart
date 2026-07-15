import 'dart:async';
import 'package:dio/dio.dart';
import 'package:resturantpos/constants.dart';
import 'package:resturantpos/services/api_services.dart' show getApiAuthKey;

class AuthorizationInterceptor extends Interceptor {
  AuthorizationInterceptor(this._dio);

  final Dio _dio;

  bool _isRefreshing = false;
  final List<Completer<void>> _refreshWaiters = [];

  // Always attach Authorization to EVERY method
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // If unauthorized and not already refreshing (and not the token endpoint)
    final is401 = err.response?.statusCode == 401;
    final isRefreshCall = err.requestOptions.path.contains('createtokenByKey');

    if (!is401 || isRefreshCall) {
      handler.next(err);
      return;
    }

    // Queue requests while we refresh once
    if (_isRefreshing) {
      final completer = Completer<void>();
      _refreshWaiters.add(completer);
      // Wait for ongoing refresh
      await completer.future;
      // After refresh completed, retry original request
      try {
        final retryResponse = await _retry(err.requestOptions);
        return handler.resolve(retryResponse);
      } catch (e) {
        return handler.next(err);
      }
    }

    _isRefreshing = true;
    try {
      // Refresh token
      final newToken = await getApiAuthKey();
      token = newToken?.toString() ?? '';
      // wake up queued
      for (final c in _refreshWaiters) {
        if (!c.isCompleted) c.complete();
      }
      _refreshWaiters.clear();

      // Retry the failed request with the new token
      final retryResponse = await _retry(err.requestOptions);
      return handler.resolve(retryResponse);
    } catch (e) {
      for (final c in _refreshWaiters) {
        if (!c.isCompleted) c.completeError(e);
      }
      _refreshWaiters.clear();
      return handler.next(err);
    } finally {
      _isRefreshing = false;
    }
  }

  Future<Response<dynamic>> _retry(RequestOptions rq) {
    final options = Options(
      method: rq.method,
      headers: {
        ...rq.headers,
        if (token.isNotEmpty) 'Authorization': 'Bearer $token',
      },
      responseType: rq.responseType,
      contentType: rq.contentType,
      followRedirects: rq.followRedirects,
      validateStatus: rq.validateStatus,
      receiveDataWhenStatusError: rq.receiveDataWhenStatusError,
      sendTimeout: rq.sendTimeout,
      receiveTimeout: rq.receiveTimeout,
      extra: rq.extra,
    );

    // IMPORTANT: use the SAME Dio (with baseUrl, interceptors, etc.)
    return _dio.request<dynamic>(
      rq.path,
      data: rq.data,
      queryParameters: rq.queryParameters,
      options: options,
      cancelToken: rq.cancelToken,
      onReceiveProgress: rq.onReceiveProgress,
      onSendProgress: rq.onSendProgress,
    );
  }
}
