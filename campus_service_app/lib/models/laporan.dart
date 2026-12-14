import '../core/json_utils.dart';
import 'fasilitas.dart';
import 'foto_laporan.dart';
import 'kategori_kerusakan.dart';
import 'riwayat_status.dart';
import 'user.dart';
import 'verifikasi_laporan.dart';

/// Laporan kerusakan fasilitas.
class Laporan {
  const Laporan({
    required this.id,
    required this.judul,
    required this.deskripsi,
    required this.status,
    required this.fasilitasId,
    required this.kategoriId,
    required this.userId,
    this.createdAt,
    this.updatedAt,
    this.fasilitas,
    this.kategori,
    this.user,
    this.foto = const [],
    this.verifikasi = const [],
    this.riwayatStatus = const [],
  });

  final int id;
  final String judul;
  final String deskripsi;
  final String status;
  final int fasilitasId;
  final int kategoriId;
  final int userId;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final Fasilitas? fasilitas;
  final KategoriKerusakan? kategori;
  final User? user;
  final List<FotoLaporan> foto;
  final List<VerifikasiLaporan> verifikasi;
  final List<RiwayatStatus> riwayatStatus;

  static const List<String> daftarStatus = [
    'Menunggu',
    'Diverifikasi',
    'Diproses',
    'Selesai',
    'Ditolak',
  ];

  bool get bisaDiubah => status == 'Menunggu';

  factory Laporan.fromJson(Map<String, dynamic> json) {
    return Laporan(
      id: parseInt(json['id']),
      judul: parseString(json['judul']),
      deskripsi: parseString(json['deskripsi']),
      status: parseString(json['status'], 'Menunggu'),
      fasilitasId: parseInt(json['fasilitas_id']),
      kategoriId: parseInt(json['kategori_id']),
      userId: parseInt(json['user_id']),
      createdAt: parseDate(json['created_at']),
      updatedAt: parseDate(json['updated_at']),
      fasilitas: json['fasilitas'] is Map
          ? Fasilitas.fromJson((json['fasilitas'] as Map).cast<String, dynamic>())
          : null,
      kategori: json['kategori'] is Map
          ? KategoriKerusakan.fromJson((json['kategori'] as Map).cast<String, dynamic>())
          : null,
      user: json['user'] is Map
          ? User.fromJson((json['user'] as Map).cast<String, dynamic>())
          : null,
      foto: (json['foto'] as List? ?? const [])
          .map((e) => FotoLaporan.fromJson((e as Map).cast<String, dynamic>()))
          .toList(),
      verifikasi: (json['verifikasi'] as List? ?? const [])
          .map((e) => VerifikasiLaporan.fromJson((e as Map).cast<String, dynamic>()))
          .toList(),
      riwayatStatus: (json['riwayat_status'] as List? ?? const [])
          .map((e) => RiwayatStatus.fromJson((e as Map).cast<String, dynamic>()))
          .toList(),
    );
  }
}
