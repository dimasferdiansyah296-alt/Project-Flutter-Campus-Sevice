import 'dart:typed_data';

import '../core/api_client.dart';
import '../core/paginated.dart';
import '../models/dashboard_data.dart';
import '../models/fasilitas.dart';
import '../models/kategori_kerusakan.dart';
import '../models/laporan.dart';
import '../models/notifikasi.dart';
import '../models/user.dart';

/// Berkas yang akan diunggah ke backend.
class UploadFile {
  const UploadFile(this.bytes, {required this.filename, this.mimeType});

  final Uint8List bytes;
  final String filename;
  final String? mimeType;
}

/// Kumpulan endpoint REST API Campus Service.
class ApiService {
  ApiService._();

  static final ApiService instance = ApiService._();

  final ApiClient _client = ApiClient.instance;

  Map<String, dynamic> _asMap(dynamic value) => (value as Map).cast<String, dynamic>();

  // ---------------------------------------------------------------- Autentikasi

  Future<({User user, String token})> login(String email, String password) async {
    final data = _asMap(await _client.post('/login', body: {
      'email': email,
      'password': password,
    }));
    return (
      user: User.fromJson(_asMap(data['user'])),
      token: data['token'].toString(),
    );
  }

  Future<({User user, String token})> register({
    required String nama,
    required String nim,
    required String email,
    required String password,
    required String konfirmasiPassword,
  }) async {
    final data = _asMap(await _client.post('/register', body: {
      'nama': nama,
      'nim': nim,
      'email': email,
      'password': password,
      'password_confirmation': konfirmasiPassword,
    }));
    return (
      user: User.fromJson(_asMap(data['user'])),
      token: data['token'].toString(),
    );
  }

  Future<User> me() async {
    final data = _asMap(await _client.get('/me'));
    return User.fromJson(_asMap(data['user']));
  }

  Future<void> logout() async {
    await _client.post('/logout');
  }

  // -------------------------------------------------------------------- Profil

  Future<User> updateProfile({
    String? nama,
    String? email,
    String? nim,
    String? password,
    String? konfirmasiPassword,
    UploadFile? fotoProfil,
  }) async {
    final fields = <String, dynamic>{};
    if (nama != null) fields['nama'] = nama;
    if (email != null) fields['email'] = email;
    if (nim != null) fields['nim'] = nim;
    if (password != null && password.isNotEmpty) fields['password'] = password;
    if (konfirmasiPassword != null && konfirmasiPassword.isNotEmpty) {
      fields['password_confirmation'] = konfirmasiPassword;
    }

    final files = fotoProfil == null
        ? const <dynamic>[]
        : [
            ApiClient.fotoPart(
              'foto_profil',
              fotoProfil.bytes,
              filename: fotoProfil.filename,
              mimeType: fotoProfil.mimeType,
            ),
          ];

    final data = _asMap(await _client.multipart('/profile', method: 'PUT', fields: fields, files: files.cast()));
    return User.fromJson(_asMap(data['user']));
  }

  // ----------------------------------------------------------------- Dashboard

  Future<DashboardData> getDashboard() async {
    return DashboardData.fromJson(_asMap(await _client.get('/dashboard')));
  }

  // ----------------------------------------------------------------- Fasilitas

  Future<List<Fasilitas>> getFasilitas({String? q}) async {
    final data = await _client.get('/fasilitas', query: {'all': 1, 'q': q});
    return (data as List)
        .map((e) => Fasilitas.fromJson(_asMap(e)))
        .toList();
  }

  Future<Paginated<Fasilitas>> getFasilitasPaged({String? q, int page = 1}) async {
    final data = await _client.get('/fasilitas', query: {'q': q, 'page': page});
    return Paginated.fromJson(data, Fasilitas.fromJson);
  }

  Future<Fasilitas> createFasilitas({
    required String namaFasilitas,
    required String lokasi,
    String? deskripsi,
  }) async {
    final data = _asMap(await _client.post('/fasilitas', body: {
      'nama_fasilitas': namaFasilitas,
      'lokasi': lokasi,
      'deskripsi': deskripsi,
    }));
    return Fasilitas.fromJson(_asMap(data['fasilitas']));
  }

  Future<Fasilitas> updateFasilitas(
    int id, {
    required String namaFasilitas,
    required String lokasi,
    String? deskripsi,
  }) async {
    final data = _asMap(await _client.put('/fasilitas/$id', body: {
      'nama_fasilitas': namaFasilitas,
      'lokasi': lokasi,
      'deskripsi': deskripsi,
    }));
    return Fasilitas.fromJson(_asMap(data['fasilitas']));
  }

  Future<void> deleteFasilitas(int id) async {
    await _client.delete('/fasilitas/$id');
  }

  // ------------------------------------------------------- Kategori kerusakan

  Future<List<KategoriKerusakan>> getKategori({String? q}) async {
    final data = await _client.get('/kategori', query: {'all': 1, 'q': q});
    return (data as List)
        .map((e) => KategoriKerusakan.fromJson(_asMap(e)))
        .toList();
  }

  Future<Paginated<KategoriKerusakan>> getKategoriPaged({String? q, int page = 1}) async {
    final data = await _client.get('/kategori', query: {'q': q, 'page': page});
    return Paginated.fromJson(data, KategoriKerusakan.fromJson);
  }

  Future<KategoriKerusakan> createKategori({required String namaKategori, String? deskripsi}) async {
    final data = _asMap(await _client.post('/kategori', body: {
      'nama_kategori': namaKategori,
      'deskripsi': deskripsi,
    }));
    return KategoriKerusakan.fromJson(_asMap(data['kategori']));
  }

  Future<KategoriKerusakan> updateKategori(
    int id, {
    required String namaKategori,
    String? deskripsi,
  }) async {
    final data = _asMap(await _client.put('/kategori/$id', body: {
      'nama_kategori': namaKategori,
      'deskripsi': deskripsi,
    }));
    return KategoriKerusakan.fromJson(_asMap(data['kategori']));
  }

  Future<void> deleteKategori(int id) async {
    await _client.delete('/kategori/$id');
  }

  // ------------------------------------------------------------------ Laporan

  Future<Paginated<Laporan>> getLaporan({
    String? q,
    String? status,
    int? kategoriId,
    int? fasilitasId,
    int page = 1,
    int perPage = 10,
  }) async {
    final data = await _client.get('/laporan', query: {
      'q': q,
      'status': status,
      'kategori_id': kategoriId,
      'fasilitas_id': fasilitasId,
      'page': page,
      'per_page': perPage,
    });
    return Paginated.fromJson(data, Laporan.fromJson);
  }

  Future<Laporan> getLaporanDetail(int id) async {
    final data = _asMap(await _client.get('/laporan/$id'));
    return Laporan.fromJson(_asMap(data['laporan']));
  }

  Future<Laporan> createLaporan({
    required String judul,
    required String deskripsi,
    required int fasilitasId,
    required int kategoriId,
    List<UploadFile> foto = const [],
  }) async {
    final data = _asMap(await _client.multipart('/laporan', fields: {
      'judul': judul,
      'deskripsi': deskripsi,
      'fasilitas_id': fasilitasId,
      'kategori_id': kategoriId,
    }, files: [
      for (final file in foto)
        ApiClient.fotoPart('foto[]', file.bytes, filename: file.filename, mimeType: file.mimeType),
    ]));
    return Laporan.fromJson(_asMap(data['laporan']));
  }

  Future<Laporan> updateLaporan(
    int id, {
    required String judul,
    required String deskripsi,
    required int fasilitasId,
    required int kategoriId,
    List<UploadFile> fotoBaru = const [],
    List<int> hapusFoto = const [],
  }) async {
    final fields = <String, dynamic>{
      'judul': judul,
      'deskripsi': deskripsi,
      'fasilitas_id': fasilitasId,
      'kategori_id': kategoriId,
    };
    for (var i = 0; i < hapusFoto.length; i++) {
      fields['hapus_foto[$i]'] = hapusFoto[i];
    }

    final data = _asMap(await _client.multipart('/laporan/$id', method: 'PUT', fields: fields, files: [
      for (final file in fotoBaru)
        ApiClient.fotoPart('foto[]', file.bytes, filename: file.filename, mimeType: file.mimeType),
    ]));
    return Laporan.fromJson(_asMap(data['laporan']));
  }

  Future<void> deleteLaporan(int id) async {
    await _client.delete('/laporan/$id');
  }

  // --------------------------------------------------------------- Verifikasi

  Future<Laporan> verifikasiLaporan(int id, {required String statusBaru, String? catatan}) async {
    final data = _asMap(await _client.post('/laporan/$id/verifikasi', body: {
      'status_baru': statusBaru,
      'catatan': catatan,
    }));
    return Laporan.fromJson(_asMap(data['laporan']));
  }

  // ---------------------------------------------------------------- Notifikasi

  Future<({int belumDibaca, Paginated<Notifikasi> notifikasi})> getNotifikasi({
    bool unreadOnly = false,
    int page = 1,
  }) async {
    final data = _asMap(await _client.get('/notifikasi', query: {
      if (unreadOnly) 'unread': 1,
      'page': page,
    }));
    return (
      belumDibaca: (data['belum_dibaca'] as num?)?.toInt() ?? 0,
      notifikasi: Paginated.fromJson(data['notifikasi'], Notifikasi.fromJson),
    );
  }

  Future<void> markNotifikasiRead(int id) async {
    await _client.patch('/notifikasi/$id/read');
  }

  Future<void> markSemuaNotifikasiRead() async {
    await _client.patch('/notifikasi/read-all');
  }
}
