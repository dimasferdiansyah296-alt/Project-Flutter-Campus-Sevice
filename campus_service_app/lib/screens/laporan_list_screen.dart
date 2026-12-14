import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/api_client.dart';
import '../models/fasilitas.dart';
import '../models/kategori_kerusakan.dart';
import '../models/laporan.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../widgets/empty_state.dart';
import '../widgets/laporan_card.dart';
import 'laporan_detail_screen.dart';
import 'laporan_form_screen.dart';

/// Daftar laporan dengan pencarian, filter, dan pagination.
class LaporanListScreen extends StatefulWidget {
  const LaporanListScreen({
    super.key,
    this.initialStatus,
    this.judul = 'Daftar Laporan',
    this.showFab = true,
  });

  final String? initialStatus;
  final String judul;
  final bool showFab;

  @override
  State<LaporanListScreen> createState() => LaporanListScreenState();
}

class LaporanListScreenState extends State<LaporanListScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();

  final List<Laporan> _items = [];
  List<KategoriKerusakan> _kategori = [];
  List<Fasilitas> _fasilitas = [];

  String? _status;
  int? _kategoriId;
  int? _fasilitasId;
  String _q = '';

  int _page = 1;
  int _lastPage = 1;
  bool _loading = true;
  bool _memuatLagi = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _status = widget.initialStatus;
    _scrollController.addListener(_onScroll);
    _muatFilter();
    refresh();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 240) {
      _muatLagi();
    }
  }

  Future<void> _muatFilter() async {
    try {
      final results = await Future.wait([
        ApiService.instance.getKategori(),
        ApiService.instance.getFasilitas(),
      ]);
      if (!mounted) return;
      setState(() {
        _kategori = results[0] as List<KategoriKerusakan>;
        _fasilitas = results[1] as List<Fasilitas>;
      });
    } catch (_) {
      // Filter opsional; abaikan bila gagal.
    }
  }

  Future<void> refresh() async {
    setState(() {
      _loading = true;
      _error = null;
      _page = 1;
    });
    try {
      final result = await ApiService.instance.getLaporan(
        q: _q.isEmpty ? null : _q,
        status: _status,
        kategoriId: _kategoriId,
        fasilitasId: _fasilitasId,
        page: 1,
      );
      if (!mounted) return;
      setState(() {
        _items
          ..clear()
          ..addAll(result.items);
        _lastPage = result.lastPage;
        _page = 1;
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
        _error = 'Tidak dapat memuat daftar laporan.';
        _loading = false;
      });
    }
  }

  Future<void> _muatLagi() async {
    if (_memuatLagi || _page >= _lastPage || _loading) return;
    setState(() => _memuatLagi = true);
    try {
      final result = await ApiService.instance.getLaporan(
        q: _q.isEmpty ? null : _q,
        status: _status,
        kategoriId: _kategoriId,
        fasilitasId: _fasilitasId,
        page: _page + 1,
      );
      if (!mounted) return;
      setState(() {
        _items.addAll(result.items);
        _page += 1;
        _lastPage = result.lastPage;
        _memuatLagi = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _memuatLagi = false);
    }
  }

  Future<void> _bukaDetail(int id) async {
    final berubah = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => LaporanDetailScreen(laporanId: id)),
    );
    if (berubah == true) refresh();
  }

  Future<void> _buatLaporan() async {
    final dibuat = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const LaporanFormScreen()),
    );
    if (dibuat == true) refresh();
  }

  bool get _adaFilter => _status != null || _kategoriId != null || _fasilitasId != null;

  void _bukaFilter() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        String? status = _status;
        int? kategoriId = _kategoriId;
        int? fasilitasId = _fasilitasId;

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
                  const Text('Filter Laporan',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String?>(
                    initialValue: status,
                    decoration: const InputDecoration(labelText: 'Status'),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('Semua status')),
                      for (final item in Laporan.daftarStatus)
                        DropdownMenuItem(value: item, child: Text(item)),
                    ],
                    onChanged: (value) => setSheetState(() => status = value),
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<int?>(
                    initialValue: kategoriId,
                    decoration: const InputDecoration(labelText: 'Kategori Kerusakan'),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('Semua kategori')),
                      for (final item in _kategori)
                        DropdownMenuItem(value: item.id, child: Text(item.namaKategori)),
                    ],
                    onChanged: (value) => setSheetState(() => kategoriId = value),
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<int?>(
                    initialValue: fasilitasId,
                    decoration: const InputDecoration(labelText: 'Fasilitas'),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('Semua fasilitas')),
                      for (final item in _fasilitas)
                        DropdownMenuItem(value: item.id, child: Text(item.namaFasilitas)),
                    ],
                    onChanged: (value) => setSheetState(() => fasilitasId = value),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            setState(() {
                              _status = null;
                              _kategoriId = null;
                              _fasilitasId = null;
                            });
                            Navigator.pop(sheetContext);
                            refresh();
                          },
                          child: const Text('Reset'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: () {
                            setState(() {
                              _status = status;
                              _kategoriId = kategoriId;
                              _fasilitasId = fasilitasId;
                            });
                            Navigator.pop(sheetContext);
                            refresh();
                          },
                          child: const Text('Terapkan'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.judul),
        actions: [
          IconButton(
            tooltip: 'Filter',
            onPressed: _bukaFilter,
            icon: Badge(
              isLabelVisible: _adaFilter,
              child: const Icon(Icons.filter_list),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(58),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: (value) {
                _q = value.trim();
                refresh();
              },
              decoration: InputDecoration(
                hintText: 'Cari judul atau deskripsi laporan...',
                prefixIcon: const Icon(Icons.search),
                isDense: true,
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _searchController.clear();
                          _q = '';
                          refresh();
                        },
                      ),
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: widget.showFab && !auth.isAdmin
          ? FloatingActionButton.extended(
              onPressed: _buatLaporan,
              icon: const Icon(Icons.add),
              label: const Text('Buat Laporan'),
            )
          : null,
      body: RefreshIndicator(onRefresh: refresh, child: _buildBody()),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return ErrorRetry(message: _error!, onRetry: refresh);
    }
    if (_items.isEmpty) {
      return ListView(
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.12),
          const EmptyState(
            icon: Icons.assignment_outlined,
            title: 'Tidak ada laporan',
            message: 'Belum ada laporan yang sesuai dengan pencarian atau filter.',
          ),
        ],
      );
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      itemCount: _items.length + 1,
      itemBuilder: (context, index) {
        if (index == _items.length) {
          if (_memuatLagi) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 18),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          if (_page < _lastPage) {
            return const SizedBox(height: 20);
          }
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 18),
            child: Center(
              child: Text('${_items.length} laporan ditampilkan',
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
            ),
          );
        }

        final laporan = _items[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: LaporanCard(
            laporan: laporan,
            tampilkanPelapor: context.read<AuthProvider>().isAdmin,
            onTap: () => _bukaDetail(laporan.id),
          ),
        );
      },
    );
  }
}
