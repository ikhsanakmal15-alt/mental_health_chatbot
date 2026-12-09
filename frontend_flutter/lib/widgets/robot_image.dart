import 'package:flutter/material.dart';

import '../core/constants/app_assets.dart';
import '../core/constants/app_colors.dart';

/// Gambar maskot robot. Bila file gambar belum ada, otomatis memakai ikon
/// robot bawaan sehingga aplikasi tidak error.
class RobotImage extends StatelessWidget {
  final double size;
  final BoxFit fit;

  const RobotImage({super.key, required this.size, this.fit = BoxFit.contain});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      AppAssets.robot,
      width: size,
      height: size,
      fit: fit,
      errorBuilder: (_, __, ___) => Icon(
        Icons.smart_toy_rounded,
        size: size * 0.8,
        color: AppColors.primary,
      ),
    );
  }
}

/// Avatar bulat berisi wajah robot (header, bubble chat, dll.).
class RobotAvatar extends StatelessWidget {
  final double size;
  final bool ring;

  const RobotAvatar({super.key, this.size = 44, this.ring = true});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.10),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: [Color(0xFF3A2D8F), Color(0xFF241B63)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: ring
            ? Border.all(
                color: AppColors.primaryLight.withValues(alpha: 0.55),
                width: size * 0.04)
            : null,
        boxShadow: ring ? AppColors.softShadow : null,
      ),
      child: ClipOval(
        child: Image.asset(
          AppAssets.robot,
          fit: BoxFit.cover,
          alignment: const Alignment(0, -0.75), // fokus ke wajah robot
          errorBuilder: (_, __, ___) => Icon(
            Icons.smart_toy_rounded,
            size: size * 0.55,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}
