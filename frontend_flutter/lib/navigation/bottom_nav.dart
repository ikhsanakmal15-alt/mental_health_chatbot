import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../screens/chat/chat_landing_screen.dart';
import '../screens/history/history_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/tips/tips_screen.dart';

class BottomNav extends StatefulWidget {
  final String userName;
  final String userEmail;

  const BottomNav({
    super.key,
    required this.userName,
    required this.userEmail,
  });

  @override
  State<BottomNav> createState() => _BottomNavState();
}

class _NavItem {
  final String label;
  final IconData icon;
  final IconData activeIcon;

  const _NavItem(this.label, this.icon, this.activeIcon);
}

class _BottomNavState extends State<BottomNav> {
  int currentIndex = 0;

  // Urutan mengikuti mockup: Beranda, Chat AI, Riwayat, Tips, Profil.
  static const List<_NavItem> items = [
    _NavItem('Beranda', Icons.home_outlined, Icons.home_rounded),
    _NavItem('Chat AI', Icons.chat_bubble_outline_rounded,
        Icons.chat_bubble_rounded),
    _NavItem('Riwayat', Icons.access_time_rounded, Icons.access_time_filled_rounded),
    _NavItem('Tips', Icons.lightbulb_outline_rounded, Icons.lightbulb_rounded),
    _NavItem('Profil', Icons.person_outline_rounded, Icons.person_rounded),
  ];

  Widget _page() {
    switch (currentIndex) {
      case 0:
        return HomeScreen(
          userName: widget.userName,
          userEmail: widget.userEmail,
          onOpenTab: (i) => setState(() => currentIndex = i),
        );
      case 1:
        return const ChatLandingScreen();
      case 2:
        return const HistoryScreen();
      case 3:
        return const TipsScreen();
      default:
        return ProfileScreen(
          userName: widget.userName,
          userEmail: widget.userEmail,
          showBack: false,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      extendBody: false,
      body: _page(),
      bottomNavigationBar: _buildBar(),
    );
  }

  Widget _buildBar() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 24,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 10, 8, 8),
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(child: _buildItem(i)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildItem(int i) {
    final item = items[i];
    final active = currentIndex == i;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => currentIndex = i),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            width: active ? 58 : 40,
            height: 36,
            decoration: BoxDecoration(
              color: active ? AppColors.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(18),
              boxShadow: active
                  ? [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.30),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            child: Icon(
              active ? item.activeIcon : item.icon,
              size: 23,
              color: active ? Colors.white : AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            item.label,
            maxLines: 1,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              color: active ? AppColors.primaryLight : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
