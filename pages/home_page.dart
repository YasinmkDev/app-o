import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'package:desktop_multi_window/desktop_multi_window.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:provider/provider.dart';
import 'package:resturantpos/global/global_functions.dart';
import 'package:resturantpos/pages/cash%20tray/cash_tray.dart';
import 'package:resturantpos/pages/crm/leads/leads.dart';
import 'package:resturantpos/pages/crm/reminders/reminder_tabs.dart';
import 'package:resturantpos/pages/crm/tasks/tasks.dart';
import 'package:resturantpos/pages/inventories/inventory%20pages/select_inventory.dart';
import 'package:resturantpos/pages/orders/current_orders.dart';
import 'package:resturantpos/pages/orders/orders.dart';
import 'package:resturantpos/pages/refund/refund_order.dart';
import 'package:resturantpos/pages/restaurant/restaurant_tables.dart';
import 'package:resturantpos/pages/settings/settings.dart';
import 'package:resturantpos/pages/splash_screen.dart';
import 'package:resturantpos/pages/users%20and%20employees/change_user.dart';
import 'package:resturantpos/pages/users%20and%20employees/time_clock.dart';
import 'package:resturantpos/pages/about_page.dart';
import 'package:resturantpos/pages/tawk_chat_page.dart';
import 'package:resturantpos/pages/auth/validate_license.dart';
import 'package:resturantpos/repositories/cashtrays/cashtray_repository.dart';
import 'package:resturantpos/utils.dart';
import '../constants.dart';
import '../constants/app_version.dart';
import '../global/global_data.dart';
import '../global/global_vars.dart';
import '../models/user.dart';
import '../repositories/country_repository.dart';
import '../repositories/last_update_repository.dart';
import '../services/background services/background_refresh_service.dart';
import '../services/hive_services.dart';
import '../services/isar_services/isar_services.dart';
import '../widgets/simple_cupertino_dialog.dart';
import 'catalogs/products.dart';
import 'management/customer management/customers.dart';
import 'management/management.dart';
import 'orders/new_order.dart';
import 'orders/new_order_mobile.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key, this.payload}) : super(key: key);
  final String? payload;

  @override
  State<HomePage> createState() => _HomePageState();
}

void myIsolateFunction(SendPort sendPort) {
  // Isolate function implementation
}

// final displayPlugin = FlutterPresentationDisplay();

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  TimeClockValue selectedTimeClock = TimeClockValue.checkIn;
  late TextEditingController txtComment = TextEditingController();
  /// Locale keys for [DropdownButton] values (stable, not translated strings).
  static const List<String> _homeLayoutModeKeys = [
    'classic_design',
    'flat_mode',
  ];
  late String selectedDropDownItem;
  bool isFlatMode = false;
  Timer? userTimer;
  Timer? _onlineStatusTimer;
  late Future<Map<String, String>?> _licenseInfoFuture;
  // List<Display>? displays;

  // Animation controllers (kept for potential future use, but currently disabled to prevent layout issues)
  late AnimationController _fadeController;
  late AnimationController _slideController;

  @override
  void initState() {
    super.initState();
    _licenseInfoFuture = HiveService().getLicenseInfo();
    selectedDropDownItem = _homeLayoutModeKeys[0];
    checkDayIsOpen();

    // Initialize animations
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    // Animations disabled to prevent layout issues when returning to page

    // Use a delayed callback to ensure the widget tree is fully built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        fetchFirstItemDataAndRefreshData();
        // Check license expiration
        _checkLicenseExpiration();
        // Animations disabled to prevent layout issues
        _startOnlineStatusMonitoring();
      }
    });

    if (defaultTargetPlatform == TargetPlatform.android) {
      _loadDisplays();
    }
  }

  /// Check license expiration and show warning/lock dialog if needed
  Future<void> _checkLicenseExpiration() async {
    try {
      final licenseInfo = await HiveService().getLicenseInfo();
      if (licenseInfo == null) return;

      final totalDaysStr = licenseInfo["TotalDays"];
      if (totalDaysStr == null || totalDaysStr.isEmpty) return;

      final totalDays = int.tryParse(totalDaysStr);
      if (totalDays == null) return;

      // Wait a bit to ensure context is ready
      await Future.delayed(const Duration(milliseconds: 500));

      if (!mounted) return;

      if (totalDays < 1) {
        // License expired - show non-dismissible dialog
        _showLicenseExpiredDialog();
      } else if (totalDays > 0 && totalDays <= 5) {
        // License expiring soon - show warning dialog (only if days > 0 and <= 5)
        _showLicenseWarningDialog(totalDays);
      }
    } catch (e) {
      print("Error checking license expiration: $e");
    }
  }

  /// Show non-dismissible dialog when license is expired
  void _showLicenseExpiredDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: kBlackColor.withValues(alpha: 0.8),
      builder: (context) => WillPopScope(
        onWillPop: () async => false, // Prevent back button
        child: AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: roundedRadiusBy10,
          ),
          backgroundColor: Theme.of(context).brightness == Brightness.dark
              ? const Color(0xFF1E1E1E)
              : kWhiteColor,
          title: Row(
            children: [
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: kRedColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.error_outline,
                  color: kRedColor,
                  size: 32,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  getLocaleString("license_expired", context),
                  style: const TextStyle(
                    color: kRedColor,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                getLocaleString(
                    "your_license_has_expired_please_contact_your_administrator_to_renew_your_license",
                    context),
                style: const TextStyle(
                  fontSize: 16,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: EdgeInsets.all(kPaddingMedium),
                decoration: BoxDecoration(
                  color: kRedColor.withValues(alpha: 0.1),
                  borderRadius: roundedRadiusBy10,
                  border: Border.all(
                    color: kRedColor.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, color: kRedColor, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        getLocaleString(
                            "the_application_is_locked_until_the_license_is_renewed",
                            context),
                        style: const TextStyle(
                          fontSize: 14,
                          color: kRedColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            Padding(
              padding: EdgeInsets.all(kPaddingMedium),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context); // Close dialog
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ValidateLicense(),
                          ),
                          (route) => false,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kPrimaryColor,
                        padding: EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: roundedRadiusBy10,
                        ),
                      ),
          child: LocaleText(
            "renew_license",
                        style: const TextStyle(
                          color: kWhiteColor,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Show warning dialog when license is expiring soon
  void _showLicenseWarningDialog(int daysLeft) {
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: kBlackColor.withValues(alpha: 0.5),
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: roundedRadiusBy10,
        ),
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF1E1E1E)
            : kWhiteColor,
        title: Row(
          children: [
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: kOrangeColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.warning_amber_rounded,
                color: kOrangeColor,
                size: 32,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
            child: Text(
              getLocaleString("license_expiring_soon", context),
                style: const TextStyle(
                  color: kOrangeColor,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "${daysLeft} ${daysLeft == 1 ? getLocaleString('day', context) : getLocaleString('days', context)} ${getLocaleString('left_until_your_license_expires', context)}.",
              style: const TextStyle(
                fontSize: 16,
                height: 1.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              getLocaleString(
                  "please_contact_your_administrator_to_renew_your_license_to_avoid_service_interruption",
                  context),
              style: const TextStyle(
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: EdgeInsets.all(kPaddingMedium),
              decoration: BoxDecoration(
                color: kOrangeColor.withValues(alpha: 0.1),
                borderRadius: roundedRadiusBy10,
                border: Border.all(
                  color: kOrangeColor.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline,
                      color: kOrangeColor, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      getLocaleString(
                          "after_expiration_the_application_will_be_locked",
                          context),
                      style: const TextStyle(
                        fontSize: 14,
                        color: kOrangeColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: appSurfaceRadius,
              ),
            ),
            child: Text(
              getLocaleString("ok", context),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  void fetchFirstItemDataAndRefreshData() async {
    try {
      final adValue = getLocalAdministrationByName(cacheTimerResetKey);
      final adminValueStr = "${adValue?['administrationValue']}";
      final secs = int.tryParse(adminValueStr) ?? 120;

      // If cacheTimerReset is "0", disable background refresh completely
      if (adminValueStr == "0") {
        print('Background refresh disabled (cacheTimerReset = 0)');
        return;
      }

      // Fetch initial timestamps for all entities to avoid unnecessary first refreshes
      final repo = LastUpdateRepository();
      final Map<String, DateTime?> initialTimestamps = {};

      try {
        initialTimestamps['items'] = await repo.getLastItemDate();
      } catch (e) {
        print('Failed to get items timestamp: $e');
      }

      try {
        initialTimestamps['users'] = await repo.getLastUserDate();
      } catch (e) {
        print('Failed to get users timestamp: $e');
      }

      try {
        initialTimestamps['employees'] = await repo.getLastEmployeeDate();
      } catch (e) {
        print('Failed to get employees timestamp: $e');
      }

      try {
        initialTimestamps['categories'] = await repo.getLastMenuCategoryDate();
      } catch (e) {
        print('Failed to get categories timestamp: $e');
      }

      // Keep backward compatibility for firstItemTime
      firstItemTime = initialTimestamps['items'];

      if (mounted) {
        DataRefreshScheduler.instance.start(
          interval: Duration(seconds: secs),
          context: context,
          initialLastSeenUtcByKey: initialTimestamps,
        );
      }
    } catch (e) {
      print('Error in fetchFirstItemDataAndRefreshData: $e');
    }
  }

  /// ---------------- ONLINE / OFFLINE MONITORING ----------------

  void _startOnlineStatusMonitoring() {
    // Run an immediate check
    _checkOnlineStatus();

    // Then keep checking periodically
    _onlineStatusTimer?.cancel();
    _onlineStatusTimer =
        Timer.periodic(const Duration(seconds: 10), (_) => _checkOnlineStatus());
  }

  Future<void> _checkOnlineStatus() async {
    if (baseUrl.isEmpty) return;

    final previous = isOnline;
    bool online = false;

    try {
      final uri = Uri.parse(baseUrl);
      final normalizedUri = uri.path.isEmpty
          ? uri.replace(path: '/')
          : uri; // ensure we hit a valid path

      final client = HttpClient()..connectionTimeout = const Duration(seconds: 3);
      final request = await client.getUrl(normalizedUri);
      request.followRedirects = true;
      final response = await request.close();
      await response.drain();
      client.close(force: true);

      online = true; // any HTTP response means the API host is reachable
    } catch (_) {
      online = false;
    }

    if (online != previous) {
      isOnline = online;
      if (mounted) {
        setState(() {});
      }
    }
  }

  Future<void> _loadDisplays() async {
    try {
      // displays = await displayPlugin.getDisplays();
      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      print('Error loading displays: $e');
    }
  }

  // Future<void> openAndroidSecondScreen() async {
  //   if (displays == null || displays!.length < 2) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(content: Text("No second screen detected")),
  //     );
  //     return;
  //   }
  //
  //   final success = await displayPlugin.showSecondaryDisplay(
  //     displayId: displays![1].displayId!,
  //     routerName: '/client_screen',
  //   );
  //
  //   if (success == true) {
  //     await displayPlugin
  //         .transferDataToPresentation(jsonEncode({"guest-1": []}));
  //   }
  // }

  int? customerWindowId;
  bool isPrinting = false;
  DateTime? firstItemTime;

  Future<void> openCustomerWindow() async {
    final window = await DesktopMultiWindow.createWindow(jsonEncode({
      'args1': 'Sub window',
      'args2': 100,
      'args3': true,
      "height":getHeight(context),
      'business': 'business_test',
    }));
    window
      ..setFrame(const Offset(0, 0) & const Size(1280, 720))
      ..center()
      ..setTitle('Another window')
      ..show();
  }

  void checkDayIsOpen() {
    moneyCounts = moneyCounts
        .where((element) => (element["cashTray"] ?? '') == cashTrayId)
        .toList();
    final List filtered = moneyCounts
        .where((element) => (element["status"] == 0 || element["status"] == 1))
        .toList();
    Map? moneyCount = filtered.isNotEmpty ? (filtered.last as Map) : null;
    if (moneyCount != null) {
      isDayOpen = true;
      final dateStr = moneyCount["date"]?.toString() ?? '';
      if (dateStr.isNotEmpty) {
        try {
          isDayToday = isToday(DateTime.parse(dateStr));
        } catch (e) {
          isDayToday = false;
        }
      } else {
        isDayToday = false;
      }
    }
  }

  bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  @override
  Widget build(BuildContext context) {
    //02202406243560
    // 02202406243248
    //02202406242146
    // Set system UI overlay style once, not on every build
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
        statusBarColor: Color.fromRGBO(0, 0, 0, 0),
        statusBarIconBrightness: Brightness.light));

    return Consumer<GlobalData>(
      builder: (context, globalData, child) {
        User? signedUser = globalData.signedUser;
        return WillPopScope(
          onWillPop: () async {
            showCupertinoModalPopup(
                context: context,
                builder: (context) {
                  return SimpleCupertinoDialog(
                    contentText: '',
                    alertText: 'exit',
                    yesPressed: () {
                      exit(0);
                    },
                    noPressed: () {
                        Navigator.pop(context);
                    },
                  );
                });
            return false;
          },
          child: GestureDetector(
            onTap: () {
              Provider.of<GlobalData>(context, listen: false)
                  .setUserActive(true);
            },
            child: LayoutBuilder(
              builder: (context, constraints) {
                // Use LayoutBuilder to ensure layout is complete before building
                return Scaffold(
                  backgroundColor: isDarkMode
                      ? const Color(0xFF121212)
                      : const Color(0xFFF8F9FA),
                  appBar: _buildModernAppBar(context, signedUser),
                  drawer: _buildModernDrawer(context, signedUser),
                  body: _buildModernBody(context, signedUser),
                  floatingActionButton: _buildChatFab(context),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildChatFab(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(right: 16, bottom: 16),
      child: Tooltip(
        message: Locales.string(context, 'live_chat'),
        child: Material(
          elevation: 4,
          shadowColor: kBlackColor.withValues(alpha: 0.26),
          borderRadius: BorderRadius.circular(28),
          color: kTransparentColor,
          child: InkWell(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => const TawkChatPage(),
                ),
              );
            },
            borderRadius: BorderRadius.circular(28),
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                color: kPrimaryColor,
                boxShadow: [
                  BoxShadow(
                    color: kPrimaryColor.withValues(alpha: 0.35),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                  BoxShadow(
                    color: kBlackColor.withValues(alpha: 0.15),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.support_agent_rounded,
                color: kWhiteColor,
                size: 28,
              ),
            ),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildModernAppBar(
      BuildContext context, User signedUser) {
    // Check if MediaQuery is available to prevent tooltip layout errors
    final mediaQuery = MediaQuery.maybeOf(context);
    final width = mediaQuery?.size.width ?? 0;
    final showSecondScreenButton =
        getLocalAdministrationByName(showSecondScreenButtonKey)?[
                "administrationValue"] ==
            "true";

    final cs = Theme.of(context).colorScheme;
    return AppBar(
      title: Row(
        children: [
          Container(
            padding: EdgeInsets.all(kPaddingSmall),
            decoration: BoxDecoration(
              color: kPrimaryColor.withValues(alpha: 0.12),
              borderRadius: roundedRadiusBy10,
            ),
            child: const Icon(
              Icons.restaurant_menu,
              color: kPrimaryColor,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                LocaleText(
                  selectedAppType != null
                      ? _localeKeyForAppType(selectedAppType!)
                      : 'restaurant_pos',
                  style: TextStyle(
                    color: cs.onSurface,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                Text(
                  "${getLocaleString("welcome_back", context)}, ${signedUser.username ?? ''}",
                  style: TextStyle(
                    color: cs.onSurface.withValues(alpha: 0.6),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        // Online / Offline futuristic status (tap for a joke)
        _buildOnlineStatusIndicator(context),
        // Change user - show signed user avatar with tooltip
        Padding(
          padding: EdgeInsets.only(right: 8),
          child: Material(
            color: kTransparentColor,
            child: Tooltip(
              message: Locales.string(context, "change_user"),
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    CupertinoPageRoute(
                      builder: (_) =>
                          const ChangeUserScreen(isLogging: false),
                    ),
                  ).then((_) {
                    if (mounted) setState(() {});
                  });
                },
                borderRadius: roundedRadiusBy10,
                child: Container(
                  padding: EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: cs.onSurface.withValues(alpha: 0.06),
                    borderRadius: roundedRadiusBy10,
                  ),
                  child: _buildSignedUserAvatar(signedUser),
                ),
              ),
            ),
          ),
        ),
        // Second screen button - check width safely
        (width > 600 && showSecondScreenButton)
            ? Padding(
                padding: EdgeInsets.only(right: 8),
                child: Material(
                  color: kTransparentColor,
                  child: InkWell(
                    onTap: () {
                      if (defaultTargetPlatform == TargetPlatform.windows) {
                        openCustomerWindow();
                      } else {
                        // openAndroidSecondScreen();
                      }
                    },
                    borderRadius: roundedRadiusBy10,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 12, vertical: kPaddingSmall),
                      decoration: BoxDecoration(
                        color: cs.onSurface.withValues(alpha: 0.06),
                        borderRadius: roundedRadiusBy10,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.screen_share,
                              color: cs.onSurface, size: 18),
                          const SizedBox(width: 4),
                          Text(
                            Locales.string(context, "second_screen"),
                            style: TextStyle(
                                color: cs.onSurface, fontSize: textSmallStyle.fontSize),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              )
            : const SizedBox.shrink(),
        const SizedBox(width: 8),
      ],
    );
  }

  static const List<String> _internetJokeKeys = [
    'internet_joke_1',
    'internet_joke_2',
    'internet_joke_3',
    'internet_joke_4',
    'internet_joke_5',
    'internet_joke_6',
    'internet_joke_7',
    'internet_joke_8',
  ];

  /// Futuristic animated online/offline indicator in the AppBar. Tap to see a joke.
  Widget _buildOnlineStatusIndicator(BuildContext context) {
    final online = isOnline;
    final baseColor = online ? kGreenColor : kRedColor;
    final label = online
        ? Locales.string(context, "status_online")
        : Locales.string(context, "status_offline");

    return Padding(
      padding: EdgeInsets.only(right: 8),
      child: Material(
        color: kTransparentColor,
        child: InkWell(
          onTap: () {
            final key = _internetJokeKeys[
                (DateTime.now().millisecondsSinceEpoch % _internetJokeKeys.length)];
            final joke = getLocaleString(key, context);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  joke,
                  style: TextStyle(
                    color: kWhiteColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    fontFamily: appFontFamily,
                  ),
                ),
                backgroundColor: kGreyColor.withValues(alpha: 0.8),
                duration: const Duration(seconds: 4),
                behavior: SnackBarBehavior.floating,
              ),
            );
          },
          borderRadius: roundedRadiusBy10,
          child: Tooltip(
            message: online
                ? Locales.string(context, "online_status_tap_tooltip")
                : Locales.string(context, "offline_status_tap_tooltip"),
            child: AnimatedContainer(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOutCubic,
        padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: roundedRadiusBy10,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              baseColor.withValues(alpha: 0.95),
              baseColor.withValues(alpha: 0.55),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: baseColor.withValues(alpha: 0.6),
              blurRadius: 16,
              spreadRadius: 1,
              offset: const Offset(0, 2),
            ),
          ],
          border: Border.all(
            color: kWhiteColor.withValues(alpha: 0.4),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              transitionBuilder: (child, animation) =>
                  ScaleTransition(scale: animation, child: child),
              child: Icon(
                online ? Icons.cloud_done_rounded : Icons.cloud_off_rounded,
                key: ValueKey<bool>(online),
                color: kWhiteColor,
                size: 18,
              ),
            ),
            const SizedBox(width: 6),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 400),
              style: TextStyle(
                color: kWhiteColor,
                fontSize: textSmallStyle.fontSize,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
                shadows: [
                  Shadow(
                    color: kBlackColor.withValues(alpha: 0.4),
                    blurRadius: 4,
                  ),
                ],
              ),
              child: Text(label),
            ),
          ],
        ),
      ),
        ),
        ),
      ),
    );
  }

  Widget _buildModernDrawer(BuildContext context, User signedUser) {
    return Drawer(
      backgroundColor: isDarkMode ? const Color(0xFF1E1E1E) : kWhiteColor,
      child: Column(
        children: [
          _buildDrawerHeader(context),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                const SizedBox(height: 12),
                _buildDrawerUserTile(signedUser),
                const SizedBox(height: 4),
                _buildDrawerSectionLabel("menu"),
                _buildDrawerItem(
                  icon: Icons.settings_outlined,
                  title: "settings",
                  onTap: () {
                    Navigator.push(
                      context,
                      CupertinoPageRoute(builder: (_) => const SettingsPage()),
                    ).then((value) {
                      if (mounted) setState(() {});
                    });
                  },
                  show: signedUser.isAdministrator == true,
                ),
                _buildDrawerItem(
                  icon: Icons.info_outline_rounded,
                  title: "about",
                  onTap: () {
                    Navigator.push(
                      context,
                      CupertinoPageRoute(builder: (_) => const AboutPage()),
                    );
                  },
                ),
                _buildDrawerItem(
                  icon: Icons.swap_horiz_rounded,
                  title: "select_another_branch",
                  onTap: () => _showBranchChangeDialog(context),
                ),
                _buildDrawerItem(
                  icon: Icons.logout_rounded,
                  title: "sign_out",
                  danger: true,
                  onTap: () => _showSignOutDialog(context),
                ),
                Divider(
                  height: 24,
                  thickness: 1,
                  indent: 16,
                  endIndent: 16,
                  color: (isDarkMode ? kWhiteColor : kBlackColor)
                      .withValues(alpha: 0.08),
                ),
                _buildDrawerSectionLabel("preferences"),
                _buildDesignSelector(),
                _buildAppExpiryInfo(),
                // Version info
                Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: kPaddingMedium, vertical: kPaddingSmall),
                  child: Text(
                    "v${AppVersion.fullVersion}",
                    style: TextStyle(
                      color: isDarkMode ? kWhiteColor.withValues(alpha: 0.70) : kBlackColor.withValues(alpha: 0.54),
                      fontSize: 12,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Small avatar for the signed user in the top-right corner
  Widget _buildSignedUserAvatar(User? signedUser) {
    // Try to resolve employee photo from global employees list
    Map<String, dynamic>? emp;
    try {
      if (signedUser?.employeeId != null &&
          signedUser!.employeeId!.isNotEmpty) {
        emp = employees.firstWhere(
          (e) => e["employeeId"] == signedUser.employeeId,
          orElse: () => <String, dynamic>{},
        );
      }
    } catch (_) {
      emp = null;
    }

    final String? photoB64 = emp?["photo"] as String?;
    final String initials = Utils.usernameInitials(signedUser?.username);

    final bool hasPhoto =
        photoB64 != null && photoB64.trim().isNotEmpty && photoB64 != "null";

    return CircleAvatar(
      radius: 16,
      backgroundColor: kBlackColor.withValues(alpha: 0.1),
      child: hasPhoto
          ? ClipOval(
              child: Image.memory(
                base64Decode(photoB64),
                width: 28,
                height: 28,
                fit: BoxFit.cover,
              ),
            )
          : Text(
              initials,
              style: TextStyle(
                color: kTextColor,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
    );
  }

  Widget _buildDrawerHeader(BuildContext context) {
    final appTypeName = selectedAppType != null
        ? getLocaleString(_localeKeyForAppType(selectedAppType!), context)
        : Locales.string(context, "select_pos");
    final branchName =
        (Provider.of<GlobalData>(context, listen: false).branch["name"] ?? "")
            .toString()
            .trim();

    return FutureBuilder<Map<String, String>?>(
      future: _licenseInfoFuture,
      builder: (context, snapshot) {
        final hardwareName = _getLicenseHardwareLabel(snapshot.data);
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 22, 20, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 58,
                        height: 58,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: kBlackColor.withValues(alpha: 0.04),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                              color: kBlackColor.withValues(alpha: 0.08), width: 1.5),
                        ),
                        child: Image.asset(
                          "assets/images/pos.png",
                          width: 32,
                          height: 32,
                          color: kPrimaryColor,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              appTypeName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.onSurface,
                                fontSize: 21,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            if (branchName.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(Icons.store_mall_directory_outlined,
                                      color: Theme.of(context).colorScheme.onSurfaceVariant, size: 14),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      branchName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                          color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 13),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (hardwareName != null) ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: kBlackColor.withValues(alpha: 0.04),
                        borderRadius: BorderRadius.circular(100),
                        border:
                            Border.all(color: kBlackColor.withValues(alpha: 0.08)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.computer_rounded,
                              color: Theme.of(context).colorScheme.onSurfaceVariant, size: 14),
                          const SizedBox(width: 7),
                          Flexible(
                            child: Text(
                              hardwareName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Small uppercase muted group label for drawer sections.
  Widget _buildDrawerSectionLabel(String text) {
    return Padding(
      padding: EdgeInsets.fromLTRB(22, 8, 16, 6),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          color: (isDarkMode ? kWhiteColor : kBlackColor).withValues(alpha: 0.45),
          fontSize: textSmallStyle.fontSize,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  /// Premium profile card showing who is currently signed in.
  Widget _buildDrawerUserTile(User signedUser) {
    final name = (signedUser.username ?? '').trim();
    final isAdmin = (signedUser.isAdministrator == true) ||
        (signedUser.posAdministrator == true);
    final textColor = isDarkMode ? kWhiteColor : const Color(0xFF1A1D29);

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 12),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: kBlackColor.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kBlackColor.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: [
          _buildSignedUserAvatar(signedUser),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name.isEmpty ? '—' : name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      color: textColor,
                      fontSize: 15,
                      fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 2),
                  decoration: BoxDecoration(
                    color: kBlackColor.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                          isAdmin
                              ? Icons.verified_rounded
                              : Icons.person_outline_rounded,
                          color: kTextColor,
                          size: 12),
                      const SizedBox(width: 4),
                      Text(
                        isAdmin ? 'Administrator' : 'Staff',
                        style: TextStyle(
                            color: kTextColor,
                            fontSize: textSmallStyle.fontSize,
                            fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool show = true,
    bool danger = false,
  }) {
    if (!show) return const SizedBox.shrink();

    final Color textColor = danger
        ? const Color(0xFFDC2626)
        : (isDarkMode ? kWhiteColor : const Color(0xFF1A1D29));
    final Color accent = danger ? const Color(0xFFDC2626) : textColor.withValues(alpha: 0.70);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 3),
      child: Material(
        color: kTransparentColor,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 9),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: accent, size: 21),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: LocaleText(
                    title,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(Icons.chevron_right_rounded,
                    size: 20,
                    color: isDarkMode ? kWhiteColor.withValues(alpha: 0.30) : kBlackColor.withValues(alpha: 0.26)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String? _getLicenseHardwareLabel(Map<String, String>? licenseInfo) {
    final hardwareName = licenseInfo?["HardwareName"]?.trim();
    if (hardwareName != null && hardwareName.isNotEmpty) {
      return hardwareName;
    }

    final hardware = licenseInfo?["Hardware"]?.trim();
    if (hardware != null && hardware.isNotEmpty) {
      return hardware;
    }

    return null;
  }

  Widget _buildDesignSelector() {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      margin: EdgeInsets.fromLTRB(16, 4, 16, 8),
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest
            .withValues(alpha: isDarkMode ? 0.30 : 0.70),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colorScheme.outline.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: kBlackColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(Icons.dashboard_customize_outlined,
                    size: 18, color: colorScheme.onSurfaceVariant),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: LocaleText(
                  "home_page_design",
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildDesignOption(
                  modeKey: 'classic_design',
                  icon: Icons.grid_view_rounded,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildDesignOption(
                  modeKey: 'flat_mode',
                  icon: Icons.view_agenda_outlined,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDesignOption({
    required String modeKey,
    required IconData icon,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final bool selected = selectedDropDownItem == modeKey;
    return Material(
      color: kTransparentColor,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          setState(() {
            selectedDropDownItem = modeKey;
            isFlatMode = modeKey == 'flat_mode';
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: EdgeInsets.symmetric(vertical: 14, horizontal: kPaddingSmall),
          decoration: BoxDecoration(
            color: selected
                ? kBlackColor.withValues(alpha: 0.08)
                : colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? kBlackColor.withValues(alpha: 0.20)
                  : colorScheme.outline.withValues(alpha: 0.25),
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(icon,
                      size: 26,
                      color: selected
                          ? colorScheme.onSurface
                          : colorScheme.onSurfaceVariant),
                  if (selected)
                    Positioned(
                      right: -8,
                      top: -8,
                      child: Container(
                        padding: EdgeInsets.all(1.5),
                        decoration: BoxDecoration(
                          color: colorScheme.onSurface,
                          shape: BoxShape.circle,
                          border: Border.all(color: colorScheme.surface, width: 1.5),
                        ),
                        child: Icon(Icons.check,
                            size: 10, color: Theme.of(context).scaffoldBackgroundColor),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              LocaleText(
                modeKey,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colorScheme.onSurface,
                  fontSize: 12.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppExpiryInfo() {
    return FutureBuilder<Map<String, String>?>(
      future: HiveService().getLicenseInfo(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data == null) {
          return const SizedBox.shrink();
        }

        final licenseInfo = snapshot.data!;
        final totalDaysStr = licenseInfo["TotalDays"];
        if (totalDaysStr == null || totalDaysStr.isEmpty) {
          return const SizedBox.shrink();
        }

        final totalDays = int.tryParse(totalDaysStr);
        if (totalDays == null) {
          return const SizedBox.shrink();
        }

        final isNegative = totalDays < 0;
        final isLow = totalDays <= 5 && totalDays >= 0;

        Color backgroundColor;
        Color borderColor;
        Color textColor;
        IconData iconData;

        if (isNegative) {
          backgroundColor = kRedColor.withValues(alpha: 0.1);
          borderColor = kRedColor.withValues(alpha: 0.3);
          textColor = kRedColor;
          iconData = Icons.error_outline;
        } else if (isLow) {
          backgroundColor = kOrangeColor.withValues(alpha: 0.1);
          borderColor = kOrangeColor.withValues(alpha: 0.3);
          textColor = kOrangeColor;
          iconData = Icons.warning_amber_rounded;
        } else {
          backgroundColor = kBlackColor.withValues(alpha: 0.04);
          borderColor = kBlackColor.withValues(alpha: 0.08);
          textColor = kTextColor;
          iconData = Icons.schedule;
        }

        String displayText;
        if (isNegative) {
          displayText = getLocaleString("license_expired", context);
        } else if (totalDays == 0) {
          displayText = getLocaleString("license_expires_today", context);
        } else {
          final daysText = totalDays == 1
              ? getLocaleString("day", context)
              : getLocaleString("days", context);
          displayText =
              "${getLocaleString("the_app_expires_in", context)} $totalDays $daysText";
        }

        return Container(
          margin: EdgeInsets.all(kPaddingMedium),
          padding: EdgeInsets.all(kPaddingMedium),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: roundedRadiusBy10,
            border: Border.all(color: borderColor, width: 1),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(iconData, color: textColor, size: 16),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  displayText,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildModernBody(BuildContext context, User signedUser) {
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 600;
    final isTablet = width >= 600 && width < 1000;

    return Container(
      padding: EdgeInsets.all(isMobile ? 6 : (isTablet ? 10 : 16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildWelcomeSection(context, signedUser),

          SizedBox(height: isMobile ? 12 : (isTablet ? 16 : 20)),
          Expanded(
            child: isFlatMode
                ? _buildFlatModeGrid(signedUser)
                : _buildModernGrid(signedUser),
          ),
        ],
      ),
    );
  }


  Widget _buildWelcomeSection(BuildContext context, User signedUser) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;

    return Container(
      padding: EdgeInsets.all(isSmallScreen ? 12 : 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            kPrimaryColor.withValues(alpha: 0.1),
            kPrimaryColor.withValues(alpha: 0.05),
          ],
        ),
        borderRadius: roundedRadiusBy10,
        border: Border.all(color: kPrimaryColor.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(isSmallScreen ? 8 : 12),
            decoration: BoxDecoration(
              color: kPrimaryColor,
              borderRadius: roundedRadiusBy10,
            ),
            child: Icon(
              Icons.dashboard,
              color: kWhiteColor,
              size: isSmallScreen ? 20 : 24,
            ),
          ),
          SizedBox(width: isSmallScreen ? 12 : 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "${_getGreeting(context)}!",
                  style: TextStyle(
                    fontSize: isSmallScreen ? 16 : 20,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? kWhiteColor : kBlackColor.withValues(alpha: 0.87),
                  ),
                ),
                SizedBox(height: isSmallScreen ? 2 : 4),
                Text(
                  "${getLocaleString("ready_to_manage_your", context)} ${getLocaleString(selectedAppType != null ? _localeKeyForAppType(selectedAppType!) : 'restaurant_pos', context)}?",
                  style: TextStyle(
                    fontSize: isSmallScreen ? 12 : 14,
                    color: isDarkMode ? kWhiteColor.withValues(alpha: 0.70) : kBlackColor.withValues(alpha: 0.54),
                  ),
                ),
              ],
            ),
          ),
          if (isDayOpen && isDayToday)
            Container(
              padding: EdgeInsets.symmetric(
                  horizontal: isSmallScreen ? 8 : 12,
                  vertical: isSmallScreen ? 4 : 6),
              decoration: BoxDecoration(
                color: kGreenColor,
                borderRadius: appSurfaceRadius,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.circle,
                      color: kWhiteColor, size: isSmallScreen ? 6 : 8),
                  SizedBox(width: isSmallScreen ? 2 : 4),
                  Text(
                    getLocaleString("day_open", context),
                    style: TextStyle(
                      color: kWhiteColor,
                      fontSize: isSmallScreen ? 10 : 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// Locale JSON keys for [AppType] (see `assets/locales/*.json`).
  String _localeKeyForAppType(AppType type) {
    switch (type) {
      case AppType.Retail:
        return 'retail';
      case AppType.Restaurant:
        return 'restaurant';
      case AppType.Waiter:
        return 'waiter';
      case AppType.Boutique:
        return 'boutique';
      case AppType.BeautySaloon:
        return 'beautysaloon';
      case AppType.Jobber:
        return 'jobber';
      case AppType.Services:
        return 'services';
      case AppType.Negotiate:
        return 'negotiate';
      case AppType.Pharmacy:
        return 'pharmacy';
      case AppType.WholeSale:
        return 'wholesale';
      case AppType.GroceryStore:
        return 'grocerystore';
      case AppType.FastFood:
        return 'fastfood';
    }
  }

  String _getGreeting(BuildContext context) {
    final hour = DateTime.now().hour;
    if (hour < 12) return getLocaleString("good_morning", context);
    if (hour < 17) return getLocaleString("good_afternoon", context);
    return getLocaleString("good_evening", context);
  }

  Widget _buildModernGrid(User? signedUser) {
    final width = MediaQuery.of(context).size.width;
    final isTablet = width >= 600 && width < 1000;
    final isMobile = width < 600;

    return GridView.count(
      crossAxisCount: _getCrossAxisCount(),
      crossAxisSpacing: isMobile ? 6 : (isTablet ? 10 : 12), // Reduced spacing
      mainAxisSpacing: isMobile ? 6 : (isTablet ? 10 : 12), // Reduced spacing
      childAspectRatio: _getChildAspectRatio(),
      padding:
          EdgeInsets.all(isMobile ? 4 : (isTablet ? 8 : 12)), // Reduced padding
      children: _buildModernCards(signedUser),
    );
  }

  Widget _buildFlatModeGrid(User? signedUser) {
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 600;
    final isTablet = width >= 600 && width < 1000;

    return ListView(
      padding: EdgeInsets.symmetric(
        vertical: isMobile ? 4 : (isTablet ? 6 : 0),
        horizontal: isMobile ? 4 : (isTablet ? 6 : 0),
      ),
      children: _buildFlatModeCards(signedUser),
    );
  }

  int _getCrossAxisCount() {
    final width = MediaQuery.of(context).size.width;
    if (width > 1400) return 6;
    if (width > 1000) return 5;
    if (width > 900) return 4; // Tablets: 4 columns
    if (width > 300) return 3; // Tablets: 4 columns (was 3)
    // Mobile: 2 columns
    return 2;
  }

  double _getChildAspectRatio() {
    final width = MediaQuery.of(context).size.width;
    if (width > 1200) return 1.15; // Slightly reduced
    if (width > 900) return 1.0; // More compact for tablets
    if (width > 600) return 0.9; // More compact for smaller tablets (was 1.0)
    // For mobile with 2 columns, make cards more compact vertically
    return 0.75; // Slightly taller than before for better touch targets
  }

  bool _administrationEnabled(List<dynamic> administrations, int index) {
    if (index < 0 || index >= administrations.length) return false;
    final raw = administrations[index];
    if (raw is! Map) return false;
    return raw["administrationValue"]?.toString() == "true";
  }

  List<Widget> _buildModernCards(User? signedUser) {
    List<Widget> cards = [];

    // Core functionality cards
    if (selectedAppType != AppType.Waiter &&
        _administrationEnabled(entryScreenAdministrations, 0)) {
      cards.add(_buildModernCard(
        title: "start_new_order",
        imagePath: "assets/images/newOrder.png",
        color: kPrimaryColor,
        onTap: () => _handleNewOrder(),
      ));
    }

    if (_administrationEnabled(entryScreenAdministrations, 2)) {
      cards.add(_buildModernCard(
        title: "current_orders",
        imagePath: "assets/images/currentOrder.png",
        color: kPrimaryColor,
        onTap: () => Navigator.push(
            context, MaterialPageRoute(builder: (_) => CurrentOrders())),
      ));
    }

    if (_administrationEnabled(entryScreenAdministrations, 3)) {
      cards.add(_buildModernCard(
        title: "delivery",
        imagePath: "assets/images/delivery.png",
        color: kPrimaryColor,
        onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => CurrentOrders(orderType: OrderType.Delivery))),
      ));
    }

    if (_administrationEnabled(entryScreenAdministrations, 4)) {
      cards.add(_buildModernCard(
        title: "pick_up",
        imagePath: "assets/images/pickup.png",
        color: kPrimaryColor,
        onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => CurrentOrders(orderType: OrderType.PickUp))),
      ));
    }

    if ((selectedAppType == AppType.Waiter ||
            selectedAppType == AppType.Restaurant) &&
        _administrationEnabled(entryScreenAdministrations, 5)) {
      cards.add(_buildModernCard(
        title: "dine_in",
        imagePath: "assets/images/dine_in.png",
        color: kBlueAccentColor,
        onTap: () => _handleDineIn(),
      ));
    }

    if (_administrationEnabled(entryScreenAdministrations, 6)) {
      cards.add(_buildModernCard(
        title: selectedAppType == AppType.Waiter ||
                selectedAppType == AppType.Restaurant
            ? "menu"
            : "products_menu",
        imagePath: "assets/images/products.png",
        color: kPrimaryColor,
        onTap: () => _handleProductsMenu(),
      ));
    }

    if (_administrationEnabled(entryScreenAdministrations, 7)) {
      cards.add(_buildModernCard(
        title: "time_clock",
        imagePath: "assets/images/time_clock.png",
        color: kOrangeColor,
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const TimeClockScreen())),
      ));
    }

    // Inventory Counting / Inventory changes (Show inventory changes button)
    if (selectedAppType != AppType.Waiter &&
        getLocalAdministrationByName(showInventoryChangesButtonKey)?["administrationValue"] == "true") {
      cards.add(_buildModernCard(
        title: "inventory_counting",
        imagePath: "assets/images/counting.png",
        color: kBlueAccentColor,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SelectInventory(
              isSelecting: false,
            ),
          ),
        ),
      ));
    }

    // Administrator cards
    if (signedUser?.isAdministrator == true) {
      if (selectedAppType != AppType.Waiter &&
          _administrationEnabled(entryScreenAdministrations, 8)) {
        cards.add(_buildModernCard(
          title: "management",
          imagePath: "assets/images/managment.png",
          color: kGreyColor.withValues(alpha: 0.7),
          onTap: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const StuffManagementPage())),
        ));
      }

      // Hide Customers, Cash Tray, Refund for Waiter role
      if (selectedAppType != AppType.Waiter) {
        if (_administrationEnabled(entryScreenAdministrations, 9)) {
          cards.add(_buildModernCard(
            title: "customers",
            imagePath: "assets/images/customer.png",
            color: kPrimaryColor,
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const CustomersPage())),
          ));
        }
        if (_administrationEnabled(entryScreenAdministrations, 1)) {
          cards.add(_buildModernCard(
            title: "order_history",
            imagePath: "assets/images/order.png",
            color: kPrimaryColor,
            onTap: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => const OrdersPage())),
          ));
        }
        if (_administrationEnabled(entryScreenAdministrations, 10)) {
          cards.add(_buildModernCard(
            title: "cash_tray",
            imagePath: "assets/images/cash_tray.png",
            color: kPrimaryColor,
            onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const CashTrayPage()))
                .then((value) {
              checkDayIsOpen();
            }),
          ));
        }
        if (_administrationEnabled(entryScreenAdministrations, 15)) {
          cards.add(_buildModernCard(
            title: "refund",
            imagePath: "assets/images/return.png",
            color: kRedColor,
            onTap: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => RefundOrderPage())),
          ));
        }
      }
    }
    // Additional cards based on app type
    if (selectedAppType == AppType.Jobber ||
        selectedAppType == AppType.Services) {
      if (_administrationEnabled(entryScreenAdministrations, 12)) {
        cards.add(_buildModernCard(
          title: "Leads",
          imagePath: "assets/images/leads.png",
          color: kBlueAccentColor,
          onTap: () => Navigator.push(
              context, MaterialPageRoute(builder: (_) => const LeadsPage())),
        ));
      }

      if (_administrationEnabled(entryScreenAdministrations, 13)) {
        cards.add(_buildModernCard(
          title: "tasks",
          imagePath: "assets/images/tasks.png",
          color: kOrangeColor,
          onTap: () => Navigator.push(
              context, MaterialPageRoute(builder: (_) => const TasksPage())),
        ));
      }

      if (_administrationEnabled(entryScreenAdministrations, 14)) {
        cards.add(_buildModernCard(
          title: "reminders",
          imagePath: "assets/images/reminder.png",
          color: kYellowColor,
          onTap: () => Navigator.push(
              context, MaterialPageRoute(builder: (_) => const ReminderTabs())),
        ));
      }
    }

    // Fallback: if the dashboard is fully hidden by configuration or the
    // administration list hasn't populated yet, show the core home cards so the
    // user never lands on a blank screen.
    if (cards.isEmpty) {
      debugPrint(
          "Home dashboard fallback: no configured cards found; showing defaults.");

      if (selectedAppType != AppType.Waiter) {
        cards.add(_buildModernCard(
          title: "start_new_order",
          imagePath: "assets/images/newOrder.png",
          color: kPrimaryColor,
          onTap: () => _handleNewOrder(),
        ));
      }

      cards.add(_buildModernCard(
        title: "current_orders",
        imagePath: "assets/images/currentOrder.png",
        color: kPrimaryColor,
        onTap: () => Navigator.push(
            context, MaterialPageRoute(builder: (_) => CurrentOrders())),
      ));

      cards.add(_buildModernCard(
        title: selectedAppType == AppType.Waiter ||
                selectedAppType == AppType.Restaurant
            ? "menu"
            : "products_menu",
        imagePath: "assets/images/products.png",
        color: kPrimaryColor,
        onTap: () => _handleProductsMenu(),
      ));

      if (signedUser?.isAdministrator == true) {
        cards.add(_buildModernCard(
          title: "order_history",
          imagePath: "assets/images/order.png",
          color: kPrimaryColor,
          onTap: () => Navigator.push(
              context, MaterialPageRoute(builder: (_) => const OrdersPage())),
        ));
        cards.add(_buildModernCard(
          title: "cash_tray",
          imagePath: "assets/images/cash_tray.png",
          color: kPrimaryColor,
          onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const CashTrayPage()))
              .then((value) {
            checkDayIsOpen();
          }),
        ));
      }
    }

    return cards;
  }

  List<Widget> _buildFlatModeCards(User? signedUser) {
    List<Widget> cards = [];
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final isTablet = screenWidth >= 600 && screenWidth < 1000;

    // More cards per row for tablets
    final cardsPerRow = isMobile ? 2 : (isTablet ? 4 : 3);

    // Create rows of cards for flat mode
    List<Widget> currentRow = [];

    // Call _buildModernCards() once and store the result
    final modernCards = _buildModernCards(signedUser);

    for (int i = 0; i < modernCards.length; i++) {
      // Add card directly without Expanded - we'll wrap it in Expanded inside the Row
      currentRow.add(modernCards[i]);

      if (currentRow.length == cardsPerRow || i == modernCards.length - 1) {
        cards.add(
          Padding(
            padding: EdgeInsets.only(
              bottom: isMobile ? 6 : (isTablet ? 8 : 12),
              left: isMobile ? 2 : (isTablet ? 4 : 0),
              right: isMobile ? 2 : (isTablet ? 4 : 0),
            ),
            child: Row(
              children: currentRow
                  .map(
                    (card) => Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: isMobile ? 2 : (isTablet ? 3 : 4),
                        ),
                        child: card,
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        );
        currentRow = [];
      }
    }

    return cards;
  }

  Widget _buildModernCard({
    required String title,
    required String imagePath,
    required Color color,
    required VoidCallback onTap,
    String? displayText, // when set, shown as plain Text instead of LocaleText
  }) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final isTablet = screenWidth >= 600 && screenWidth < 1000;
    final isDesktop = screenWidth >= 1000;

    // More responsive sizing
    final iconSize =
        isMobile ? 60.0 : 100.0;
    final fontSize =
        isMobile ? 12.0 : (isTablet ? 16.0 : (isDesktop ? 16.0 : 18.0));
    final padding = isMobile ? 6.0 : (isTablet ? 8.0 : 12.0);

    return Material(
      color: kTransparentColor,
      child: InkWell(
        onTap: onTap,
        borderRadius: isFlatMode ? null : roundedRadiusBy10,
        child: Container(
          decoration: BoxDecoration(
            color: isDarkMode ? const Color(0xFF2D2D2D) : kWhiteColor,
            borderRadius:
                isFlatMode ? null : roundedRadiusBy10,
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.2),
                blurRadius: isMobile ? 4 : (isTablet ? 6 : 8),
                offset: Offset(0, isMobile ? 2 : (isTablet ? 3 : 4)),
              ),
            ],
            border: Border.all(
              color: color.withValues(alpha: 0.3),
              width: isMobile ? 0.8 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(padding),
                decoration: BoxDecoration(
                  borderRadius: roundedRadiusBy10,
                ),
                child: Image.asset(
                  imagePath,
                  width: iconSize,
                  height: iconSize,
                  fit: BoxFit.contain,
                ),
              ),
              SizedBox(height: isMobile ? 2.0 : (isTablet ? 3.0 : 4.0)),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 2 : (isTablet ? 4 : 6),
                ),
                child: displayText != null
                    ? Text(
                        displayText,
                        style: TextStyle(
                          color: isDarkMode ? kWhiteColor : kBlackColor.withValues(alpha: 0.87),
                          fontSize: fontSize,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: isMobile ? 1 : 2,
                        overflow: TextOverflow.ellipsis,
                      )
                    : LocaleText(
                        title,
                        style: TextStyle(
                          color: isDarkMode ? kWhiteColor : kBlackColor.withValues(alpha: 0.87),
                          fontSize: fontSize,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: isMobile ? 1 : 2,
                        overflow: TextOverflow.ellipsis,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleNewOrder() {
    debugPrint('Start New Order button pressed');
    if ((isDayOpen && isDayToday) ||
        getLocalAdministrationByName(
                allowDayNoCloseStartingKey)?["administrationValue"] ==
            "true") {
      // Customer name at new order is now collected only when the order is
      // actually created (inside saveInitialOrder), not when opening the screen.
      _continueToNewOrder();
    } else {
      showErrorSnackBar(
          context, getLocaleString("please_open_the_day", context));
    }
  }

  void _continueToNewOrder({bool customerNameStepCompleted = false}) {
    if (isMobileView ||
        (getLocalAdministrationByName(
                orderUsingCartKey)?["administrationValue"] ==
            "true")) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => NewOrderMobileScreen(
            customerNameStepCompleted: customerNameStepCompleted,
          ),
        ),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => NewOrderScreen(
            customerNameStepCompleted: customerNameStepCompleted,
          ),
        ),
      );
    }
  }

  void _handleDineIn() {
    if ((isDayOpen && isDayToday) ||
        getLocalAdministrationByName(
                allowDayNoCloseStartingKey)?["administrationValue"] ==
            "true") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const RestaurantTablesPage()),
      );
    } else {
      showErrorSnackBar(
          context, getLocaleString("please_open_the_day", context));
    }
  }

  void _handleProductsMenu() {
    if (selectedInventory != null) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const Products()),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => SelectInventory(
            onSelect: (inventory) {
              if (mounted) {
                setState(() {
                  selectedInventory = inventory;
                });
              }
            },
            isSelecting: true,
          ),
        ),
      );
    }
  }

  void _showSignOutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: LocaleText('exit'),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await HiveService().updateSignedUserId("");
              await HiveService().updateSignedBaseUrl("");
              await HiveService().updateSignedBranchId("");
              baseUrl = "";
              Navigator.pushAndRemoveUntil(
                context,
                CupertinoPageRoute(builder: (_) => SplashScreen()),
                (route) => false,
              );
            },
            child: const LocaleText('Yes'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const LocaleText('No'),
          ),
        ],
      ),
    );
  }

  void _showBranchChangeDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: LocaleText('exit'),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await HiveService().updateSignedBranchId("");
              await HiveService().updateSignedStationId("");
              await HiveService().updateSignedCashTrayId("");
              await IsarDbService.clearAllCache();
              if (!mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                CupertinoPageRoute(builder: (_) => SplashScreen()),
                (route) => false,
              );
            },
            child: const LocaleText('Yes'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const LocaleText('No'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    userTimer?.cancel();
    _onlineStatusTimer?.cancel();
    // Note: DataRefreshScheduler is a singleton and handles context validation
    // It will automatically skip operations when context becomes invalid
    // No need to stop it here as other pages might be using it
    super.dispose();
  }
}

class DrawerListTile extends StatelessWidget {
  const DrawerListTile({
    super.key,
    required this.icon,
    required this.text,
    required this.onPressed,
  });
  final IconData icon;
  final String text;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 5),
      child: InkWell(
        onTap: onPressed,
        child: Material(
          shape: RoundedRectangleBorder(
            borderRadius: appSurfaceRadius,
          ),
          elevation: 5,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: kPaddingSmall, vertical: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(
                  icon,
                  size: 25,
                  color: kPrimaryColor,
                ),
                LocaleText(
                  text,
                  style: textNormalWhiteStyle.copyWith(color: kPrimaryColor),
                  textAlign: TextAlign.center,
                ),
                const Text("")
              ],
            ),
          ),
        ),
      ),
    );
  }
}
