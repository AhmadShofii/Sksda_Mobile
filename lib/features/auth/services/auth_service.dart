import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exceptions.dart';
import '../../../core/storage/auth_storage.dart';
import '../models/user_model.dart';

class ResortOption {
  final int id;
  final String namaResort;
  final String? kodeResort;

  const ResortOption({
    required this.id,
    required this.namaResort,
    this.kodeResort,
  });

  factory ResortOption.fromJson(Map<String, dynamic> json) {
    return ResortOption(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      namaResort: (json['nama_resort'] ?? json['nama'] ?? '').toString(),
      kodeResort: json['kode_resort']?.toString(),
    );
  }
}

class AuthService {
  AuthService._();

  static Future<UserModel> login({
    required String username,
    required String password,
  }) async {
    final body = {'username': username.trim(), 'password': password};

    final response = await ApiClient.post(ApiConfig.login, body: body);

    if (response is Map &&
        response['status'] == true &&
        response['data'] != null) {
      final data = response['data'] as Map<String, dynamic>;
      final token = data['token']?.toString() ?? '';
      final expiresAt = data['expires_at']?.toString() ?? '';
      final userData = data['user'] as Map<String, dynamic>;
      final user = UserModel.fromJson(userData);

      // ENFORCE STAFF ONLY
      if (user.role != 'staf') {
        // Immediately revoke on backend if desired or clear
        throw ForbiddenException(
          'Akses Ditolak: Aplikasi mobile ini khusus diperuntukkan bagi Pegawai (Staf). '
          'Akun Anda memiliki peran "${user.role}".',
        );
      }

      await AuthStorage.saveSession(
        token: token,
        expiresAt: expiresAt,
        user: user,
      );

      return user;
    }

    throw ApiException(
      response is Map && response['message'] != null
          ? response['message'].toString()
          : 'Login gagal. Periksa kembali username dan password Anda.',
    );
  }

  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String username,
    required String password,
    required int resortId,
  }) async {
    final body = {
      'name': name.trim(),
      'email': email.trim().toLowerCase(),
      'username': username.trim().toLowerCase(),
      'password': password,
      'resort_id': resortId,
    };

    final response = await ApiClient.post(ApiConfig.register, body: body);

    if (response is Map && response['status'] == true) {
      return Map<String, dynamic>.from(response);
    }

    throw ApiException(
      response is Map && response['message'] != null
          ? response['message'].toString()
          : 'Pendaftaran gagal.',
    );
  }

  static Future<Map<String, dynamic>> requestMobileOtp({required String email}) async {
    final response = await ApiClient.post(ApiConfig.mobileForgotPassword,
      body: {'email': email.trim().toLowerCase()});
    if (response is Map && response['status'] == true) {
      return Map<String, dynamic>.from(response);
    }
    throw ApiException('Respons server tidak valid.');
  }

  static Future<String> verifyMobileOtp({required String email, required String otp}) async {
    final response = await ApiClient.post(ApiConfig.mobileVerifyOtp,
      body: {'email': email.trim().toLowerCase(), 'otp': otp.trim()});
    if (response is Map && response['status'] == true &&
        response['data'] is Map &&
        (response['data']['reset_token'] ?? '').toString().isNotEmpty) {
      return response['data']['reset_token'].toString();
    }
    throw ApiException(response is Map
      ? (response['message'] ?? 'OTP tidak valid.').toString()
      : 'Respons server tidak valid.');
  }

  static Future<void> resetMobilePassword({
    required String resetToken,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final response = await ApiClient.post(ApiConfig.mobileResetPassword,
      body: {'reset_token': resetToken, 'new_password': newPassword,
        'confirm_password': confirmPassword});
    if (response is Map && response['status'] == true) return;
    throw ApiException(response is Map
      ? (response['message'] ?? 'Reset password gagal.').toString()
      : 'Respons server tidak valid.');
  }

  static Future<void> validateRestoredSession() async {
    final generation = AuthStorage.generation;
    final user = AuthStorage.currentUser;
    if (user == null) return;
    try {
      final response = await ApiClient.get(ApiConfig.profil);
      if (generation != AuthStorage.generation) return;
      if (response is! Map || response['status'] != true || response['data'] is! Map) {
        throw ApiException('Validasi sesi belum berhasil.');
      }
      final data = Map<String, dynamic>.from(response['data'] as Map);
      final verified = UserModel.fromJson(data);
      if (verified.id != user.id || verified.role != 'staf' ||
          data['status'].toString() != '1') {
        await AuthStorage.clearSessionIfCurrent(generation);
        return;
      }
      await AuthStorage.updateUserIfCurrent(generation, verified);
    } on SessionExpiredException {
      await AuthStorage.clearSessionIfCurrent(generation);
    } on ForbiddenException {
      await AuthStorage.clearSessionIfCurrent(generation);
    }
  }

  // True means server acknowledged logout, not independently verified revocation.
  static Future<bool> logout() async {
    final generation = AuthStorage.generation;
    var acknowledged = false;
    try {
      if (AuthStorage.token != null) {
        final response = await ApiClient.post(ApiConfig.logout);
        acknowledged = response is Map && response['status'] == true;
      }
    } catch (_) {
      // Ignore network errors on logout to allow local wipe
    } finally {
      await AuthStorage.clearSessionIfCurrent(generation);
    }
    return acknowledged;
  }

  static Future<List<ResortOption>> getPublicResorts() async {
    try {
      final response = await ApiClient.get(ApiConfig.publicResorts);
      if (response is Map && response['data'] is List) {
        return (response['data'] as List)
            .map((item) => ResortOption.fromJson(item as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (_) {
      rethrow;
    }
  }
}
