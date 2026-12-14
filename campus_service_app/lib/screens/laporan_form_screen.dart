import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../core/api_client.dart';
import '../models/fasilitas.dart';
import '../models/kategori_kerusakan.dart';
import '../models/laporan.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/snack.dart';

/// Foto yang dipilih pengguna sebelum dikirim ke server.
class _FotoTerpilih {
  _FotoTerpilih({required this.bytes, required this.filename, this.mimeType});
  final Uint8List bytes;
  final String filename;
  final String? mimeType;
}

/// Form membuat laporan baru atau mengubah laporan yang masih berstatus Menunggu.
class LaporanFormScreen extends StatefulWidget {
  const LaporanFormScreen({super.key, this.laporan});

  final Laporan? laporan;

  bool get modeEdit => laporan != null;

  @override
  State<LaporanFormScreen> createState() => _LaporanFormScreenState();
}

class _LaporanFormScreenState extends State<LaporanFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _judulController = TextEditingController();
  final _deskripsiController = TextEditingController();
  final _picker = ImagePicker();

  List<Fasilitas> _fasilitas = [];
  List<KategoriKerusakan> _kategori = [];
  int? _fasilitasId;
  int? _kategoriId;

  final List<_FotoTerpilih> _fotoBaru = [];
  final Set<int> _hapusFoto = {};

  bool _memuat = true;
  bool _menyimpan = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final laporan = widget.laporan;
    if (laporan != null) {
      _judulController.text = laporan.judul;
      _deskripsiController.text = laporan.deskripsi;
      _fasilitasId = laporan.fasilitasId;
      _kategoriId = laporan.kategoriId;
    }
    _muatMaster();
  }

  @override
  void dispose() {
    _judulController.dispose();
    _deskripsiController.dispose();
    super.dispose();
  }

  Future<void> _muatMaster() async {
    setState(() {
      _memuat = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        ApiService.instance.getFasilitas(),
        ApiService.instance.getKategori(),
      ]);
      if (!mounted) return;
      setState(() {
        _fasilitas = results[0] as List<Fasilitas>;
        _kategori = results[1] as List<KategoriKerusakan>;
        _memuat = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _memuat = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Tidak dapat memuat data fasilitas dan kategori.';
        _memuat = false;
      });
    }
  }

  String? _mimeFromName(String name) {
    final lower = name.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) return 'image/jpeg';
    if (lower.endsWith('.webp')) return 'image/webp';
    if (lower.endsWith('.gif')) return 'image/gif';
    return 'image/jpeg';
  }

  Future<void> _pilihFoto() async {
    try {
      final hasil = await _picker.pickMultiImage(imageQuality: 70, maxWidth: 1600);
      if (hasil.isEmpty) return;
      final daftar = <_FotoTerpilih>[];
      for (final file in hasil) {
        final bytes = await file.readAsBytes();
        daftar.add(_FotoTerpilih(
          bytes: bytes,
          filename: file.name,
          mimeType: _mimeFromName(file.name),
        ));
      }
      setState(() => _fotoBaru.addAll(daftar));
    } catch (_) {
      if (!mounted) return;
      showSnack(context, 'Gagal memilih foto.', error: true);
    }
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    if (_fasilitasId == null || _kategoriId == null) {
      showSnack(context, 'Pilih fasilitas dan kategori kerusakan.', error: true);
      return;
    }

    setState(() => _menyimpan = true);
    try {
      if (widget.modeEdit) {
        await ApiService.instance.updateLaporan(
          widget.laporan!.id,
          judul: _judulController.text.trim(),
          deskripsi: _deskripsiController.text.trim(),
          fasilitasId: _fasilitasId!,
          kategoriId: _kategoriId!,
          fotoBaru: [
            for (final foto in _fotoBaru)
              UploadFile(foto.bytes, filename: foto.filename, mimeType: foto.mimeType),
          ],
          hapusFoto: _hapusFoto.toList(),
        );
      } else {
        await ApiService.instance.createLaporan(
          judul: _judulController.text.trim(),
          deskripsi: _deskripsiController.text.trim(),
          fasilitasId: _fasilitasId!,
          kategoriId: _kategoriId!,
          foto: [
            for (final foto in _fotoBaru)
              UploadFile(foto.bytes, filename: foto.filename, mimeType: foto.mimeType),
          ],
        );
      }

      if (!mounted) return;
      showSnack(context, widget.modeEdit ? 'Laporan berhasil diperbarui.' : 'Laporan berhasil dibuat.');
      Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (!mounted) return;
      showSnack(context, error.message, error: true);
    } catch (_) {
      if (!mounted) return;
      showSnack(context, 'Gagal menyimpan laporan.', error: true);
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.modeEdit ? 'Ubah Laporan' : 'Buat Laporan')),
      body: _memuat
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? ErrorRetry(message: _error!, onRetry: _muatMaster)
              : Form(
                  key: _formKey,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                    children: [
                      const _Label('Judul Laporan'),
                      TextFormField(
                        controller: _judulController,
                        maxLength: 150,
                        decoration: const InputDecoration(hintText: 'Contoh: Lampu kelas mati'),
                        validator: (value) => (value == null || value.trim().isEmpty)
                            ? 'Judul wajib diisi.'
                            : null,
                      ),
                      const SizedBox(height: 6),
                      const _Label('Fasilitas'),
                      DropdownButtonFormField<int>(
                        initialValue: _fasilitasId,
                        isExpanded: true,
                        decoration: const InputDecoration(hintText: 'Pilih fasilitas'),
                        items: [
                          for (final item in _fasilitas)
                            DropdownMenuItem(
                              value: item.id,
                              child: Text('${item.namaFasilitas} — ${item.lokasi}',
                                  overflow: TextOverflow.ellipsis),
                            ),
                        ],
                        onChanged: (value) => setState(() => _fasilitasId = value),
                        validator: (value) => value == null ? 'Fasilitas wajib dipilih.' : null,
                      ),
                      const SizedBox(height: 16),
                      const _Label('Kategori Kerusakan'),
                      DropdownButtonFormField<int>(
                        initialValue: _kategoriId,
                        isExpanded: true,
                        decoration: const InputDecoration(hintText: 'Pilih kategori'),
                        items: [
                          for (final item in _kategori)
                            DropdownMenuItem(
                              value: item.id,
                              child: Text(item.namaKategori, overflow: TextOverflow.ellipsis),
                            ),
                        ],
                        onChanged: (value) => setState(() => _kategoriId = value),
                        validator: (value) => value == null ? 'Kategori wajib dipilih.' : null,
                      ),
                      const SizedBox(height: 16),
                      const _Label('Deskripsi Kerusakan'),
                      TextFormField(
                        controller: _deskripsiController,
                        maxLines: 5,
                        decoration: const InputDecoration(
                          hintText: 'Jelaskan kondisi kerusakan secara singkat dan jelas.',
                        ),
                        validator: (value) => (value == null || value.trim().isEmpty)
                            ? 'Deskripsi wajib diisi.'
                            : null,
                      ),
                      const SizedBox(height: 18),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const _Label('Foto Bukti'),
                          TextButton.icon(
                            onPressed: _pilihFoto,
                            icon: const Icon(Icons.add_a_photo_outlined, size: 18),
                            label: const Text('Tambah'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      _bagianFoto(),
                      const SizedBox(height: 26),
                      FilledButton.icon(
                        onPressed: _menyimpan ? null : _simpan,
                        icon: _menyimpan
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : const Icon(Icons.send),
                        label: Text(_menyimpan ? 'Menyimpan...' : 'Kirim Laporan'),
                      ),
                    ],
                  ),
                ),
    );
  }

  Widget _bagianFoto() {
    final fotoLama = widget.laporan?.foto.where((f) => !_hapusFoto.contains(f.id)).toList() ?? [];

    if (fotoLama.isEmpty && _fotoBaru.isEmpty) {
      return InkWell(
        onTap: _pilihFoto,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 120,
          decoration: BoxDecoration(
            color: const Color(0xFFF0F3F9),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFD5DCE8)),
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.image_outlined, size: 34, color: Colors.grey.shade500),
                const SizedBox(height: 8),
                Text('Ketuk untuk memilih foto bukti',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12.5)),
              ],
            ),
          ),
        ),
      );
    }

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final foto in fotoLama)
          _thumb(
            Image.network(foto.urlFoto, fit: BoxFit.cover),
            badge: 'Tersimpan',
            onHapus: () => setState(() => _hapusFoto.add(foto.id)),
          ),
        for (final foto in _fotoBaru)
          _thumb(
            Image.memory(foto.bytes, fit: BoxFit.cover),
            badge: 'Baru',
            onHapus: () => setState(() => _fotoBaru.remove(foto)),
          ),
      ],
    );
  }

  Widget _thumb(Widget image, {required String badge, required VoidCallback onHapus}) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(width: 104, height: 104, child: image),
        ),
        Positioned(
          left: 4,
          top: 4,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: badge == 'Baru' ? AppTheme.secondary : Colors.black54,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(badge, style: const TextStyle(color: Colors.white, fontSize: 10)),
          ),
        ),
        Positioned(
          right: 2,
          top: 2,
          child: InkWell(
            onTap: onHapus,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
              child: const Icon(Icons.close, color: Colors.white, size: 14),
            ),
          ),
        ),
      ],
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
    );
  }
}
