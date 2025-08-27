import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  final SharedPreferences _sharedPreferences;

  StorageService(this._sharedPreferences);

  // Auth
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'current_user';

  Future<void> setToken(String token) async {
    await _sharedPreferences.setString(_tokenKey, token);
  }

  String? getToken() {
    return _sharedPreferences.getString(_tokenKey);
  }

  Future<void> clearToken() async {
    await _sharedPreferences.remove(_tokenKey);
  }

  Future<void> setUser(Map<String, dynamic> user) async {
    await _sharedPreferences.setString(_userKey, jsonEncode(user));
  }

  Map<String, dynamic>? getUser() {
    final userString = _sharedPreferences.getString(_userKey);
    if (userString != null) {
      return jsonDecode(userString) as Map<String, dynamic>;
    }
    return null;
  }

  Future<void> clearUser() async {
    await _sharedPreferences.remove(_userKey);
  }

  Future<void> clearAll() async {
    await _sharedPreferences.clear();
  }

  // Settings
  static const String _soundEnabledKey = 'sound_enabled';
  static const String _vibrationEnabledKey = 'vibration_enabled';
  static const String _autoSyncEnabledKey = 'auto_sync_enabled';

  Future<void> setSoundEnabled(bool enabled) async {
    await _sharedPreferences.setBool(_soundEnabledKey, enabled);
  }

  bool getSoundEnabled() {
    return _sharedPreferences.getBool(_soundEnabledKey) ?? true;
  }

  Future<void> setVibrationEnabled(bool enabled) async {
    await _sharedPreferences.setBool(_vibrationEnabledKey, enabled);
  }

  bool getVibrationEnabled() {
    return _sharedPreferences.getBool(_vibrationEnabledKey) ?? true;
  }

  Future<void> setAutoSyncEnabled(bool enabled) async {
    await _sharedPreferences.setBool(_autoSyncEnabledKey, enabled);
  }

  bool getAutoSyncEnabled() {
    return _sharedPreferences.getBool(_autoSyncEnabledKey) ?? true;
  }
}
