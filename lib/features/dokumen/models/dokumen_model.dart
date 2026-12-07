class DokumenItem {
  final int id;
  final String judul;
  final String kode;
  final String tanggal;
  final String kategori;
  final String status; // 'Disetujui', 'Draft', 'Terkirim', 'Ditolak'
  final String aksi; // 'Lihat >', 'Edit >', 'Lacak >', 'Perbaiki >'
  final String? filePath;

  DokumenItem({
    required this.id,
    required this.judul,
    required this.kode,
    required this.tanggal,
    required this.kategori,
    required this.status,
    required this.aksi,
    this.filePath,
  });

  factory DokumenItem.fromJson(Map<String, dynamic> json) {
    return DokumenItem(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      judul: json['nama']?.toString() ?? '',
      kode: json['nomor']?.toString() ?? '',
      tanggal: json['tanggal']?.toString() ?? '',
      kategori: json['kategori']?.toString() ?? 'Laporan',
      status: (json['status'] as Map)['text'].toString(),
      aksi: json['aksi']?.toString() ?? 'Lihat >',
      filePath: json['adaFile'] == true ? json['fileNama']?.toString() : null,
    );
  }
}
