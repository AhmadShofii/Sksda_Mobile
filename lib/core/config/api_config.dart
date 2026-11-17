import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';

class ApiConfig {
  ApiConfig._();

  static String _overrideBaseUrl = '';

  static String get defaultBaseUrl {
    if (kIsWeb) {
      return 'http://localhost:8080/api';
    }
    try {
      if (Platform.isAndroid) {
        // 10.0.2.2 is standard Android emulator host mapping.
        // For physical device, user can set LAN IP in settings.
        return 'http://10.0.2.2:8080/api';
      }
    } catch (_) {}
    return 'http://localhost:8080/api';
  }

  static String get baseUrl {
    if (_overrideBaseUrl.isNotEmpty) {
      return _overrideBaseUrl;
    }
    return defaultBaseUrl;
  }

  static void setBaseUrl(String url) {
    _overrideBaseUrl = url.trim().replaceAll(RegExp(r'/+$'), '');
  }

  // Endpoints
  static String get login => '$baseUrl/auth/login';
  static String get register => '$baseUrl/auth/register';
  static String get logout => '$baseUrl/auth/logout';
  static String get publicResorts => '$baseUrl/public/resorts';

  static String get dashboardSummary => '$baseUrl/dashboard/summary';
  static String get dashboardTrend => '$baseUrl/dashboard/trend';

  static String get tugas => '$baseUrl/tugas';
  static String tugasDetail(int id) => '$baseUrl/tugas/$id';
  static String tugasProgress(int id) => '$baseUrl/tugas/$id/progress';
  static String tugasChecklist(int id) => '$baseUrl/tugas/$id/checklist';
  static String tugasChecklistUpdate(int id, int checklistId) =>
      '$baseUrl/tugas/$id/checklist/$checklistId';
  static String tugasKomentar(int id) => '$baseUrl/tugas/$id/komentar';
  static String tugasAktivitas(int id) => '$baseUrl/tugas/$id/aktivitas';
  static String tugasLampiran(int id) => '$baseUrl/tugas/$id/lampiran';
  static String tugasLampiranDownload(int id, int lampiranId) =>
      '$baseUrl/tugas/$id/lampiran/$lampiranId/download';

  static String get disposisi => '$baseUrl/disposisi';
  static String disposisiDetail(int id) => '$baseUrl/disposisi/$id';
  static String disposisiTimeline(int id) => '$baseUrl/disposisi/$id/timeline';
  static String disposisiTerima(int id) => '$baseUrl/disposisi/$id/terima';
  static String disposisiTindakLanjut(int id) =>
      '$baseUrl/disposisi/$id/tindak-lanjut';
  static String disposisiKlarifikasi(int id) =>
      '$baseUrl/disposisi/$id/klarifikasi';
  static String disposisiSelesai(int id) => '$baseUrl/disposisi/$id/selesai';

  static String get suratMasuk => '$baseUrl/surat-masuk';
  static String suratMasukDetail(int id) => '$baseUrl/surat-masuk/$id';
  static String suratMasukPreview(int id) => '$baseUrl/surat-masuk/$id/preview';
  static String suratMasukFile(int id) => '$baseUrl/surat-masuk/$id/file';

  static String get suratKeluar => '$baseUrl/surat-keluar';
  static String suratKeluarDetail(int id) => '$baseUrl/surat-keluar/$id';
  static String suratKeluarPreview(int id) =>
      '$baseUrl/surat-keluar/$id/preview';
  static String suratKeluarFile(int id) => '$baseUrl/surat-keluar/$id/file';

  static String get arsip => '$baseUrl/arsip';
  static String arsipDetail(int id) => '$baseUrl/arsip/$id';
  static String arsipFile(int id) => '$baseUrl/arsip/$id/file';

  static String get notifikasi => '$baseUrl/notifikasi';
  static String get notifikasiUnreadCount => '$baseUrl/notifikasi/unread-count';
  static String get notifikasiReadAll => '$baseUrl/notifikasi/read-all';
  static String notifikasiRead(int id) => '$baseUrl/notifikasi/$id/read';
  static String notifikasiDelete(int id) => '$baseUrl/notifikasi/$id';

  static String get profil => '$baseUrl/profil';
  static String get profilPassword => '$baseUrl/profil/password';
  static String get jadwalSaya => '$baseUrl/jadwal-saya';
}
