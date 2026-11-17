import '../../../core/network/api_exceptions.dart';
import 'dart:typed_data';
import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';
import '../models/surat_model.dart';

class SuratService {
  SuratService._();

  static Future<List<SuratItem>> getSuratMasuk({
    String? search,
    String? status,
  }) async {
    try {
      final query = <String, String>{};
      if (search != null && search.isNotEmpty) query['search'] = search;
      if (status != null && status.isNotEmpty) query['status'] = status;

      final response = await ApiClient.get(
        ApiConfig.suratMasuk,
        queryParams: query,
      );
      if (response is Map && response['data'] is List) {
        return (response['data'] as List)
            .map(
              (item) => SuratItem.fromJson(
                item as Map<String, dynamic>,
                jenis: 'masuk',
              ),
            )
            .toList();
      }
      throw const FormatException(
        'Format respons daftar surat dari backend tidak valid.',
      );
    } catch (_) {
      rethrow;
    }
  }

  static Future<List<SuratItem>> getSuratKeluar({
    String? search,
    String? klasifikasi,
  }) async {
    try {
      final query = <String, String>{};
      if (search != null && search.isNotEmpty) query['search'] = search;
      if (klasifikasi != null && klasifikasi.isNotEmpty)
        query['klasifikasi'] = klasifikasi;

      final response = await ApiClient.get(
        ApiConfig.suratKeluar,
        queryParams: query,
      );
      if (response is Map && response['data'] is List) {
        return (response['data'] as List)
            .map(
              (item) => SuratItem.fromJson(
                item as Map<String, dynamic>,
                jenis: 'keluar',
              ),
            )
            .toList();
      }
      throw const FormatException(
        'Format respons daftar surat dari backend tidak valid.',
      );
    } catch (_) {
      rethrow;
    }
  }

  static Future<SuratItem> createSuratKeluar({
    required String noAgenda,
    required String noSurat,
    required String tanggal,
    required String tujuan,
    required String perihal,
    String? klasifikasi,
  }) async {
    final body = {
      'no_agenda': noAgenda,
      'no_surat': noSurat,
      'tanggal': tanggal,
      'tujuan': tujuan,
      'perihal': perihal,
      'klasifikasi': klasifikasi ?? 'Biasa',
    };

    final response = await ApiClient.post(ApiConfig.suratKeluar, body: body);

    if (response is Map && response['data'] != null) {
      return SuratItem.fromJson(
        response['data'] as Map<String, dynamic>,
        jenis: 'keluar',
      );
    }

    throw const FormatException('Respons pembuatan surat keluar tidak valid.');
  }

  static Future<void> uploadSuratKeluarFile({
    required int suratId,
    required String fileName,
    required Uint8List fileBytes,
  }) async {
    const maxFileSize = 10 * 1024 * 1024;

    if (fileBytes.isEmpty) {
      throw ArgumentError('File tidak boleh kosong.');
    }

    if (fileBytes.length > maxFileSize) {
      throw ArgumentError('Ukuran file maksimal 10 MB.');
    }

    final extension = fileName.split('.').last.toLowerCase();
    const allowedExtensions = {'pdf', 'docx', 'jpg', 'jpeg', 'png'};

    if (!allowedExtensions.contains(extension)) {
      throw ArgumentError('Format file harus PDF, DOCX, JPG/JPEG, atau PNG.');
    }

    final idempotencyKey =
        'upload-sk-$suratId-${DateTime.now().microsecondsSinceEpoch}';

    Future<void> kirimFile() async {
      await ApiClient.uploadMultipartBytes(
        url: ApiConfig.suratKeluarFile(suratId),
        fieldName: 'file',
        fileName: fileName,
        fileBytes: fileBytes,
        extraHeaders: {'Idempotency-Key': idempotencyKey},
      );
    }

    try {
      await kirimFile();
    } on ApiException catch (e) {
      if (!e.toString().contains('Upload file timeout')) {
        rethrow;
      }

      await kirimFile();
    }
  }

  static Future<Uint8List> downloadSuratKeluarFile(int suratId) async {
    return await ApiClient.downloadBytes(ApiConfig.suratKeluarFile(suratId));
  }

  static List<SuratItem> _fallbackSuratMasuk() {
    return [
      SuratItem(
        id: 1,
        nomor: 'S.123/MenLHK/Setjen/2023',
        noAgenda: 'AGD-001',
        perihal: 'Undangan Rapat Koordinasi Konservasi Nasional',
        pihak: 'Kementerian LHK',
        klasifikasi: 'Penting',
        tanggal: '12 Okt 2023, 09:00 WIB',
        jenis: 'masuk',
        status: 'Penting',
        isi:
            'Mohon kehadiran Kepala Balai pada rapat koordinasi yang akan diselenggarakan secara hibrida di Gedung Manggala Wanabakti...',
      ),
      SuratItem(
        id: 2,
        nomor: 'B.456/BKSDA-JT/TU/10/2023',
        noAgenda: 'AGD-002',
        perihal: 'Laporan Bulanan Patroli Kawasan',
        pihak: 'Balai TN Karimunjawa',
        klasifikasi: 'Biasa',
        tanggal: '10 Okt 2023, 14:30 WIB',
        jenis: 'masuk',
        status: 'Biasa',
        isi:
            'Terlampir laporan kegiatan patroli kawasan periode September 2023 termasuk rekapitulasi temuan satwa liar...',
      ),
      SuratItem(
        id: 3,
        nomor: 'S.789/DinasHut/Prov/2023',
        noAgenda: 'AGD-003',
        perihal: 'Permohonan Bantuan Tenaga Ahli',
        pihak: 'Dinas Kehutanan Prov Jateng',
        klasifikasi: 'Didisposisikan',
        tanggal: '08 Okt 2023, 11:15 WIB',
        jenis: 'masuk',
        status: 'Didisposisikan',
        isi:
            'Permohonan penugasan personil untuk identifikasi jenis satwa liar di kawasan hutan lindung Pemalang Selatan.',
      ),
    ];
  }

  static List<SuratItem> _fallbackSuratKeluar() {
    return [
      SuratItem(
        id: 101,
        nomor: 'S.123/BKSDA-JT/2023',
        noAgenda: 'SK-2023-089',
        perihal: 'Undangan Rapat Koordinasi Pengelolaan Kawasan Konservasi',
        pihak: 'Kepala Dinas Lingkungan Hidup Provinsi Jawa Tengah',
        klasifikasi: 'Biasa',
        tanggal: '24 Okt 2023, 10:30 WIB',
        jenis: 'keluar',
        status: 'Draft',
        isi:
            'Dalam rangka sinkronisasi program kerja pengelolaan kawasan konservasi dan keanekaragaman hayati di wilayah Provinsi Jawa Tengah...',
      ),
      SuratItem(
        id: 102,
        nomor: 'S.095/BKSDA-JT/PK/2023',
        noAgenda: 'SK-2023-090',
        perihal: 'Pemberitahuan Pelaksanaan Patroli Rutin Sektor II',
        pihak: 'Camat Watukumpul',
        klasifikasi: 'Biasa',
        tanggal: '20 Okt 2023, 08:00 WIB',
        jenis: 'keluar',
        status: 'Terkirim',
      ),
    ];
  }
}
