import 'package:flutter/material.dart';

/// Palet warna MindCare (satu sumber untuk seluruh aplikasi).
///
/// Prinsip: satu warna utama (ungu), satu warna aksen lembut (teal),
/// permukaan gelap bertingkat, dan beberapa warna pendukung yang
/// hanya dipakai sebagai penanda kategori.
class AppColors {
  AppColors._();

  // ---------------- PRIMARY ----------------
  static const Color primary = Color(0xFF7C4DFF);
  static const Color primaryLight = Color(0xFFB388FF);
  static const Color primaryDeep = Color(0xFF5B3FD9);
  static const Color secondary = Color(0xFFB388FF);

  // ---------------- BACKGROUND / SURFACE ----------------
  static const Color background = Color(0xFF0A0B1A);
  static const Color surface = Color(0xFF13142A);
  static const Color card = Color(0xFF181A33);
  static const Color surfaceTint = Color(0xFF1E1A3F);

  static const Color onPrimary = Colors.white;

  // ---------------- TEXT ----------------
  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Color(0xB3FFFFFF); // 70%
  static const Color textMuted = Color(0x73FFFFFF); // 45%

  // ---------------- ACCENT (penanda kategori) ----------------
  static const Color accentTeal = Color(0xFF5EDBD5);
  static const Color accentAmber = Color(0xFFFFC857);
  static const Color accentGreen = Color(0xFF7DDC91);
  static const Color accentRose = Color(0xFFFF8FA3);
  static const Color accentBlue = Color(0xFF7FB2FF);

  // ---------------- STATUS ----------------
  static const Color success = Color(0xFF34C759);
  static const Color warning = Color(0xFFFFC107);
  static const Color error = Color(0xFFFF4D4F);

  // ---------------- CHAT ----------------
  static const Color userBubble = Color(0xFF7C4DFF);
  static const Color botBubble = Color(0xFF181A33);

  // ---------------- GLASS / BORDER ----------------
  static const Color glass = Color(0x0FFFFFFF); // 6%
  static const Color border = Color(0x14FFFFFF); // 8%
  static const Color divider = Color(0x0DFFFFFF); // 5%

  // ---------------- GRADIENT ----------------
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF7C4DFF), Color(0xFFB388FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient softGlowGradient = LinearGradient(
    colors: [Color(0xFF7C4DFF), Color(0xFF3A2A6A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ---------------- TAMBAHAN TEMA UNGU GELAP ----------------
  static const Color surfaceHigh = Color(0xFF211F45);
  static const Color backgroundTop = Color(0xFF1B1546);
  static const Color backgroundBottom = Color(0xFF0A0B1A);

  static const LinearGradient pageGradient = LinearGradient(
    colors: [backgroundTop, backgroundBottom],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient heroGradient = LinearGradient(
    colors: [Color(0xFF6B45F0), Color(0xFF3A2A8A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static List<BoxShadow> softShadow = [
    BoxShadow(
      color: const Color(0xFF7C4DFF).withValues(alpha: 0.14),
      blurRadius: 18,
      offset: const Offset(0, 6),
    ),
  ];
}
