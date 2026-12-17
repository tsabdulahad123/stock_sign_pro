import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/audit_item.dart';
import '../models/user_profile.dart';

/// Persists the authenticated user profile/session and offline audit scans
/// locally on the device using SharedPreferences.
class LocalStorageService {
  static const String _userProfileKey = 'user_profile';
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _autoSyncKey = 'auto_sync';
  static const String _itemsKeyPrefix = 'audit_items_';

  late final SharedPreferences _prefs;

  Future<LocalStorageService> init() async {
    _prefs = await SharedPreferences.getInstance();
    return this;
  }

  // ---------- User Session & Profile Persistence ----------

  Future<void> saveUserProfile(UserProfile profile) async {
    await _prefs.setString(_userProfileKey, jsonEncode(profile.toJson()));
    await _prefs.setBool(_isLoggedInKey, true);
  }

  UserProfile? getUserProfile() {
    final isLoggedIn = _prefs.getBool(_isLoggedInKey) ?? false;
    final raw = _prefs.getString(_userProfileKey);
    if (!isLoggedIn || raw == null || raw.isEmpty) return null;
    try {
      return UserProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> clearSession() async {
    await _prefs.remove(_userProfileKey);
    await _prefs.remove(_isLoggedInKey);
    // Clean up legacy demo keys if present from older app builds
    await _prefs.remove('employeeId');
    await _prefs.remove('serverUrl');
    await _prefs.remove('demoMode');
  }

  // ---------- Audit Items Persistence (Offline-First) ----------

  String _itemsKey(String uid) => '$_itemsKeyPrefix$uid';

  List<AuditItem> loadAuditItems(String uid) {
    if (uid.isEmpty) return [];
    final raw = _prefs.getString(_itemsKey(uid));
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => AuditItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveAuditItems(String uid, List<AuditItem> items) async {
    if (uid.isEmpty) return;
    await _prefs.setString(
      _itemsKey(uid),
      jsonEncode(items.map((e) => e.toJson()).toList()),
    );
  }

  // ---------- Preferences ----------

  bool getAutoSync() => _prefs.getBool(_autoSyncKey) ?? false;

  Future<void> setAutoSync(bool value) async {
    await _prefs.setBool(_autoSyncKey, value);
  }
}
