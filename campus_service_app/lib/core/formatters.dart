/// Pemformatan tanggal dan waktu dalam Bahasa Indonesia.
const List<String> _namaBulan = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

String _dua(int value) => value.toString().padLeft(2, '0');

/// Contoh keluaran: 26 November 2026.
String formatTanggal(DateTime? date) {
  if (date == null) return '-';
  final local = date.toLocal();
  return '${local.day} ${_namaBulan[local.month - 1]} ${local.year}';
}

/// Contoh keluaran: 26 Nov 2026, 14:05.
String formatTanggalWaktu(DateTime? date) {
  if (date == null) return '-';
  final local = date.toLocal();
  return '${local.day} ${_namaBulan[local.month - 1].substring(0, 3)} ${local.year}, '
      '${_dua(local.hour)}:${_dua(local.minute)}';
}

/// Contoh keluaran: 14:05.
String formatJam(DateTime? date) {
  if (date == null) return '-';
  final local = date.toLocal();
  return '${_dua(local.hour)}:${_dua(local.minute)}';
}
