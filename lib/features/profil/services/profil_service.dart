import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/auth_storage.dart';
import '../models/profil_model.dart';

class ProfilService {
  ProfilService._();

  static Future<ProfilPegawai> getProfile() async {
    final response = await ApiClient.get(ApiConfig.profil);

    if (response is Map && response['data'] is Map) {
      return ProfilPegawai.fromJson(
        Map<String, dynamic>.from(response['data'] as Map),
      );
    }

    throw const FormatException('Respons profil dari backend tidak valid.');
  }

  static Future<void> updateProfile({
    required String nama,
    required String email,
    required String telepon,
  }) async {
    final body = {
      'nama': nama.trim(),
      'email': email.trim(),
      'telepon': telepon.trim(),
    };

    await ApiClient.put(ApiConfig.profil, body: body);

    // Update local user object
    final current = AuthStorage.currentUser;
    if (current != null) {
      final updated = current.copyWith(
        name: nama,
        email: email,
        noWhatsapp: telepon,
      );
      await AuthStorage.saveSession(
        token: AuthStorage.token!,
        expiresAt: '',
        user: updated,
      );
    }
  }

  static Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    final body = {
      'kata_sandi_lama': oldPassword,
      'kata_sandi_baru': newPassword,
    };

    await ApiClient.post(ApiConfig.profilPassword, body: body);
    await AuthStorage.clearSession();
  }
}
