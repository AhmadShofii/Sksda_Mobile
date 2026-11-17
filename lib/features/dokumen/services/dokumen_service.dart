import '../models/dokumen_model.dart';
import '../../surat/services/surat_service.dart';

class DokumenService {
  DokumenService._();

  static Future<List<DokumenItem>> getDokumenList({String? filter}) async {
    final skList = await SuratService.getSuratKeluar();

    return skList.map((sk) {
      final isApproved = sk.status == 'Terkirim';

      return DokumenItem(
        id: sk.id,
        judul: sk.perihal,
        kode: sk.nomor,
        tanggal: sk.tanggal,
        kategori: sk.klasifikasi,
        status: isApproved ? 'Disetujui' : 'Draft',
        aksi: isApproved ? 'Lihat >' : 'Edit >',
        filePath: sk.filePath,
      );
    }).toList();
  }
}
