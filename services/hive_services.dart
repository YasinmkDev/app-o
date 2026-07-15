import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:path_provider/path_provider.dart';
import 'package:resturantpos/models/order.dart';
import 'package:resturantpos/models/order_line.dart';
import '../constants.dart';

class HiveService {
  static Future<void>? _initFuture;
  static final Map<String, Future<Box<dynamic>>> _boxFutures = {};
  static bool _adaptersRegistered = false;

  Future<void> init() {
    return _initFuture ??= _initInternal();
  }

  Future<void> _initInternal() async {
    final hiveDir = await getCustomHiveDirectory();

    await Hive.initFlutter(hiveDir.path);
    if (!_adaptersRegistered) {
      Hive.registerAdapter(OrderAdapter());
      Hive.registerAdapter(OrderLineAdapter());
      _adaptersRegistered = true;
    }

    final boxesToSeed = <Map<String, dynamic>>[
      {'name': 'user', 'defaultValues': {'user_id': ""}},
      {
        'name': 'pos_inventory_list',
        'defaultValues': {'pos_inventory_list_id': ""}
      },
      {'name': 'orders'},
      {
        'name': 'pos_api_licence',
        'defaultValues': {'pos_api_license_value': ""}
      },
      {'name': 'order_lines'},
      {'name': 'branch', 'defaultValues': {'branch_id': ""}},
      {'name': 'station', 'defaultValues': {'station_id': ""}},
      {'name': 'cash_tray', 'defaultValues': {'cash_tray_id': ""}},
      {
        'name': 'appType',
        'defaultValues': {'selectedAppType': AppType.Waiter.name.toString()}
      },
      {'name': 'url', 'defaultValues': {'base_url': ""}},
      {
        'name': 'language_pref',
        'defaultValues': {'manual_language_code': ""}
      },
      {'name': 'pos_license', 'defaultValues': {'pos_license_key': ""}},
      {'name': 'pos_web_back', 'defaultValues': {'pos_web_back_url': ""}},
      {
        'name': 'license_info',
        'defaultValues': {'license_data': <String, String>{}}
      },
      {'name': 'sync_dates', 'defaultValues': <String, dynamic>{}},
    ];

    for (final spec in boxesToSeed) {
      await _ensureBox(
        spec['name'] as String,
        defaultValues:
            spec['defaultValues'] as Map<String, dynamic>?,
      );
    }
  }

  Future<Box<dynamic>> _ensureBox(
    String name, {
    Map<String, dynamic>? defaultValues,
  }) {
    return _boxFutures.putIfAbsent(name, () async {
      final box = Hive.isBoxOpen(name)
          ? Hive.box<dynamic>(name)
          : await Hive.openBox(name);
      if (defaultValues != null) {
        for (final entry in defaultValues.entries) {
          if (!box.containsKey(entry.key)) {
            await box.put(entry.key, entry.value);
          }
        }
      }
      return box;
    });
  }

  Future<Box<dynamic>> _box(String name) async {
    await init();
    return _ensureBox(name);
  }

  updateInventoryListId(String id) async {
    Box box = await _box('pos_inventory_list');
    await box.put('pos_inventory_list_id', id);
  }

  updateSignedUserId(String id) async {
    Box box = await _box('user');
    await box.put('user_id', id);
  }

  updateApiLicense(String id) async {
    Box box = await _box('pos_api_licence');
    await box.put('pos_api_licence_value', id);
  }

  updateWebBackUrl(String id) async {
    Box box = await _box('pos_web_back');
    await box.put('pos_web_back_url', id);
  }

  updateLicenseKey(String licenseKey) async {
    Box box = await _box('pos_license');
    await box.put('pos_license_key', licenseKey);
  }

  updateSignedBranchId(String id) async {
    Box box = await _box('branch');
    await box.put('branch_id', id);
  }

  updateSignedStationId(String id) async {
    Box box = await _box('station');
    await box.put('station_id', id);
  }

  updateSignedCashTrayId(String id) async {
    Box box = await _box('cash_tray');
    await box.put('cash_tray_id', id);
  }

  updateSignedBaseUrl(String url) async {
    Box box = await _box('url');
    await box.put('base_url', url);
  }
// appType update

  updateAppType(String appType) async {
    Box box = await _box('appType');
    await box.put('selectedAppType', appType);
  }

  Future<DateTime?> getLastSyncDate(String entityName) async {
    Box box = await _box('sync_dates');
    final dateStr = box.get(entityName) as String?;
    if (dateStr == null || dateStr.isEmpty) return null;
    return DateTime.tryParse(dateStr);
  }

  Future<void> setLastSyncDate(String entityName, DateTime date) async {
    Box box = await _box('sync_dates');
    await box.put(entityName, date.toIso8601String());
  }

  // Manual language override: set when the user explicitly picks a language in
  // Settings, so it survives restarts and is not clobbered by the backend
  // user/DefaultLanguage value on the next sign-in.
  Future<void> updateManualLanguageCode(String code) async {
    Box box = await _box('language_pref');
    await box.put('manual_language_code', code);
  }

  Future<String> getManualLanguageCode() async {
    Box box = await _box('language_pref');
    return box.get('manual_language_code', defaultValue: "") as String;
  }

  getSignedInventoryListId() async {
    Box box = await _box('pos_inventory_list');
    String branchId = box.get('pos_inventory_list_id');
    return branchId;
  }

  getSignedBaseUrl() async {
    Box box = await _box('url');
    String baseUrl = box.get('base_url');
    return baseUrl;
  }

  getApiLicense() async {
    Box box = await _box('pos_api_licence');
    String baseUrl = box.get('pos_api_licence_value');
    return baseUrl;
  }

  getWebBackUrl() async {
    Box box = await _box('pos_web_back');
    String backUrl = box.get('pos_web_back_url');
    return backUrl;
  }

  getLicenseKey() async {
    Box box = await _box('pos_license');
    String licenseKey = box.get('pos_license_key');
    return licenseKey;
  }

  getSignedUserId() async {
    Box box = await _box('user');
    String userId = box.get('user_id');
    return userId;
  }

  getSignedBranchId() async {
    Box box = await _box('branch');
    String branchId = box.get('branch_id');
    return branchId;
  }

  getSignedStationId() async {
    Box box = await _box('station');
    String stationId = box.get('station_id');
    return stationId;
  }

  getSignedCashTrayId() async {
    Box box = await _box('cash_tray');
    String cashTrayId = box.get('cash_tray_id');
    return cashTrayId;
  }

  // get App Type
  getSelectedAppType() async {
    Box box = await _box('appType');
    String appType = box.get('selectedAppType');
    return appType;
  }

  displayData() async {
    Box box = await _box('user');
  }

  clearData() async {
    Box box = await _box('order_lines');
    Box orderbox = await _box('orders');
    await box.clear();
    await orderbox.clear();
  }

  Future<void> addOrderToHive(Order order) async {
    final box = await _box('orders');
    await box.add(order);
  }

  Future<void> addOrderLineToHive(OrderLine orderLine) async {
    final box = await _box('order_lines');
    await box.add(orderLine);
  }

  Future<List<Order>> getOrdersFromHive() async {
    final box = await _box('orders');
    var orders = box.values.cast<Order>();
    List<Order> data = orders.toList();
    return data;
  }

  Future<List<OrderLine>> getOrderLinesFromHive() async {
    final box = await _box('order_lines');
    var orders = box.values.cast<OrderLine>();
    List<OrderLine> data = orders.toList();
    return data;
  }

  Future<void> deleteSingleOrder(int key) async {
    try {
      final newBox = await _box("orders");
      await newBox.delete(key);
    } catch (err) {
      print(err);
    }
  }

  Future<void> deleteSingleOrderLine(int key) async {
    final box = await _box('order_lines');
    await box.delete(key);
  }

  Future<void> setTrialExpirationDate() async {
    final now = DateTime.now();
    final _expirationBox = await _box('expiration');
    final expirationDate = now.add(Duration(days: 30)); // 1 month later
    await _expirationBox.put(
        'expirationDate', expirationDate.toIso8601String());
  }

  Future<bool> dateExists() async {
    final _expirationBox = await _box('expiration');
    final expirationDateStr = _expirationBox.get('expirationDate');
    if (expirationDateStr != null) {
      final expirationDate = DateTime.parse(expirationDateStr);
      return expirationDate.isBefore(DateTime.now());
    }
    return false;
  }

  Future<bool> hasTrialExpired() async {
    final _expirationBox = await _box('expiration');
    final expirationDateStr = _expirationBox.get('expirationDate');
    if (expirationDateStr != null) {
      final expirationDate = DateTime.parse(expirationDateStr);
      return expirationDate.isBefore(DateTime.now());
    }
    return false;
  }

  Future getExpirationDate() async {
    final _expirationBox = await _box('expiration');
    final date = await _expirationBox.get('expirationDate');
    return DateTime.parse(date);
  }

  // License Info Methods
  /// Save complete license information map
  Future<void> saveLicenseInfo(Map<String, String> licenseData) async {
    Box box = await _box('license_info');
    await box.put('license_data', licenseData);
  }

  /// Get complete license information map
  Future<Map<String, String>?> getLicenseInfo() async {
    Box box = await _box('license_info');
    final data = box.get('license_data');
    if (data != null && data is Map) {
      return Map<String, String>.from(data);
    }
    return null;
  }

  /// Get a specific license value by key
  Future<String?> getLicenseValue(String key) async {
    final licenseData = await getLicenseInfo();
    return licenseData?[key];
  }

  /// Clear license information
  Future<void> clearLicenseInfo() async {
    Box box = await _box('license_info');
    await box.put('license_data', <String, String>{});
  }

  // ---------------- CUSTOMERS CACHE ----------------
  // Lightweight branch-scoped cache for the customers list so a slow
  // /customer/GetAllByBranch never blocks startup: the cached list is shown
  // instantly and refreshed in the background. Stored as a JSON string keyed
  // by branchId. See docs/backend/customers-endpoint-timeout.md.

  Future<void> cacheCustomers(String branchId, String jsonStr) async {
    if (branchId.isEmpty) return;
    final box = await _box('customers_cache');
    await box.put(branchId, jsonStr);
  }

  Future<String?> getCachedCustomers(String branchId) async {
    if (branchId.isEmpty) return null;
    final box = await _box('customers_cache');
    return box.get(branchId) as String?;
  }

  // get directory path
  Future<Directory> getCustomHiveDirectory() async {
    Directory appDocDir;

    if (Platform.isAndroid || Platform.isIOS) {
      appDocDir = await getApplicationSupportDirectory();
    } else if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      appDocDir = await getApplicationSupportDirectory();
    } else {
      throw UnsupportedError("Unsupported platform");
    }

    // Keep desktop debug builds isolated per executable path so multiple
    // cloned Flutter apps do not fight over the same Hive lock files.
    final hiveNamespace = sha1
        .convert(utf8.encode(Platform.resolvedExecutable))
        .toString()
        .substring(0, 8);
    final customDir = Directory('${appDocDir.path}/hive_$hiveNamespace');
    if (!await customDir.exists()) {
      await customDir.create(recursive: true);
    }

    return customDir;
  }
}
