import '../core/json_utils.dart';

/// Data fasilitas kampus.
class Fasilitas {
  const Fasilitas({
    required this.id,
    required this.namaFasilitas,
    required this.lokasi,
    this.deskripsi,
    this.jumlahLaporan = 0,
  });

  final int id;
  final String namaFasilitas;
  final String lokasi;
  final String? deskripsi;
  final int jumlahLaporan;

  factory Fasilitas.fromJson(Map<String, dynamic> json) {
    return Fasilitas(
      id: parseInt(json['id']),
      namaFasilitas: parseString(json['nama_fasilitas']),
      lokasi: parseString(json['lokasi']),
      deskripsi: json['deskripsi']?.toString(),
      jumlahLaporan: parseInt(json['laporan_count']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nama_fasilitas': namaFasilitas,
        'lokasi': lokasi,
        'deskripsi': deskripsi,
      };
}
