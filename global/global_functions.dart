// import 'package:connectivity_plus/connectivity_plus.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:desktop_multi_window/desktop_multi_window.dart';
import 'package:esc_pos_printer_plus/esc_pos_printer_plus.dart';
import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:flutter/foundation.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:web_socket_channel/io.dart';

import '../constants.dart';
import '../models/order_line.dart';
import '../models/user.dart';
import '../models/language.dart';
import '../pages/printing page/print_repository.dart';
import '../repositories/items and modifiers/items_repository.dart';
import '../services/hive_services.dart';

import 'global_vars.dart';
import 'administration_value_normalizer.dart';
import '../data/administration_defaults.dart';

double parseDouble(String? text) {
  if (text == '' || text == null) {
    return 0;
  }
  return double.parse(text);
}

/// Safe localization lookup.
///
/// `flutter_locales` returns the literal string `"$<key>"` when a key is not
/// found in the bundle it loaded at startup (see flutter_locales locales.dart:
/// `_localizedStings[key] ?? "\$$key"`). That raw key (e.g. `$unhold_order`)
/// then leaks into the UI whenever a translation key is added to the JSON after
/// the app was built, because asset JSON is only read once at launch.
///
/// This wrapper hides that failure: if the result comes back as a missing-key
/// marker, it returns [fallback] when provided, otherwise a humanized version
/// of the key (`unhold_order` -> `Unhold Order`) so customers never see a raw
/// variable name.
String tr(BuildContext context, String key, {String? fallback}) {
  final value = Locales.string(context, key);
  if (value.startsWith('\$')) {
    if (fallback != null && fallback.isNotEmpty) return fallback;
    return _humanizeLocaleKey(value.substring(1));
  }
  return value;
}

/// Turns a snake_case locale key into a Title Cased label.
String _humanizeLocaleKey(String key) {
  final words = key.replaceAll('_', ' ').trim().split(RegExp(r'\s+'));
  return words
      .where((w) => w.isNotEmpty)
      .map((w) => w[0].toUpperCase() + w.substring(1))
      .join(' ');
}

/// Whether a user/employee JSON map is active (`isActive` / `is_active`).
/// Missing/null is treated as active so older API payloads still list the row.
/// Display name for [branchId] using in-memory [branches] in [global_vars]
/// (populated at login / branch flows; uses `name` as in [SelectBranch]).
String? branchDisplayNameFromGlobals(String? branchId) {
  final id = branchId?.trim() ?? '';
  if (id.isEmpty || id == nullId) return null;
  final idLower = id.toLowerCase();
  for (final raw in branches) {
    if (raw is! Map) continue;
    final m = Map<String, dynamic>.from(raw);
    final bid =
        (m['branchId'] ?? m['branch_id'] ?? m['id'])?.toString().trim() ?? '';
    if (bid.toLowerCase() != idLower) continue;
    final n = (m['name'] ??
            m['branchName'] ??
            m['branch_name'] ??
            m['description'] ??
            '')
        .toString()
        .trim();
    if (n.isNotEmpty) return n;
  }
  return null;
}

/// All `branchId` → display name from [branches] for subtitles / lookups.
Map<String, String> branchIdToNameMapFromGlobals() {
  final out = <String, String>{};
  for (final raw in branches) {
    if (raw is! Map) continue;
    final m = Map<String, dynamic>.from(raw);
    final id =
        (m['branchId'] ?? m['branch_id'] ?? m['id'])?.toString().trim() ?? '';
    if (id.isEmpty || id == nullId) continue;
    final n = (m['name'] ??
            m['branchName'] ??
            m['branch_name'] ??
            m['description'] ??
            '')
        .toString()
        .trim();
    if (n.isNotEmpty) {
      out[id] = n;
      out[id.toLowerCase()] = n;
    }
  }
  return out;
}

bool mapIndicatesActive(Map<dynamic, dynamic> map) {
  final v = map['isActive'] ?? map['is_active'];
  if (v == null) return true;
  if (v is bool) return v;
  if (v is num) return v != 0;
  final s = v.toString().trim().toLowerCase();
  if (s == 'false' || s == '0' || s == 'no') return false;
  if (s == 'true' || s == '1' || s == 'yes') return true;
  return true;
}

String doFormat(double price) => '${price.toStringAsFixed(2)}';

/// Returns the price to display for an item based on [showPriceWithTaxKey].
/// When administration is true: price with tax; when false: price only.
double getDisplayPriceForItem(Map<String, dynamic> item) {
  final admin = getLocalAdministrationByName(showPriceWithTaxKey);
  final raw = admin?["administrationValue"] ?? admin?["value"];
  final showWithTax = raw?.toString().trim().toLowerCase() == "true";
  if (showWithTax) {
    final v = item["pricewithTax"] ?? item["PricewithTax"] ?? item["price_with_tax"] ?? item["price"];
    return (v is num) ? v.toDouble() : (double.tryParse(v?.toString() ?? "") ?? 0.0);
  }
  final v = item["price"] ?? item["pricewithTax"] ?? item["PricewithTax"] ?? item["price_with_tax"];
  return (v is num) ? v.toDouble() : (double.tryParse(v?.toString() ?? "") ?? 0.0);
}

/// Stores modifier definitions for [itemId] so [getModifiersForItem] / inline zones work without an API call.
/// Used when modifiers are embedded on the product payload from the menu API.
void seedModifiersCacheForItem(String? itemId, List<dynamic> modifiers) {
  final id = itemId?.toString().trim();
  if (id == null || id.isEmpty) return;
  if (modifiers.isEmpty) return;
  modifiersCacheByItemId[id] = modifiers
      .map((e) => e is Map
          ? Map<String, dynamic>.from(
              e.map((k, v) => MapEntry(k.toString(), v)))
          : e)
      .toList();
}

/// Returns modifiers for the given item from the by-item cache (loaded via [loadModifiersForItem]).
/// Use this after loading so modifier_group_name and groups are correct. Returns [] if not yet loaded.
List<dynamic> getModifiersForItem(String? itemId) {
  if (itemId == null || itemId.toString().trim().isEmpty) return [];
  final id = itemId.toString().trim();
  final cached = modifiersCacheByItemId[id];
  if (cached != null) return List<dynamic>.from(cached);
  return [];
}

/// Loads modifiers for [itemId], caches them, returns the list.
///
/// NOTE: API fetching is intentionally disabled for now (per request).
/// This function is currently **cache-only** and will never hit the network.
Future<List<dynamic>> loadModifiersForItem(String? itemId) async {
  if (itemId == null || itemId.toString().trim().isEmpty) return [];
  final id = itemId.toString().trim();
  final existing = modifiersCacheByItemId[id];
  if (existing != null) return List<dynamic>.from(existing);
  // API disabled: return empty when not already cached.
  return [];
}

int intParser(String text) {
  return text.isNotEmpty ? int.parse(text) : 0;
}

String monthName(int m) {
  switch (m) {
    case 1:
      return 'January';
    case 2:
      return 'February';
    case 3:
      return 'March';
    case 4:
      return 'April';
    case 5:
      return 'May';
    case 6:
      return 'June';
    case 7:
      return 'July';
    case 8:
      return 'August';
    case 9:
      return 'September';
    case 10:
      return 'October';
    case 11:
      return 'November';
    default:
      return 'December';
  }
}

String getCurrentDate() {
  return DateTime.now().toString().substring(0, 10);
}

String getToday() {
  DateTime dateTime = DateTime.now();
  switch (dateTime.weekday) {
    case 1:
      return 'Monday';
    case 2:
      return 'Tuesday';
    case 3:
      return 'Wednesday';
    case 4:
      return 'Thursday';
    case 5:
      return 'Friday';
    case 6:
      return 'Saturday';
    default:
      return 'Friday';
  }
}

String getCurrentTime() {
  DateTime dateTime = DateTime.now();
  int hour = dateTime.hour > 12 ? dateTime.hour % 12 : dateTime.hour;
  return "${hour < 10 ? "0${hour}" : hour}:${dateTime.minute < 10 ? "0${dateTime.minute}" : dateTime.minute}:${dateTime.second} ${hour < 13 ? 'am' : 'pm'}";
}

String getFormattedDate(String date) {
  DateTime dateTime = DateTime.parse(date);
  return "${monthName(dateTime.month)} ${dateTime.day < 10 ? '0' : ''}${dateTime.day} , ${dateTime.year}";
}

String getFormattedDateAndTime(String date) {
  DateTime dateTime = DateTime.parse(date);
  int hour = dateTime.hour > 12 ? dateTime.hour % 12 : dateTime.hour;
  String formattedTime =
      "${hour < 10 ? "0$hour" : hour} : ${dateTime.minute < 10 ? "0${dateTime.minute}" : dateTime.minute} : "
      "${dateTime.second} ${dateTime.hour < 12 ? "am" : "pm"}";
  return "${monthName(dateTime.month)} ${dateTime.day < 10 ? '0' : ''}${dateTime.day} , ${dateTime.year} , $formattedTime";
}

void showError(
  text,
  context,
) {
  // DEMO MODE: temporarily suppress error popups.
  // (Keeps errors in logs but prevents noisy UI snackbars.)
  if (suppressErrorPopups) return;

  final msg = _formatUiError(text);
  if (msg.isEmpty) return;
  if (_shouldSuppressDuplicateError(msg)) return;

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        msg,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        textAlign: TextAlign.center,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      duration: const Duration(seconds: 3),
      backgroundColor: kRedColor,
      showCloseIcon: true,
    ),
  );
}

/// Green confirmation snackbar (the success counterpart to [showError]).
void showSuccess(
  text,
  context,
) {
  final msg = text?.toString() ?? '';
  if (msg.isEmpty) return;

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle_rounded, color: kWhiteColor, size: 20),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              msg,
              style: const TextStyle(
                color: kWhiteColor,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      duration: const Duration(seconds: 3),
      backgroundColor: kPayGreenColor,
      showCloseIcon: true,
    ),
  );
}

SizedBox sizedBoxHeight(double height) {
  return SizedBox(
    height: height,
  );
}

SizedBox sizedBoxWidth(double width) {
  return SizedBox(
    width: width,
  );
}

String dateDifference(String dateTime1, String dateTime2) {
  DateTime date1 = DateTime.parse(dateTime1);
  DateTime date2 = DateTime.parse(dateTime2);
  Duration difference = date2.difference(date1);
  int hours = difference.inHours % 24; // Calculate remaining hours
  int minutes = difference.inMinutes % 60; // Calculate remaining minutes
  int seconds = difference.inSeconds % 60; // Calculate remaining seconds
  return "$hours hrs $minutes min $seconds sec";
}

void showAlert(context, text) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(
      text,
      style: TextStyle(
          fontWeight: FontWeight.bold, fontSize: 16, color: kTextColor),
      textAlign: TextAlign.center,
    ),
    duration: const Duration(seconds: 2),
    backgroundColor: kBlueAccentColor,
  ));
}

bool hasUnsetEmployeeId(User? user) {
  final raw = user?.employeeId?.trim() ?? '';
  if (raw.isEmpty) return true;
  if (raw == nullId) return true;
  final normalized = raw.replaceAll('-', '').toLowerCase();
  if (normalized.isEmpty) return true;
  return RegExp(r'^0+$').hasMatch(normalized);
}

Future<void> showAdminEmployeeNotSetDialog(BuildContext context) async {
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;
  final colorScheme = theme.colorScheme;

  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'admin-employee-not-set',
    barrierColor: kBlackColor.withValues(alpha: 0.4),
    transitionDuration: const Duration(milliseconds: 260),
    pageBuilder: (_, __, ___) => const SizedBox.shrink(),
    transitionBuilder: (context, animation, _, __) {
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
      return Transform.scale(
        scale: Tween<double>(begin: 0.92, end: 1).evaluate(curved),
        child: Opacity(
          opacity: animation.value,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Material(
                color: kTransparentColor,
                child: Container(
                  margin: EdgeInsets.symmetric(horizontal: 18),
                  padding: EdgeInsets.fromLTRB(18, 18, 18, 14),
                  decoration: BoxDecoration(
                    borderRadius: appSurfaceRadius,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: isDark
                          ? <Color>[
                              colorScheme.surfaceContainerHighest.withValues(alpha: 0.95),
                              colorScheme.surfaceContainer.withValues(alpha: 0.92),
                            ]
                          : <Color>[
                              kWhiteColor.withValues(alpha: 0.98),
                              colorScheme.surfaceContainerHighest.withValues(alpha: 0.96),
                            ],
                    ),
                    border: Border.all(
                      color: colorScheme.error.withValues(alpha: 0.35),
                    ),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: kBlackColor.withValues(alpha: isDark ? 0.35 : 0.12),
                        blurRadius: 22,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: colorScheme.errorContainer.withValues(alpha: 0.75),
                            ),
                            child: Icon(
                              Icons.warning_amber_rounded,
                              color: colorScheme.onErrorContainer,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              Locales.string(
                                  context, 'admin_employee_not_configured_title'),
                              style: textMediumStyle.copyWith(
                                color: colorScheme.onSurface,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        Locales.string(
                            context, 'admin_employee_not_set_for_admin'),
                        style: textNormalStyle.copyWith(
                          color: colorScheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        Locales.string(context,
                            'admin_employee_not_set_for_admin_description'),
                        style: textSmallStyle.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: <Widget>[
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: Text(
                              Locales.string(context, 'close'),
                              style: textNormalStyle.copyWith(
                                color: colorScheme.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// Shows a dialog to edit quantity (or similar numeric value). [txtCost] is the
/// controller for the text field; [controllerText] is the label. [onOkTap] is
/// called when the user taps OK, then the dialog is closed.
void showQuantityChangeDialog({
  required BuildContext context,
  required VoidCallback onOkTap,
  required TextEditingController txtCost,
  required String controllerText,
}) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(controllerText),
      content: TextField(
        controller: txtCost,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: controllerText,
          border: const OutlineInputBorder(),
        ),
        autofocus: true,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel),
        ),
        TextButton(
          onPressed: () {
            onOkTap();
            Navigator.pop(ctx);
          },
          child: Text(MaterialLocalizations.of(ctx).okButtonLabel),
        ),
      ],
    ),
  );
}

double getWidth(BuildContext context) {
  return MediaQuery.of(context).size.width;
}

double getHeight(BuildContext context) {
  return MediaQuery.of(context).size.height;
}

MaterialColor buildMaterialColor(Color color) {
  List strengths = <double>[.05];
  Map<int, Color> swatch = {};
  final int r = color.red, g = color.green, b = color.blue;

  for (int i = 1; i < 10; i++) {
    strengths.add(0.1 * i);
  }
  strengths.forEach((strength) {
    final double ds = 0.5 - strength;
    swatch[(strength * 1000).round()] = Color.fromRGBO(
      r + ((ds < 0 ? r : (255 - r)) * ds).round(),
      g + ((ds < 0 ? g : (255 - g)) * ds).round(),
      b + ((ds < 0 ? b : (255 - b)) * ds).round(),
      1,
    );
  });
  return MaterialColor(color.value, swatch);
}

void showInfoSnackBar(
  context,
  text, {
  Color? backgroundColor,
}) {
  final msg = _formatUiError(text);
  if (msg.isEmpty) return;

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        msg,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        textAlign: TextAlign.center,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      duration: const Duration(seconds: 3),
      backgroundColor: backgroundColor ?? kRedColor,
      showCloseIcon: true,
    ),
  );
}

void showErrorSnackBar(
  context,
  text,
) {
  // DEMO MODE: temporarily suppress error popups.
  if (suppressErrorPopups) return;

  final msg = _formatUiError(text);
  if (msg.isEmpty) return;
  if (_shouldSuppressDuplicateError(msg)) return;

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        msg,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        textAlign: TextAlign.center,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      duration: const Duration(seconds: 2),
      backgroundColor: kRedColor,
      showCloseIcon: true,
    ),
  );
}

// -----------------------------------------------------------------------------
// Error message formatting (UI-safe) + de-dupe
// -----------------------------------------------------------------------------

String _formatUiError(dynamic raw) {
  if (raw == null) return '';
  var s = raw.toString();
  s = s.replaceAll('\r\n', '\n').trim();
  if (s.isEmpty) return '';

  // If a giant stack trace was passed, keep only the first meaningful line.
  final lines = s
      .split('\n')
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList();
  if (lines.isNotEmpty) s = lines.first;

  // Trim common server exception wrappers.
  // Example: "ServerException(... Internal server error ... at System.Text.Json ...)"
  final atIdx = s.indexOf(' at ');
  if (atIdx > 0) s = s.substring(0, atIdx).trim();

  // Avoid dumping URLs/objects in SnackBars.
  s = s.replaceAll(RegExp(r'https?://\S+'), '').trim();

  // Normalize some noisy prefixes.
  s = s.replaceAll(RegExp(r'^ServerException\([^)]*\)\s*,?\s*', caseSensitive: false), '').trim();
  s = s.replaceAll(RegExp(r'^DioExceptionType\.[^,]*,\s*', caseSensitive: false), '').trim();

  // Final length guard (SnackBar wraps, but keep it short).
  const maxLen = 160;
  if (s.length > maxLen) s = '${s.substring(0, maxLen).trim()}…';
  return s;
}

String _lastUiErrorMessage = '';
DateTime? _lastUiErrorAt;

bool _shouldSuppressDuplicateError(String msg) {
  final now = DateTime.now();
  final lastAt = _lastUiErrorAt;
  if (lastAt != null &&
      _lastUiErrorMessage == msg &&
      now.difference(lastAt) < const Duration(seconds: 2)) {
    return true;
  }
  _lastUiErrorMessage = msg;
  _lastUiErrorAt = now;
  return false;
}

showLoadingProgress(BuildContext context) {
  showCupertinoModalPopup(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return CupertinoAlertDialog(
            content: Center(
                child: CupertinoActivityIndicator(
          color: kBlackColor,
        )));
      });
}

showToast(String msg) {
  // fluttertoast does not support Windows/Linux desktop — guard against
  // MissingPluginException by only calling it on supported platforms.
  if (Platform.isAndroid || Platform.isIOS) {
    Fluttertoast.showToast(
        msg: msg, backgroundColor: kPrimaryColor, textColor: kTextColor);
  }
  // On desktop the message is silently dropped; callers that need visible
  // feedback on desktop should use showAlert / showError / SnackBar instead.
}

showErrorToast(String msg) {
  if (Platform.isAndroid || Platform.isIOS) {
    Fluttertoast.showToast(
        msg: msg,
        webPosition: "center",
        webBgColor: "linear-gradient(to right, #dc1c13, #dc1c13)",
        backgroundColor: kGreenColor,
        toastLength: Toast.LENGTH_LONG,
        textColor: kTextColor);
  }
}

String getTime(TimeOfDay time) {
  return '${time.hour < 10 || time.hour < 22 && time.hour >= 13 ? '0' : ''}${(time.hour <= 12 ? time.hour : time.hour % 12)}'
      ':'
      '${time.minute < 10 ? '0' : ''}${time.minute}';
}

Color getMaterialStateColor(Set<WidgetState> states) {
  return kTextColor;
}

// Future<bool> isInternetConnected() async {
//   var connectivityResult = await (Connectivity().checkConnectivity());
//   if (connectivityResult == ConnectivityResult.mobile) {
//     // I am connected to a mobile network, make sure there is actually a net connection.
//     if (await InternetConnectionChecker().hasConnection) {
//       // Mobile data detected & internet connection confirmed.
//       return true;
//     } else {
//       // Mobile data detected but no internet connection found.
//       return false;
//     }
//   } else if (connectivityResult == ConnectivityResult.wifi) {
//     // I am connected to a WIFI network, make sure there is actually a net connection.
//     if (await InternetConnectionChecker().hasConnection) {
//       // Wifi detected & internet connection confirmed.
//       return true;
//     } else {
//       // Wifi detected but no internet connection found.
//       return false;
//     }
//   } else {
//     // Neither mobile data or WIFI detected, not internet connection found.
//     return false;
//   }
// }

// checkInternetConnection(context)async{
//   if(await isInternetConnected()) {
//     return true;
//   } else{
//     showCupertinoDialog(context: context, builder: (context){
//       return SingleButtonCupertinoDialog(
//         contentText: "please try again",
//         alertText: "No Internet Connection!",
//         onPressed: (){
//           Navigator.pop(context);
//           checkInternetConnection(context);
//         },
//       );
//     });
//   }
// }

Future<void> fetchEveryThing(context, String fromDateTime) async {
  await Future.delayed(Duration(milliseconds: 1));
  try {
    // if (branches.isEmpty) {
    //   print('getting branches');
    //   branches = await getAllBranches();
    //   await Future.delayed(Duration(milliseconds: 1));
    //
    // }
    // print("getting employees");
    //   employees = await getEmployeesByBranch(branchId, 0, context);
    //   await Future.delayed(Duration(milliseconds: 1));
    //
    // }
    // print("getting customers");
    // if (customers.isEmpty) {
    //   customers = await getAllCustomers();
    //
    print("getting items and modifiers");
    List itemsFromDateTime =
        await ItemRepository().getAllItemsFromDate(fromDateTime);
    for (var updatedItem in itemsFromDateTime) {
      int index = items.indexWhere((item) => item.id == updatedItem.id);
      if (index != -1) {
        items[index] = updatedItem; // Replace existing item
      }
    }

    /// this is for another endpoints
    // print("getting categories");
    // if (categories.isEmpty) {
    //   categories = await getAllCategories(showPictures: true);
    // }
    // print("getting users");
    // if (users.isEmpty) {
    //   users = await getAllUsers();
    // }
    // print("getting posisions");
    //   positions = await getAllPositions();
    // print("getting zones");
    // if (zones.isEmpty) {
    //   zones = await getZones(branchId, context);
    // }
    // print("getting administrations");
    // if (administrations.isEmpty) {
    //   administrations = await getAdministrationsByBranch(branchId, context);
    // }
    // print("All good :)");
  } catch (error) {}
}

List sortAnything(List data, String name, {bool? descending}) {
  if (descending != null && descending) {
    data.sort((a, b) {
      final aVal = a[name];
      final bVal = b[name];
      // Handle null values: nulls go to the end
      if (aVal == null && bVal == null) return 0;
      if (aVal == null) return 1;
      if (bVal == null) return -1;
      return bVal.compareTo(aVal);
    });
  } else {
    data.sort((a, b) {
      final aVal = a[name];
      final bVal = b[name];
      // Handle null values: nulls go to the end
      if (aVal == null && bVal == null) return 0;
      if (aVal == null) return 1;
      if (bVal == null) return -1;
      return aVal.compareTo(bVal);
    });
  }

  /// sort List<Map<String,dynamic>>
  return data;
}

/// Face value used for ordering currency rows (aligned with payment panel: [exchangeRate]).
double currencyTypeDenominationValue(dynamic e) {
  if (e is! Map) return 0;
  final m = e;
  final v = m['exchangeRate'] ??
      m['actual_value'] ??
      m['actualValue'] ??
      m['value'] ??
      m['amount'];
  if (v is num) return v.toDouble();
  if (v is String) {
    return double.tryParse(v.replaceAll(',', '.')) ?? 0;
  }
  return 0;
}

String _currencyTypeSortLabel(dynamic e) {
  if (e is! Map) return '';
  final m = e;
  return (m['code'] ?? m['name'] ?? m['shortname'] ?? '')
      .toString()
      .toLowerCase();
}

/// Sorts currency types for POS grids: **ascending** by denomination (50, 100, … 100.000).
/// Zero-value rows (e.g. placeholder "USD") are placed **after** all positive denominations.
List sortCurrencyTypesByDenomination(List list) {
  list.sort((a, b) {
    final av = currencyTypeDenominationValue(a);
    final bv = currencyTypeDenominationValue(b);
    final aZero = av == 0;
    final bZero = bv == 0;
    if (aZero != bZero) return aZero ? 1 : -1;
    final cmp = av.compareTo(bv);
    if (cmp != 0) return cmp;
    return _currencyTypeSortLabel(a).compareTo(_currencyTypeSortLabel(b));
  });
  return list;
}

/// Returns true if position is active and on layout (supports both snake_case and camelCase).
bool isPositionActiveAndOnLayout(dynamic e) {
  if (e == null || e is! Map) return false;
  final active = e["is_active"] == true || e["isActive"] == true;
  final onLayout = e["is_onlayout"] == true || e["isOnlayout"] == true;
  return active && onLayout;
}

/// Sort table positions A–Z: numbers in numeric order (1, 2, 10, 11), then alphabetic by name/number.
List sortPositionsByNumberOrName(List data) {
  data.sort((a, b) {
    final aNum = a["number"]?.toString() ?? '';
    final bNum = b["number"]?.toString() ?? '';
    final aNumVal = int.tryParse(aNum.trim());
    final bNumVal = int.tryParse(bNum.trim());
    if (aNumVal != null && bNumVal != null) {
      return aNumVal.compareTo(bNumVal);
    }
    final aName = (a["name"] ?? a["number"])?.toString().toLowerCase() ?? aNum.toLowerCase();
    final bName = (b["name"] ?? b["number"])?.toString().toLowerCase() ?? bNum.toLowerCase();
    return aName.compareTo(bName);
  });
  return data;
}

void scrollToEndOfList(ScrollController scrollController) {
  if (scrollController.hasClients) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      scrollController.animateTo(
        scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }
}

void sendToSecondScreen(Map<String, List> splitLists) async {
  // try{
  print("sending to customer");
  final subWindowIds = await DesktopMultiWindow.getAllSubWindowIds();
  // Convert splitLists into a JSON-safe map
  // Handle both List<OrderLine> and List<dynamic> cases
  Map<String, List<Map<String, dynamic>>> jsonSplitLists = {
    for (var entry in splitLists.entries)
      entry.key: (entry.value is List<OrderLine>)
          ? (entry.value as List<OrderLine>).map((e) => e.toMap()).toList()
          : entry.value.map((e) {
              if (e is OrderLine) {
                return e.toMap();
              } else {
                // If it's already a map, return as is
                return e as Map<String, dynamic>;
              }
            }).toList()
  };
  for (final windowId in subWindowIds) {
    DesktopMultiWindow.invokeMethod(
      windowId,
      'broadcast',
      {
        'orderNo': orderNo,
        'orderLines': jsonSplitLists,
        'secondScreenImage':
            getLocalAdministrationByName(posSecondScreenImageKey),
        'secondScreenUrl':
            getLocalAdministrationByName(secondScreenDigitalSignageWebsiteKey),
        'company': defaultCompany,
      },
    );
  }
  // }catch(e){
  //   print(e);
  // }
}

// void sendToAndroidSecondScreen(Map<String, List> splitLists) async {
//   print("sending to  android customer");
//   // Convert splitLists into a JSON-safe map
//   Map<String, List<Map<String, dynamic>>> jsonSplitLists = {
//     for (var entry in splitLists.entries)
//       entry.key: (entry.value as List<OrderLine>).map((e) => e.toMap()).toList()
//   };
//   await displayPlugin.transferDataToPresentation(jsonEncode({
//     'orderNo': orderNo,
//     'orderLines': jsonSplitLists,
//     'secondScreenImage': getLocalAdministrationByName(posSecondScreenImageKey),
//     'secondScreenUrl':
//         getLocalAdministrationByName(secondScreenDigitalSignageWebsiteKey),
//     'company': defaultCompany,
//   }));
// }

void sendToAndroidSecondScreenUsingLocalIp(Map<String, List> splitLists) async {
  appIp = await getLocalIp();
  final channel = IOWebSocketChannel.connect('ws://$appIp:8080');
  Map<String, List<Map<String, dynamic>>> jsonSplitLists = {
    for (var entry in splitLists.entries)
      entry.key: (entry.value as List<OrderLine>).map((e) => e.toMap()).toList()
  };

  final message = jsonEncode(
    {
      'orderNo': orderNo,
      'orderLines': jsonSplitLists,
      'secondScreenImage':
          getLocalAdministrationByName(posSecondScreenImageKey),
      'secondScreenUrl':
          getLocalAdministrationByName(secondScreenDigitalSignageWebsiteKey),
      'company': defaultCompany,
    },
  );
  channel.sink.add(message);
}

/// cash tray drawer with pos printers.
// 🔌 1. Cash Drawer Connected via Receipt Printer (Most Common)

Future<void> openCashDrawer() async {
  final profile = await CapabilityProfile.load();
  final printer = NetworkPrinter(PaperSize.mm80, profile);

  final PosPrintResult result =
      await printer.connect('192.168.0.123', port: 9100); // Replace IP

  if (result == PosPrintResult.success) {
    printer
        .rawBytes(Uint8List.fromList([27, 112, 0, 25, 250])); // ESC/POS command
    printer.disconnect();
  } else {
    print('Printer connection failed: $result');
  }
}

/// open cash tray drawer bluetoth.
// final printer = BlueThermalPrinter.instance;
//
// Future<void> openCashDrawerBluetooth() async {
//   final List<BluetoothDevice> devices = await printer.getBondedDevices();
//   final device = devices.firstWhere((d) => d.name.contains("YourPrinterName"), orElse: () => null);
//
//   if (device != null) {
//     await printer.connect(device);
//     printer.writeBytes([27, 112, 0, 25, 250]); // ESC/POS
//   } else {
//     print("Bluetooth printer not found");
//   }
// }

/// open cash tray drawer using usb printer

Future<void> openCashDrawerUSB() async {
  // Sends command to COM port (change COM1 to your actual port)
  final result = await Process.run('cmd', ['/C', 'echo open > COM1']);
  print(result.stdout);
}

/// get local app ip

Future<String> getLocalIp() async {
  for (var interface in await NetworkInterface.list()) {
    for (var addr in interface.addresses) {
      if (addr.type == InternetAddressType.IPv4 &&
          !addr.isLoopback &&
          addr.address.startsWith('192.168')) {
        return addr.address;
      }
    }
  }
  return "";
}

Future<Uint8List> imageBytesToPdfBytes(
  Uint8List imageBytes, {
  // PdfPageFormat page = PdfPageFormat.letter, // or PdfPageFormat.a4
  double margin = 24, // pts (~8.5mm)
  pw.BoxFit fit = pw.BoxFit.contain,
}) async {
  final doc = pw.Document();
  final img = pw.MemoryImage(imageBytes);

  doc.addPage(
    pw.Page(
      // pageFormat: page,
      margin: pw.EdgeInsets.all(margin),
      build: (_) => pw.Center(
        child: pw.Image(img, fit: fit),
      ),
    ),
  );
  return doc.save();
}

String? filePath;

/// PDF magic bytes (first 4 of any PDF file).
const _pdfMagic = [0x25, 0x50, 0x44, 0x46]; // "%PDF"

bool _isPdfBytes(Uint8List bytes) {
  if (bytes.length < 4) return false;
  for (var i = 0; i < 4; i++) {
    if (bytes[i] != _pdfMagic[i]) return false;
  }
  return true;
}

/// Extracts base64 string from API print result (raw string or Map with data/report/content).
String? extractBase64FromPrintResult(dynamic result) {
  if (result == null) return null;
  if (result is String && result.trim().isNotEmpty) return result.trim();
  if (result is Map) {
    final data = result['data'] ?? result['report'] ?? result['content'] ?? result['base64'];
    if (data is String && data.trim().isNotEmpty) return data.trim();
    // Some APIs return list of segments
    if (data is List && data.isNotEmpty && data.first is String) return data.first.toString().trim();
  }
  return null;
}

/// Handles both PDF and image (legacy) report from print API.
/// - If API returns base64 PDF: prints via PDF path (no image decode).
/// - If API returns base64 image: uses ESC/POS + PDF fallback as before.
Future<void> printInvoiceReceipt(base64Pdf, context) async {
  final base64Str = extractBase64FromPrintResult(base64Pdf);
  if (base64Str == null || base64Str.isEmpty) return;

  Uint8List bytes;
  try {
    bytes = base64.decode(base64Str);
  } catch (_) {
    return;
  }
  if (bytes.isEmpty) return;

  // API now returns PDF; previously returned image. Detect and route accordingly.
  if (_isPdfBytes(bytes)) {
    await PrinterSmart.autoPrintSmart(
      context: context,
      pdfBytes: bytes,
    );
    return;
  }

  // Legacy: base64 image → ESC/POS + PDF fallback
  try {
    final printData = await convertBase64ToEscPosImage(base64Str);
    final pdf = await imageBytesToPdfBytes(bytes);
    await PrinterSmart.autoPrintSmart(
      context: context,
      escposBytes: printData,
      pdfBytes: pdf,
    );
  } catch (e) {
    // If image decode fails, try printing as PDF anyway (e.g. server sent PDF in unexpected encoding)
    if (_isPdfBytes(bytes)) {
      await PrinterSmart.autoPrintSmart(context: context, pdfBytes: bytes);
    } else {
      rethrow;
    }
  }
}

Future preparePdf(base64Pdf) async {
  final Uint8List bytes = base64.decode(base64Pdf);
  final String dir = (await getTemporaryDirectory()).path;
  final String path = '$dir/temp.pdf';
  final File file = File(path);
  await file.writeAsBytes(bytes);
  return file.readAsBytesSync();
}

Map? getLocalAdministrationByName(String adName) {
  final found = globalAdministrations.firstWhere(
    (e) => e["administrationName"] == adName,
    orElse: () => null,
  );
  if (found != null) return found;

  // The record may be absent because the backend bulk fetch did not return it
  // (a known capping issue) or because it has never been created for this
  // branch. Rather than creating a row during login, fall back to the
  // documented in-memory default so reads resolve to a sane value. Actual
  // creation happens only through explicit setup / admin UI paths.
  final defaultValue = baseAdministrationDefaults[adName];
  if (defaultValue != null) {
    return <String, dynamic>{
      "administrationName": adName,
      "administrationValue": defaultValue,
    };
  }
  return null;
}

/// True when category list UI should appear (location is not hidden).
/// Use [categoryListLocationKey] = NON/NONE to hide the list.
bool isCategoryListLocationActive() {
  final raw = getLocalAdministrationByName(categoryListLocationKey)
      ?["administrationValue"];
  final loc = raw?.toString().trim().toUpperCase() ?? '';
  if (loc.isEmpty || loc == 'NONE' || loc == 'NON') return false;
  return true;
}

void updateLocalAdministration(Map? administration) {
  if (administration != null) {
    normalizeAdministrationMap(administration as Map<String, dynamic>);
    // If this is a new admin (not found by ID), add it to the list
    bool found = false;
    for (var admin in globalAdministrations) {
      if (admin["administrationId"] == administration["administrationId"]) {
        globalAdministrations[globalAdministrations.indexOf(admin)] =
            administration;
        found = true;
        break;
      }
    }
    // If not found, it's a new administration - add it
    if (!found) {
      globalAdministrations.add(administration);
      print(
          "Added new administration to global list: ${administration["administrationName"]}");
    }
    categorizeAdministrations();
  }
}

void categorizeAdministrations() {
  generalAdministrations.clear();
  orderAdministrations.clear();
  paymentAdministrations.clear();
  cashTrayAdministrations.clear();
  entryScreenAdministrations.clear();
  restaurantAdministrations.clear();
  inventoryCountingAdministrations.clear();

  // General
  generalAdministrations
      .add(getLocalAdministrationByName(checkoutAfterSaleKey));
  generalAdministrations
      .add(getLocalAdministrationByName(productInfoIntervalSecondsKey));
  generalAdministrations
      .add(getLocalAdministrationByName(showInventoryBalanceKey));
  generalAdministrations.add(getLocalAdministrationByName(cacheTimerResetKey));
  generalAdministrations
      .add(getLocalAdministrationByName(defaultCustomerAsCompanyKey));
  generalAdministrations
      .add(getLocalAdministrationByName(noRetailCustomerSaleKey));
  generalAdministrations
      .add(getLocalAdministrationByName(localPrinterOrApiPrinterKey));
  generalAdministrations
      .add(getLocalAdministrationByName(posReceiptPrintingKey));
  generalAdministrations
      .add(getLocalAdministrationByName(printReceiptTwiceKey));
  generalAdministrations
      .add(getLocalAdministrationByName(defaultGenericProductBarcodeKey));
  generalAdministrations.add(getLocalAdministrationByName(useResolutionKey));
  generalAdministrations
      .add(getLocalAdministrationByName(businessThankMessageKey));
  generalAdministrations.add(getLocalAdministrationByName(enableAnimationsKey));
  generalAdministrations.add(getLocalAdministrationByName(enableCacheLocalKey));
  generalAdministrations.add(getLocalAdministrationByName(buttonBorderRadiusKey));
  generalAdministrations.add(getLocalAdministrationByName(surfaceBorderRadiusKey));

  // Order
  orderAdministrations
      .add(getLocalAdministrationByName("Show_product_quantity_list"));
  orderAdministrations
      .add(getLocalAdministrationByName("drag_and_drop_product"));
  orderAdministrations.add(
      getLocalAdministrationByName(showProductsAndCategoriesHorizontalKey));
  orderAdministrations.add(getLocalAdministrationByName("order_using_cart"));
  orderAdministrations
      .add(getLocalAdministrationByName("show_numpad_every_where"));
  orderAdministrations
      .add(getLocalAdministrationByName(posProductMenuasGridKey));
  orderAdministrations
      .add(getLocalAdministrationByName("show_modifier_as_grid"));
  orderAdministrations.add(getLocalAdministrationByName("show_matrix_as_grid"));
  orderAdministrations.add(getLocalAdministrationByName(matrixXAtributeKey));
  orderAdministrations.add(getLocalAdministrationByName(useMatrixKey));
  orderAdministrations
      .add(getLocalAdministrationByName(multipleMatrixSaleSelectionKey));
  orderAdministrations
      .add(getLocalAdministrationByName("TipCalculationBeforeTaxes"));
  orderAdministrations
      .add(getLocalAdministrationByName("show_favorite_products_button"));
  orderAdministrations
      .add(getLocalAdministrationByName("enable_barcode_scanning_text_box"));
  orderAdministrations
      .add(getLocalAdministrationByName("show_quote_order_button"));
  orderAdministrations
      .add(getLocalAdministrationByName("show_hold_order_button"));
  orderAdministrations.add(getLocalAdministrationByName("POSUseDoubleMenu"));
  orderAdministrations.add(getLocalAdministrationByName("POSMenuMoveHome"));
  orderAdministrations
      .add(getLocalAdministrationByName("BacktoEntryScreenAfterSale"));
  orderAdministrations
      .add(getLocalAdministrationByName("button_print_pre_receipt"));
  orderAdministrations
      .add(getLocalAdministrationByName("button_split_guest_order"));
  orderAdministrations
      .add(getLocalAdministrationByName("show_add_surcharge_button"));
  orderAdministrations
      .add(getLocalAdministrationByName("customer_name_at_new_order"));
  orderAdministrations.add(getLocalAdministrationByName("show_scale"));
  orderAdministrations.add(getLocalAdministrationByName("show_reprint_button"));
  orderAdministrations.add(getLocalAdministrationByName("show_tax"));
  orderAdministrations
      .add(getLocalAdministrationByName(categoryListLocationKey));
  orderAdministrations.add(getLocalAdministrationByName(popupPromotionsKey));
  orderAdministrations
      .add(getLocalAdministrationByName(posOrderLinePositionKey));
  orderAdministrations
      .add(getLocalAdministrationByName(orderLineForEachProductKey));
  orderAdministrations
      .add(getLocalAdministrationByName(enableCustomerSelectionKey));
  orderAdministrations.add(getLocalAdministrationByName(selectSalesManKey));
  orderAdministrations
      .add(getLocalAdministrationByName(useUserAsSalesManKey));
  orderAdministrations
      .add(getLocalAdministrationByName(selectUserOnSaleKey));
  orderAdministrations
      .add(getLocalAdministrationByName(posWeightValidationKey));
  orderAdministrations
      .add(getLocalAdministrationByName(scaleWeightDeltaErrorRangeAboveKey));
  orderAdministrations
      .add(getLocalAdministrationByName(scaleWeightDeltaErrorRangeBelowKey));
  orderAdministrations
      .add(getLocalAdministrationByName(showModifiersWithPriceKey));
  orderAdministrations
      .add(getLocalAdministrationByName(showCustomerSelectionMethodeKey));
  orderAdministrations.add(getLocalAdministrationByName(posShowSummaryFormKey));
  orderAdministrations
      .add(getLocalAdministrationByName(onlyOrderlineAtOrderScreenKey));
  orderAdministrations.add(getLocalAdministrationByName(enablePriceChangeKey));
  orderAdministrations
      .add(getLocalAdministrationByName(enableOrderDiscountKey));
  orderAdministrations
      .add(getLocalAdministrationByName(enableMultiTabsOrderKey));
  orderAdministrations
      .add(getLocalAdministrationByName(showSecondScreenButtonKey));

  // Restaurant
  restaurantAdministrations
      .add(getLocalAdministrationByName("table_refresh_interval"));
  restaurantAdministrations
      .add(getLocalAdministrationByName("OpenFunctionPositionForm"));
  restaurantAdministrations
      .add(getLocalAdministrationByName("ShowPositionTableasGrid"));
  restaurantAdministrations
      .add(getLocalAdministrationByName("EnterGuestNumber"));
  restaurantAdministrations
      .add(getLocalAdministrationByName("FreeTableOnPayment"));
  restaurantAdministrations
      .add(getLocalAdministrationByName("user_login_in_dine_in"));
  restaurantAdministrations
      .add(getLocalAdministrationByName("ShowSalesWithTips"));
  restaurantAdministrations
      .add(getLocalAdministrationByName("POSPrinttoKitchenAfterBill"));
  restaurantAdministrations
      .add(getLocalAdministrationByName("button_print_to_kitchen"));
    // Expose pre-receipt print toggle in Restaurant Settings tab so admins
    // can control visibility from the UI (display logic elsewhere remains).
    restaurantAdministrations
      .add(getLocalAdministrationByName(buttonPrintPreReceiptKey));
  restaurantAdministrations
      .add(getLocalAdministrationByName(showTablesOnOrderScreenKey));

  // Payment
  paymentAdministrations
      .add(getLocalAdministrationByName("DefaultTipPercentage"));
  paymentAdministrations
      .add(getLocalAdministrationByName("MaxDiscountPercentage"));
  paymentAdministrations
      .add(getLocalAdministrationByName(defaultManualDiscountMethodKey));
  paymentAdministrations
      .add(getLocalAdministrationByName(creditNoteApplicabilityKey));
  paymentAdministrations
      .add(getLocalAdministrationByName("button_fast_payment_cash"));
  paymentAdministrations
      .add(getLocalAdministrationByName("button_fast_payment_credit_card"));
  paymentAdministrations
      .add(getLocalAdministrationByName("button_fast_payment_on_account"));
  paymentAdministrations
      .add(getLocalAdministrationByName("request_signature_after_payment"));

  // Cash Tray
  cashTrayAdministrations.add(getLocalAdministrationByName("OpenCashTray"));
  cashTrayAdministrations
      .add(getLocalAdministrationByName("AllowDayNoCloseStarting"));
  cashTrayAdministrations
      .add(getLocalAdministrationByName("StartingDayAmountfromPreviousDay"));
  cashTrayAdministrations
      .add(getLocalAdministrationByName("MoneyCountingEndDay"));
  cashTrayAdministrations
      .add(getLocalAdministrationByName("PaymentsCountingEndDay"));
  cashTrayAdministrations
      .add(getLocalAdministrationByName("set_starting_day_amount"));
  cashTrayAdministrations
      .add(getLocalAdministrationByName("enable_blind_cashtray"));
  cashTrayAdministrations
      .add(getLocalAdministrationByName("StartingDayAmount"));

  // Entry Screen
  entryScreenAdministrations
      .add(getLocalAdministrationByName("show_new_order_button"));
  entryScreenAdministrations
      .add(getLocalAdministrationByName("show_orders_button"));
  entryScreenAdministrations
      .add(getLocalAdministrationByName("show_current_orders_button"));
  entryScreenAdministrations
      .add(getLocalAdministrationByName("show_delivery_button"));
  entryScreenAdministrations
      .add(getLocalAdministrationByName("show_pick_up_button"));
  entryScreenAdministrations
      .add(getLocalAdministrationByName("show_dine_in_button"));
  entryScreenAdministrations
      .add(getLocalAdministrationByName("show_menu_button"));
  entryScreenAdministrations
      .add(getLocalAdministrationByName("show_time_clock_button"));
  entryScreenAdministrations
      .add(getLocalAdministrationByName("show_management_button"));
  entryScreenAdministrations
      .add(getLocalAdministrationByName("show_customers_button"));
  entryScreenAdministrations
      .add(getLocalAdministrationByName("show_cash_tray_button"));
  entryScreenAdministrations
      .add(getLocalAdministrationByName("show_inventory_changes_button"));
  entryScreenAdministrations
      .add(getLocalAdministrationByName("show_leads_button"));
  entryScreenAdministrations
      .add(getLocalAdministrationByName("show_tasks_button"));
  entryScreenAdministrations
      .add(getLocalAdministrationByName("show_reminders_button"));
  entryScreenAdministrations
      .add(getLocalAdministrationByName("show_refund_button"));

  // Inventory counting
  inventoryCountingAdministrations.add(getLocalAdministrationByName(defaultMeasureKey));
  inventoryCountingAdministrations.add(getLocalAdministrationByName(matrixXAtributeKey));
  inventoryCountingAdministrations.add(getLocalAdministrationByName(receptionWithCostKey));
  inventoryCountingAdministrations.add(getLocalAdministrationByName(showInventoryBalanceKey));
  inventoryCountingAdministrations.add(getLocalAdministrationByName(inventoryCountingEnableReasonKey));
  inventoryCountingAdministrations.add(getLocalAdministrationByName(inventoryCountingEnableSerialNumberKey));
  inventoryCountingAdministrations.add(getLocalAdministrationByName(inventoryCountingEnableLotNumberKey));
  inventoryCountingAdministrations.add(getLocalAdministrationByName(quantityChangePermissionKey));
  inventoryCountingAdministrations.add(getLocalAdministrationByName(showAddReceptionButtonKey));
  inventoryCountingAdministrations.add(getLocalAdministrationByName(showAddInventoryCountingButtonKey));
  inventoryCountingAdministrations.add(getLocalAdministrationByName(filterInventoryCountingByEmployeeKey));
  inventoryCountingAdministrations.add(getLocalAdministrationByName(showInventoryCountingItemImageKey));
  inventoryCountingAdministrations.add(getLocalAdministrationByName(enableDefaultBulkKey));
  inventoryCountingAdministrations.add(getLocalAdministrationByName(enableMobileScannerKey));
  inventoryCountingAdministrations.add(getLocalAdministrationByName(enablePriceChangeKey));
  inventoryCountingAdministrations.add(getLocalAdministrationByName(showButtonMoveToWarehouseKey));
  inventoryCountingAdministrations.add(getLocalAdministrationByName(enableBarcodeEnterKeyKey));
  inventoryCountingAdministrations.add(getLocalAdministrationByName(enableShowAllButtonKey));
  inventoryCountingAdministrations.add(getLocalAdministrationByName(showCountingEditButtonKey));
  inventoryCountingAdministrations.add(getLocalAdministrationByName(showReceptionEditButtonKey));
  inventoryCountingAdministrations.add(getLocalAdministrationByName(showCountingViewButtonKey));
  inventoryCountingAdministrations.add(getLocalAdministrationByName(showReceptionViewButtonKey));
  inventoryCountingAdministrations.add(getLocalAdministrationByName(updateCostAfterTaxKey));
  inventoryCountingAdministrations.add(getLocalAdministrationByName(showPriceWithTaxKey));
  inventoryCountingAdministrations.add(getLocalAdministrationByName(showChooseProductButtonKey));
  inventoryCountingAdministrations.add(getLocalAdministrationByName(requestInventoryMovementKey));

  // Defensive: a setting must never appear twice within the same tab, even if
  // the backend returns duplicate administration records. Keep the first
  // occurrence of each administrationName per list.
  void dedupByName(List list) {
    final seen = <String>{};
    list.retainWhere((element) {
      if (element == null) return true;
      final name = element["administrationName"]?.toString() ?? "";
      if (name.isEmpty) return true;
      return seen.add(name);
    });
  }

  dedupByName(generalAdministrations);
  dedupByName(orderAdministrations);
  dedupByName(paymentAdministrations);
  dedupByName(cashTrayAdministrations);
  dedupByName(entryScreenAdministrations);
  dedupByName(restaurantAdministrations);
  dedupByName(inventoryCountingAdministrations);
}

String getLocaleString(String text, context) {
  return Locales.string(context, text);
}

/// Apply language based on user's languageId or DefaultLanguage administration
/// Returns true if language was changed, false otherwise
Future<bool> applyUserLanguage(BuildContext context, User? user) async {
  try {
    String? languageCode;

    // If the user has explicitly picked a language in Settings, that local
    // choice wins and must not be overwritten by the backend value on launch.
    final manualCode = await HiveService().getManualLanguageCode();
    if (manualCode.isNotEmpty) {
      if (context.mounted) {
        await Locales.change(context, manualCode);
      }
      return true;
    }

    // First, try to use user's languageId if it exists and is valid
    if (user?.languageId != null &&
        user!.languageId!.isNotEmpty &&
        user.languageId != nullId) {
      // Search for the language in the languages list
      final userLanguage = languages.firstWhere(
        (lang) => lang.languageId == user.languageId,
        orElse: () => Language(),
      );

      if (userLanguage.languageId != null &&
          userLanguage.languageCode != null) {
        languageCode = userLanguage.languageCode;
      }
    }

    // If user language is not found or doesn't exist, use DefaultLanguage administration
    if (languageCode == null) {
      final defaultLanguageAdmin =
          getLocalAdministrationByName(defaultLanguageKey);
      if (defaultLanguageAdmin != null &&
          defaultLanguageAdmin["administrationValue"] != null &&
          defaultLanguageAdmin["administrationValue"].toString().isNotEmpty &&
          defaultLanguageAdmin["administrationValue"] != nullId) {
        final defaultLanguageId =
            defaultLanguageAdmin["administrationValue"].toString();

        // Search for the default language in the languages list
        final defaultLanguage = languages.firstWhere(
          (lang) => lang.languageId == defaultLanguageId,
          orElse: () => Language(),
        );

        if (defaultLanguage.languageId != null &&
            defaultLanguage.languageCode != null) {
          languageCode = defaultLanguage.languageCode;
        }
      }
    }

    // Apply the language if we found one
    if (languageCode != null && languageCode.isNotEmpty) {
      await Locales.change(context, languageCode);
      return true;
    }

    return false;
  } catch (e) {
    debugPrint('Error applying user language: $e');
    return false;
  }
}
