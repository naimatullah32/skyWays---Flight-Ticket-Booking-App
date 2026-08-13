import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ---------- Brand ----------
  static const Color primary = Color(0xFF0D2A54);      // Midnight Blue
  static const Color primaryLight = Color(0xFF1B4B8F);
  static const Color primaryDark = Color(0xFF06172F);

  static const Color accent = Color(0xFFF5A623);       // Amber / Boarding Pass
  static const Color accentSoft = Color(0xFFFFF3DF);

  // ---------- Status ----------
  static const Color success = Color(0xFF1DB954);
  static const Color error = Color(0xFFE53935);
  static const Color warning = Color(0xFFFFA000);
  static const Color info = Color(0xFF2196F3);

  // ---------- Light Theme ----------
  static const Color lightBackground = Color(0xFFF6F8FC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightTextPrimary = Color(0xFF0D1B2A);
  static const Color lightTextSecondary = Color(0xFF6B7A90);
  static const Color lightBorder = Color(0xFFE3E8EF);
  static const Color lightField = Color(0xFFF1F4F9);

  // ---------- Dark Theme ----------
  static const Color darkBackground = Color(0xFF0A1220);
  static const Color darkSurface = Color(0xFF121C2E);
  static const Color darkCard = Color(0xFF16223A);
  static const Color darkTextPrimary = Color(0xFFF2F5FA);
  static const Color darkTextSecondary = Color(0xFF97A5BC);
  static const Color darkBorder = Color(0xFF243247);
  static const Color darkField = Color(0xFF1A2740);

  // ---------- Gradients ----------
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0D2A54), Color(0xFF1B4B8F)],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFFF5A623), Color(0xFFFFC46B)],
  );

  // ---------- Misc ----------
  static const Color shadow = Color(0x140D2A54);
  static const Color transparent = Colors.transparent;
}