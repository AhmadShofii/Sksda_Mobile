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

  static const String _keySessionOrigin = 'auth_session_origin_v1';
  static SharedPreferences? _prefs;
  static UserModel? _currentUser;
  static String? _token;
  static int _generation = 0;
  static int get generation => _generation;
  static Future<void> _tail = Future<void>.value();
  static bool _storageFailed = false;

  static Future<void> _serialize(Future<void> Function() action) {
    final result = _tail.then((_) => action());
    _tail = result.then<void>((_) {}, onError: (Object error, StackTrace stack) {});
    return result;
  }

  static final ValueNotifier<bool> authStateListenable = ValueNotifier<bool>(
    false,
  );

  static Future<void> init() => _serialize(_init);

  static Future<void> _init() async {
    _resetMemory();
    try {
      if (_storageFailed) throw StateError('Penyimpanan sesi tidak tersedia.');
      final prefs = await SharedPreferences.getInstance();
      _prefs = prefs;
      final customUrl = prefs.getString(_keyCustomBaseUrl);
      if (prefs.getString(_keySessionOrigin) != ApiConfig.baseUrl ||
          customUrl != null) {
        await _clearSession();
        await _require(prefs.remove(_keyCustomBaseUrl));
        return;
      }
      final token = prefs.getString(_keyToken);
      final userId = prefs.getInt(_keyUserId);
      final role = prefs.getString(_keyUserRole);
      if (token != null && token.isNotEmpty && userId != null && role == 'staf') {
        final user = UserModel(
          id: userId,
          name: prefs.getString(_keyUserName) ?? '',
          username: prefs.getString(_keyUserUsername) ?? '',
          email: prefs.getString(_keyUserEmail),
          role: 'staf',
          jabatan: prefs.getString(_keyUserJabatan) ?? 'Staf',
          resortId: prefs.getInt(_keyUserResortId),
          noWhatsapp: prefs.getString(_keyUserWhatsapp),
        );
        _token = token;
        _currentUser = user;
        authStateListenable.value = true;
      }
    } catch (_) {
      _storageFailed = true;
      _resetMemory();
      rethrow;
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
  }) => _serialize(() => _saveSession(token: token, expiresAt: expiresAt, user: user));

  static Future<void> _saveSession({
    required String token, required String expiresAt, required UserModel user,
  }) async {
    if (_storageFailed) throw StateError('Penyimpanan sesi tidak tersedia.');
    if (token.isEmpty) throw ArgumentError('Token kosong.');
    // STAFF-ONLY ENFORCEMENT
    if (user.role != 'staf') {
      throw Exception('Akses ditolak: Aplikasi khusus untuk peran staf.');
    }

    final prefs = _prefs ?? await SharedPreferences.getInstance();
    _resetMemory();
    try {
      // Commit the origin only after all session fields are persisted.
      await _require(prefs.remove(_keySessionOrigin));
      await _require(prefs.remove(_keyCustomBaseUrl));
      await _require(prefs.setString(_keyToken, token));
      await _require(prefs.setString(_keyTokenExpiry, expiresAt));
      await _require(prefs.setInt(_keyUserId, user.id));
      await _require(prefs.setString(_keyUserName, user.name));
      await _require(prefs.setString(_keyUserUsername, user.username));
      await _require(prefs.setString(_keyUserRole, user.role));
      await _require(prefs.setString(_keyUserJabatan, user.jabatan));
      await _require(user.email == null ? prefs.remove(_keyUserEmail)
          : prefs.setString(_keyUserEmail, user.email!));
      await _require(user.resortId == null ? prefs.remove(_keyUserResortId)
          : prefs.setInt(_keyUserResortId, user.resortId!));
      await _require(user.noWhatsapp == null ? prefs.remove(_keyUserWhatsapp)
          : prefs.setString(_keyUserWhatsapp, user.noWhatsapp!));
      await _require(prefs.setString(_keySessionOrigin, ApiConfig.baseUrl));
    } catch (_) {
      await _clearSession();
      rethrow;
    }
    _token = token;
    _currentUser = user;
    authStateListenable.value = true;
  }

  static Future<void> _require(Future<bool> operation) async {
    if (!await operation) {
      throw StateError('Penyimpanan sesi gagal.');
    }
  }

  static void _resetMemory() {
    _generation++;
    _token = null;
    _currentUser = null;
    authStateListenable.value = false;
  }

  // Update metadata without replacing the token or session generation.
  static Future<void> updateUserIfCurrent(int generation, UserModel user) =>
      _serialize(() async {
    if (_generation != generation || !isLoggedIn) return;
    if (user.id != _currentUser!.id || user.role != 'staf') {
      throw StateError('Identitas sesi tidak cocok.');
    }
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    try {
      await _require(prefs.remove(_keySessionOrigin));
      await _require(prefs.setString(_keyUserName, user.name));
      await _require(prefs.setString(_keyUserUsername, user.username));
      await _require(prefs.setString(_keyUserJabatan, user.jabatan));
      await _require(user.email == null ? prefs.remove(_keyUserEmail)
          : prefs.setString(_keyUserEmail, user.email!));
      await _require(user.resortId == null ? prefs.remove(_keyUserResortId)
          : prefs.setInt(_keyUserResortId, user.resortId!));
      await _require(user.noWhatsapp == null ? prefs.remove(_keyUserWhatsapp)
          : prefs.setString(_keyUserWhatsapp, user.noWhatsapp!));
      await _require(prefs.setString(_keySessionOrigin, ApiConfig.baseUrl));
      _currentUser = user;
    } catch (_) {
      await _clearSession();
      rethrow;
    }
  });

  static Future<void> clearSession() => _serialize(_clearSession);

  static Future<void> clearSessionIfCurrent(int generation) => _serialize(() async {
    if (_generation == generation && _token != null) await _clearSession();
  });

  static Future<void> _clearSession() async {
    _resetMemory();
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    var failed = false;
    for (final key in [
      _keySessionOrigin, _keyToken, _keyTokenExpiry, _keyUserId,
      _keyUserName, _keyUserUsername, _keyUserEmail, _keyUserRole,
      _keyUserJabatan, _keyUserResortId, _keyUserWhatsapp,
    ]) {
      try {
        await _require(prefs.remove(key));
      } catch (_) {
        failed = true;
      }
    }
    if (failed) {
      _storageFailed = true;
      throw StateError('Pembersihan sesi gagal.');
    }
  }

  static Future<void> saveCustomBaseUrl(String url) => _serialize(() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    ApiConfig.setBaseUrl(url);
    await _require(prefs.remove(_keyCustomBaseUrl));
  });

  static String getCustomBaseUrl() {
    return _prefs?.getString(_keyCustomBaseUrl) ?? '';
  }
}
