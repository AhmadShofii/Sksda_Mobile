import 'dart:typed_data';
import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';
import '../models/tugas_model.dart';

class TugasService {
  TugasService._();

  static Future<List<TugasItem>> getTugasList() async {
    try {
      final response = await ApiClient.get(ApiConfig.tugas);
      if (response is Map && response['data'] is List) {
        return (response['data'] as List)
            .map((item) => TugasItem.fromJson(item as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (_) {
      // Return representative default items from SQL dump if network is offline during dev
      rethrow;
    }
  }

  static Future<TugasItem?> getTugasDetail(int id) async {
    try {
      final response = await ApiClient.get(ApiConfig.tugasDetail(id));
      if (response is Map && response['data'] is Map) {
        return TugasItem.fromJson(response['data'] as Map<String, dynamic>);
      }
      return null;
    } catch (_) {
      rethrow;
    }
  }

  static Future<void> updateProgress(int id, int progress) async {
    await ApiClient.patch(
      ApiConfig.tugasProgress(id),
      body: {'progress': progress},
    );
  }

  static Future<List<TugasChecklistItem>> getChecklist(int id) async {
    try {
      final response = await ApiClient.get(ApiConfig.tugasChecklist(id));
      if (response is Map && response['data'] is List) {
        return (response['data'] as List)
            .map(
              (item) =>
                  TugasChecklistItem.fromJson(item as Map<String, dynamic>),
            )
            .toList();
      }
      return [];
    } catch (_) {
      rethrow;
    }
  }

  static Future<void> updateChecklist(
    int id,
    int checklistId,
    bool selesai,
  ) async {
    await ApiClient.patch(
      ApiConfig.tugasChecklistUpdate(id, checklistId),
      body: {'selesai': selesai},
    );
  }

  static Future<List<TugasKomentarItem>> getKomentar(int id) async {
    try {
      final response = await ApiClient.get(ApiConfig.tugasKomentar(id));
      if (response is Map && response['data'] is List) {
        return (response['data'] as List)
            .map(
              (item) =>
                  TugasKomentarItem.fromJson(item as Map<String, dynamic>),
            )
            .toList();
      }
      return [];
    } catch (_) {
      rethrow;
    }
  }

  static Future<void> addKomentar(int id, String isi) async {
    await ApiClient.post(ApiConfig.tugasKomentar(id), body: {'isi': isi});
  }

  static Future<List<TugasAktivitasItem>> getAktivitas(int id) async {
    try {
      final response = await ApiClient.get(ApiConfig.tugasAktivitas(id));
      if (response is Map && response['data'] is List) {
        return (response['data'] as List)
            .map(
              (item) =>
                  TugasAktivitasItem.fromJson(item as Map<String, dynamic>),
            )
            .toList();
      }
      return [];
    } catch (_) {
      rethrow;
    }
  }

  static Future<List<TugasLampiranItem>> getLampiran(int id) async {
    try {
      final response = await ApiClient.get(ApiConfig.tugasLampiran(id));
      if (response is Map && response['data'] is List) {
        return (response['data'] as List)
            .map(
              (item) =>
                  TugasLampiranItem.fromJson(item as Map<String, dynamic>),
            )
            .toList();
      }
      return [];
    } catch (_) {
      rethrow;
    }
  }

  static Future<Uint8List> downloadLampiran(int id, int lampiranId) async {
    return await ApiClient.downloadBytes(
      ApiConfig.tugasLampiranDownload(id, lampiranId),
    );
  }

}
