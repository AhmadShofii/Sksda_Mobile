class UserModel {
  final int id;
  final String name;
  final String username;
  final String? email;
  final String? noWhatsapp;
  final String role;
  final String jabatan;
  final int? resortId;

  const UserModel({
    required this.id,
    required this.name,
    required this.username,
    this.email,
    this.noWhatsapp,
    required this.role,
    required this.jabatan,
    this.resortId,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      name: (json['name'] ?? json['nama'] ?? '').toString(),
      username: (json['username'] ?? '').toString(),
      email: json['email']?.toString(),
      noWhatsapp: (json['no_whatsapp'] ?? json['telepon'])?.toString(),
      role: (json['role'] ?? 'staf').toString(),
      jabatan: (json['jabatan'] ?? 'Staf').toString(),
      resortId: json['resort_id'] != null
          ? (json['resort_id'] is int
                ? json['resort_id']
                : int.tryParse(json['resort_id'].toString()))
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'username': username,
      'email': email,
      'no_whatsapp': noWhatsapp,
      'role': role,
      'jabatan': jabatan,
      'resort_id': resortId,
    };
  }

  UserModel copyWith({
    String? name,
    String? email,
    String? noWhatsapp,
    String? jabatan,
    int? resortId,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      username: username,
      email: email ?? this.email,
      noWhatsapp: noWhatsapp ?? this.noWhatsapp,
      role: role,
      jabatan: jabatan ?? this.jabatan,
      resortId: resortId ?? this.resortId,
    );
  }
}
