import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:glucare_app/logic/services/plan_service.dart';
import 'package:glucare_app/ui/screens/home/streak_detail_screen.dart';

class StatsCard extends ConsumerWidget {
  const StatsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final planDataAsync = ref.watch(planDataProvider);
    final planData = planDataAsync.value;

    int level = 1;
    int streak = 0;
    int xp = 0;
    int xpToNext = 1000;
    bool isEnrolled = false;

    if (planData != null && planData['enrolled'] == true) {
      isEnrolled = true;
      level = planData['level'] ?? 1;
      streak = planData['currentStreak'] ?? 0;
      xp = planData['xp'] ?? 0;
      xpToNext = planData['xpToNextLevel'] ?? 500;
      
      // Optimistic update for streak
      final trackingData = ref.watch(dailyTrackingProvider).value ?? [];
      final currentDay = planData['day'] ?? 1;
      final completedDayNumbers = trackingData
          .where((e) => e['day'] != null)
          .map((e) => (e['day'] as num).toInt())
          .toSet();
          
      final today = planData['todayTracking'];
      final bool backendCompletedToday = today != null && 
          today['sleep_hours'] != null && 
          today['walking_minutes'] != null && 
          today['nutrition_score'] != null;
          
      final isTodayCompleted = ref.watch(todayCompletedProvider);
      if ((isTodayCompleted || backendCompletedToday) && !completedDayNumbers.contains(currentDay)) {
        if (isTodayCompleted && !backendCompletedToday) {
          streak += 1;
        }
      }
    } else {
      // Default untuk akun baru / belum enroll
      level = 1;
      streak = 0;
      xp = 0;
      xpToNext = 500;
    }

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const StreakDetailScreen()),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              Color(0xFF60A5FA), // Lighter blue
              Color(0xFF3B82F6), // Blue
              Color(0xFF2563EB), // Darker blue
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF3B82F6).withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Level Section
                Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Image.asset(
                        'assets/images/dashboard/badge_icon.png',
                        width: 64,
                        height: 64,
                        errorBuilder: (context, error, stackTrace) => Container(
                          width: 64,
                          height: 64,
                          decoration: const BoxDecoration(
                            color: Color(0xFFFBBF24),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.star_rounded, color: Colors.white, size: 36),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Level $level',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Sehat Konsisten',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            color: Colors.white.withOpacity(0.9),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Container(
                              width: 70,
                              height: 4,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.3),
                                borderRadius: BorderRadius.circular(2),
                              ),
                              child: FractionallySizedBox(
                                alignment: Alignment.centerLeft,
                                widthFactor: (xp / xpToNext).clamp(0.0, 1.0),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$xp / $xpToNext XP',
                          style: GoogleFonts.poppins(
                            fontSize: 9,
                            fontWeight: FontWeight.w500,
                            color: Colors.white.withOpacity(0.9),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                
                // Divider
                Container(
                  width: 1,
                  height: 40,
                  color: Colors.white.withOpacity(0.2),
                ),
                
                // Streak Section
                Column(
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.local_fire_department_rounded, color: Color(0xFFFBBF24), size: 28),
                        const SizedBox(width: 4),
                        Text(
                          '$streak',
                          style: GoogleFonts.poppins(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Streak Hari',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
