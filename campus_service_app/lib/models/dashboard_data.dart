import '../core/json_utils.dart';
import 'laporan.dart';

/// Ringkasan data dashboard pengaduan.
class DashboardData {
  const DashboardData({
    required this.totalLaporan,
    required this.ringkasanStatus,
    required this.laporanTerbaru,
    this.totalFasilitas,
    this.totalKategori,
    this.notifikasiBelumDibaca = 0,
  });

  final int totalLaporan;
  final Map<String, int> ringkasanStatus;
  final List<Laporan> laporanTerbaru;
  final int? totalFasilitas;
  final int? totalKategori;
  final int notifikasiBelumDibaca;

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    final ringkasan = <String, int>{};
    if (json['ringkasan_status'] is Map) {
      (json['ringkasan_status'] as Map).forEach((key, value) {
        ringkasan[key.toString()] = parseInt(value);
      });
    }

    return DashboardData(
      totalLaporan: parseInt(json['total_laporan']),
      ringkasanStatus: ringkasan,
      laporanTerbaru: (json['laporan_terbaru'] as List? ?? const [])
          .map((e) => Laporan.fromJson((e as Map).cast<String, dynamic>()))
          .toList(),
      totalFasilitas: json['total_fasilitas'] == null ? null : parseInt(json['total_fasilitas']),
      totalKategori: json['total_kategori'] == null ? null : parseInt(json['total_kategori']),
      notifikasiBelumDibaca: parseInt(json['notifikasi_belum_dibaca']),
    );
  }
}
