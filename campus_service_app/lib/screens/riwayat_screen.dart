import 'package:flutter/material.dart';

import '../core/api_client.dart';
import '../models/laporan.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/laporan_card.dart';
import 'laporan_detail_screen.dart';

/// Riwayat pengaduan milik pengguna beserta jejak perubahan status.
class RiwayatScreen extends StatefulWidget {
  const RiwayatScreen({super.key});

  @override
  State<RiwayatScreen> createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends State<RiwayatScreen> {
  final List<Laporan> _items = [];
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
      final result = await ApiService.instance.getLaporan(perPage: 50);
      if (!mounted) return;
      setState(() {
        _items
          ..clear()
          ..addAll(result.items);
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
        _error = 'Tidak dapat memuat riwayat pengaduan.';
        _loading = false;
      });
    }
  }

  int _hitung(String status) => _items.where((item) => item.status == status).length;

  Future<void> _bukaDetail(int id) async {
    final berubah = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => LaporanDetailScreen(laporanId: id)),
    );
    if (berubah == true) _muat();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Pengaduan'),
        actions: [
          IconButton(onPressed: _muat, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: RefreshIndicator(onRefresh: _muat, child: _buildBody()),
    );
  }

  Widget _buildBody() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) return ErrorRetry(message: _error!, onRetry: _muat);

    if (_items.isEmpty) {
      return ListView(
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.12),
          const EmptyState(
            icon: Icons.history,
            title: 'Belum ada riwayat',
            message: 'Laporan yang Anda buat akan tersimpan dan tampil di sini beserta perubahan statusnya.',
          ),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Total laporan saya',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _kotak('${_items.length}', 'Semua', AppTheme.primary)),
                    const SizedBox(width: 10),
                    Expanded(child: _kotak('${_hitung('Diproses')}', 'Diproses', AppTheme.statusDiproses)),
                    const SizedBox(width: 10),
                    Expanded(child: _kotak('${_hitung('Selesai')}', 'Selesai', AppTheme.statusSelesai)),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text('Seluruh laporan Anda',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        for (final laporan in _items)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: LaporanCard(laporan: laporan, onTap: () => _bukaDetail(laporan.id)),
          ),
      ],
    );
  }

  Widget _kotak(String nilai, String label, Color warna) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
        color: warna.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(nilai, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: warna)),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(fontSize: 11.5, color: Colors.grey.shade700)),
        ],
      ),
    );
  }
}
