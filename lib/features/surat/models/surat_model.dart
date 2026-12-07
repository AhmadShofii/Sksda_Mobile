class SuratItem {
  final int id;
  final String nomor;
  final String noAgenda;
  final String perihal;
  final String pihak; // Pengirim untuk surat masuk, Tujuan untuk surat keluar
  final String klasifikasi;
  final String tanggal;
  final String jenis; // 'masuk' or 'keluar'
  final String status; // 'diterima', 'proses', 'terkirim', 'draft'
  final String? filePath;
  final String? isi;
  final String? createdAt;
  final String? updatedAt;

  SuratItem({
    required this.id,
    required this.nomor,
    required this.noAgenda,
    required this.perihal,
    required this.pihak,
    required this.klasifikasi,
    required this.tanggal,
    required this.jenis,
    required this.status,
    this.filePath,
    this.isi,
    this.createdAt,
    this.updatedAt,
  });

  factory SuratItem.fromJson(
    Map<String, dynamic> json, {
    required String jenis,
  }) {
    final noSurat =
        json['no_surat']?.toString() ?? '';
    final noAgenda = json['no_agenda']?.toString() ?? '';
    final perihal = json['perihal']?.toString() ?? '';
    final pihak = (json['pengirim'] ?? json['asal'] ?? json['tujuan'] ?? json['instansi'] ?? '')
        .toString();
    final klasifikasi = (json['klasifikasi'] ?? 'Biasa').toString();
    final tanggal = json['tanggal']?.toString() ?? '';

    return SuratItem(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      nomor: noSurat,
      noAgenda: noAgenda,
      perihal: perihal,
      pihak: pihak,
      klasifikasi: klasifikasi,
      tanggal: tanggal,
      jenis: jenis,
      status: jenis == 'masuk'
          ? (json['is_locked'] == true || (int.tryParse(json['disposisi_count']?.toString() ?? '') ?? 0) > 0
                ? 'Didisposisikan'
                : 'Diterima')
          : (jenis == 'draft' ? 'Draft' : (json['status'] ?? json['workflow_status'] ?? 'Surat Keluar').toString()),
      filePath: json['file_path']?.toString(),
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
      isi: (json['isi_surat'] ?? json['isi'])?.toString(),
    );
  }
}
