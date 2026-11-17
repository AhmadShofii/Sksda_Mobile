class NotifikasiItem {
  final int id;
  final String judul;
  final String pesan;
  final String tipe; // 'surat', 'tugas', 'dokumen', 'sistem'
  final String waktu;
  bool isRead;

  NotifikasiItem({
    required this.id,
    required this.judul,
    required this.pesan,
    required this.tipe,
    required this.waktu,
    required this.isRead,
  });

  factory NotifikasiItem.fromJson(Map<String, dynamic> json) {
    final pesanRaw = json['pesan']?.toString() ?? '';
    String judul = 'Pemberitahuan Sistem';
    String tipe = json['tipe']?.toString() ?? 'sistem';

    if (tipe == 'surat' || pesanRaw.toLowerCase().contains('surat masuk')) {
      judul = 'Surat masuk baru';
      tipe = 'surat';
    } else if (tipe == 'tugas' || pesanRaw.toLowerCase().contains('tugas')) {
      judul = 'Tugas perlu diperiksa';
      tipe = 'tugas';
    } else if (pesanRaw.toLowerCase().contains('arsip') ||
        pesanRaw.toLowerCase().contains('dokumen')) {
      judul = 'Dokumen berhasil diarsipkan';
      tipe = 'dokumen';
    } else if (pesanRaw.toLowerCase().contains('disetujui')) {
      judul = 'Surat keluar telah disetujui';
      tipe = 'surat';
    }

    return NotifikasiItem(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      judul: judul,
      pesan: pesanRaw,
      tipe: tipe,
      waktu: json['created_at']?.toString() ?? 'Baru saja',
      isRead:
          json['is_read'] == 1 ||
          json['is_read'] == true ||
          json['is_read'] == '1',
    );
  }
}
