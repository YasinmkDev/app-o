// ignore_for_file: use_build_context_synchronously

import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:provider/provider.dart';

import 'package:resturantpos/global/administration_value_normalizer.dart';
import 'package:resturantpos/global/global_functions.dart';
import 'package:resturantpos/global/global_vars.dart';
import 'package:resturantpos/models/language.dart';
import 'package:resturantpos/pages/users and employees/time_clock.dart';
import 'package:resturantpos/repositories/administrations/cached_administrations_repository.dart';
import 'package:resturantpos/repositories/branch_repository.dart';
import 'package:resturantpos/repositories/categories/cached_categories_repository.dart';
import 'package:resturantpos/repositories/combo_repository.dart';
import 'package:resturantpos/repositories/payments/payment_types_repository.dart';
import 'package:resturantpos/repositories/users%20and%20employees/cached_employees_repository.dart';
import 'package:resturantpos/repositories/promotions_repository.dart';
import 'package:resturantpos/repositories/station_repository.dart';
import 'package:resturantpos/repositories/tables_repository.dart';
import 'package:resturantpos/services/chose_api_integration.dart';
import 'package:resturantpos/widgets/custom_button.dart';
import '../constants.dart';
import '../constants/app_version.dart';
import '../global/global_data.dart';
import '../repositories/cashtrays/cached_cash_repository.dart';
import '../repositories/inventory_repository.dart';
import '../repositories/items and modifiers/cached_items_repository.dart';
import '../repositories/users and employees/cached_users_repository.dart';
import '../repositories/customers/cached_customer_repository.dart';
import '../services/api_services.dart';
import '../services/hive_services.dart';
import '../services/isar_services/isar_services.dart';
import '../services/sync_manager.dart';
import 'auth/validate_license.dart';
import 'branch/branches.dart';
import 'logs/logs_page.dart';

final localhostServer = InAppLocalhostServer(documentRoot: 'assets');
// WebViewEnvironment? webViewEnvironment; // Not available in flutter_inappwebview 5.8.0

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

Future<bool> checkInternetConnectivity() async {
  final connectivityResult = await Connectivity().checkConnectivity();
  return connectivityResult != ConnectivityResult.none;
}

enum _StepState { pending, working, ok, error }

class _SplashScreenState extends State<SplashScreen> {
  // UI strings
  String infoText = "";
  String errorText = "";
  bool expired = false;

  // flow flags
  bool _navigated = false;
  bool _isExpandedError = false;
  bool _isMinimized = false;

  // Customers and Products are loaded in the background (off the blocking
  // startup path) so a slow endpoint can't hold up the splash. These guard
  // against starting the background load more than once across resumes.
  bool _customersBgStarted = false;
  bool _productsBgStarted = false;

  // steps/progress
  final List<String> _labels = [
    "Authorize",
    "Load Branch",
    "Administrations",
    "Languages",
    "Money Counts",
    "Money Count Lines",
    "Cash Trays",
    // "Branches", // Removed as requested
    "Stations",
    "Customers",
    "Products",
    "Promotions",
    "Promotion Lines",
    "Combos",
    "Matrix",
    "Matrix Attributes",
    "Categories",
    "Users",
    "Positions",
    "Zones",
    "Load Employees",
    "Payment Types",
    "Money Types",
    "Currency Types",
    "Inventory Lists",
    "Selected Inventory",
    "Company",
  ];
  late List<_StepState> _states;
  int _currentIndex = -1;
  int _resumeFromIndex = 0;

  double get _progress {
    final done = _states.where((s) => s == _StepState.ok).length;
    final total = _states.length;
    if (total == 0) return 0;
    // give a tiny boost while a step is in progress
    return (done + (_currentIndex >= 0 ? 0.25 : 0)) / total;
  }

  final HiveService hiveService = HiveService();

  ScrollController controller = ScrollController();

  @override
  void initState() {
    super.initState();
    _states = List<_StepState>.filled(_labels.length, _StepState.pending,
        growable: false);

    Future.delayed(const Duration(milliseconds: 300), () async {
      isMobileView = getWidth(context) < 600;
      await _initWebViewCrossPlatform();
      await _startApp(resetFlow: true);
    });
  }

  Future<void> _initWebViewCrossPlatform() async {
    // WebViewEnvironment is not available in flutter_inappwebview 5.8.0
    // Windows WebView initialization is handled automatically by the plugin
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      // Debugging is enabled by default in debug mode for version 5.8.0
      // No need for explicit call
    }
  }

  // ---------------------------- START / FLOW ----------------------------

  Future<void> _startApp({required bool resetFlow}) async {
    if (!mounted) return;
    if (resetFlow) {
      // Full reset (initial entry or explicit full restart)
      setState(() {
        errorText = "";
        infoText = "";
        _navigated = false;
        _currentIndex = -1;
        _resumeFromIndex = 0;
        _customersBgStarted = false;
        _productsBgStarted = false;
        for (int i = 0; i < _states.length; i++) {
          _states[i] = _StepState.pending;
        }
      });
    } else {
      // Smart retry: resume from the first failed step (or current step)
      final failedIndex = _states.indexWhere((s) => s == _StepState.error);
      final startFrom = failedIndex >= 0 ? failedIndex : _currentIndex;
      setState(() {
        errorText = "";
        _resumeFromIndex = (startFrom >= 0) ? startFrom : 0;
        if (_resumeFromIndex >= 0 && _resumeFromIndex < _states.length) {
          _states[_resumeFromIndex] = _StepState.pending;
        }
      });
    }

    var appType = await hiveService.getSelectedAppType();
    print(appType);
    print("is the app type");
    selectedAppType =
        AppType.values.where((element) => element.name == appType).first;
    isDarkMode =
        Provider.of<GlobalData>(context, listen: false).getTheme().brightness ==
            Brightness.dark;
    // prepare basics
    branchId = await hiveService.getSignedBranchId();
    stationId = await hiveService.getSignedStationId();
    cashTrayId = await hiveService.getSignedCashTrayId();
    inventoryListId = await hiveService.getSignedInventoryListId();

    if (baseUrl.isEmpty) {
      baseUrl = await hiveService.getSignedBaseUrl();
    }

    // Update DioClient with the loaded baseUrl
    if (baseUrl.isNotEmpty) {
      dio.updateBaseUrl(baseUrl);
    }

    final licenseKey = await hiveService.getLicenseKey();
    if (licenseKey == null || licenseKey.isEmpty) {
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const ValidateLicense()),
        (route) => false,
      );
      return;
    }

    if (baseUrl.isEmpty) {
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const ChooseApiIntegrationPage()),
        (route) => false,
      );
      return;
    }

    await _fetchEverything(context, startFromIndex: _resumeFromIndex);
    _goNextIfReady(); // final gate
  }

  bool _isAuthOrTokenError(Object e) {
    if (e is DioException) {
      final code = e.response?.statusCode;
      return code == 401 || code == 403;
    }
    // Fallback for non-Dio exceptions (ServerException, stringly errors, etc.)
    final s = e.toString().toLowerCase();
    return s.contains('401') ||
        s.contains('403') ||
        s.contains('unauthorized') ||
        s.contains('forbidden') ||
        s.contains('token');
  }

  /// Transient network failures that are worth retrying automatically
  /// (dropped connections, timeouts, transient 5xx) rather than aborting the
  /// whole startup flow. Auth errors are handled separately and must NOT retry.
  bool _isTransientNetworkError(Object e) {
    if (_isAuthOrTokenError(e)) return false;
    if (e is TimeoutException) return true;
    if (e is DioException) {
      switch (e.type) {
        case DioExceptionType.connectionError:
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return true;
        case DioExceptionType.unknown:
          return true;
        default:
          break;
      }
      final code = e.response?.statusCode;
      if (code != null && code >= 500) return true;
    }
    final s = e.toString().toLowerCase();
    return s.contains('connection closed') ||
        s.contains('connection reset') ||
        s.contains('connection refused') ||
        s.contains('timed out') ||
        s.contains('timeout') ||
        s.contains('socketexception') ||
        s.contains('httpexception');
  }

  void _invalidateTokenAndRestartFromAuth() {
    token = "";
    if (!mounted) return;
    setState(() {
      _resumeFromIndex = 0;
      for (int i = 0; i < _states.length; i++) {
        _states[i] = _StepState.pending;
      }
    });
  }

  // Helper to run a single step with index and label
  Future<void> _runStep(
      int i, String label, Future<void> Function() job) async {
    if (!mounted) return;
    setState(() {
      infoText = label;
      _currentIndex = i;
      _states[i] = _StepState.working;
    });

    // Retry transient network failures (dropped connections / timeouts)
    // automatically so a single flaky response doesn't abort the whole
    // startup flow.
    const int maxAttempts = 3;

    try {
      Object? lastError;
      for (int attempt = 1; attempt <= maxAttempts; attempt++) {
        try {
          // Add timeout to prevent hanging
          await Future.any([
            job(),
            Future.delayed(const Duration(seconds: 60), () {
              throw TimeoutException('Step "$label" timed out after 60 seconds',
                  const Duration(seconds: 60));
            }),
          ]);
          lastError = null;
          break;
        } catch (e) {
          lastError = e;
          if (attempt >= maxAttempts || !_isTransientNetworkError(e)) {
            rethrow;
          }
          print(
              'Transient error in step $i ($label), attempt $attempt/$maxAttempts: $e');
          if (mounted) {
            setState(() {
              infoText = "$label (retrying $attempt/$maxAttempts)…";
            });
          }
          // Small backoff before retrying.
          await Future.delayed(Duration(milliseconds: 800 * attempt));
        }
      }
      if (lastError != null) throw lastError;

      if (!mounted) return;
      setState(() {
        _states[i] = _StepState.ok;
        _resumeFromIndex = (i + 1).clamp(0, _states.length);
      });
    } catch (e) {
      if (!mounted) return;

      // Enhanced error logging for debugging
      print('ERROR in step $i ($label): $e');
      print('Stack trace: ${StackTrace.current}');

      setState(() {
        _states[i] = _StepState.error;
        errorText = 'Error in $label: ${e.toString()}';
      });

      // stop further loading on first error
      if (_isAuthOrTokenError(e)) {
        // If auth/token failed mid-flow, do a smart reset to auth only.
        _invalidateTokenAndRestartFromAuth();
      } else {
        // Resume from the failed step next time.
        setState(() => _resumeFromIndex = i);
      }
      throw e;
    }
  }

  Future<void> _fetchEverything(BuildContext context,
      {int startFromIndex = 0}) async {
    final start = startFromIndex.clamp(0, _labels.length - 1);

    // 0 Authorize (only if needed or if resuming from auth)
    if (start <= 0 && _states[0] != _StepState.ok) {
      await _runStep(0, _labels[0], () async {
        if (token.toString().isEmpty) {
          token = await getApiAuthKey();
        }
      });
    }
    // Make sure required IDs exist — else go choose branch
    if (branchId.isEmpty ||
        stationId.isEmpty ||
        inventoryListId.isEmpty) {
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => BranchesPage(onSelect: () {}, isSelecting: false)),
      );
      return;
    }

    // 1 Branch
    if (start <= 1 && _states[1] != _StepState.ok) {
      await _runStep(1, _labels[1], () async {
        try {
          if (signedBranch == null) {
            print('Loading branch with ID: $branchId');
            signedBranch = await getBranchById(branchId);
            print(
                'Branch loaded successfully: ${signedBranch?['name'] ?? 'Unknown'}');
          }
        } catch (e) {
          print('Failed to load branch: $e');
          // Try to get branches list as fallback
          try {
            print('Attempting to load all branches as fallback...');
            final allBranches = await BranchRepository().getAllBranches();
            if (allBranches.isNotEmpty) {
              // Find the branch by ID in the list
              signedBranch = allBranches.firstWhere(
                (branch) => branch['branch_config_id'] == branchId,
                orElse: () => allBranches.first, // fallback to first branch
              );
              print(
                  'Fallback successful: ${signedBranch?['name'] ?? 'Unknown'}');
            }
          } catch (fallbackError) {
            print('Fallback also failed: $fallbackError');
            rethrow; // Re-throw the original error
          }
        }
      });
    }

    // 2 administrations
    if (start <= 2 && _states[2] != _StepState.ok) {
      await _runStep(2, _labels[2], () async {
        final needsUpdate = await SyncManager.hasUpdates('administrations', getLastAdministrationDate);
        if (administrations.isEmpty || needsUpdate) {
        print("administrations are empty or need update, fetching");
        try {
          administrations = await CachedAdministrationsRepository()
              .getAdministrationsByBranch(branchId, context, forceRemote: needsUpdate);

          // Validate administrations data
          if (administrations.isEmpty) {
            print("WARNING: No administrations loaded for branch $branchId");
            // Don't throw error, just log warning and continue
            // The app should still work with empty administrations
          } else {
            print(
                "Successfully loaded ${administrations.length} administrations");
            normalizeAdministrationList(administrations);
            globalAdministrations.clear();
            globalAdministrations.addAll(administrations);
            categorizeAdministrations();
            // Apply UI radiuses from administrations (live theme update)
            Provider.of<GlobalData>(context, listen: false)
                .applyUiRadiiFromAdministrations();
          }
        } catch (e) {
          print("ERROR loading administrations: $e");
          // Set empty list instead of throwing error
          await saveLog('ERROR', 'Get Administrations', e);
          // Don't rethrow - let the app continue with empty administrations
        }
        }
      });
    }
    // 3 Languages
    if (start <= 3 && _states[3] != _StepState.ok) {
      await _runStep(3, _labels[3], () async {
      try {
        print("Starting to load languages...");
        final languagesData = await getAllLanguages();
        print("Languages API response received: ${languagesData.runtimeType}");

        languages.clear();

        // The API returns a map like: {guid: "language name"}
        if (languagesData is Map && languagesData.isNotEmpty) {
          languages = (languagesData as Map<String, dynamic>)
              .entries
              .map((entry) => Language.fromMapEntry(entry))
              .where((lang) =>
                  lang.languageId != null && lang.languageId!.isNotEmpty)
              .toList();
          print("Successfully loaded ${languages.length} languages from Map");
        } else if (languagesData is List && languagesData.isNotEmpty) {
          // Handle list format if API returns list
          languages = languagesData
              .map((lang) {
                if (lang is Map) {
                  return Language.fromMap(Map<String, dynamic>.from(lang));
                }
                return Language();
              })
              .where((lang) =>
                  lang.languageId != null && lang.languageId!.isNotEmpty)
              .toList();
          print("Successfully loaded ${languages.length} languages from List");
        } else {
          print(
              "WARNING: Languages data is empty or in unexpected format: ${languagesData.runtimeType}");
          languages = [];
        }

        if (languages.isEmpty) {
          print(
              "WARNING: No languages loaded, app will continue with default language");
        } else {
          print(
              "Languages step completed successfully with ${languages.length} languages");
        }
      } catch (e, stackTrace) {
        print("ERROR loading languages: $e");
        print("Stack trace: $stackTrace");
        await saveLog('ERROR', 'Get Languages', e);
        languages = []; // Ensure languages list is initialized even on error
        print("Languages step completed with error, continuing...");
        // Don't rethrow - let the app continue with empty languages
        // The step will still be marked as ok since we're not throwing
      }
      });
    }

    // 4 Money Counts
    if (start <= 4 && _states[4] != _StepState.ok) {
      await _runStep(4, _labels[4], () async {
        final needsUpdate = await SyncManager.hasUpdates('moneyCounts', getLastMoneyCountDate);
        if (moneyCounts.isEmpty || needsUpdate)
          moneyCounts = await CachedCashTrayRepository().getAllMoneyCounts(forceRemote: needsUpdate);
      });
    }

    // 5 Money Count Lines
    if (start <= 5 && _states[5] != _StepState.ok) {
      await _runStep(5, _labels[5], () async {
        final needsUpdate = await SyncManager.hasUpdates('moneyCountLists', getLastMoneyCountListDate);
        if (moneyCountLists.isEmpty || needsUpdate)
          moneyCountLists =
              await CachedCashTrayRepository().getAllMoneyCountLists(forceRemote: needsUpdate);
      });
    }

    // 6 Cash Trays
    if (start <= 6 && _states[6] != _StepState.ok) {
      await _runStep(6, _labels[6], () async {
        final needsUpdate = await SyncManager.hasUpdates('cashTrays', getLastCashtrayDate);
        if (cashTrays.isEmpty || needsUpdate)
          cashTrays = await CachedCashTrayRepository().getAllCashTrays(forceRemote: needsUpdate);
      });
    }

    // 7 Stations
    if (start <= 7 && _states[7] != _StepState.ok) {
      await _runStep(7, _labels[7], () async {
        if (stations.isEmpty) stations = await StationRepository().getAllStations();
      });
    }

    // 8 Customers — deferred (non-blocking).
    // /customer/GetAllByBranch can take minutes on large branches, so it must
    // not gate startup. We kick the load off in the background (cache-first)
    // and mark the step done immediately; the list fills in once ready.
    // See docs/backend/customers-endpoint-timeout.md.
    if (start <= 8 && _states[8] != _StepState.ok) {
      await _runStep(8, _labels[8], () async {
        _startCustomersBackgroundLoad();
      });
    }

    // 9 Products — deferred (non-blocking).
    // The paginated product load also runs in the background. On a fresh
    // install (empty cache) items stream into the order screen as pages
    // arrive; on later launches the cache fills the list near-instantly.
    if (start <= 9 && _states[9] != _StepState.ok) {
      await _runStep(9, _labels[9], () async {
        _startProductsBackgroundLoad();
      });
    }

    // 10 Promotions
    if (start <= 10 && _states[10] != _StepState.ok) {
      await _runStep(10, _labels[10], () async {
        if (await SyncManager.hasUpdates('promotions', getLastPromotionDate)) {
          promotions.clear();
        }
        if (promotions.isEmpty)
          promotions = await PromotionsRepository().getAllPromotions(branchId);
      });
    }

    // 11 Promotion Lines
    if (start <= 11 && _states[11] != _StepState.ok) {
      await _runStep(11, _labels[11], () async {
        if (await SyncManager.hasUpdates('promotionLines', getLastPromotionLineDate)) {
          promotionLines.clear();
        }
        if (promotionLines.isEmpty)
          promotionLines = await PromotionsRepository().getAllPromotionLines();
      });
    }

    // 12 Combos — deferred (non-blocking).
    // Combos use the same slow `/combo/GetAllByBranch` pattern as products and
    // are appended to `items`, so they ride along with the product background
    // load (started above) instead of gating startup.
    if (start <= 12 && _states[12] != _StepState.ok) {
      await _runStep(12, _labels[12], () async {
        _startProductsBackgroundLoad();
      });
    }

    // 13 Matrix — non-fatal: server-side ObjectDisposedException on CustomUnitOfWork
    // causes intermittent 500s on this endpoint. Empty matrixes is safe; the app
    // can still operate without variant/matrix data. Backend bug tracked separately.
    if (start <= 13 && _states[13] != _StepState.ok) {
      await _runStep(13, _labels[13], () async {
        if (await SyncManager.hasUpdates('matrixes', getLastMatrixDate)) {
          matrixes.clear();
        }
        if (matrixes.isEmpty) {
          try {
            matrixes = await getAllMatrix();
          } catch (e) {
            await saveLog('ERROR', 'Matrix load (non-fatal)', e);
            debugPrint('Matrix load failed, continuing without matrix data: $e');
          }
        }
      });
    }

    // 14 Matrix Attributes — non-fatal for the same reason as step 13.
    if (start <= 14 && _states[14] != _StepState.ok) {
      await _runStep(14, _labels[14], () async {
        if (await SyncManager.hasUpdates('matrixAttributes', getLastAttributeDate)) {
          matrixAttributes.clear();
        }
        if (matrixAttributes.isEmpty) {
          try {
            matrixAttributes = await getMatrixAttributes();
          } catch (e) {
            await saveLog('ERROR', 'Matrix Attributes load (non-fatal)', e);
            debugPrint('Matrix Attributes load failed, continuing: $e');
          }
        }
      });
    }

    // 15 Categories
    if (start <= 15 && _states[15] != _StepState.ok) {
      await _runStep(15, _labels[15], () async {
        final needsUpdate = await SyncManager.hasUpdates('categories', getLastMenuCategoryDate);
        if (categories.isEmpty || needsUpdate)
          categories =
              await CachedCategoriesRepository().getAllCategoriesLight(forceRemote: needsUpdate);
      });
    }
    // 16 Users
    if (start <= 16 && _states[16] != _StepState.ok) {
      await _runStep(16, _labels[16], () async {
        final needsUpdate = await SyncManager.hasUpdates('users', getLastUserDate);
        if (users.isEmpty || needsUpdate)
          users = await CachedUsersRepository().getAllUsersLight(forceRemote: needsUpdate);
      });
    }

    // 17 Positions
    if (start <= 17 && _states[17] != _StepState.ok) {
      await _runStep(17, _labels[17], () async {
        if (await SyncManager.hasUpdates('positions', getLastPositionDate)) {
          positions.clear();
        }
        if (positions.isEmpty)
          positions = await TablesRepository().getAllPositions();
      });
    }

    // 18 Zones
    if (start <= 18 && _states[18] != _StepState.ok) {
      await _runStep(18, _labels[18], () async {
        if (zones.isEmpty) zones = await getZones(branchId);
      });
    }

    // 19 Employees
    if (start <= 19 && _states[19] != _StepState.ok) {
      await _runStep(19, _labels[19], () async {
        final needsUpdate = await SyncManager.hasUpdates('employees', getLastEmployeeDate);
        if (employees.isEmpty || needsUpdate)
          employees = await CachedEmployeesRepository().getAllEmployeesLight(forceRemote: needsUpdate);
      });
    }

    // 20 Payment Types
    if (start <= 20 && _states[20] != _StepState.ok) {
      await _runStep(20, _labels[20], () async {
        if (paymentTypes.isEmpty)
          paymentTypes = await PaymentTypesRepository().getPaymentTypes();
      });
    }

    // 21 Money Types
    if (start <= 21 && _states[21] != _StepState.ok) {
      await _runStep(21, _labels[21], () async {
        if (moneyTypes.isEmpty) moneyTypes = await getMoneyTypes();
      });
    }

    // 22 Currency Types
    if (start <= 22 && _states[22] != _StepState.ok) {
      await _runStep(22, _labels[22], () async {
        if (currencyTypes.isEmpty) currencyTypes = await getCurrencyTypes();
        sortCurrencyTypesByDenomination(currencyTypes);
      });
    }

    // 23 Inventory Lists
    if (start <= 23 && _states[23] != _StepState.ok) {
      await _runStep(23, _labels[23], () async {
        inventoryLists = await InventoryRepository().getInventoryLists();
      });
    }

    // 24 Selected Inventory
    if (start <= 24 && _states[24] != _StepState.ok) {
      await _runStep(24, _labels[24], () async {
        if (inventoryListId.isNotEmpty) {
          selectedInventory =
              await InventoryRepository().getInventoryListById(inventoryListId);
        }
      });
    }

    // 25 Company
    if (start <= 25 && _states[25] != _StepState.ok) {
      await _runStep(25, _labels[25], () async {
        if (signedBranch != null) {
          defaultCompany = await getCompanyById(signedBranch?["companyId"]);
        }
      });
    }

    if (!mounted) return;
    setState(() {
      infoText = "All set!";
      _currentIndex = -1;
      _resumeFromIndex = _states.length;
    });
  }

  // ---------------------------- DEFERRED LOADS ----------------------------
  // Customers and Products are pulled off the blocking startup path. These
  // fire-and-forget loads keep running after the splash navigates away; they
  // only mutate the global lists/caches and never touch BuildContext, so they
  // are safe to outlive this screen.

  void _startCustomersBackgroundLoad() {
    if (_customersBgStarted) return;
    _customersBgStarted = true;
    unawaited(_loadCustomersInBackground());
  }

  Future<void> _loadCustomersInBackground() async {
    try {
      final repo = CachedCustomerRepository();
      // 1) Show whatever we cached previously, instantly.
      final cached = await repo.getCached(branchId);
      if (cached.isNotEmpty && customers.isEmpty) {
        customers = cached;
      }
      // 2) Refresh from the (possibly slow) endpoint without blocking startup if needed.
      final needsUpdate = await SyncManager.hasUpdates('customers', getLastCustomerDate);
      if (needsUpdate || customers.isEmpty) {
        final fresh = await repo.refreshFromRemote(branchId);
        if (fresh.isNotEmpty) {
          customers = fresh;
        }
      }
    } catch (e) {
      await saveLog('ERROR', 'Background customers load', e);
    }
  }

  void _startProductsBackgroundLoad() {
    if (_productsBgStarted) return;
    _productsBgStarted = true;
    unawaited(_loadProductsInBackground());
  }

  Future<void> _loadProductsInBackground() async {
    // Items (paginated). Streams pages into the live list on the network path.
    try {
      final needsUpdate = await SyncManager.hasUpdates('items', getLastItemDate);
      bool streamed = false;
      final result = await CachedItemsRepository().getAllItemsLightPaginated(
        forceRemote: needsUpdate,
        onPageLoaded: (page, _, __) {
          // Network path: stream each page into the live list so the order
          // screen fills in progressively while the rest keeps loading.
          streamed = true;
          items.addAll(page);
        },
        onProgress: (currentCount, pageNumber) {
          if (mounted) {
            setState(() {
              infoText = "Products ($currentCount loaded, page $pageNumber)";
            });
          }
        },
      );
      // Cache path: nothing was streamed because the list came straight from
      // the cache — add it now. (We never clear `items` here so combos appended
      // below are preserved.)
      if (!streamed && result.isNotEmpty) {
        items.addAll(result);
      }
    } catch (e) {
      await saveLog('ERROR', 'Background products load', e);
    }

    // Combos hit the same slow `/combo/GetAllByBranch` pattern and are part of
    // the product catalog (appended to `items`), so they load here too — in
    // their own block so an items failure doesn't skip them, and vice versa.
    try {
      if (combos.isEmpty) {
        combos = await ComboRepository().getAllCombo();
        if (combos.isNotEmpty) items.addAll(combos);
      }
    } catch (e) {
      await saveLog('ERROR', 'Background combos load', e);
    }
  }

  void _goNextIfReady() {
    if (_navigated) return;

    final ready = baseUrl.isNotEmpty &&
        branchId.isNotEmpty &&
        stationId.isNotEmpty &&
        inventoryListId.isNotEmpty &&
        selectedInventory != null &&
        _states.every((s) => s == _StepState.ok);

    if (ready) {
      _navigated = true;
      if (mounted) {
        Provider.of<GlobalData>(context, listen: false)
            .setSignedBranch(signedBranch!);
        signedStation = stations.firstWhere(
          (s) => s["stationConfigId"] == stationId,
          orElse: () => signedStation,
        );
        if (signedStation != null) {
          Provider.of<GlobalData>(context, listen: false)
              .setSignedStation(signedStation!);
        }
        Navigator.pushAndRemoveUntil(
          context,
          CupertinoPageRoute(builder: (_) => const TimeClockScreen()),
          (route) => false,
        );
      }
    }
  }

  // ---------------------------- UI ----------------------------

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    // Logo is square, sized by width but capped. Also cap by height so it
    // doesn't eat all vertical space on wide-but-short windows.
    final logoSize = (size.width * 0.42)
        .clamp(100.0, 200.0)
        .clamp(0.0, size.height * 0.30);
    final logoAreaHeight = logoSize + 36.0; // 28 top + 8 bottom padding
    // Space remaining after the logo; reserve 36px for version text + gap.
    final availableForCard = (size.height - logoAreaHeight - 36.0).clamp(120.0, double.infinity);
    final cardMaxHeight = _isMinimized
        ? 200.0
        : (size.height * 0.62).clamp(200.0, 640.0).clamp(0.0, availableForCard);

    return Scaffold(
      backgroundColor: isDarkMode ? kBlackColor : kWhiteColor,
      body: SafeArea(
        child: Stack(
          children: [
            Container(
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage("assets/images/splash_background.gif"),
                  fit: BoxFit.cover,
                ),
              ),
              child: Column(
                children: [
                  // Header with logo (responsive, square, no distortion)
                  Padding(
                    padding: const EdgeInsets.only(top: 28, bottom: 8),
                    child: Center(
                      child: SizedBox(
                        width: logoSize,
                        height: logoSize,
                        child: ClipRRect(
                          borderRadius: roundedRadiusBy15,
                          // The logo gif ships with a solid black background.
                          // Screen blend makes the black pixels disappear so
                          // the splash background shows through behind the logo.
                          child: BlendMask(
                            blendMode: BlendMode.screen,
                            child: Image.asset("assets/images/logo_gif.gif",
                                fit: BoxFit.cover),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Main card at bottom
                  Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: 980,
                          minWidth: 340,
                          maxHeight: cardMaxHeight,
                        ),
                        child: _buildGlassCard(context),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Logs button in top right corner
            Positioned(
              top: 10,
              right: 10,
              child: Container(
                decoration: BoxDecoration(
                  color: kBlackColor.withValues(alpha: 0.6),
                  borderRadius: appSurfaceRadius,
                  border: Border.all(color: kWhiteColor.withValues(alpha: 0.30)),
                ),
                child: TextButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      CupertinoPageRoute(
                        builder: (_) => const LogViewer(),
                      ),
                    );
                  },
                  icon: const Icon(
                    Icons.description,
                    color: kWhiteColor,
                    size: 20,
                  ),
                  label: LocaleText(
                    "Logs",
                    style: textNormalWhiteStyle.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: kPaddingSmall,
                    ),
                  ),
                ),
              ),
            ),
            // Version text at bottom
            Positioned(
              bottom: 10,
              left: 0,
              right: 0,
              child: Center(
                child: Text(
                  "v${AppVersion.fullVersion}",
                  style: textNormalWhiteStyle.copyWith(
                    fontSize: 12,
                    color: kWhiteColor.withValues(alpha: 0.7),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Leading status indicator for a startup step. The in-progress step shows a
  /// live spinner instead of a static icon so the splash feels responsive.
  Widget _stepIcon(_StepState state) {
    switch (state) {
      case _StepState.ok:
        return const Icon(Icons.check_circle_rounded,
            color: kGreenColor, size: 20);
      case _StepState.working:
        return const SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(
            strokeWidth: 2.2,
            valueColor: AlwaysStoppedAnimation<Color>(kWhiteColor),
          ),
        );
      case _StepState.error:
        return const Icon(Icons.error_rounded, color: kRedColor, size: 20);
      case _StepState.pending:
        return Icon(Icons.radio_button_unchecked,
            color: kWhiteColor.withValues(alpha: 0.38), size: 20);
    }
  }

  Widget _buildGlassCard(BuildContext context) {
    return Container(
      margin: EdgeInsets.all(kPaddingSmall),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: kBlackColor.withValues(alpha: .40),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: kWhiteColor.withValues(alpha: 0.12)),
        boxShadow: [BoxShadow(color: kBlackColor.withValues(alpha: 0.26), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Title row with loading text + spinner + minimize button + Change API button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Left side: Loading indicator (single pill)
              Flexible(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: kBlackColor.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(30),
                    border:
                        Border.all(color: kWhiteColor.withValues(alpha: 0.12)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      LoadingAnimationWidget.horizontalRotatingDots(
                          size: 18, color: kWhiteColor),
                      SizedBox(width: 10.w),
                      Flexible(
                        child: Text(
                          infoText.isEmpty
                              ? Locales.string(context, "Loading")
                              : infoText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textNormalWhiteStyle.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              // Right side: Minimize button + Change API button
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Change API button - always visible
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          kPrimaryColor.withValues(alpha: 0.8),
                          kPrimaryColor.withValues(alpha: 0.6),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: appSurfaceRadius,
                      border: Border.all(
                        color: kWhiteColor.withValues(alpha: 0.3),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: kPrimaryColor.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Material(
                      color: kTransparentColor,
                      child: InkWell(
                        onTap: () async {
                          await HiveService().updateSignedBaseUrl("");
                          await HiveService().updateSignedBranchId("");
                          baseUrl = "";
                          await IsarDbService.clearAllCache();
                          if (!mounted) return;
                          Navigator.pushAndRemoveUntil(
                            context,
                            CupertinoPageRoute(
                                builder: (_) =>
                                    const ChooseApiIntegrationPage()),
                            (route) => false,
                          );
                        },
                        borderRadius: appSurfaceRadius,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: kPaddingSmall,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.settings_ethernet,
                                color: kWhiteColor,
                                size: 18,
                              ),
                              SizedBox(width: 6),
                              LocaleText(
                                "Change API",
                                style: textNormalWhiteStyle.copyWith(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  // Minimize/Maximize button
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _isMinimized = !_isMinimized;
                      });
                    },
                    child: Container(
                      padding: EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: kWhiteColor.withValues(alpha: 0.2),
                        borderRadius: appSurfaceRadius,
                        border: Border.all(color: kWhiteColor.withValues(alpha: 0.30)),
                      ),
                      child: Icon(
                        _isMinimized
                            ? Icons.keyboard_arrow_up
                            : Icons.keyboard_arrow_down,
                        color: kWhiteColor,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Progress bar with live percentage
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LayoutBuilder(
                    builder: (context, c) {
                      final p = _progress.clamp(0.0, 1.0);
                      return Stack(
                        children: [
                          Container(
                            height: 8,
                            width: c.maxWidth,
                            color: kWhiteColor.withValues(alpha: 0.10),
                          ),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOut,
                            height: 8,
                            width: c.maxWidth * p,
                            decoration: const BoxDecoration(
                                gradient: kPrimaryGradient),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              Text(
                "${(_progress.clamp(0.0, 1.0) * 100).round()}%",
                style: textNormalWhiteStyle.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Step list (scrollable, no overflow) - only show when not minimized
          if (!_isMinimized) ...[
            Flexible(
              child: Container(
                decoration: BoxDecoration(
                  color: kBlackColor.withValues(alpha: .25),
                  borderRadius: appSurfaceRadius,
                  border: Border.all(color: kWhiteColor.withValues(alpha: 0.10)),
                ),
                child: Scrollbar(
                  thumbVisibility: true,
                  controller: controller,
                  child: ListView.separated(
                    controller: controller,
                    padding:
                        EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: kPaddingSmall),
                    itemCount: _labels.length,
                    separatorBuilder: (_, __) =>
                        Divider(color: kWhiteColor.withValues(alpha: 0.12), height: 8),
                    itemBuilder: (context, i) {
                      final state = _states[i];
                      return Row(
                        children: [
                          _stepIcon(state),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _labels[i],
                              style: textNormalWhiteStyle.copyWith(
                                color: state == _StepState.pending
                                    ? kWhiteColor.withValues(alpha: 0.55)
                                    : kWhiteColor,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ] else ...[
            // Show only current step when minimized
            Container(
              padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: kPaddingSmall),
              decoration: BoxDecoration(
                color: kBlackColor.withValues(alpha: .25),
                borderRadius: appSurfaceRadius,
                border: Border.all(color: kWhiteColor.withValues(alpha: 0.10)),
              ),
              child: _currentIndex >= 0
                  ? Row(
                      children: [
                        _stepIcon(_states[_currentIndex]),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _labels[_currentIndex],
                            style: textNormalWhiteStyle.copyWith(
                              color: kWhiteColor,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    )
                  : SizedBox.shrink(),
            ),
          ],

          // Error panel + actions
          if (errorText.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: kPaddingSmall),
              decoration: BoxDecoration(
                  color: kWhiteColor, borderRadius: appSurfaceRadius),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      _isExpandedError
                          ? errorText
                          : "Contact System Administrator!",
                      textAlign: TextAlign.center,
                      style: textNormalWhiteStyle.copyWith(color: kRedColor),
                    ),
                  ),
                  IconButton(
                    padding: EdgeInsets.zero,
                    onPressed: () =>
                        setState(() => _isExpandedError = !_isExpandedError),
                    icon: Icon(
                        _isExpandedError
                            ? Icons.keyboard_arrow_up
                            : Icons.keyboard_arrow_down,
                        size: 32,
                        color: kBlackColor),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // 3 actions in one row (Retry / Change API / Logs)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: kPaddingSmall),
              child: Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      color: kPrimaryColor.withValues(alpha: .35),
                      onTap: () => _startApp(resetFlow: false),
                      widget: Center(
                          child:
                              LocaleText("Retry", style: textNormalWhiteStyle)),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: CustomButton(
                      color: kPrimaryColor.withValues(alpha: .30),
                      onTap: () async {
                        await HiveService().updateSignedBaseUrl("");
                        await HiveService().updateSignedBranchId("");
                        baseUrl = "";
                        await IsarDbService.clearAllCache();
                        if (!mounted) return;
                        Navigator.pushAndRemoveUntil(
                          context,
                          CupertinoPageRoute(
                              builder: (_) => const SplashScreen()),
                          (route) => false,
                        );
                      },
                      widget: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          LocaleText("Change API",
                              style: textNormalWhiteStyle.copyWith(
                                  fontSize: 12, color: kPrimaryColor)),
                          const SizedBox(width: 6),
                          Icon(Icons.arrow_forward_ios,
                              color: kPrimaryColor, size: 18),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: CustomButton(
                      color: kPrimaryColor.withValues(alpha: .30),
                      onTap: () {
                        Navigator.push(
                            context,
                            CupertinoPageRoute(
                                builder: (_) => const LogViewer()));
                      },
                      widget: Center(
                          child: LocaleText("Logs",
                              style: textNormalWhiteStyle.copyWith(
                                  color: kPrimaryColor))),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
    controller.dispose();
  }
}

/// Composites its child onto the backdrop using the given [blendMode].
///
/// Used to drop the solid black background of the splash logo gif: with
/// [BlendMode.screen] the black pixels (0,0,0) leave the backdrop untouched,
/// effectively making them transparent.
class BlendMask extends SingleChildRenderObjectWidget {
  final BlendMode blendMode;

  const BlendMask({
    Key? key,
    required this.blendMode,
    Widget? child,
  }) : super(key: key, child: child);

  @override
  _RenderBlendMask createRenderObject(BuildContext context) =>
      _RenderBlendMask(blendMode);

  @override
  void updateRenderObject(
      BuildContext context, _RenderBlendMask renderObject) {
    renderObject.blendMode = blendMode;
  }
}

class _RenderBlendMask extends RenderProxyBox {
  BlendMode blendMode;

  _RenderBlendMask(this.blendMode);

  @override
  void paint(PaintingContext context, Offset offset) {
    context.canvas.saveLayer(
      offset & size,
      Paint()..blendMode = blendMode,
    );
    super.paint(context, offset);
    context.canvas.restore();
  }
}
