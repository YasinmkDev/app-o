import 'package:dio/dio.dart';
import 'package:resturantpos/constants.dart';
import 'package:resturantpos/services/dio_services/authorization_interceptor.dart';
import 'package:resturantpos/services/dio_services/concurrency_interceptor.dart';
import 'package:resturantpos/services/dio_services/dio_constants.dart';
import 'package:resturantpos/services/dio_services/logger_interceptor.dart';
import 'package:resturantpos/services/dio_services/request_scheduler.dart';
import 'package:resturantpos/services/dio_services/server_exceptions.dart';
import '../log_service.dart';

class DioClient {
  late final Dio _dio;

  DioClient()
      : _dio = Dio(
          BaseOptions(
            baseUrl: baseUrl,
            connectTimeout: const Duration(seconds: 120),
            receiveTimeout: const Duration(seconds: 120),
            headers: const {
              'Content-Type': 'application/json; charset=UTF-8',
              'accept': 'application/json',
            },
            responseType: ResponseType.json,
          ),
        ) {
    // Order matters: ConcurrencyInterceptor FIRST, then auth, then logger
    _dio.interceptors.addAll([
      ConcurrencyInterceptor(RequestScheduler.instance), // Must be first - gates all requests
      AuthorizationInterceptor(_dio), // needs the same Dio instance for retry
      LoggerInterceptor(),
    ]);
  }

  // Expose the Dio in a controlled way if needed
  Dio get raw => _dio;

  /// Update the base URL dynamically
  void updateBaseUrl(String newBaseUrl) {
    _dio.options.baseUrl = newBaseUrl;
  }

  /// Get the current base URL
  String get currentBaseUrl => _dio.options.baseUrl;

  // Useful options
  Options get binaryResponse => Options(responseType: ResponseType.bytes);
  Options noBaseUrl({Map<String, dynamic>? headers}) =>
      Options(headers: headers); // pass absolute URL to skip baseUrl

  /// Create Options for background requests.
  /// Background requests will be skipped if the scheduler is busy.
  /// Merges with any existing options (headers, extra, etc.)
  Options bgOptions([Options? base]) {
    final extra = Map<String, dynamic>.from(base?.extra ?? {});
    extra[DioConstants.backgroundRequestKey] = true;
    return (base ?? Options()).copyWith(extra: extra);
  }

  // -------- http verbs
  Future<Response> get(
    String url, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      return await _dio.get(
        url,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onReceiveProgress: onReceiveProgress,
      );
    } on DioException catch (e) {
      await LogService()
          .log('ERROR', 'GET $url exception', stackTrace: e.toString());
      throw ServerException(e);
    }
  }

  Future<Response> post(
    String url, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    ProgressCallback? onSendProgress,
    CancelToken? cancelToken,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      return await _dio.post(
        url,
        data: data,
        queryParameters: queryParameters,
        options: options,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      await LogService()
          .log('ERROR', 'POST $url exception', stackTrace: e.toString());
      throw ServerException(e);
    }
  }

  Future<Response> put(
    String url, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      return await _dio.put(
        url,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      );
    } on DioException catch (e) {
      await LogService()
          .log('ERROR', 'PUT $url exception', stackTrace: e.toString());
      throw ServerException(e);
    }
  }

  Future<Response> delete(
    String url, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      return await _dio.delete(
        url,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      await LogService()
          .log('ERROR', 'DELETE $url exception', stackTrace: e.toString());
      throw ServerException(e);
    }
  }
}
