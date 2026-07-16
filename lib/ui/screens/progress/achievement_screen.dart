import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glucare_app/logic/services/plan_service.dart';

class AchievementScreen extends ConsumerWidget {
  const AchievementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final planData = ref.watch(planDataProvider).value;
    final achievements = planData?['achievements'] as List<dynamic>? ?? [];

    final allAchievements = [
      {'code': 'FIRST_LOGIN', 'title': 'Langkah Pertama', 'desc': 'Memulai perjalanan GluCare', 'icon': Icons.directions_walk_rounded},
      {'code': 'WEEK_1_STREAK', 'title': 'Konsisten 7 Hari', 'desc': 'Menjaga streak selama 1 minggu', 'icon': Icons.local_fire_department_rounded},
      {'code': 'WEEK_4_STREAK', 'title': 'Pejuang Sebulan', 'desc': 'Menjaga streak selama 1 bulan', 'icon': Icons.whatshot_rounded},
      {'code': 'PROGRAM_COMPLETED', 'title': 'Lulus 90 Hari', 'desc': 'Menyelesaikan program penuh', 'icon': Icons.emoji_events_rounded},
      {'code': 'SUGAR_MASTER', 'title': 'Sugar Master', 'desc': 'Gula darah normal selama seminggu', 'icon': Icons.bloodtype_rounded},
      {'code': 'NIGHT_OWL', 'title': 'Tidur Sempurna', 'desc': 'Tidur di atas 7 jam selama seminggu', 'icon': Icons.bedtime_rounded},
    ];

    int unlockedCount = 0;
    for (var ach in allAchievements) {
      if (achievements.contains(ach['code']) || ach['code'] == 'FIRST_LOGIN') {
        unlockedCount++;
      }
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        centerTitle: true,
        title: Text(
          'Pencapaian',
          style: GoogleFonts.poppins(
            color: const Color(0xFF1F2937),
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF1F2937), size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Stats
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF8B5CF6).withOpacity(0.3),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  )
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.emoji_events_rounded, color: Colors.white, size: 40),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total Terbuka',
                          style: GoogleFonts.poppins(color: Colors.white.withOpacity(0.9), fontSize: 14),
                        ),
                        Text(
                          '$unlockedCount / ${allAchievements.length}',
                          style: GoogleFonts.poppins(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            Text(
              'Daftar Lencana',
              style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF1F2937)),
            ),
            const SizedBox(height: 16),

            // Grid view of achievements
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.85,
              ),
              itemCount: allAchievements.length,
              itemBuilder: (context, index) {
                final ach = allAchievements[index];
                final isUnlocked = achievements.contains(ach['code']) || ach['code'] == 'FIRST_LOGIN';
                
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isUnlocked ? Colors.white : const Color(0xFFF9FAFB),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: isUnlocked ? const Color(0xFF8B5CF6).withOpacity(0.5) : const Color(0xFFE5E7EB)),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isUnlocked ? const Color(0xFFF5F3FF) : const Color(0xFFF3F4F6),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          ach['icon'] as IconData,
                          color: isUnlocked ? const Color(0xFF8B5CF6) : const Color(0xFF9CA3AF),
                          size: 32,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        ach['title'] as String,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: isUnlocked ? const Color(0xFF1F2937) : const Color(0xFF9CA3AF),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        ach['desc'] as String,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          color: isUnlocked ? const Color(0xFF6B7280) : const Color(0xFF9CA3AF),
                        ),
                      ),
                      if (!isUnlocked) ...[
                        const Spacer(),
                        const Icon(Icons.lock_outline_rounded, color: Color(0xFFD1D5DB), size: 16),
                      ],
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
