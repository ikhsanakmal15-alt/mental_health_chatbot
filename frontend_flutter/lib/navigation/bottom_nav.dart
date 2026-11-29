import 'package:flutter/material.dart';

import '../screens/home/home_screen.dart';
import '../screens/chat/chat_screen.dart';
import '../screens/tips/tips_screen.dart';
import '../screens/history/history_screen.dart';

import '../core/constants/app_colors.dart';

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

class _BottomNavState extends State<BottomNav> {
  int currentIndex = 0;

  late final List<Widget> pages;

  @override
  void initState() {
    super.initState();

    pages = [
      // =====================================================
      // HOME
      // =====================================================

      HomeScreen(
        userName: widget.userName,
        userEmail: widget.userEmail,
      ),

      // =====================================================
      // CHAT
      // =====================================================

      const ChatScreen(),

      // =====================================================
      // TIPS
      // =====================================================

      const TipsScreen(),

      // =====================================================
      // RIWAYAT
      // =====================================================

      const HistoryScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[currentIndex],

      // =====================================================
      // BOTTOM NAVIGATION
      // =====================================================

      bottomNavigationBar: Container(
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(
            alpha: 0.9,
          ),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                alpha: 0.25,
              ),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),

        child: ClipRRect(
          borderRadius: BorderRadius.circular(26),

          child: BottomNavigationBar(
            currentIndex: currentIndex,

            onTap: (index) {
              setState(() {
                currentIndex = index;
              });
            },

            type: BottomNavigationBarType.fixed,

            backgroundColor: Colors.transparent,

            elevation: 0,

            selectedItemColor: AppColors.primaryLight,

            unselectedItemColor: AppColors.textMuted,

            showUnselectedLabels: true,

            selectedFontSize: 12,

            unselectedFontSize: 11,

            items: const [

              // =================================================
              // HOME
              // =================================================

              BottomNavigationBarItem(
                icon: Icon(
                  Icons.home_outlined,
                ),
                activeIcon: Icon(
                  Icons.home,
                ),
                label: "Home",
              ),

              // =================================================
              // CHAT
              // =================================================

              BottomNavigationBarItem(
                icon: Icon(
                  Icons.chat_bubble_outline,
                ),
                activeIcon: Icon(
                  Icons.chat_bubble,
                ),
                label: "Chat",
              ),

              // =================================================
              // TIPS
              // =================================================

              BottomNavigationBarItem(
                icon: Icon(
                  Icons.lightbulb_outline,
                ),
                activeIcon: Icon(
                  Icons.lightbulb,
                ),
                label: "Tips",
              ),

              // =================================================
              // RIWAYAT
              // =================================================

              BottomNavigationBarItem(
                icon: Icon(
                  Icons.history_outlined,
                ),
                activeIcon: Icon(
                  Icons.history,
                ),
                label: "Riwayat",
              ),
            ],
          ),
        ),
      ),
    );
  }
}