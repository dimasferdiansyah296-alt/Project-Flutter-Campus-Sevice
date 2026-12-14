import 'package:flutter/material.dart';

import '../../core/api_client.dart';
import '../../models/kategori_kerusakan.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/snack.dart';

/// Kelola data kategori kerusakan (tambah, ubah, hapus, lihat) untuk admin.
class KategoriManageScreen extends StatefulWidget {
  const KategoriManageScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<KategoriManageScreen> createState() => _KategoriManageScreenState();
}

class _KategoriManageScreenState extends State<KategoriManageScreen> {
  final List<KategoriKerusakan> _items = [];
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
      final data = await ApiService.instance.getKategori();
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
        _error = 'Tidak dapat memuat data kategori.';
        _loading = false;
      });
    }
  }

  Future<void> _form({KategoriKerusakan? kategori}) async {
    final namaController = TextEditingController(text: kategori?.namaKategori ?? '');
    final deskripsiController = TextEditingController(text: kategori?.deskripsi ?? '');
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
                Text(kategori == null ? 'Tambah Kategori' : 'Ubah Kategori',
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                const SizedBox(height: 16),
                TextFormField(
                  controller: namaController,
                  decoration: const InputDecoration(
                      labelText: 'Nama Kategori', hintText: 'Contoh: Kelistrikan'),
                  validator: (value) =>
                      (value == null || value.trim().isEmpty) ? 'Nama kategori wajib diisi.' : null,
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
      if (kategori == null) {
        await ApiService.instance.createKategori(
          namaKategori: namaController.text.trim(),
          deskripsi: deskripsiController.text.trim().isEmpty ? null : deskripsiController.text.trim(),
        );
      } else {
        await ApiService.instance.updateKategori(
          kategori.id,
          namaKategori: namaController.text.trim(),
          deskripsi: deskripsiController.text.trim().isEmpty ? null : deskripsiController.text.trim(),
        );
      }
      if (!mounted) return;
      showSnack(context, 'Data kategori tersimpan.');
      _muat();
    } on ApiException catch (error) {
      if (!mounted) return;
      showSnack(context, error.message, error: true);
    } catch (_) {
      if (!mounted) return;
      showSnack(context, 'Gagal menyimpan kategori.', error: true);
    }
  }

  Future<void> _hapus(KategoriKerusakan kategori) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Kategori'),
        content: Text('Hapus kategori "${kategori.namaKategori}"?'),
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
      await ApiService.instance.deleteKategori(kategori.id);
      if (!mounted) return;
      showSnack(context, 'Kategori berhasil dihapus.');
      _muat();
    } on ApiException catch (error) {
      if (!mounted) return;
      showSnack(context, error.message, error: true);
    } catch (_) {
      if (!mounted) return;
      showSnack(context, 'Gagal menghapus kategori.', error: true);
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
          label: const Text('Tambah Kategori'),
        ),
        body: body,
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Kategori')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _form(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Kategori'),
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
            icon: Icons.category_outlined,
            title: 'Belum ada kategori',
            message: 'Tambahkan kategori kerusakan terlebih dahulu.',
          ),
        ],
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      itemCount: _items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final kategori = _items[index];
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: AppTheme.statusDiproses.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.category_outlined,
                      color: AppTheme.statusDiproses, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(kategori.namaKategori,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
                      if (kategori.deskripsi != null && kategori.deskripsi!.isNotEmpty) ...[
                        const SizedBox(height: 5),
                        Text(kategori.deskripsi!,
                            style: TextStyle(color: Colors.grey.shade600, fontSize: 12.5, height: 1.35)),
                      ],
                      const SizedBox(height: 8),
                      Text('${kategori.jumlahLaporan} laporan',
                          style: TextStyle(color: Colors.grey.shade500, fontSize: 11.5)),
                    ],
                  ),
                ),
                Column(
                  children: [
                    IconButton(
                      tooltip: 'Ubah',
                      onPressed: () => _form(kategori: kategori),
                      icon: const Icon(Icons.edit_outlined, size: 20),
                    ),
                    IconButton(
                      tooltip: 'Hapus',
                      onPressed: () => _hapus(kategori),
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
