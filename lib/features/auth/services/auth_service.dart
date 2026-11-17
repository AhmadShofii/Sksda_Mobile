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

  static Future<void> logout() async {
    try {
      if (AuthStorage.token != null) {
        await ApiClient.post(ApiConfig.logout);
      }
    } catch (_) {
      // Ignore network errors on logout to allow local wipe
    } finally {
      await AuthStorage.clearSession();
    }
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
