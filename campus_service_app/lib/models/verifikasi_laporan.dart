import '../core/json_utils.dart';
import 'user.dart';

/// Catatan verifikasi yang dilakukan admin terhadap sebuah laporan.
class VerifikasiLaporan {
  const VerifikasiLaporan({
    required this.id,
    required this.statusBaru,
    this.catatan,
    this.createdAt,
    this.admin,
  });

  final int id;
  final String statusBaru;
  final String? catatan;
  final DateTime? createdAt;
  final User? admin;

  factory VerifikasiLaporan.fromJson(Map<String, dynamic> json) {
    return VerifikasiLaporan(
      id: parseInt(json['id']),
      statusBaru: parseString(json['status_baru']),
      catatan: json['catatan']?.toString(),
      createdAt: parseDate(json['created_at']),
      admin: json['admin'] is Map
          ? User.fromJson((json['admin'] as Map).cast<String, dynamic>())
          : null,
    );
  }
}
