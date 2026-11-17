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
  });

  factory SuratItem.fromJson(
    Map<String, dynamic> json, {
    required String jenis,
  }) {
    final noSurat =
        json['no_surat']?.toString() ?? 'S.${json['id']}/BKSDA/2026';
    final noAgenda = json['no_agenda']?.toString() ?? '${json['id']}';
    final perihal = json['perihal']?.toString() ?? '';
    final pihak = (json['pengirim'] ?? json['tujuan'] ?? json['instansi'] ?? '')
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
          ? (json['disposisi_count'] != null && json['disposisi_count'] > 0
                ? 'Didisposisikan'
                : 'Diterima')
          : (json['file_path'] != null ? 'Terkirim' : 'Draft'),
      filePath: json['file_path']?.toString(),
      isi: json['isi']?.toString(),
    );
  }
}
