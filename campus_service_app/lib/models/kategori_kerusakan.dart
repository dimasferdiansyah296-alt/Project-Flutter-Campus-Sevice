import '../core/json_utils.dart';

/// Kategori kerusakan fasilitas.
class KategoriKerusakan {
  const KategoriKerusakan({
    required this.id,
    required this.namaKategori,
    this.deskripsi,
    this.jumlahLaporan = 0,
  });

  final int id;
  final String namaKategori;
  final String? deskripsi;
  final int jumlahLaporan;

  factory KategoriKerusakan.fromJson(Map<String, dynamic> json) {
    return KategoriKerusakan(
      id: parseInt(json['id']),
      namaKategori: parseString(json['nama_kategori']),
      deskripsi: json['deskripsi']?.toString(),
      jumlahLaporan: parseInt(json['laporan_count']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nama_kategori': namaKategori,
        'deskripsi': deskripsi,
      };
}
