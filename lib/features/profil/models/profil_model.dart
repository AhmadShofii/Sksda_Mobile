class ProfilPegawai {
  final int id;
  final String nama;
  final String username;
  final String email;
  final String telepon;
  final String jabatan;
  final String role;
  final String seksiUnit;
  final String golonganRuang;
  final String statusKepegawaian;
  final String nip;
  final int tugasSelesai;
  final int disposisiMasuk;

  ProfilPegawai({
    required this.id,
    required this.nama,
    required this.username,
    required this.email,
    required this.telepon,
    required this.jabatan,
    required this.role,
    this.seksiUnit = '',
    this.golonganRuang = '',
    this.statusKepegawaian = '',
    this.nip = '',
    this.tugasSelesai = 0,
    this.disposisiMasuk = 0,
  });

  factory ProfilPegawai.fromJson(Map<String, dynamic> json) {
    return ProfilPegawai(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      nama:
          json['nama']?.toString() ??
          json['name']?.toString() ??
          '',
      username: json['username']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      telepon:
          json['telepon']?.toString() ??
          json['no_whatsapp']?.toString() ??
          '',
      jabatan:
          json['jabatan']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
      tugasSelesai: int.tryParse(json['tugas_selesai']?.toString() ?? '') ?? 0,
      disposisiMasuk: int.tryParse(json['disposisi_masuk']?.toString() ?? '') ?? 0,      nip: json['nip']?.toString() ?? '',
      seksiUnit: json['resort_id'] == null ? '' : 'Resort ID ${json['resort_id']}',
    );
  }
}
