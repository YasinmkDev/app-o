import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:resturantpos/repositories/users%20and%20employees/employees_repository.dart';

import '../../global/global_functions.dart';
import '../../global/global_vars.dart';
import '../../repositories/items and modifiers/cached_items_repository.dart';
import '../../repositories/items and modifiers/items_repository.dart';
import '../../repositories/users and employees/cached_employees_repository.dart';
import '../../repositories/users and employees/cached_users_repository.dart';
import '../../repositories/categories/cached_categories_repository.dart';
import '../../repositories/categories/category_repository.dart';
import '../../repositories/users and employees/users_repository.dart';
import '../../repositories/last_update_repository.dart';
import '../../services/dio_services/dio_client.dart';

class DataRefreshScheduler with WidgetsBindingObserver {
  DataRefreshScheduler._();
  static final DataRefreshScheduler instance = DataRefreshScheduler._();

  final _repo = LastUpdateRepository();
  Timer? _timer;
  bool _inFlight = false;
  bool _pausedByLifecycle = false;
  int _pauseCount = 0;
  StreamSubscription<dynamic>? _connSub;
  BuildContext? _lastContext;

  /// Pause background refresh (reference-counted).
  ///
  /// Use this when a foreground screen needs to own refresh priority
  /// (e.g., Restaurant Tables auto-refresh).
  void pause() {
    _pauseCount++;
    print('DataRefreshScheduler paused (count=$_pauseCount)');
  }

  /// Resume background refresh (reference-counted).
  ///
  /// If pause() was called multiple times, resume() must be called the same
  /// number of times to fully resume.
  void resume() {
    if (_pauseCount > 0) {
      _pauseCount--;
    }
    print('DataRefreshScheduler resumed (count=$_pauseCount)');
  }

  bool get isPaused => _pauseCount > 0;

  /// Last server timestamp fully applied per entity key
  /// Keys: 'items', 'users', 'employees', 'categories'
  final Map<String, DateTime?> _lastSeenUtcByKey = {
    'items': null,
    'users': null,
    'employees': null,
    'categories': null,
  };

  /// Configure interval via administration value (seconds) or a default.
  void start(
      {required Duration interval,
      required BuildContext context,
      DateTime? initialLastSeenUtc,
      Map<String, DateTime?>? initialLastSeenUtcByKey}) {
    stop(); // idempotent
    print("refreshing");
    // Back-compat: if only one timestamp provided, treat it as items
    if (initialLastSeenUtc != null) {
      _lastSeenUtcByKey['items'] = initialLastSeenUtc;
    }
    // Merge any provided per-entity initial timestamps
    if (initialLastSeenUtcByKey != null) {
      for (final entry in initialLastSeenUtcByKey.entries) {
        _lastSeenUtcByKey[entry.key] =
            entry.value ?? _lastSeenUtcByKey[entry.key];
      }
    }
    WidgetsBinding.instance.addObserver(this);

    _connSub = Connectivity()
        .onConnectivityChanged
        .listen((List<ConnectivityResult> results) {
      final bool hasConnection =
          results.any((r) => r != ConnectivityResult.none);

      if (!hasConnection) {
        _timer?.cancel();
      } else {
        // Only restart timer if context is still valid
        if (_isContextValid(_lastContext ?? context)) {
          _restartTimer(interval, _lastContext ?? context);
        }
      }
    });

    _restartTimer(interval, context);
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    _connSub?.cancel();
    _connSub = null;
    WidgetsBinding.instance.removeObserver(this);
    _inFlight = false;
    _pauseCount = 0;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Pause polling while app is not active to save battery and avoid races.
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _pausedByLifecycle = true;
      _timer?.cancel();
    } else if (state == AppLifecycleState.resumed && _pausedByLifecycle) {
      _pausedByLifecycle = false;
      // kick a quick check right away - only if context is valid
      if (_isContextValid(_lastContext)) {
        _tick(_lastContext);
      }
    }
  }

  /// Helper to check if context is still valid and mounted
  bool _isContextValid(BuildContext? context) {
    if (context == null) return false;
    try {
      // Check if context is still valid by trying to access it
      // This will throw if context is disposed
      context.widget;
      // Try to traverse the widget tree to verify the context is intact
      context.findAncestorStateOfType<State<StatefulWidget>>();
      return true;
    } catch (e) {
      // Context is invalid/disposed
      return false;
    }
  }

  void _restartTimer(Duration interval, BuildContext context) {
    // Only store context if it's valid
    if (_isContextValid(context)) {
      _lastContext = context;
    }
    _timer?.cancel();
    // Quick first check - only if context is valid
    if (_isContextValid(context)) {
      _tick(context);
      _timer = Timer.periodic(interval, (_) {
        // Verify context is still valid before each tick
        if (_isContextValid(_lastContext)) {
          _tick(_lastContext);
        }
      });
    }
  }

  Future<void> _tick(BuildContext? context) async {
    // Verify context is valid before proceeding
    if (_inFlight || !_isContextValid(context) || isPaused) return;

    // Check if cacheTimerReset is set to "0" - if so, stop refreshing
    final adValue = getLocalAdministrationByName(cacheTimerResetKey);
    final adminValueStr = "${adValue?['administrationValue']}";
    if (adminValueStr == "0") {
      print('Background refresh stopped (cacheTimerReset = 0)');
      stop();
      return;
    }

    _inFlight = true;
    try {
      // Process entities SEQUENTIALLY to avoid cross-thread/cross-timer races
      // 1) Items
      try {
        final latestItems = await _repo.getLastItemDate();
        final lastApplied = _lastSeenUtcByKey['items'];
        if (latestItems != null &&
            (lastApplied == null || latestItems.isAfter(lastApplied))) {
          // Use lastApplied (or very old date if first time) as the sinceUtc parameter
          // This fetches items changed AFTER lastApplied, up to latestItems
          final sinceUtc = lastApplied ?? DateTime(1970, 1, 1).toUtc();
          await _refreshItemsDelta(context!, sinceUtc: sinceUtc);
          // Update to latestItems after successful fetch
          _lastSeenUtcByKey['items'] = latestItems;
        }
      } catch (e) {
        print('Error refreshing items: $e');
      }

      // 2) Users
      try {
        final latestUsers = await _repo.getLastUserDate();
        final lastApplied = _lastSeenUtcByKey['users'];
        if (latestUsers != null &&
            (lastApplied == null || latestUsers.isAfter(lastApplied))) {
          // Use lastApplied (or very old date if first time) as the sinceUtc parameter
          final sinceUtc = lastApplied ?? DateTime(1970, 1, 1).toUtc();
          await _refreshUsersDelta(context!, sinceUtc: sinceUtc);
          _lastSeenUtcByKey['users'] = latestUsers;
        }
      } catch (e) {
        print('Error refreshing users: $e');
      }

      // 3) Employees
      try {
        final latestEmployees = await _repo.getLastEmployeeDate();
        final lastApplied = _lastSeenUtcByKey['employees'];
        if (latestEmployees != null &&
            (lastApplied == null || latestEmployees.isAfter(lastApplied))) {
          // Use lastApplied (or very old date if first time) as the sinceUtc parameter
          final sinceUtc = lastApplied ?? DateTime(1970, 1, 1).toUtc();
          await _refreshEmployeesDelta(context!, sinceUtc: sinceUtc);
          _lastSeenUtcByKey['employees'] = latestEmployees;
        }
      } catch (e) {
        print('Error refreshing employees: $e');
      }

      // 4) Categories
      try {
        final latestCategories = await _repo.getLastMenuCategoryDate();
        final lastApplied = _lastSeenUtcByKey['categories'];
        if (latestCategories != null &&
            (lastApplied == null || latestCategories.isAfter(lastApplied))) {
          // Use lastApplied (or very old date if first time) as the sinceUtc parameter
          final sinceUtc = lastApplied ?? DateTime(1970, 1, 1).toUtc();
          await _refreshCategoriesDelta(context!, sinceUtc: sinceUtc);
          _lastSeenUtcByKey['categories'] = latestCategories;
        }
      } catch (e) {
        print('Error refreshing categories: $e');
      }
    } catch (e) {
      print('Error in _tick: $e');
      // swallow; next tick will try again (could also add backoff/jitter here)
    } finally {
      _inFlight = false;
    }
  }

  /// Fetch only changed items and modifiers and merge safely into the in-memory cache and local cache.
  Future<void> _refreshItemsDelta(BuildContext context,
      {required DateTime sinceUtc}) async {
    final iso = sinceUtc.toIso8601String(); // server expects ISO-8601
    final bgOptions = DioClient().bgOptions();
    final List<dynamic> patches = await ItemRepository()
        .getAllItemsFromDate(iso, options: bgOptions)
        .catchError((_) => <dynamic>[]);
    if (patches.isEmpty) return;

    // Build an in-memory index for O(1) merges
    final Map<dynamic, dynamic> byId = {
      for (final it in items) it.id: it,
    };

    for (final p in patches) {
      // Assuming your item model has id + maybe isDeleted
      final id = p.id;
      if (p.isDeleted == true) {
        byId.remove(id);
      } else {
        byId[id] = p;
      }
    }
    CachedItemsRepository().applyPatches(patches);
    items
      ..clear()
      ..addAll(byId.values);

    // If you have a ChangeNotifier/Provider that the UI listens to, notify here.
    // Provider.of<GlobalData>(context, listen: false).notifyItemsUpdated();
  }

  /// Fetch only changed users and merge safely into the in-memory cache and local cache.
  Future<void> _refreshUsersDelta(BuildContext context,
      {required DateTime sinceUtc}) async {
    final iso = sinceUtc.toIso8601String(); // server expects ISO-8601
    final bgOptions = DioClient().bgOptions();
    final List<dynamic> patches = await UsersRepository()
        .getAllUsersFromDate(iso, options: bgOptions)
        .catchError((_) => <dynamic>[]);
    if (patches.isEmpty) return;

    // Apply patches to cache
    await CachedUsersRepository().applyPatches(patches);

    // If you have a ChangeNotifier/Provider that the UI listens to, notify here.
    // Provider.of<GlobalData>(context, listen: false).notifyUsersUpdated();
  }

  /// Fetch only changed employees and merge safely into the in-memory cache and local cache.
  Future<void> _refreshEmployeesDelta(BuildContext context,
      {required DateTime sinceUtc}) async {
    final iso = sinceUtc.toIso8601String(); // server expects ISO-8601
    final bgOptions = DioClient().bgOptions();
    final List<dynamic> patches = await EmployeesRepository()
        .getAllEmployeesFromDate(iso, options: bgOptions)
        .catchError((_) => <dynamic>[]);
    if (patches.isEmpty) return;

    // Apply patches to cache
    await CachedEmployeesRepository().applyPatches(patches);

    // If you have a ChangeNotifier/Provider that the UI listens to, notify here.
    // Provider.of<GlobalData>(context, listen: false).notifyEmployeesUpdated();
  }

  /// Fetch only changed categories and merge safely into the in-memory cache and local cache.
  Future<void> _refreshCategoriesDelta(BuildContext context,
      {required DateTime sinceUtc}) async {
    final iso = sinceUtc.toIso8601String(); // server expects ISO-8601
    final bgOptions = DioClient().bgOptions();
    final List<dynamic> patches = await CategoryRepository()
        .getAllCategoriesFromDate(iso, options: bgOptions)
        .catchError((_) => <dynamic>[]);
    if (patches.isEmpty) return;

    // Apply patches to cache
    await CachedCategoriesRepository().applyPatches(patches);
  }
}
