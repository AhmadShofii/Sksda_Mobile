import '../../../core/network/api_exceptions.dart';
import 'dart:typed_data';
import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';
import '../models/surat_model.dart';

class SuratService {
  SuratService._();

  static String get _drafts => '${ApiConfig.baseUrl}/staf/surat-keluar/drafts';

  static SuratItem _item(dynamic response, String jenis) {
    if (response is! Map || response['status'] != true || response['data'] is! Map) {
      throw const FormatException('Respons surat tidak valid.');
    }
    final item = SuratItem.fromJson(Map<String, dynamic>.from(response['data'] as Map), jenis: jenis);
    if (item.id <= 0) throw const FormatException('ID surat tidak valid.');
    return item;
  }

  static Future<SuratItem> getDetail(SuratItem item) async {
    if (item.jenis == 'draft') return getDraft(item.id);
    final url = item.jenis == 'masuk' ? ApiConfig.suratMasukDetail(item.id) :
      item.jenis == 'arsip' ? ApiConfig.arsipDetail(item.id) : ApiConfig.suratKeluarDetail(item.id);
    return _item(await ApiClient.get(url), item.jenis);
  }

  static Future<List<SuratItem>> getArsip() async {
    final r = await ApiClient.get(ApiConfig.arsip);
    if (r is! Map || r['status'] != true || r['data'] is! List) throw const FormatException('Respons arsip tidak valid.');
    return (r['data'] as List).map((row) => _item({'status': true, 'data': row}, 'arsip')).toList();
  }

  static Future<List<SuratItem>> getDrafts() async {
    final response = await ApiClient.get(_drafts);
    if (response is! Map || response['status'] != true || response['data'] is! List) {
      throw const FormatException('Respons daftar draft tidak valid.');
    }
    return (response['data'] as List).map((row) => _item({'status': true, 'data': row}, 'draft')).toList();
  }

  static Future<SuratItem> getDraft(int id) async => _item(await ApiClient.get('$_drafts/$id'), 'draft');

  static Future<SuratItem> saveDraft(Map<String, String> body, {int? id}) async {
    final response = id == null ? await ApiClient.post(_drafts, body: body) : await ApiClient.patch('$_drafts/$id', body: body);
    return _item(response, 'draft');
  }

  static Future<SuratItem> finalizeDraft(int id) async => _item(await ApiClient.post('$_drafts/$id/finalize'), 'keluar');

  static Future<void> uploadDraftFile(int id, String name, Uint8List bytes) async {
    if (bytes.isEmpty || bytes.length > 10 * 1024 * 1024 || !{'pdf','docx','jpg','jpeg','png'}.contains(name.split('.').last.toLowerCase())) {
      throw ArgumentError('Lampiran tidak valid (maksimal 10 MB).');
    }
    final response = await ApiClient.uploadMultipartBytes(url: '$_drafts/$id/file', fieldName: 'file', fileName: name, fileBytes: bytes);
    if (response is! Map || response['status'] != true) throw const FormatException('Upload belum terkonfirmasi.');
  }

  static Future<Uint8List> downloadAttachment(SuratItem item) {
    if (item.id <= 0) throw ArgumentError('ID surat tidak valid.');
    switch (item.jenis) {
      case 'draft': return downloadDraftFile(item.id);
      case 'masuk': return ApiClient.downloadBytes(ApiConfig.suratMasukFile(item.id));
      case 'keluar': return downloadSuratKeluarFile(item.id);
      case 'arsip': return ApiClient.downloadBytes(ApiConfig.arsipFile(item.id));
      default: throw ArgumentError('Jenis surat tidak valid.');
    }
  }

  static Future<Uint8List> downloadDraftFile(int id) => ApiClient.downloadBytes('$_drafts/$id/file');

  static Future<void> removeDraftFile(int id) async {
    final response = await ApiClient.delete('$_drafts/$id/file');
    if (response is! Map || response['status'] != true) throw const FormatException('Penghapusan belum terkonfirmasi.');
  }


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

}
