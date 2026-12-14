import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import 'admin/kelola_screen.dart';
import 'dashboard_screen.dart';
import 'laporan_form_screen.dart';
import 'laporan_list_screen.dart';
import 'notifikasi_screen.dart';
import 'profil_screen.dart';
import 'riwayat_screen.dart';

/// Kerangka utama setelah login: navigasi bawah dan akses fitur sesuai peran.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final _dashboardKey = GlobalKey<DashboardScreenState>();
  final _laporanKey = GlobalKey<LaporanListScreenState>();
  final _notifikasiKey = GlobalKey<NotifikasiScreenState>();

  int _index = 0;
  int _belumDibaca = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _muatUnread());
  }

  Future<void> _muatUnread() async {
    try {
      final hasil = await ApiService.instance.getNotifikasi(page: 1);
      if (!mounted) return;
      setState(() => _belumDibaca = hasil.belumDibaca);
    } catch (_) {
      // Diabaikan bila gagal memuat jumlah notifikasi.
    }
  }

  void _pilihTab(int index) {
    setState(() => _index = index);
    if (index == 0) _dashboardKey.currentState?.load();
    if (index == 1) _laporanKey.currentState?.refresh();
    if (index == 3) _notifikasiKey.currentState?.muat();
  }

  Future<void> _buatLaporan() async {
    final dibuat = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const LaporanFormScreen()),
    );
    if (dibuat == true) {
      _dashboardKey.currentState?.load();
      _laporanKey.currentState?.refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isAdmin = auth.isAdmin;

    final screens = <Widget>[
      DashboardScreen(key: _dashboardKey),
      LaporanListScreen(
        key: _laporanKey,
        judul: isAdmin ? 'Semua Laporan' : 'Laporan Saya',
        showFab: false,
      ),
      if (isAdmin) const KelolaScreen() else const RiwayatScreen(),
      NotifikasiScreen(
        key: _notifikasiKey,
        onUnreadChanged: (jumlah) {
          if (mounted) setState(() => _belumDibaca = jumlah);
        },
      ),
      const ProfilScreen(),
    ];

    final tampilkanFab = !isAdmin && (_index == 0 || _index == 1);

    return Scaffold(
      body: IndexedStack(index: _index, children: screens),
      floatingActionButton: tampilkanFab
          ? FloatingActionButton.extended(
              onPressed: _buatLaporan,
              icon: const Icon(Icons.add),
              label: const Text('Buat Laporan'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _pilihTab,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          const NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            selectedIcon: Icon(Icons.assignment),
            label: 'Laporan',
          ),
          if (isAdmin)
            const NavigationDestination(
              icon: Icon(Icons.tune_outlined),
              selectedIcon: Icon(Icons.tune),
              label: 'Kelola',
            )
          else
            const NavigationDestination(
              icon: Icon(Icons.history_outlined),
              selectedIcon: Icon(Icons.history),
              label: 'Riwayat',
            ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: _belumDibaca > 0,
              label: Text('$_belumDibaca'),
              child: const Icon(Icons.notifications_none),
            ),
            selectedIcon: Badge(
              isLabelVisible: _belumDibaca > 0,
              label: Text('$_belumDibaca'),
              child: const Icon(Icons.notifications),
            ),
            label: 'Notifikasi',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
