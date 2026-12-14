import '../core/json_utils.dart';
import 'laporan.dart';

/// Notifikasi perkembangan laporan untuk pelapor.
class Notifikasi {
  const Notifikasi({
    required this.id,
    required this.judul,
    required this.pesan,
    required this.isRead,
    this.laporanId,
    this.createdAt,
    this.laporan,
  });

  final int id;
  final String judul;
  final String pesan;
  final bool isRead;
  final int? laporanId;
  final DateTime? createdAt;
  final Laporan? laporan;

  factory Notifikasi.fromJson(Map<String, dynamic> json) {
    return Notifikasi(
      id: parseInt(json['id']),
      judul: parseString(json['judul']),
      pesan: parseString(json['pesan']),
      isRead: json['is_read'] == true || json['is_read'] == 1,
      laporanId: json['laporan_id'] == null ? null : parseInt(json['laporan_id']),
      createdAt: parseDate(json['created_at']),
      laporan: json['laporan'] is Map
          ? Laporan.fromJson((json['laporan'] as Map).cast<String, dynamic>())
          : null,
    );
  }
}
