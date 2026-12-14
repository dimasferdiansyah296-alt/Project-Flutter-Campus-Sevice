import 'package:flutter/material.dart';

import '../core/api_client.dart';
import '../core/formatters.dart';
import '../models/notifikasi.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/snack.dart';
import 'laporan_detail_screen.dart';

/// Daftar notifikasi perkembangan laporan untuk pengguna.
class NotifikasiScreen extends StatefulWidget {
  const NotifikasiScreen({super.key, this.onUnreadChanged});

  /// Dipanggil saat jumlah notifikasi belum dibaca berubah.
  final ValueChanged<int>? onUnreadChanged;

  @override
  State<NotifikasiScreen> createState() => NotifikasiScreenState();
}

class NotifikasiScreenState extends State<NotifikasiScreen> {
  final List<Notifikasi> _items = [];
  int _belumDibaca = 0;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    muat();
  }

  Future<void> muat() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await ApiService.instance.getNotifikasi(page: 1);
      if (!mounted) return;
      setState(() {
        _items
          ..clear()
          ..addAll(result.notifikasi.items);
        _belumDibaca = result.belumDibaca;
        _loading = false;
      });
      widget.onUnreadChanged?.call(_belumDibaca);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Tidak dapat memuat notifikasi.';
        _loading = false;
      });
    }
  }

  Future<void> _tandaiSemua() async {
    try {
      await ApiService.instance.markSemuaNotifikasiRead();
      if (!mounted) return;
      showSnack(context, 'Semua notifikasi ditandai sudah dibaca.');
      muat();
    } catch (_) {
      if (!mounted) return;
      showSnack(context, 'Gagal menandai notifikasi.', error: true);
    }
  }

  Future<void> _bukaNotifikasi(Notifikasi notifikasi) async {
    if (!notifikasi.isRead) {
      try {
        await ApiService.instance.markNotifikasiRead(notifikasi.id);
      } catch (_) {
        // Abaikan kegagalan penandaan.
      }
    }

    if (!mounted) return;
    if (notifikasi.laporanId == null) {
      muat();
      return;
    }

    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => LaporanDetailScreen(laporanId: notifikasi.laporanId!)),
    );
    if (mounted) muat();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifikasi'),
        actions: [
          if (_belumDibaca > 0)
            IconButton(
              tooltip: 'Tandai semua dibaca',
              onPressed: _tandaiSemua,
              icon: const Icon(Icons.done_all),
            ),
        ],
      ),
      body: RefreshIndicator(onRefresh: muat, child: _buildBody()),
    );
  }

  Widget _buildBody() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) return ErrorRetry(message: _error!, onRetry: muat);

    if (_items.isEmpty) {
      return ListView(
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.12),
          const EmptyState(
            icon: Icons.notifications_none,
            title: 'Belum ada notifikasi',
            message: 'Pemberitahuan perkembangan status laporan Anda akan tampil di sini.',
          ),
        ],
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      itemCount: _items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final notifikasi = _items[index];
        return Card(
          color: notifikasi.isRead ? Colors.white : const Color(0xFFEAF1FB),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => _bukaNotifikasi(notifikasi),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.notifications_active_outlined,
                        color: AppTheme.primary, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                notifikasi.judul,
                                style: TextStyle(
                                  fontWeight: notifikasi.isRead ? FontWeight.w600 : FontWeight.w800,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            if (!notifikasi.isRead)
                              Container(
                                width: 9,
                                height: 9,
                                decoration: const BoxDecoration(
                                    color: AppTheme.danger, shape: BoxShape.circle),
                              ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text(
                          notifikasi.pesan,
                          style: TextStyle(color: Colors.grey.shade700, fontSize: 12.8, height: 1.4),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          formatTanggalWaktu(notifikasi.createdAt),
                          style: TextStyle(color: Colors.grey.shade500, fontSize: 11.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
