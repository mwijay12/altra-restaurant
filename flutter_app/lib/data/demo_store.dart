import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Local presentation-state persistence for the non-production demo.
/// This is deliberately not used for auth, roles, secrets, or authorization.
class DemoStore {
  static const _orderStatusesKey = 'altra.demo.order-statuses.v1';
  static const _dishesKey = 'altra.demo.menu-dishes.v1';

  static Future<Map<String, String>> loadOrderStatuses() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_orderStatusesKey);
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map((key, value) => MapEntry(key, value.toString()));
    } on FormatException {
      return {};
    } on TypeError {
      return {};
    }
  }

  static Future<void> saveOrderStatuses(Map<String, String> statuses) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_orderStatusesKey, jsonEncode(statuses));
  }

  static Future<bool> hasSavedDishes() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.containsKey(_dishesKey);
  }

  static Future<List<Map<String, String>>> loadDishes() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_dishesKey);
    if (raw == null) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded.whereType<Map<String, dynamic>>().map((dish) => dish.map((key, value) => MapEntry(key, value.toString()))).toList();
    } on FormatException {
      return [];
    } on TypeError {
      return [];
    }
  }

  static Future<void> saveDishes(List<Map<String, String>> dishes) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_dishesKey, jsonEncode(dishes));
  }

  static Future<bool> loadSetting(String key, {required bool fallback}) async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool('altra.demo.setting.$key') ?? fallback;
  }

  static Future<void> saveSetting(String key, bool value) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool('altra.demo.setting.$key', value);
  }
}
