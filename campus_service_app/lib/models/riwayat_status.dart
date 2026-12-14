import '../core/json_utils.dart';

/// Catatan riwayat perubahan status sebuah laporan.
class RiwayatStatus {
  const RiwayatStatus({
    required this.id,
    required this.status,
    this.keterangan,
    this.createdAt,
  });

  final int id;
  final String status;
  final String? keterangan;
  final DateTime? createdAt;

  factory RiwayatStatus.fromJson(Map<String, dynamic> json) {
    return RiwayatStatus(
      id: parseInt(json['id']),
      status: parseString(json['status']),
      keterangan: json['keterangan']?.toString(),
      createdAt: parseDate(json['created_at']),
    );
  }
}
