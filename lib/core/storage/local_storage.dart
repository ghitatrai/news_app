import 'package:shared_preferences/shared_preferences.dart';

/// A clean wrapper around SharedPreferences.
/// All features use this instead of calling SharedPreferences directly.
/// This makes testing easy — just mock LocalStorage.
class LocalStorage {
  final SharedPreferences _prefs;

  LocalStorage({required SharedPreferences prefs}) : _prefs = prefs;

  // ─── String ──────────────────────────────────────────────────────────────
  Future<bool> setString(String key, String value) =>
      _prefs.setString(key, value);

  String? getString(String key) => _prefs.getString(key);

  // ─── Bool ─────────────────────────────────────────────────────────────────
  Future<bool> setBool(String key, {required bool value}) =>
      _prefs.setBool(key, value);

  bool getBool(String key, {bool defaultValue = false}) =>
      _prefs.getBool(key) ?? defaultValue;

  // ─── Int ──────────────────────────────────────────────────────────────────
  Future<bool> setInt(String key, int value) =>
      _prefs.setInt(key, value);

  int getInt(String key, {int defaultValue = 0}) =>
      _prefs.getInt(key) ?? defaultValue;

  // ─── String List ──────────────────────────────────────────────────────────
  Future<bool> setStringList(String key, List<String> value) =>
      _prefs.setStringList(key, value);

  List<String> getStringList(String key) =>
      _prefs.getStringList(key) ?? [];

  // ─── Remove / Clear ───────────────────────────────────────────────────────
  Future<bool> remove(String key) => _prefs.remove(key);

  Future<bool> clear() => _prefs.clear();

  // ─── Exists ───────────────────────────────────────────────────────────────
  bool containsKey(String key) => _prefs.containsKey(key);
}