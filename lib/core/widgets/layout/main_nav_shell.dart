import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'dart:ui';
import 'package:glucare_app/core/constants/app_colors.dart';
import 'package:glucare_app/ui/screens/home/dashboard_screen.dart';
import 'package:glucare_app/ui/screens/analysis/analysis_screen.dart';
import 'package:glucare_app/ui/screens/program/program_screen.dart';
import 'package:glucare_app/ui/screens/progress/progress_screen.dart';
import 'package:glucare_app/ui/screens/profile/profile_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:glucare_app/logic/services/notification_service.dart';

/// Shell navigasi utama yang membungkus 5 tab utama.
/// Menggunakan IndexedStack agar state setiap tab dipertahankan
/// dan perpindahan tab terasa instan tanpa animasi push/pop.
class MainNavShell extends StatefulWidget {
  final int initialIndex;
  const MainNavShell({super.key, this.initialIndex = 0});

  @override
  State<MainNavShell> createState() => _MainNavShellState();
}

class _MainNavShellState extends State<MainNavShell> {
  late int _currentIndex;
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
    _checkInactivityReminder();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _checkInactivityReminder() async {
    final prefs = await SharedPreferences.getInstance();
    final isOn = prefs.getBool('is_daily_reminder_on') ?? false;
    if (isOn) {
      await NotificationService().cancelDailyReminder();
      await NotificationService().scheduleDailyReminder();
    }
  }

  void _switchToTab(int index) {
    if (index != _currentIndex && index >= 0 && index < 5) {
      setState(() => _currentIndex = index);
      _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
      );
    }
  }

  // Daftar 5 halaman tab utama
  List<Widget> get _pages => [
    DashboardContent(onGoToProgram: () => _switchToTab(2)),
    const AnalysisContent(),
    const ProgramScreen(),
    const ProgressScreen(),
    const ProfileContent(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // PageView untuk memberikan animasi geser saat pindah tab
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(), // Cegah geser manual dengan jari agar rapi
        onPageChanged: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        children: _pages,
      ),

      // Bottom nav persistent
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: Colors.grey,
          selectedFontSize: 11.0,
          unselectedFontSize: 10.0,
          elevation: 0, // Using container shadow instead
          currentIndex: _currentIndex,
          onTap: (index) {
            if (index != _currentIndex) {
              setState(() => _currentIndex = index);
              _pageController.animateToPage(
                index,
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeOutCubic,
              );
            }
          },
          items: [
            BottomNavigationBarItem(
              icon: const HugeIcon(icon: HugeIcons.strokeRoundedHome01, color: Colors.grey, size: 24),
              activeIcon: const HugeIcon(icon: HugeIcons.strokeRoundedHome01, color: AppColors.primary, size: 24),
              label: "Beranda",
            ),
            BottomNavigationBarItem(
              icon: const HugeIcon(icon: HugeIcons.strokeRoundedStethoscope, color: Colors.grey, size: 24),
              activeIcon: const HugeIcon(icon: HugeIcons.strokeRoundedStethoscope, color: AppColors.primary, size: 24),
              label: "Analisis",
            ),
            BottomNavigationBarItem(
              icon: const HugeIcon(icon: HugeIcons.strokeRoundedTarget01, color: Colors.grey, size: 24),
              activeIcon: const HugeIcon(icon: HugeIcons.strokeRoundedTarget01, color: AppColors.primary, size: 24),
              label: "Program",
            ),
            BottomNavigationBarItem(
              icon: const HugeIcon(icon: HugeIcons.strokeRoundedActivity01, color: Colors.grey, size: 24),
              activeIcon: const HugeIcon(icon: HugeIcons.strokeRoundedActivity01, color: AppColors.primary, size: 24),
              label: "Progres",
            ),
            BottomNavigationBarItem(
              icon: const HugeIcon(icon: HugeIcons.strokeRoundedUserGroup, color: Colors.grey, size: 24),
              activeIcon: const HugeIcon(icon: HugeIcons.strokeRoundedUserGroup, color: AppColors.primary, size: 24),
              label: "Profil",
            ),
          ],
        ),
      ),
    );
  }
}
