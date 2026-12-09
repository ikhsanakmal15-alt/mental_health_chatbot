import 'package:flutter/material.dart';

import '../../core/constants/app_assets.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_style.dart';
import '../../widgets/app_widgets.dart';
import '../../widgets/robot_image.dart';
import '../../widgets/service_card.dart';
import 'chat_screen.dart';

/// Menu "Chat AI": sapaan robot + pilihan layanan (Informasi / Konsultasi).
/// Kartu layanan sengaja dibuat tipis (ringkas) agar tidak memakan layar.
class ChatLandingScreen extends StatelessWidget {
  const ChatLandingScreen({super.key});

  void _open(BuildContext context, String service) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ChatScreen(initialService: service)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: AppBackground(
        child: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(AppSpace.page, 12, AppSpace.page, 24),
            children: [
              _header(),
              const SizedBox(height: 18),
              FadeSlideIn(child: _greeting()),
              const SizedBox(height: 22),
              const Text('Pilih Layanan Chat', style: AppText.h2),
              const SizedBox(height: 12),
              FadeSlideIn(
                index: 1,
                child: ServiceCard(
                  title: 'Informasi',
                  subtitle: 'Penjelasan, tips, dan edukasi seputar kesehatan mental',
                  icon: Icons.menu_book_rounded,
                  imageAsset: AppAssets.serviceInfo,
                  color: AppColors.primary,
                  onTap: () => _open(context, 'Informasi'),
                ),
              ),
              const SizedBox(height: 10),
              FadeSlideIn(
                index: 2,
                child: ServiceCard(
                  title: 'Konsultasi',
                  subtitle: 'Ceritakan perasaanmu, dapatkan dukungan awal dan saran',
                  icon: Icons.favorite_rounded,
                  imageAsset: AppAssets.serviceConsult,
                  color: AppColors.accentRose,
                  onTap: () => _open(context, 'Konsultasi'),
                ),
              ),
              const SizedBox(height: 18),
              _studentArt(),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------
  // HEADER
  // ---------------------------------------------------------
  Widget _header() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(26),
        boxShadow: AppColors.softShadow,
      ),
      child: const Row(
        children: [
          RobotAvatar(size: 54),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MindCare AI',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Layanan Informasi & Konsultasi\nKesehatan Mental Mahasiswa',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------
  // ROBOT + BUBBLE SAPAAN
  // ---------------------------------------------------------
  Widget _greeting() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const RobotImage(size: 128),
        const SizedBox(width: 6),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(22),
              boxShadow: AppColors.softShadow,
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Halo! 👋',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Aku MindCare AI. Siap menemani kamu kapan saja. '
                  'Stres, cemas, atau butuh informasi seputar kesehatan '
                  'mental? Yuk, mulai chat! 💜',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12.5,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _studentArt() {
    return Center(
      child: Image.asset(
        AppAssets.student,
        height: 150,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
      ),
    );
  }
}
