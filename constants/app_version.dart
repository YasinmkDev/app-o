import 'dart:ui';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

/// App version constants
/// Update these values when releasing a new version
class AppVersion {
  // Version format: major.minor.patch+buildNumber
  // Example: 1.2.9+1 means version 1.2.9 with build number 1
  static const String version = "1.3.3";
  static const String buildNumber = "1";

  static DateTime? _cachedBuildDate;

  /// Full version string: "1.2.9 (1)"
  static String get fullVersion => '$version ($buildNumber)';

  /// Version with build: "1.2.9+1"
  static String get versionWithBuild => '$version+$buildNumber';

  /// App name
  static const String appName = "SELECT POS";

  /// First install / build date stored in Hive (`app_info` box).
  static Future<DateTime> loadBuildDate() async {
    if (_cachedBuildDate != null) return _cachedBuildDate!;
    try {
      final box = await Hive.openBox('app_info');
      final stored = box.get('build_date');
      if (stored != null) {
        _cachedBuildDate = DateTime.parse(stored.toString());
      } else {
        _cachedBuildDate = DateTime.now();
        await box.put('build_date', _cachedBuildDate!.toIso8601String());
      }
    } catch (_) {
      _cachedBuildDate = DateTime.now();
    }
    return _cachedBuildDate!;
  }

  /// Locale-aware date for the About / Settings cards.
  static String formatBuildDate(DateTime date) {
    final locale = PlatformDispatcher.instance.locale.toString();
    return DateFormat.yMMMd(locale).format(date);
  }
}
