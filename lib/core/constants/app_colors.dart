import 'package:flutter/material.dart';

/// Kumpulan warna resmi aplikasi SilaseZ.
///
/// Jangan hardcode warna di widget manapun, selalu gunakan class ini
/// atau `Theme.of(context)` agar konsisten dan mudah di-maintain.
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF4D9960);
  static const Color secondary = Color(0xFF6EBF83);

  static const Color darkGreen = Color(0xFF00695C);

  static const Color background = Color(0xFFF8F8F8);

  static const Color white = Colors.white;
  static const Color black = Colors.black;

  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);

  static const Color border = Color(0xFFD9D9D9);

  static const Color error = Color(0xFFD32F2F);
  static const Color errorBackground = Color(0xFFFDECEA);

  static const Color success = Color(0xFF388E3C);
  static const Color warning = Color(0xFFF9A825);
}
