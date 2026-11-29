import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Ukuran dan gaya teks bersama agar semua layar konsisten.
class AppSpace {
  AppSpace._();
  static const double xs = 6;
  static const double sm = 10;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;

  /// Padding horizontal standar semua layar.
  static const double page = 20;
}

class AppRadius {
  AppRadius._();
  static const double chip = 14;
  static const double card = 20;
  static const double hero = 26;
}

class AppText {
  AppText._();

  static const TextStyle h1 = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 1.25,
  );

  static const TextStyle h2 = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 18,
    fontWeight: FontWeight.w700,
    height: 1.3,
  );

  static const TextStyle title = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 15.5,
    fontWeight: FontWeight.w600,
    height: 1.3,
  );

  static const TextStyle body = TextStyle(
    color: AppColors.textSecondary,
    fontSize: 14,
    height: 1.55,
  );

  static const TextStyle caption = TextStyle(
    color: AppColors.textMuted,
    fontSize: 12,
    height: 1.4,
  );

  static const TextStyle eyebrow = TextStyle(
    color: AppColors.primaryLight,
    fontSize: 11.5,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.6,
  );
}
