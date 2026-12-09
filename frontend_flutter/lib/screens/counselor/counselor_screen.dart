import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_style.dart';
import '../../widgets/app_widgets.dart';
import '../../widgets/robot_image.dart';

class CounselorScreen extends StatelessWidget {
  const CounselorScreen({super.key});

  static const String _waNumber = "6287827912460";

  /// ================= BUKA LINK =================
  Future<void> _open(BuildContext context, String link) async {
    final ok = await launchUrl(
      Uri.parse(link),
      mode: LaunchMode.externalApplication,
    );
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Tidak dapat membuka tautan")),
      );
    }
  }

  Future<void> openWhatsApp(BuildContext context, String phone) =>
      _open(context, "https://wa.me/$phone");

  Future<void> openInstagram(BuildContext context) =>
      _open(context, "https://www.instagram.com/upa_bk_unm/");

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: AppBackground(
        child: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
                AppSpace.page, 8, AppSpace.page, 32),
            children: [
              /// ================= TOP BAR =================
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_ios_new_rounded,
                        size: 20),
                  ),
                  const Text(
                    "Bantuan Konselor",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              /// ================= HERO =================
              FadeSlideIn(child: _hero()),
              const SizedBox(height: 14),

              /// ================= MOTIVASI =================
              FadeSlideIn(index: 1, child: _quote()),

              const SizedBox(height: 26),
              const Text("Hubungi Konselor", style: AppText.h2),
              const SizedBox(height: 12),

              /// ================= KONSELOR =================
              FadeSlideIn(
                index: 2,
                child: _CounselorCard(
                  name: "Konselor Kampus",
                  specialization: "Kesehatan Mental Mahasiswa",
                  icon: Icons.person_rounded,
                  color: AppColors.primary,
                  onTap: () => openWhatsApp(context, _waNumber),
                ),
              ),
              const SizedBox(height: 12),
              FadeSlideIn(
                index: 3,
                child: _CounselorCard(
                  name: "Psikolog Universitas",
                  specialization: "Konseling Akademik & Emosi",
                  icon: Icons.psychology_alt_rounded,
                  color: AppColors.accentTeal,
                  onTap: () => openWhatsApp(context, _waNumber),
                ),
              ),

              const SizedBox(height: 26),
              const Text("Kanal Lainnya", style: AppText.h2),
              const SizedBox(height: 12),

              /// ================= INSTAGRAM =================
              _instagram(context),
              const SizedBox(height: 12),

              /// ================= INFO KAMPUS =================
              _campusInfo(),

              const SizedBox(height: 18),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  "Jika kamu merasa dalam keadaan darurat atau ingin menyakiti diri sendiri, segera hubungi orang terdekat atau layanan darurat setempat.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11.5,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  Widget _hero() {
    return Container(
      clipBehavior: Clip.antiAlias,
      padding: const EdgeInsets.fromLTRB(20, 20, 12, 20),
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.38),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.support_agent_rounded,
                          color: Colors.white, size: 15),
                      SizedBox(width: 6),
                      Text(
                        "Layanan Konseling",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  "Butuh Teman Bicara? 🌿",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "Konselor siap membantu kamu menghadapi stres dan tekanan akademik.",
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 12.5,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          const RobotImage(size: 112),
        ],
      ),
    );
  }

  Widget _quote() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("💜", style: TextStyle(fontSize: 22)),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              "Tidak apa-apa meminta bantuan. Berbicara adalah langkah berani menuju pemulihan mental.",
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13.5,
                height: 1.5,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _instagram(BuildContext context) {
    return GestureDetector(
      onTap: () => openInstagram(context),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            const IconTile(
              icon: Icons.camera_alt_rounded,
              color: AppColors.accentRose,
              size: 46,
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Instagram", style: AppText.caption),
                  SizedBox(height: 3),
                  Text(
                    "@upa_bk_unm",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.open_in_new_rounded,
                  color: AppColors.primaryLight, size: 18),
            ),
          ],
        ),
      ),
    );
  }

  Widget _campusInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconTile(
            icon: Icons.location_on_rounded,
            color: AppColors.accentAmber,
            size: 46,
          ),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Datang Langsung",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  "Bagi mahasiswa yang ingin berkonsultasi bisa datang langsung ke ruang UPT Layanan BK di lantai 12 Menara Pinisi UNM pada hari/jam kerja.",
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12.5,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// ================= CARD KONSELOR =================
class _CounselorCard extends StatelessWidget {
  final String name;
  final String specialization;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _CounselorCard({
    required this.name,
    required this.specialization,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
        boxShadow: AppColors.softShadow,
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [color, color.withValues(alpha: 0.55)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Icon(icon, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TagPill(label: specialization, color: color),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: onTap,
              icon: const Icon(Icons.chat_rounded, size: 19),
              label: const Text(
                "Chat WhatsApp",
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
