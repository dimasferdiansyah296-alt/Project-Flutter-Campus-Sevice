import 'package:flutter/material.dart';

/// Palet warna dan tema aplikasi Campus Service.
class AppTheme {
  AppTheme._();

  static const Color primary = Color(0xFF1D5FA8);
  static const Color primaryDark = Color(0xFF134070);
  static const Color secondary = Color(0xFF2E9E8F);
  static const Color background = Color(0xFFF4F6FA);
  static const Color surface = Colors.white;
  static const Color danger = Color(0xFFD64545);

  static const Color statusMenunggu = Color(0xFFF29B18);
  static const Color statusDiverifikasi = Color(0xFF2F80ED);
  static const Color statusDiproses = Color(0xFF7B5BD6);
  static const Color statusSelesai = Color(0xFF2E9E5B);
  static const Color statusDitolak = Color(0xFFD64545);

  /// Warna latar & teks untuk sebuah status laporan.
  static Color statusColor(String status) {
    switch (status) {
      case 'Menunggu':
        return statusMenunggu;
      case 'Diverifikasi':
        return statusDiverifikasi;
      case 'Diproses':
        return statusDiproses;
      case 'Selesai':
        return statusSelesai;
      case 'Ditolak':
        return statusDitolak;
      default:
        return Colors.grey;
    }
  }

  static IconData statusIcon(String status) {
    switch (status) {
      case 'Menunggu':
        return Icons.hourglass_empty;
      case 'Diverifikasi':
        return Icons.verified_outlined;
      case 'Diproses':
        return Icons.build_outlined;
      case 'Selesai':
        return Icons.check_circle_outline;
      case 'Ditolak':
        return Icons.cancel_outlined;
      default:
        return Icons.info_outline;
    }
  }

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: primary,
      primary: primary,
      secondary: secondary,
      brightness: Brightness.light,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      appBarTheme: const AppBarTheme(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFD5DCE8)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFD5DCE8)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primary, width: 1.6),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: surface,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: primary.withValues(alpha: 0.12),
        elevation: 3,
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
