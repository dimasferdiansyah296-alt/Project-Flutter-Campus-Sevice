import 'package:campus_service_app/core/formatters.dart';
import 'package:campus_service_app/models/laporan.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formatTanggal menampilkan tanggal dalam Bahasa Indonesia', () {
    expect(formatTanggal(DateTime(2026, 11, 26)), '26 November 2026');
  });

  test('Laporan.fromJson membaca status dan relasi dasar', () {
    final laporan = Laporan.fromJson({
      'id': 1,
      'judul': 'Lampu mati',
      'deskripsi': 'Lampu ruang kelas mati total.',
      'status': 'Menunggu',
      'fasilitas_id': 2,
      'kategori_id': 3,
      'user_id': 4,
      'foto': [],
      'fasilitas': {'id': 2, 'nama_fasilitas': 'Ruang Kelas A101', 'lokasi': 'Gedung A'},
    });

    expect(laporan.judul, 'Lampu mati');
    expect(laporan.status, 'Menunggu');
    expect(laporan.bisaDiubah, isTrue);
    expect(laporan.fasilitas?.lokasi, 'Gedung A');
  });
}
