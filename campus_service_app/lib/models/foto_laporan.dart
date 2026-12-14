import '../core/json_utils.dart';

/// Berkas foto bukti kerusakan.
class FotoLaporan {
  const FotoLaporan({
    required this.id,
    required this.laporanId,
    required this.pathFoto,
    this.urlFoto = '',
  });

  final int id;
  final int laporanId;
  final String pathFoto;
  final String urlFoto;

  factory FotoLaporan.fromJson(Map<String, dynamic> json) {
    return FotoLaporan(
      id: parseInt(json['id']),
      laporanId: parseInt(json['laporan_id']),
      pathFoto: parseString(json['path_foto']),
      urlFoto: parseString(json['url_foto']),
    );
  }
}
