class DisposisiItem {
  final int id;
  final String nomorDisposisi;
  final String perihal;
  final String nomorSuratAsal;
  final String asalSurat;
  final String batasWaktu;
  final String batasWaktuJam;
  final String sifat;
  final String instruksi;
  String status;
  String? catatanTindakLanjut;
  final String namaPengirim;
  final String namaPenerima;
  final List<DisposisiTimelineItem> timeline;

  DisposisiItem({
    required this.id,
    required this.nomorDisposisi,
    required this.perihal,
    required this.nomorSuratAsal,
    required this.asalSurat,
    required this.batasWaktu,
    required this.batasWaktuJam,
    required this.sifat,
    required this.instruksi,
    required this.status,
    this.catatanTindakLanjut,
    required this.namaPengirim,
    required this.namaPenerima,
    this.timeline = const [],
  });

  factory DisposisiItem.fromJson(Map<String, dynamic> json) {
    return DisposisiItem(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      nomorDisposisi:
          json['nomor_disposisi']?.toString() ?? 'DISP/2026/10/${json['id']}',
      perihal:
          json['perihal']?.toString() ??
          json['surat_perihal']?.toString() ??
          '',
      nomorSuratAsal:
          json['no_surat']?.toString() ??
          json['nomor_surat_asal']?.toString() ??
          '',
      asalSurat:
          json['pengirim_surat']?.toString() ??
          json['asal_surat']?.toString() ??
          'BKSDA Jateng',
      batasWaktu: json['batas_waktu']?.toString() ?? 'Hari ini',
      batasWaktuJam: json['batas_waktu_jam']?.toString() ?? '15:00',
      sifat: (json['sifat']?.toString() ?? 'Segera').toUpperCase(),
      instruksi: json['instruksi']?.toString() ?? '',
      status: json['status']?.toString() ?? 'menunggu',
      catatanTindakLanjut: json['catatan']?.toString(),
      namaPengirim: json['pengirim_nama']?.toString() ?? 'Kepala Seksi',
      namaPenerima: json['penerima_nama']?.toString() ?? 'Staf',
    );
  }
}

class DisposisiTimelineItem {
  final int id;
  final String aktivitas;
  final String statusSesudah;
  final String? catatan;
  final String waktu;

  const DisposisiTimelineItem({
    required this.id,
    required this.aktivitas,
    required this.statusSesudah,
    this.catatan,
    required this.waktu,
  });

  factory DisposisiTimelineItem.fromJson(Map<String, dynamic> json) {
    return DisposisiTimelineItem(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      aktivitas: json['aktivitas']?.toString() ?? 'Aktivitas Disposisi',
      statusSesudah: json['status_sesudah']?.toString() ?? '',
      catatan: json['catatan']?.toString(),
      waktu: json['created_at']?.toString() ?? '',
    );
  }
}
