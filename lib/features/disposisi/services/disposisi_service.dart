import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';
import '../models/disposisi_model.dart';

class DisposisiService {
  DisposisiService._();

  static Future<List<DisposisiItem>> getDisposisiList({
    String? status,
    String? search,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (status != null && status.isNotEmpty) queryParams['status'] = status;
      if (search != null && search.isNotEmpty) queryParams['search'] = search;

      final response = await ApiClient.get(
        ApiConfig.disposisi,
        queryParams: queryParams,
      );

      if (response is Map && response['data'] is List) {
        return (response['data'] as List)
            .map((item) => DisposisiItem.fromJson(item as Map<String, dynamic>))
            .toList();
      }
      throw const FormatException('Respons daftar disposisi tidak valid.');
    } catch (_) {
      rethrow;
    }
  }

  static Future<DisposisiItem?> getDisposisiDetail(int id) async {
    try {
      final response = await ApiClient.get(ApiConfig.disposisiDetail(id));
      if (response is Map && response['data'] is Map) {
        return DisposisiItem.fromJson(response['data'] as Map<String, dynamic>);
      }
      throw const FormatException('Respons detail disposisi tidak valid.');
    } catch (_) {
      rethrow;
    }
  }

  static Future<List<Map<String, dynamic>>> getTimeline(int id) async {
    final response = await ApiClient.get(ApiConfig.disposisiTimeline(id));
    if (response is! Map || response['status'] != true || response['data'] is! Map || response['data']['timeline'] is! List) {
      throw const FormatException('Respons riwayat tidak valid.');
    }
    return (response['data']['timeline'] as List).map((row) => Map<String, dynamic>.from(row as Map)).toList();
  }

  static Future<void> terimaDisposisi(int id) async {
    await ApiClient.patch(ApiConfig.disposisiTerima(id));
  }

  static Future<void> isiTindakLanjut(int id, String catatan) async {
    await ApiClient.patch(
      ApiConfig.disposisiTindakLanjut(id),
      body: {'hasil_tindak_lanjut': catatan},
    );
  }

  static Future<void> klarifikasi(int id, String catatan) async {
    await ApiClient.post(
      ApiConfig.disposisiKlarifikasi(id),
      body: {'catatan': catatan},
    );
  }

  static Future<void> selesaikanDisposisi(int id) async {
    await ApiClient.patch(ApiConfig.disposisiSelesai(id));
  }

  static List<DisposisiItem> _fallbackDispositions() {
    return [
      DisposisiItem(
        id: 45,
        nomorDisposisi: 'DISP/2023/10/045',
        perihal: 'Undangan Rapat Koordinasi Konservasi Satwa Dilindungi',
        nomorSuratAsal: 'B.124/MenLHK/10/2023',
        asalSurat: 'Kementerian LHK',
        batasWaktu: 'Hari ini',
        batasWaktuJam: '15:00',
        sifat: 'SEGERA',
        instruksi:
            'Harap hadiri dan siapkan bahan paparan terkait pengelolaan kawasan konservasi.',
        status: 'menunggu',
        namaPengirim: 'Kepala Seksi Wilayah II',
        namaPenerima: 'Staf Pemalang',
      ),
      DisposisiItem(
        id: 42,
        nomorDisposisi: 'DISP/2023/10/042',
        perihal: 'Laporan Patroli Pengamanan Hutan B...',
        nomorSuratAsal: 'S-98/BKSDA-JT/Tu/2023',
        asalSurat: 'Tim Patroli Lapangan',
        batasWaktu: 'Besok',
        batasWaktuJam: '12:00',
        sifat: 'PENTING',
        instruksi:
            'Pelajari laporan dan buat resume untuk dibahas bersama kepala seksi.',
        status: 'dalam_proses',
        namaPengirim: 'Kepala Seksi Wilayah II',
        namaPenerima: 'Staf Pemalang',
      ),
      DisposisiItem(
        id: 38,
        nomorDisposisi: 'DISP/2023/10/038',
        perihal: 'Laporan Konflik Satwa di Desa Sukan...',
        nomorSuratAsal: 'Pengaduan-Masyarakat-092',
        asalSurat: 'Desa Sukamaju',
        batasWaktu: '24 Okt 2023',
        batasWaktuJam: '17:00',
        sifat: 'SEGERA',
        instruksi:
            'Koordinasikan dengan tim lapangan untuk penanganan dan evakuasi segera.',
        status: 'selesai',
        namaPengirim: 'Kepala Seksi Wilayah II',
        namaPenerima: 'Staf Pemalang',
      ),
    ];
  }
}
