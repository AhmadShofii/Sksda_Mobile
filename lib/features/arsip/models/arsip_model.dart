class ArsipItem {
  final int id;
  final String indexNo;
  final String judul;
  final String subJudul;
  final String jenisDokumen;
  final String tahun;
  final String nomorDokumen;
  final String tanggalDokumen;
  final String diarsipkanOleh;
  final String waktuArsip;
  final String status;
  final String? filePath;

  ArsipItem({
    required this.id,
    required this.indexNo,
    required this.judul,
    required this.subJudul,
    required this.jenisDokumen,
    required this.tahun,
    required this.nomorDokumen,
    required this.tanggalDokumen,
    required this.diarsipkanOleh,
    required this.waktuArsip,
    this.status = 'Diarsipkan',
    this.filePath,
  });

  factory ArsipItem.fromJson(Map<String, dynamic> json, int idx) {
    return ArsipItem(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      indexNo: (idx + 1).toString().padLeft(2, '0'),
      judul:
          json['perihal']?.toString() ??
          json['judul']?.toString() ??
          'Arsip Surat',
      subJudul:
          json['keterangan']?.toString() ??
          json['instansi']?.toString() ??
          'BKSDA Jateng',
      jenisDokumen: json['jenis'] == 'surat_masuk'
          ? 'Surat Masuk'
          : 'Surat Keluar',
      tahun:
          json['tahun']?.toString() ??
          (json['created_at'] != null
              ? json['created_at'].toString().split('-').first
              : '2026'),
      nomorDokumen:
          json['no_surat']?.toString() ??
          json['kode_arsip']?.toString() ??
          'ARS-001',
      tanggalDokumen: json['tanggal']?.toString() ?? '12/06/2026',
      diarsipkanOleh: json['diarsipkan_oleh']?.toString() ?? 'Pegawai',
      waktuArsip: json['created_at']?.toString() ?? '15/06/2026 10:30',
      filePath: json['file_path']?.toString(),
    );
  }
}
