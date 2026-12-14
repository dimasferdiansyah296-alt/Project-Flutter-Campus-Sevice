import '../core/json_utils.dart';

/// Pengguna aplikasi (mahasiswa/user maupun admin).
class User {
  const User({
    required this.id,
    required this.nama,
    required this.email,
    required this.role,
    this.nim,
    this.fotoProfil,
    this.urlFotoProfil = '',
  });

  final int id;
  final String nama;
  final String email;
  final String role;
  final String? nim;
  final String? fotoProfil;
  final String urlFotoProfil;

  bool get isAdmin => role == 'admin';

  String get inisial {
    final parts = nama.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts[1].substring(0, 1)).toUpperCase();
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: parseInt(json['id']),
      nama: parseString(json['nama']),
      email: parseString(json['email']),
      role: parseString(json['role'], 'user'),
      nim: json['nim']?.toString(),
      fotoProfil: json['foto_profil']?.toString(),
      urlFotoProfil: parseString(json['url_foto_profil']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nama': nama,
        'email': email,
        'role': role,
        'nim': nim,
        'foto_profil': fotoProfil,
        'url_foto_profil': urlFotoProfil,
      };
}
