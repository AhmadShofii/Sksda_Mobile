class TugasItem {
  final int id;
  final String kode;
  final String judul;
  final String deskripsi;
  final String pic;
  final String picRole;
  final String avatar;
  final String prioritas;
  final String? deadline;
  final bool lewatDeadline;
  int progress;
  String status;
  final String pemberiNama;
  final int assignedTo;
  final int createdBy;

  TugasItem({
    required this.id,
    required this.kode,
    required this.judul,
    required this.deskripsi,
    required this.pic,
    required this.picRole,
    required this.avatar,
    required this.prioritas,
    this.deadline,
    required this.lewatDeadline,
    required this.progress,
    required this.status,
    required this.pemberiNama,
    required this.assignedTo,
    required this.createdBy,
  });

  factory TugasItem.fromJson(Map<String, dynamic> json) {
    return TugasItem(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      kode: json['kode']?.toString() ?? 'TGS-${json['id']}',
      judul: json['judul']?.toString() ?? '',
      deskripsi: json['deskripsi']?.toString() ?? '',
      pic: json['pic']?.toString() ?? 'Staf',
      picRole: json['picRole']?.toString() ?? 'Staf',
      avatar: json['avatar']?.toString() ?? 'ST',
      prioritas: json['prioritas']?.toString() ?? 'NORMAL',
      deadline: json['deadline']?.toString(),
      lewatDeadline: json['lewatDeadline'] == true,
      progress: json['progress'] is int
          ? json['progress']
          : int.tryParse(json['progress']?.toString() ?? '') ?? 0,
      status: json['status']?.toString() ?? 'Belum Mulai',
      pemberiNama: json['pemberi_nama']?.toString() ?? 'Kepala Seksi',
      assignedTo: json['assigned_to'] is int
          ? json['assigned_to']
          : int.tryParse(json['assigned_to']?.toString() ?? '') ?? 0,
      createdBy: json['created_by'] is int
          ? json['created_by']
          : int.tryParse(json['created_by']?.toString() ?? '') ?? 0,
    );
  }
}

class TugasChecklistItem {
  final int id;
  final String teks;
  bool selesai;

  TugasChecklistItem({
    required this.id,
    required this.teks,
    required this.selesai,
  });

  factory TugasChecklistItem.fromJson(Map<String, dynamic> json) {
    return TugasChecklistItem(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      teks: json['teks']?.toString() ?? '',
      selesai:
          json['selesai'] == 1 ||
          json['selesai'] == true ||
          json['selesai'] == '1',
    );
  }
}

class TugasKomentarItem {
  final int id;
  final String isi;
  final String nama;
  final String role;
  final String createdAt;

  TugasKomentarItem({
    required this.id,
    required this.isi,
    required this.nama,
    required this.role,
    required this.createdAt,
  });

  factory TugasKomentarItem.fromJson(Map<String, dynamic> json) {
    return TugasKomentarItem(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      isi: json['isi']?.toString() ?? '',
      nama: json['nama']?.toString() ?? 'User',
      role: json['role']?.toString() ?? 'staf',
      createdAt: json['created_at']?.toString() ?? '',
    );
  }
}

class TugasAktivitasItem {
  final int id;
  final String jenis;
  final String keterangan;
  final String createdAt;

  TugasAktivitasItem({
    required this.id,
    required this.jenis,
    required this.keterangan,
    required this.createdAt,
  });

  factory TugasAktivitasItem.fromJson(Map<String, dynamic> json) {
    return TugasAktivitasItem(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      jenis: json['jenis']?.toString() ?? 'progress',
      keterangan: json['keterangan']?.toString() ?? '',
      createdAt: json['created_at']?.toString() ?? '',
    );
  }
}

class TugasLampiranItem {
  final int id;
  final String namaFile;
  final int ukuranFile;
  final String? tipeFile;

  TugasLampiranItem({
    required this.id,
    required this.namaFile,
    required this.ukuranFile,
    this.tipeFile,
  });

  factory TugasLampiranItem.fromJson(Map<String, dynamic> json) {
    return TugasLampiranItem(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      namaFile:
          json['file_name']?.toString() ??
          json['nama_file']?.toString() ??
          'Lampiran',
      ukuranFile: json['file_size'] is int
          ? json['file_size']
          : int.tryParse(json['file_size']?.toString() ?? '') ?? 0,
      tipeFile: json['file_type']?.toString(),
    );
  }
}
