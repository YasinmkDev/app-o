import 'dart:async';

/// Centralized request scheduler that serializes API calls to prevent overlapping requests.
///
/// This scheduler ensures that only ONE request runs at a time by default, preventing
/// the backend "Cross-thread operation detected" errors. It provides two modes:
/// - run<T>(action): Queues foreground requests and executes them sequentially
/// - tryRunBackground<T>(action): Attempts background requests; returns null immediately if busy
///
/// IMPORTANT: For Dio interceptors, the action function should call handler.next()
/// synchronously and return immediately. The actual HTTP request completion is tracked
/// separately via onResponse/onError in the interceptor.
///
/// Usage:
///   - Foreground requests: await scheduler.run(() { handler.next(options); return true; });
///   - Background requests: final result = await scheduler.tryRunBackground(() { handler.next(options); return true; });
///     (result will be null if busy)
class RequestScheduler {
  RequestScheduler._();
  static final RequestScheduler instance = RequestScheduler._();

  bool _isRunning = false;
  final List<_Task> _queue = [];
  int _activeCount = 0;

  /// Whether the scheduler is currently executing a request
  bool get isBusy => _isRunning;

  /// Number of requests currently in the queue (active + pending)
  int get activeCount => _activeCount;

  /// Run a foreground request: queues the request and executes it when available.
  /// All foreground requests are executed sequentially in FIFO order.
  /// The action function is executed synchronously - it should call handler.next()
  /// and return immediately.
  Future<T> run<T>(T Function() action) async {
    final completer = Completer<T>();
    _activeCount++;
    _queue.add(_Task<T>(completer, action));
    _processNext();
    return completer.future;
  }

  /// Try to run a background request: if the scheduler is busy, returns null immediately.
  /// If available, executes the request and returns the result.
  /// Background requests are "best-effort" and should not queue up.
  /// The action function is executed synchronously - it should call handler.next()
  /// and return immediately.
  T? tryRunBackground<T>(T Function() action) {
    if (_isRunning) {
      // Scheduler is busy, skip this background request
      return null;
    }

    // Mark as running and execute synchronously
    _isRunning = true;
    _activeCount++;
    try {
      final result = action();
      // Note: For Dio, we don't wait for HTTP completion here.
      // The interceptor's onResponse/onError will call release() to mark completion.
      return result;
    } catch (e) {
      // If action throws, release immediately
      _isRunning = false;
      _activeCount--;
      _processNext();
      rethrow;
    }
  }

  /// Release the scheduler lock. Called by the interceptor when a request completes.
  void release() {
    if (_isRunning) {
      _isRunning = false;
      _activeCount--;
      _processNext();
    }
  }

  void _processNext() {
    if (_isRunning || _queue.isEmpty) {
      return;
    }

    _isRunning = true;
    final task = _queue.removeAt(0);
    try {
      final result = task.action();
      if (!task.completer.isCompleted) {
        task.completer.complete(result);
      }
      // Note: For Dio, we don't release here - the interceptor's onResponse/onError will call release().
    } catch (error) {
      if (!task.completer.isCompleted) {
        task.completer.completeError(error);
      }
      // If action throws, release immediately
      _isRunning = false;
      _activeCount--;
      _processNext();
    }
  }
}

/// Internal task representation
class _Task<T> {
  final Completer<T> completer;
  final T Function() action;

  _Task(this.completer, this.action);
}
