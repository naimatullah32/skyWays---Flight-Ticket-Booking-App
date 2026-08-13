import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../Config/AppConstants/app_constants.dart';
import '../../Data/Exceptions/app_exceptions.dart';

class StorageService {
  final SharedPreferences _prefs;
  final FlutterSecureStorage _secure;

  StorageService({
    required SharedPreferences prefs,
    FlutterSecureStorage? secure,
  })  : _prefs = prefs,
        _secure = secure ?? const FlutterSecureStorage();

  // ---------------- TOKEN (secure) ----------------

  Future<void> saveToken(String token) async {
    try {
      await _secure.write(key: AppConstants.keyToken, value: token);
    } catch (_) {
      throw CacheException('Unable to save session');
    }
  }

  Future<String?> getToken() async {
    try {
      return await _secure.read(key: AppConstants.keyToken);
    } catch (_) {
      return null;
    }
  }

  Future<void> deleteToken() async {
    await _secure.delete(key: AppConstants.keyToken);
  }

  Future<bool> get isLoggedIn async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  // ---------------- USER (prefs) ----------------

  Future<void> saveUser(Map<String, dynamic> user) async {
    await _prefs.setString(AppConstants.keyUser, jsonEncode(user));
  }

  Map<String, dynamic>? getUser() {
    final raw = _prefs.getString(AppConstants.keyUser);
    if (raw == null) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  Future<void> deleteUser() async {
    await _prefs.remove(AppConstants.keyUser);
  }

  // ---------------- ONBOARDING ----------------

  Future<void> setOnboardingDone() async {
    await _prefs.setBool(AppConstants.keyOnboarding, true);
  }

  bool get isOnboardingDone =>
      _prefs.getBool(AppConstants.keyOnboarding) ?? false;

  // ---------------- THEME ----------------
  // 0 = system, 1 = light, 2 = dark

  Future<void> saveThemeMode(int index) async {
    await _prefs.setInt(AppConstants.keyThemeMode, index);
  }

  int get themeModeIndex => _prefs.getInt(AppConstants.keyThemeMode) ?? 0;

  // ---------------- CLEAR ALL ----------------

  Future<void> clearSession() async {
    await deleteToken();
    await deleteUser();
    // onboarding aur theme jaan bujh kar rakhe hain
  }

  // ---------------- RECENT SEARCHES ----------------

  Future<void> saveRecentSearches(List<String> encoded) async {
    await _prefs.setStringList(AppConstants.keyRecentSearches, encoded);
  }

  List<String> getRecentSearches() =>
      _prefs.getStringList(AppConstants.keyRecentSearches) ?? [];

  Future<void> clearRecentSearches() async {
    await _prefs.remove(AppConstants.keyRecentSearches);
  }

  // ---------------- SAVED PASSENGER ----------------

  Future<void> savePassengerData(Map<String, dynamic> data) async {
    await _prefs.setString(AppConstants.keySavedPassenger, jsonEncode(data));
  }

  Map<String, dynamic>? getPassengerData() {
    final raw = _prefs.getString(AppConstants.keySavedPassenger);
    if (raw == null) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }
}