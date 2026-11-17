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

  static List<TugasItem> _fallbackTasks() {
    return [
      TugasItem(
        id: 1,
        kode: 'TGS-23-089',
        judul: 'Penyusunan Laporan Tahunan Konservasi',
        deskripsi:
            'Drafting dokumen laporan akhir tahun untuk evaluasi kegiatan konservasi wilayah Jawa Tengah.',
        pic: 'Staf Pemalang',
        picRole: 'Staf SKSDA II',
        avatar: 'KA',
        prioritas: 'TINGGI',
        deadline: 'Besok',
        lewatDeadline: false,
        progress: 75,
        status: 'Berjalan',
        pemberiNama: 'Kepala Balai',
        assignedTo: 3,
        createdBy: 2,
      ),
      TugasItem(
        id: 2,
        kode: 'TGS-23-090',
        judul: 'Patroli Wilayah Sektor B',
        deskripsi:
            'Jadwal patroli rutin pengamanan hutan lindung bersama masyarakat mitra konservasi.',
        pic: 'Staf Pemalang',
        picRole: 'Staf SKSDA II',
        avatar: 'KS',
        prioritas: 'SEDANG',
        deadline: '15 Okt',
        lewatDeadline: false,
        progress: 0,
        status: 'Belum Mulai',
        pemberiNama: 'Kasi Wilayah I',
        assignedTo: 3,
        createdBy: 2,
      ),
      TugasItem(
        id: 3,
        kode: 'TGS-23-091',
        judul: 'Evaluasi Perizinan Penangkaran',
        deskripsi:
            'Review dokumen perpanjangan izin PT. Flora Fauna Lestari serta verifikasi lapangan.',
        pic: 'Staf Pemalang',
        picRole: 'Staf SKSDA II',
        avatar: 'PT',
        prioritas: 'SEDANG',
        deadline: '20 Okt',
        lewatDeadline: false,
        progress: 100,
        status: 'Menunggu Review',
        pemberiNama: 'Seksi P3',
        assignedTo: 3,
        createdBy: 2,
      ),
      TugasItem(
        id: 4,
        kode: 'TGS-23-092',
        judul: 'Update Data Kepegawaian',
        deskripsi:
            'Pembaruan SK Pangkat triwulan III dan arsip digital pegawai resort.',
        pic: 'Staf Pemalang',
        picRole: 'Staf SKSDA II',
        avatar: 'TU',
        prioritas: 'RENDAH',
        deadline: '01 Okt',
        lewatDeadline: false,
        progress: 100,
        status: 'Selesai',
        pemberiNama: 'Bagian TU',
        assignedTo: 3,
        createdBy: 1,
      ),
    ];
  }
}
