import 'package:flutter/material.dart';

/// Warna dan tema aplikasi. Ganti nilai di sini agar sesuai desain Figma.
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF8B4513); // cokelat batik
  static const Color accent = Color(0xFFE0A526); // emas
  static const Color background = Color(0xFFFFF8EE); // krem
}

class AppTheme {
  AppTheme._();

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      secondary: AppColors.accent,
      surface: AppColors.background,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
      ),
    );
  }
}
