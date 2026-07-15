import 'dart:async';
import 'package:dio/dio.dart';
import 'dio_constants.dart';
import 'request_scheduler.dart';

/// Dio interceptor that enforces request concurrency control.
///
/// This interceptor prevents overlapping API requests by serializing them.
/// - Foreground requests: queued and executed sequentially
/// - Background requests: skipped immediately if scheduler is busy
///
/// Background requests are identified by RequestOptions.extra['bg'] == true.
/// When a background request is skipped, it is rejected with DioExceptionType.cancel.
///
/// IMPORTANT: This interceptor must be registered FIRST in the interceptor chain,
/// before AuthorizationInterceptor, so that background requests are cancelled
/// before any auth work is done.
///
/// The interceptor uses RequestScheduler to serialize when handler.next() is called.
/// Since Dio requests execute asynchronously after handler.next(), we serialize
/// the calls to handler.next() to ensure only one request starts at a time.
class ConcurrencyInterceptor extends Interceptor {
  ConcurrencyInterceptor(this._scheduler);

  final RequestScheduler _scheduler;

  @override
  void onRequest(
      RequestOptions options, RequestInterceptorHandler handler) {
    // Check if this is a background request
    final isBackground = options.extra[DioConstants.backgroundRequestKey] == true;

    if (isBackground) {
      // Background request: try to run immediately, skip if busy
      final result = _scheduler.tryRunBackground(() {
        handler.next(options);
        return true;
      });

      if (result == null) {
        // Scheduler was busy, reject this background request
        final error = DioException(
          requestOptions: options,
          type: DioExceptionType.cancel,
          error: 'Skipped background request because API is busy',
        );
        handler.reject(error);
        return;
      }
      // Request proceeded - onResponse/onError will call release()
    } else {
      // Foreground request: queue and wait for turn
      // Schedule the request and proceed when it's the request's turn
      // Convert Future<bool> to Future<void> for unawaited
      unawaited(_scheduler.run(() {
        handler.next(options);
        return true;
      }).then((_) {}));
      // Note: handler.next() is called synchronously inside the scheduler action
      // when it's the request's turn. The actual HTTP request will proceed
      // asynchronously, and onResponse/onError will call release() when done.
    }
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    // Release the scheduler lock when request completes
    _scheduler.release();
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // Release the scheduler lock when request fails
    // But only if this wasn't a cancelled background request (to avoid double-release)
    final isSkippedBackground = err.type == DioExceptionType.cancel &&
        (err.message?.contains('Skipped background request') ?? false);
    if (!isSkippedBackground) {
      _scheduler.release();
    }
    handler.next(err);
  }
}