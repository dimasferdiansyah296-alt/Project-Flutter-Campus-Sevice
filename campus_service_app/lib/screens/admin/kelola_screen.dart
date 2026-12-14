import 'package:flutter/material.dart';

import 'fasilitas_manage_screen.dart';
import 'kategori_manage_screen.dart';

/// Halaman kelola data master untuk admin (fasilitas dan kategori kerusakan).
class KelolaScreen extends StatelessWidget {
  const KelolaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Kelola Data'),
          bottom: const TabBar(
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(text: 'Fasilitas', icon: Icon(Icons.apartment_outlined, size: 20)),
              Tab(text: 'Kategori', icon: Icon(Icons.category_outlined, size: 20)),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            FasilitasManageScreen(embedded: true),
            KategoriManageScreen(embedded: true),
          ],
        ),
      ),
    );
  }
}
