import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/auth/models/user_model.dart';
import '../config/api_config.dart';

class AuthStorage {
  AuthStorage._();

  static const String _keyToken = 'auth_token';
  static const String _keyTokenExpiry = 'auth_token_expiry';
  static const String _keyUserId = 'auth_user_id';
  static const String _keyUserName = 'auth_user_name';
  static const String _keyUserUsername = 'auth_user_username';
  static const String _keyUserEmail = 'auth_user_email';
  static const String _keyUserRole = 'auth_user_role';
  static const String _keyUserJabatan = 'auth_user_jabatan';
  static const String _keyUserResortId = 'auth_user_resort_id';
  static const String _keyUserWhatsapp = 'auth_user_whatsapp';
  static const String _keyCustomBaseUrl = 'custom_base_url';

  static SharedPreferences? _prefs;
  static UserModel? _currentUser;
  static String? _token;

  static final ValueNotifier<bool> authStateListenable = ValueNotifier<bool>(
    false,
  );

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    final customUrl = _prefs?.getString(_keyCustomBaseUrl);
    if (customUrl != null && customUrl.isNotEmpty) {
      ApiConfig.setBaseUrl(customUrl);
    }
    _token = _prefs?.getString(_keyToken);
    final userId = _prefs?.getInt(_keyUserId);
    final role = _prefs?.getString(_keyUserRole);

    if (_token != null &&
        _token!.isNotEmpty &&
        userId != null &&
        role == 'staf') {
      _currentUser = UserModel(
        id: userId,
        name: _prefs?.getString(_keyUserName) ?? '',
        username: _prefs?.getString(_keyUserUsername) ?? '',
        email: _prefs?.getString(_keyUserEmail),
        role: role ?? 'staf',
        jabatan: _prefs?.getString(_keyUserJabatan) ?? 'Staf',
        resortId: _prefs?.getInt(_keyUserResortId),
        noWhatsapp: _prefs?.getString(_keyUserWhatsapp),
      );
      authStateListenable.value = true;
    } else {
      authStateListenable.value = false;
    }
  }

  static bool get isLoggedIn =>
      _token != null &&
      _token!.isNotEmpty &&
      _currentUser != null &&
      _currentUser!.role == 'staf';

  static String? get token => _token;

  static UserModel? get currentUser => _currentUser;

  static Future<void> saveSession({
    required String token,
    required String expiresAt,
    required UserModel user,
  }) async {
    // STAFF-ONLY ENFORCEMENT
    if (user.role != 'staf') {
      throw Exception('Akses ditolak: Aplikasi khusus untuk peran staf.');
    }

    _token = token;
    _currentUser = user;

    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.setString(_keyToken, token);
    await prefs.setString(_keyTokenExpiry, expiresAt);
    await prefs.setInt(_keyUserId, user.id);
    await prefs.setString(_keyUserName, user.name);
    await prefs.setString(_keyUserUsername, user.username);
    if (user.email != null) {
      await prefs.setString(_keyUserEmail, user.email!);
    }
    await prefs.setString(_keyUserRole, user.role);
    await prefs.setString(_keyUserJabatan, user.jabatan);
    if (user.resortId != null) {
      await prefs.setInt(_keyUserResortId, user.resortId!);
    }
    if (user.noWhatsapp != null) {
      await prefs.setString(_keyUserWhatsapp, user.noWhatsapp!);
    }

    authStateListenable.value = true;
  }

  static Future<void> clearSession() async {
    _token = null;
    _currentUser = null;

    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.remove(_keyToken);
    await prefs.remove(_keyTokenExpiry);
    await prefs.remove(_keyUserId);
    await prefs.remove(_keyUserName);
    await prefs.remove(_keyUserUsername);
    await prefs.remove(_keyUserEmail);
    await prefs.remove(_keyUserRole);
    await prefs.remove(_keyUserJabatan);
    await prefs.remove(_keyUserResortId);
    await prefs.remove(_keyUserWhatsapp);

    authStateListenable.value = false;
  }

  static Future<void> saveCustomBaseUrl(String url) async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.setString(_keyCustomBaseUrl, url);
    ApiConfig.setBaseUrl(url);
  }

  static String getCustomBaseUrl() {
    return _prefs?.getString(_keyCustomBaseUrl) ?? '';
  }
}
