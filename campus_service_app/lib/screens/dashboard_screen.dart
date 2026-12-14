import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/api_client.dart';
import '../models/dashboard_data.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/laporan_card.dart';
import 'laporan_detail_screen.dart';
import 'laporan_list_screen.dart';

/// Dashboard pengaduan: ringkasan jumlah laporan per status dan laporan terbaru.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => DashboardScreenState();
}

class DashboardScreenState extends State<DashboardScreen> {
  DashboardData? _data;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await ApiService.instance.getDashboard();
      if (!mounted) return;
      setState(() {
        _data = data;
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
        _error = 'Tidak dapat memuat data dashboard.';
        _loading = false;
      });
    }
  }

  void _bukaStatus(String status) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => LaporanListScreen(initialStatus: status, judul: 'Laporan $status'),
      ),
    );
  }

  Future<void> _bukaDetail(int id) async {
    final berubah = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => LaporanDetailScreen(laporanId: id)),
    );
    if (berubah == true) load();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _buildBody(auth),
    );
  }

  Widget _buildBody(AuthProvider auth) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return ErrorRetry(message: _error!, onRetry: load);
    }

    final data = _data!;
    final user = auth.user;

    return RefreshIndicator(
      onRefresh: load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        children: [
          _header(user?.nama ?? '-', auth.isAdmin),
          const SizedBox(height: 16),
          if (auth.isAdmin) ...[
            Row(
              children: [
                Expanded(
                  child: _statKecil(
                    Icons.apartment_outlined,
                    'Total Fasilitas',
                    '${data.totalFasilitas ?? 0}',
                    AppTheme.secondary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _statKecil(
                    Icons.category_outlined,
                    'Total Kategori',
                    '${data.totalKategori ?? 0}',
                    AppTheme.statusDiproses,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
          _kartuTotal(data.totalLaporan, auth.isAdmin),
          const SizedBox(height: 16),
          const Text('Ringkasan Status',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          _gridStatus(data.ringkasanStatus),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Laporan Terbaru',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
              TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const LaporanListScreen(judul: 'Semua Laporan')),
                ),
                child: const Text('Lihat semua'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (data.laporanTerbaru.isEmpty)
            const EmptyState(
              icon: Icons.inbox_outlined,
              title: 'Belum ada laporan',
              message: 'Laporan yang masuk akan tampil di sini.',
            )
          else
            Column(
              children: [
                for (final laporan in data.laporanTerbaru)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: LaporanCard(
                      laporan: laporan,
                      tampilkanPelapor: auth.isAdmin,
                      onTap: () => _bukaDetail(laporan.id),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _header(String nama, bool isAdmin) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primary, AppTheme.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: Colors.white24,
            child: Text(
              nama.isEmpty ? '?' : nama.substring(0, 1).toUpperCase(),
              style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Halo, $nama',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isAdmin ? 'Admin Pengelola' : 'Mahasiswa / Pelapor',
                    style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statKecil(IconData icon, String label, String nilai, Color warna) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: warna.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: warna, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(nilai, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                  Text(label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _kartuTotal(int total, bool isAdmin) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.assignment_outlined, color: AppTheme.primary, size: 26),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('$total', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
                  Text(
                    isAdmin ? 'Total laporan seluruh pengguna' : 'Total laporan saya',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12.5),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _gridStatus(Map<String, int> ringkasan) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final lebar = constraints.maxWidth;
        final kolom = lebar > 640 ? 5 : (lebar > 400 ? 3 : 2);
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final status in [
              'Menunggu',
              'Diverifikasi',
              'Diproses',
              'Selesai',
              'Ditolak',
            ])
              SizedBox(
                width: (lebar - (kolom - 1) * 12) / kolom,
                child: _kartuStatus(status, ringkasan[status] ?? 0),
              ),
          ],
        );
      },
    );
  }

  Widget _kartuStatus(String status, int jumlah) {
    final warna = AppTheme.statusColor(status);
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => _bukaStatus(status),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(AppTheme.statusIcon(status), color: warna, size: 22),
              const SizedBox(height: 10),
              Text('$jumlah', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: warna)),
              const SizedBox(height: 2),
              Text(
                status,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade700, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
