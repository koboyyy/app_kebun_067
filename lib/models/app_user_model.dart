class UserModel {
  final String uid;
  final String nama;
  final String email;
  final String? foto;
  final String role;
  final DateTime createdAt;

  UserModel({
    required this.uid,
    required this.nama,
    required this.email,
    this.foto,
    required this.role,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'nama': nama,
      'email': email,
      'foto': foto,
      'role': role,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uid: json['uid'],
      nama: json['nama'],
      email: json['email'],
      foto: json['foto'],
      role: json['role'] ?? 'anggota',
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}
