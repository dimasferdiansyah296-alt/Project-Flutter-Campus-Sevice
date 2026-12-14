import 'package:flutter/material.dart';

import '../../core/api_client.dart';
import '../../models/fasilitas.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/snack.dart';

/// Kelola data fasilitas (tambah, ubah, hapus, lihat) untuk admin.
class FasilitasManageScreen extends StatefulWidget {
  const FasilitasManageScreen({super.key, this.embedded = false});

  /// Bila true, layar ini dipakai di dalam TabBar tanpa Scaffold sendiri.
  final bool embedded;

  @override
  State<FasilitasManageScreen> createState() => _FasilitasManageScreenState();
}

class _FasilitasManageScreenState extends State<FasilitasManageScreen> {
  final List<Fasilitas> _items = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await ApiService.instance.getFasilitas();
      if (!mounted) return;
      setState(() {
        _items
          ..clear()
          ..addAll(data);
        _loading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Tidak dapat memuat data fasilitas.';
        _loading = false;
      });
    }
  }

  Future<void> _form({Fasilitas? fasilitas}) async {
    final namaController = TextEditingController(text: fasilitas?.namaFasilitas ?? '');
    final lokasiController = TextEditingController(text: fasilitas?.lokasi ?? '');
    final deskripsiController = TextEditingController(text: fasilitas?.deskripsi ?? '');
    final formKey = GlobalKey<FormState>();

    final disimpan = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(fasilitas == null ? 'Tambah Fasilitas' : 'Ubah Fasilitas',
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                const SizedBox(height: 16),
                TextFormField(
                  controller: namaController,
                  decoration: const InputDecoration(labelText: 'Nama Fasilitas'),
                  validator: (value) =>
                      (value == null || value.trim().isEmpty) ? 'Nama wajib diisi.' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: lokasiController,
                  decoration: const InputDecoration(
                      labelText: 'Lokasi', hintText: 'Gedung, lantai, atau area'),
                  validator: (value) =>
                      (value == null || value.trim().isEmpty) ? 'Lokasi wajib diisi.' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: deskripsiController,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Deskripsi (opsional)'),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: () {
                    if (formKey.currentState!.validate()) Navigator.pop(sheetContext, true);
                  },
                  child: const Text('Simpan'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (disimpan != true) return;

    try {
      if (fasilitas == null) {
        await ApiService.instance.createFasilitas(
          namaFasilitas: namaController.text.trim(),
          lokasi: lokasiController.text.trim(),
          deskripsi: deskripsiController.text.trim().isEmpty ? null : deskripsiController.text.trim(),
        );
      } else {
        await ApiService.instance.updateFasilitas(
          fasilitas.id,
          namaFasilitas: namaController.text.trim(),
          lokasi: lokasiController.text.trim(),
          deskripsi: deskripsiController.text.trim().isEmpty ? null : deskripsiController.text.trim(),
        );
      }
      if (!mounted) return;
      showSnack(context, 'Data fasilitas tersimpan.');
      _muat();
    } on ApiException catch (error) {
      if (!mounted) return;
      showSnack(context, error.message, error: true);
    } catch (_) {
      if (!mounted) return;
      showSnack(context, 'Gagal menyimpan fasilitas.', error: true);
    }
  }

  Future<void> _hapus(Fasilitas fasilitas) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Fasilitas'),
        content: Text('Hapus "${fasilitas.namaFasilitas}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.danger),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (konfirmasi != true) return;

    try {
      await ApiService.instance.deleteFasilitas(fasilitas.id);
      if (!mounted) return;
      showSnack(context, 'Fasilitas berhasil dihapus.');
      _muat();
    } on ApiException catch (error) {
      if (!mounted) return;
      showSnack(context, error.message, error: true);
    } catch (_) {
      if (!mounted) return;
      showSnack(context, 'Gagal menghapus fasilitas.', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final body = RefreshIndicator(onRefresh: _muat, child: _buildBody());

    if (widget.embedded) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _form(),
          icon: const Icon(Icons.add),
          label: const Text('Tambah Fasilitas'),
        ),
        body: body,
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Fasilitas')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _form(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Fasilitas'),
      ),
      body: body,
    );
  }

  Widget _buildBody() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) return ErrorRetry(message: _error!, onRetry: _muat);
    if (_items.isEmpty) {
      return ListView(
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.1),
          const EmptyState(
            icon: Icons.apartment_outlined,
            title: 'Belum ada fasilitas',
            message: 'Tambahkan data fasilitas kampus terlebih dahulu.',
          ),
        ],
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      itemCount: _items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final fasilitas = _items[index];
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: AppTheme.secondary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.apartment_outlined, color: AppTheme.secondary, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(fasilitas.namaFasilitas,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.place_outlined, size: 13, color: Colors.grey),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(fasilitas.lokasi,
                                style: TextStyle(color: Colors.grey.shade700, fontSize: 12.5)),
                          ),
                        ],
                      ),
                      if (fasilitas.deskripsi != null && fasilitas.deskripsi!.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(fasilitas.deskripsi!,
                            style: TextStyle(color: Colors.grey.shade600, fontSize: 12, height: 1.35)),
                      ],
                      const SizedBox(height: 8),
                      Text('${fasilitas.jumlahLaporan} laporan',
                          style: TextStyle(color: Colors.grey.shade500, fontSize: 11.5)),
                    ],
                  ),
                ),
                Column(
                  children: [
                    IconButton(
                      tooltip: 'Ubah',
                      onPressed: () => _form(fasilitas: fasilitas),
                      icon: const Icon(Icons.edit_outlined, size: 20),
                    ),
                    IconButton(
                      tooltip: 'Hapus',
                      onPressed: () => _hapus(fasilitas),
                      icon: const Icon(Icons.delete_outline, size: 20, color: AppTheme.danger),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
