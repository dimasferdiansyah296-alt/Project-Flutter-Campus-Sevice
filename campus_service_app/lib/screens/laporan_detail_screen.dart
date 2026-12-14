import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/api_client.dart';
import '../core/formatters.dart';
import '../models/laporan.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/snack.dart';
import '../widgets/status_badge.dart';
import 'laporan_form_screen.dart';

/// Halaman detail laporan: deskripsi, foto, riwayat status, dan verifikasi.
class LaporanDetailScreen extends StatefulWidget {
  const LaporanDetailScreen({super.key, required this.laporanId});

  final int laporanId;

  @override
  State<LaporanDetailScreen> createState() => _LaporanDetailScreenState();
}

class _LaporanDetailScreenState extends State<LaporanDetailScreen> {
  Laporan? _laporan;
  bool _loading = true;
  bool _berubah = false;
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
      final laporan = await ApiService.instance.getLaporanDetail(widget.laporanId);
      if (!mounted) return;
      setState(() {
        _laporan = laporan;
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
        _error = 'Tidak dapat memuat detail laporan.';
        _loading = false;
      });
    }
  }

  Future<void> _ubah() async {
    final diperbarui = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => LaporanFormScreen(laporan: _laporan)),
    );
    if (diperbarui == true) {
      _berubah = true;
      _muat();
    }
  }

  Future<void> _hapus() async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Laporan'),
        content: const Text('Laporan ini akan dihapus permanen. Lanjutkan?'),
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
      await ApiService.instance.deleteLaporan(widget.laporanId);
      if (!mounted) return;
      showSnack(context, 'Laporan berhasil dihapus.');
      Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (!mounted) return;
      showSnack(context, error.message, error: true);
    } catch (_) {
      if (!mounted) return;
      showSnack(context, 'Gagal menghapus laporan.', error: true);
    }
  }

  Future<void> _verifikasi() async {
    final laporan = _laporan!;
    String status = laporan.status == 'Menunggu' ? 'Diverifikasi' : laporan.status;
    final catatanController = TextEditingController();

    final dikirim = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Verifikasi & Ubah Status',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text('Tetapkan status penanganan laporan ini.',
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 12.5)),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: status,
                    decoration: const InputDecoration(labelText: 'Status Baru'),
                    items: [
                      for (final item in Laporan.daftarStatus)
                        DropdownMenuItem(value: item, child: Text(item)),
                    ],
                    onChanged: (value) => setSheetState(() => status = value ?? status),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: catatanController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Catatan (opsional)',
                      hintText: 'Alasan status atau keterangan tindak lanjut.',
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: () => Navigator.pop(sheetContext, true),
                    icon: const Icon(Icons.check),
                    label: const Text('Simpan Perubahan Status'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    if (dikirim != true) return;

    try {
      await ApiService.instance.verifikasiLaporan(
        widget.laporanId,
        statusBaru: status,
        catatan: catatanController.text.trim().isEmpty ? null : catatanController.text.trim(),
      );
      if (!mounted) return;
      showSnack(context, 'Status laporan diperbarui.');
      _berubah = true;
      _muat();
    } on ApiException catch (error) {
      if (!mounted) return;
      showSnack(context, error.message, error: true);
    } catch (_) {
      if (!mounted) return;
      showSnack(context, 'Gagal memperbarui status.', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) Navigator.of(context).pop(_berubah);
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Detail Laporan'),
          actions: [
            if (_laporan != null && auth.isAdmin)
              IconButton(
                tooltip: 'Verifikasi',
                onPressed: _verifikasi,
                icon: const Icon(Icons.fact_check_outlined),
              ),
          ],
        ),
        body: _buildBody(auth),
      ),
    );
  }

  Widget _buildBody(AuthProvider auth) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) return ErrorRetry(message: _error!, onRetry: _muat);

    final laporan = _laporan!;
    final pemilik = laporan.userId == auth.user?.id;
    final bisaDiubah = pemilik && laporan.bisaDiubah;

    return RefreshIndicator(
      onRefresh: _muat,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      StatusBadge(laporan.status),
                      const Spacer(),
                      Text('#${laporan.id}', style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(laporan.judul,
                      style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, height: 1.3)),
                  const SizedBox(height: 16),
                  _baris(Icons.place_outlined, 'Fasilitas',
                      '${laporan.fasilitas?.namaFasilitas ?? '-'} • ${laporan.fasilitas?.lokasi ?? '-'}'),
                  _baris(Icons.category_outlined, 'Kategori', laporan.kategori?.namaKategori ?? '-'),
                  if (auth.isAdmin)
                    _baris(Icons.person_outline, 'Pelapor', laporan.user?.nama ?? '-'),
                  _baris(Icons.schedule, 'Dibuat', formatTanggalWaktu(laporan.createdAt)),
                  _baris(Icons.update, 'Diperbarui', formatTanggalWaktu(laporan.updatedAt)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const _JudulBagian('Deskripsi'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(laporan.deskripsi, style: const TextStyle(height: 1.5)),
            ),
          ),
          const SizedBox(height: 18),
          _JudulBagian('Foto Bukti (${laporan.foto.length})'),
          if (laporan.foto.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    Icon(Icons.image_not_supported_outlined, color: Colors.grey.shade500),
                    const SizedBox(width: 10),
                    Text('Tidak ada foto bukti.', style: TextStyle(color: Colors.grey.shade600)),
                  ],
                ),
              ),
            )
          else
            SizedBox(
              height: 116,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: laporan.foto.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final foto = laporan.foto[index];
                  return GestureDetector(
                    onTap: () => _lihatFoto(foto.urlFoto),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        foto.urlFoto,
                        width: 116,
                        height: 116,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          width: 116,
                          height: 116,
                          color: const Color(0xFFEDF1F7),
                          child: Icon(Icons.broken_image_outlined, color: Colors.grey.shade500),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          const SizedBox(height: 18),
          const _JudulBagian('Riwayat Status'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: laporan.riwayatStatus.isEmpty
                  ? Text('Belum ada riwayat.', style: TextStyle(color: Colors.grey.shade600))
                  : Column(
                      children: [
                        for (var i = 0; i < laporan.riwayatStatus.length; i++)
                          _itemRiwayat(
                            laporan.riwayatStatus[i].status,
                            laporan.riwayatStatus[i].keterangan,
                            formatTanggalWaktu(laporan.riwayatStatus[i].createdAt),
                            terakhir: i == laporan.riwayatStatus.length - 1,
                          ),
                      ],
                    ),
            ),
          ),
          if (laporan.verifikasi.isNotEmpty) ...[
            const SizedBox(height: 18),
            _JudulBagian('Catatan Verifikasi Admin'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    for (final verifikasi in laporan.verifikasi)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                StatusBadge(verifikasi.statusBaru, compact: true),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    verifikasi.admin?.nama ?? 'Admin',
                                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                                  ),
                                ),
                                Text(formatTanggal(verifikasi.createdAt),
                                    style: TextStyle(color: Colors.grey.shade500, fontSize: 11.5)),
                              ],
                            ),
                            if (verifikasi.catatan != null && verifikasi.catatan!.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 6, left: 2),
                                child: Text(verifikasi.catatan!,
                                    style: const TextStyle(height: 1.4, fontSize: 13)),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
          if (bisaDiubah) ...[
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      foregroundColor: AppTheme.danger,
                      side: const BorderSide(color: AppTheme.danger),
                    ),
                    onPressed: _hapus,
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Hapus'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _ubah,
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Ubah'),
                  ),
                ),
              ],
            ),
          ] else if (auth.isAdmin) ...[
            const SizedBox(height: 24),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                foregroundColor: AppTheme.danger,
                side: const BorderSide(color: AppTheme.danger),
              ),
              onPressed: _hapus,
              icon: const Icon(Icons.delete_outline),
              label: const Text('Hapus Laporan'),
            ),
          ],
          if (auth.isAdmin) ...[
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _verifikasi,
              icon: const Icon(Icons.fact_check_outlined),
              label: const Text('Verifikasi / Ubah Status'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _baris(IconData icon, String label, String nilai) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: Colors.grey.shade600),
          const SizedBox(width: 8),
          SizedBox(
            width: 84,
            child: Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
          ),
          Expanded(
            child: Text(nilai, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, height: 1.35)),
          ),
        ],
      ),
    );
  }

  Widget _itemRiwayat(String status, String? keterangan, String waktu, {required bool terakhir}) {
    final warna = AppTheme.statusColor(status);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 13,
                height: 13,
                margin: const EdgeInsets.only(top: 3),
                decoration: BoxDecoration(color: warna, shape: BoxShape.circle),
              ),
              if (!terakhir)
                Expanded(
                  child: Container(width: 2, color: const Color(0xFFE0E6EF)),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: terakhir ? 0 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(status, style: TextStyle(fontWeight: FontWeight.w700, color: warna, fontSize: 13.5)),
                      const Spacer(),
                      Text(waktu, style: TextStyle(color: Colors.grey.shade500, fontSize: 11.5)),
                    ],
                  ),
                  if (keterangan != null && keterangan.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(keterangan,
                          style: TextStyle(color: Colors.grey.shade700, fontSize: 12.5, height: 1.4)),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _lihatFoto(String url) {
    showDialog<void>(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          children: [
            InteractiveViewer(
              child: Image.network(
                url,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const Padding(
                  padding: EdgeInsets.all(40),
                  child: Icon(Icons.broken_image_outlined, color: Colors.white54, size: 48),
                ),
              ),
            ),
            Positioned(
              right: 6,
              top: 6,
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _JudulBagian extends StatelessWidget {
  const _JudulBagian(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(text, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
    );
  }
}
