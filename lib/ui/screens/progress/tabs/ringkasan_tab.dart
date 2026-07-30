import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glucare_app/logic/services/plan_service.dart';
import 'package:glucare_app/ui/screens/home/dashboard_screen.dart';
import 'package:glucare_app/ui/screens/progress/achievement_screen.dart';

class RingkasanTab extends ConsumerWidget {
  const RingkasanTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final planData = ref.watch(planDataProvider).value;
    final analysisData = DashboardContent.analysisDataNotifier.value;
    
    final currentDay = (planData?['day'] as num? ?? 1).toInt();
    final streak = (planData?['currentStreak'] as num? ?? 0).toInt();
    final maxStreak = (planData?['bestStreak'] as num? ?? streak).toInt();
    final level = (planData?['level'] as num? ?? 1).toInt();
    final xp = (planData?['xp'] as num? ?? 0).toInt();
    final xpToNext = (planData?['xpToNextLevel'] as num? ?? 500).toInt();
    
    final riskStatus = analysisData?['riskStatus']?.toString() ?? 'Belum Ada';
    final score = (analysisData?['score'] as num? ?? 0).toInt();
    
    double progressPercent = (currentDay / 90.0) * 100.0;
    if (progressPercent > 100) progressPercent = 100.0;
    final remainingDays = (90 - currentDay).clamp(0, 90);

    final achievements = planData?['achievements'] as List<dynamic>? ?? [];
    final unlockedCount = achievements.length;
    final totalBadges = 8;

    // Tentukan warna risiko
    Color riskColor;
    String riskEmoji;
    if (riskStatus.toLowerCase() == 'tinggi' || riskStatus.toLowerCase() == 'berisiko') {
      riskColor = const Color(0xFFEF4444);
      riskEmoji = '🔴';
    } else if (riskStatus.toLowerCase() == 'sedang' || riskStatus.toLowerCase() == 'perlu diperhatikan') {
      riskColor = const Color(0xFFF59E0B);
      riskEmoji = '🟡';
    } else {
      riskColor = const Color(0xFF10B981);
      riskEmoji = '🟢';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Snapshot Hari Program
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Program 90 Hari',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF2563EB),
                      ),
                    ),
                  ),
                  Text(
                    '${progressPercent.toInt()}% Selesai',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF2563EB),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                'Hari ke-$currentDay dari 90',
                style: GoogleFonts.poppins(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                remainingDays > 0 ? '$remainingDays hari lagi menuju penyelesaian program' : 'Selamat! Anda telah menyelesaikan 90 hari program.',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: const Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: progressPercent / 100.0,
                  backgroundColor: const Color(0xFFF1F5F9),
                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF2563EB)),
                  minHeight: 12,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // 2. Snapshot Cepat Status Pengguna (Level, Streak, Badge)
        Row(
          children: [
            Expanded(
              child: _buildSnapshotItem(
                title: 'Level $level',
                value: '$xp / $xpToNext XP',
                icon: Icons.bolt_rounded,
                color: const Color(0xFFF59E0B),
                bgColor: const Color(0xFFFEF3C7),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _buildSnapshotItem(
                title: 'Streak 🔥',
                value: '$maxStreak Hari (terpanjang)',
                icon: Icons.local_fire_department_rounded,
                color: const Color(0xFFEA580C),
                bgColor: const Color(0xFFFFEDD5),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3E8FF),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.workspace_premium_rounded, color: Color(0xFF9333EA), size: 26),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Badge Terkumpul',
                      style: GoogleFonts.poppins(fontSize: 13, color: const Color(0xFF64748B), fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$unlockedCount dari $totalBadges',
                      style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B)),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Colors.grey[400]),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // 3. Risiko Terbaru (sesuai spesifikasi prompt)
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: riskColor.withValues(alpha: 0.35), width: 1.8),
            boxShadow: [
              BoxShadow(
                color: riskColor.withValues(alpha: 0.06),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Risiko Terbaru',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1E293B),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: riskColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          riskEmoji,
                          style: const TextStyle(fontSize: 13),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          riskStatus,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: riskColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    'Health Score: ',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF475569),
                    ),
                  ),
                  Text(
                    '$score',
                    style: GoogleFonts.poppins(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: riskColor,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '→ $riskEmoji $riskStatus',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1E293B),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '(dibandingkan skor awal saat mulai program)',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                  color: const Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // 4. Pencapaian Section
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Pencapaian Anda',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1E293B),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AchievementScreen()),
                );
              },
              child: Text(
                'Lihat Semua',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF2563EB),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _buildAchievementList(achievements),
        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildSnapshotItem({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required Color bgColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 12),
          Text(title, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
          const SizedBox(height: 2),
          Text(value, style: GoogleFonts.poppins(fontSize: 13, color: const Color(0xFF64748B))),
        ],
      ),
    );
  }

  Widget _buildAchievementList(List<dynamic> unlockedCodes) {
    final previewAchievements = [
      {'code': 'FIRST_STEP', 'title': 'Langkah Pertama', 'desc': 'Melakukan tracking harian pertama', 'icon': Icons.directions_walk_rounded},
      {'code': 'STREAK_7', 'title': 'Konsisten 7 Hari', 'desc': 'Menjaga streak selama 1 minggu', 'icon': Icons.local_fire_department_rounded},
      {'code': 'PROGRAM_COMPLETED', 'title': 'Lulus 90 Hari', 'desc': 'Menyelesaikan program penuh', 'icon': Icons.emoji_events_rounded},
    ];

    return Column(
      children: previewAchievements.map((ach) {
        final isUnlocked = unlockedCodes.contains(ach['code']);
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isUnlocked ? Colors.white : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: isUnlocked ? const Color(0xFF2563EB).withValues(alpha: 0.3) : const Color(0xFFE2E8F0)),
            boxShadow: [
              if (isUnlocked)
                BoxShadow(
                  color: const Color(0xFF2563EB).withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isUnlocked ? const Color(0xFFEFF6FF) : const Color(0xFFF1F5F9),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  ach['icon'] as IconData,
                  color: isUnlocked ? const Color(0xFF2563EB) : const Color(0xFF94A3B8),
                  size: 26,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ach['title'] as String,
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: isUnlocked ? const Color(0xFF1E293B) : const Color(0xFF94A3B8),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      ach['desc'] as String,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: isUnlocked ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
                      ),
                    ),
                  ],
                ),
              ),
              if (isUnlocked)
                const Icon(Icons.check_circle_rounded, color: Color(0xFF10B981), size: 22)
              else
                const Icon(Icons.lock_outline_rounded, color: Color(0xFFCBD5E1), size: 22),
            ],
          ),
        );
      }).toList(),
    );
  }
}
