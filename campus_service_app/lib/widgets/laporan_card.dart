import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../models/laporan.dart';
import '../theme/app_theme.dart';
import 'status_badge.dart';

/// Kartu ringkasan sebuah laporan untuk ditampilkan pada daftar.
class LaporanCard extends StatelessWidget {
  const LaporanCard({
    super.key,
    required this.laporan,
    this.onTap,
    this.tampilkanPelapor = false,
  });

  final Laporan laporan;
  final VoidCallback? onTap;
  final bool tampilkanPelapor;

  @override
  Widget build(BuildContext context) {
    final warna = AppTheme.statusColor(laporan.status);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: warna.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(AppTheme.statusIcon(laporan.status), color: warna),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          laporan.judul,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, height: 1.3),
                        ),
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            const Icon(Icons.place_outlined, size: 13, color: Colors.grey),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                laporan.fasilitas?.namaFasilitas ?? '-',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: Colors.grey.shade700, fontSize: 12.5),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusBadge(laporan.status, compact: true),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  _chip(Icons.category_outlined, laporan.kategori?.namaKategori ?? '-'),
                  _chip(Icons.photo_outlined, '${laporan.foto.length} foto'),
                  if (tampilkanPelapor && laporan.user != null)
                    _chip(Icons.person_outline, laporan.user!.nama),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'Dilaporkan ${formatTanggalWaktu(laporan.createdAt)}',
                style: TextStyle(color: Colors.grey.shade500, fontSize: 11.5),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F3F9),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.grey.shade700),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 11.5, color: Colors.grey.shade800)),
        ],
      ),
    );
  }
}
