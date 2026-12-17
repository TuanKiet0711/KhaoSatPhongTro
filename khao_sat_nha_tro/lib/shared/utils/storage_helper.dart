import 'package:shared_preferences/shared_preferences.dart';
import 'package:khao_sat_nha_tro/shared/constants/storage_constants.dart';

class StorageHelper {
  StorageHelper._();

  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
    // Ensure stable local deviceId for device lock (checkidmay)
    if ((_prefs?.getString(StorageConstants.deviceId) ?? '').isEmpty) {
      final generated = 'mobile-${DateTime.now().millisecondsSinceEpoch}';
      await _prefs?.setString(StorageConstants.deviceId, generated);
    }
  }

  static String get token => _prefs?.getString(StorageConstants.token) ?? '';
  static Future<void> setToken(String value) async =>
      await _prefs?.setString(StorageConstants.token, value);

  static String get maCtv => _prefs?.getString(StorageConstants.maCtv) ?? '';
  static Future<void> setMaCtv(String value) async =>
      await _prefs?.setString(StorageConstants.maCtv, value);

  static String get hoTen => _prefs?.getString(StorageConstants.hoTen) ?? '';
  static Future<void> setHoTen(String value) async =>
      await _prefs?.setString(StorageConstants.hoTen, value);

  static String get soDienThoai =>
      _prefs?.getString(StorageConstants.soDienThoai) ?? '';
  static Future<void> setSoDienThoai(String value) async =>
      await _prefs?.setString(StorageConstants.soDienThoai, value);

  static String get deviceId =>
      _prefs?.getString(StorageConstants.deviceId) ?? 'mobile-default-001';

  static bool get isDbInitialized =>
      _prefs?.getBool(StorageConstants.isDbInitialized) ?? false;
  static Future<void> setDbInitialized(bool value) async =>
      await _prefs?.setBool(StorageConstants.isDbInitialized, value);

  static bool get isOfflineDemo =>
      _prefs?.getBool(StorageConstants.isOfflineDemo) ?? false;
  static Future<void> setOfflineDemo(bool value) async =>
      await _prefs?.setBool(StorageConstants.isOfflineDemo, value);

  static String get customBaseUrl =>
      _prefs?.getString(StorageConstants.customBaseUrl) ?? '';
  static Future<void> setCustomBaseUrl(String value) async =>
      await _prefs?.setString(StorageConstants.customBaseUrl, value);

  static bool get isLoggedIn => token.isNotEmpty && maCtv.isNotEmpty;

  /// Xóa phiên đăng nhập nhưng giữ nguyên dữ liệu DB cục bộ (Offline-First)
  static Future<void> clearSession() async {
    await _prefs?.remove(StorageConstants.token);
    await _prefs?.remove(StorageConstants.maCtv);
    await _prefs?.remove(StorageConstants.hoTen);
    await _prefs?.remove(StorageConstants.soDienThoai);
    await _prefs?.remove(StorageConstants.isOfflineDemo);
  }

  /// Xóa toàn bộ SharedPreferences
  static Future<void> clear() async {
    await _prefs?.clear();
  }
}
