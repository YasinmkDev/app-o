
import 'package:shared_preferences/shared_preferences.dart';

class MyStorageManager {
  static void saveData(String key, dynamic value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value is int) {
      prefs.setInt(key, value);
    } else if (value is String) {
      prefs.setString(key, value);
    } else if (value is bool) {
      prefs.setBool(key, value);
    } else {
      print("Invalid Type");
    }
  }

  static Future<dynamic> readData(String key) async {
    final prefs = await SharedPreferences.getInstance();
    dynamic obj = prefs.get(key);
    return obj;
  }

  static Future<bool> deleteData(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.remove(key);
  }

  static Future<void> setStartDate(DateTime date) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('startDate', date.toIso8601String());
  }

  static Future<DateTime?> getStartDate() async {
    final prefs = await SharedPreferences.getInstance();
    final startDateStr = prefs.getString('startDate');
    if (startDateStr != null) {
      return DateTime.parse(startDateStr);
    }
    return null;
  }

  static Future<bool> isExpired(DateTime currentTime) async {
    final startDate = await getStartDate();
    if (startDate == null) {
      await setStartDate(currentTime);
      return false; // Not expired, first launch
    }
    final expiryDate = startDate.add(Duration(days: 30));
    return currentTime.isAfter(expiryDate);
  }
}