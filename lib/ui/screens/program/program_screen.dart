import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:glucare_app/core/constants/app_colors.dart';
import 'package:glucare_app/logic/services/plan_service.dart';
import 'package:glucare_app/logic/services/auth_service.dart';
import 'package:glucare_app/logic/providers/network_provider.dart';

class ProgramScreen extends ConsumerStatefulWidget {
  const ProgramScreen({super.key});

  @override
  ConsumerState<ProgramScreen> createState() => _ProgramScreenState();
}

class _ProgramScreenState extends ConsumerState<ProgramScreen> {
  final _planService = PlanService();
  bool _isLoading = true;
  bool _isEnrolled = false;
  Map<String, dynamic>? _planData;

  @override
  void initState() {
    super.initState();
    _fetchPlanData();
  }

  Future<void> _fetchPlanData() async {
    final user = AuthService().currentUser;
    if (user == null || user.uid.isEmpty) return;
    try {
      final data = await _planService.getPlanData(user.uid);
      if (mounted) {
        setState(() {
          _planData = data;
          _isEnrolled = data['enrolled'] ?? false;
          _isLoading = false;
        });
        // Sync shared task state from backend
        ref.read(dailyTaskProvider.notifier).initFromBackend(data['todayTracking']);
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _submitDailyData() async {
    final user = AuthService().currentUser;
    if (user == null || user.uid.isEmpty) return;

    final targets = _planData?['targets'] ?? {};
    final sleepHours = (targets['sleep'] as num?)?.toDouble() ?? 7.5;
    final walkMinutes = (targets['walking'] as num?)?.toInt() ?? 30;
    final currentDay = _planData?['day'] ?? 1;
    final taskState = ref.read(dailyTaskProvider);

    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
            child: CircularProgressIndicator(color: AppColors.primary)),
      );

      await ref.read(dailyTaskProvider.notifier).submitAll(
        userId: user.uid,
        day: currentDay,
        sleepHours: sleepHours,
        walkMinutes: walkMinutes,
        nutritionScore: 85.0,
        ref: ref,
      );

      if (mounted) {
        Navigator.pop(context);

        // Show Fire Celebration Overlay
        showDialog(
          context: context,
          barrierColor: Colors.black87,
          builder: (context) {
            Future.delayed(const Duration(milliseconds: 2500), () {
              if (Navigator.canPop(context)) Navigator.pop(context);
            });
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Lottie.asset(
                    'assets/images/fire/fire.json',
                    width: 240,
                    height: 240,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Luar Biasa! 🔥',
                    style: GoogleFonts.poppins(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      decoration: TextDecoration.none,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '+${taskState.xpEarned} XP',
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      color: const Color(0xFFFBBF24),
                      fontWeight: FontWeight.w600,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ],
              ),
            );
          },
        );

        _fetchPlanData();
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        // ignore error — state already reverted in notifier
      }
    }
  }

  void _showGlucoseInputDialog(BuildContext context, int day) {
    final TextEditingController glucoseController = TextEditingController();
    bool isSubmitting = false;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Text(
                'Catat Gula Darah',
                style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hasil Pengukuran (mg/dL)',
                    style: GoogleFonts.poppins(fontSize: 13, color: const Color(0xFF4B5563)),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: glucoseController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold),
                    decoration: InputDecoration(
                      hintText: 'Contoh: 110',
                      suffixText: 'mg/dL',
                      filled: true,
                      fillColor: const Color(0xFFF9FAFB),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[300]!)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[300]!)),
                      focusedBorder: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12)), borderSide: BorderSide(color: Color(0xFFEF4444), width: 2)),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: isSubmitting ? null : () => Navigator.pop(context),
                  child: Text('Batal', style: GoogleFonts.poppins(color: Colors.grey)),
                ),
                ElevatedButton(
                  onPressed: isSubmitting
                      ? null
                      : () async {
                          if (glucoseController.text.isEmpty) return;
                          
                          setDialogState(() => isSubmitting = true);
                          try {
                            final user = AuthService().currentUser;
                            final result = await _planService.submitGlucoseTracking(
                              userId: user!.uid,
                              day: day,
                              glucoseValue: double.parse(glucoseController.text.replaceAll(',', '.')),
                            );
                            
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Gula Darah Tersimpan! +${result['xp_gained'] ?? 0} XP'),
                                  backgroundColor: Colors.green,
                                )
                              );
                              Navigator.pop(context);
                              _fetchPlanData();
                            }
                          } catch (e) {
                            if (mounted) {
                              String errorMsg = e.toString().replaceFirst('Exception: ', '');
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorMsg)));
                            }
                            setDialogState(() => isSubmitting = false);
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEF4444),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: isSubmitting
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : Text('Simpan', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isOffline = ref.watch(networkProvider) == NetworkStatus.offline;

    if (_isLoading && !isOffline) {
      return const Scaffold(
        backgroundColor: Color(0xFFF8F9FB),
        body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }

    if (!_isEnrolled) {
      return Scaffold(
        backgroundColor: const Color(0xFFF8F9FB),
        body: SafeArea(
          child: Column(
            children: [
              // Custom Header like Analysis Screen
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                color: const Color(0xFFF8F9FB),
                child: Row(
                  children: [
                    Text(
                      'Program 90 Hari',
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    color: Color(0xFFEFF6FF),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.flag_rounded, size: 54, color: Color(0xFF2563EB)),
                ),
                const SizedBox(height: 20),
                Text(
                  'Program 90 Hari GluCare',
                  style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 10),
                Text(
                  'Anda belum mengaktifkan Program Intervensi Metabolik 90 Hari. Tentukan target harian Anda untuk mulai melacak progres dan membangun kebiasaan sehat.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary, height: 1.5),
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pushNamed(context, '/setup-program'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2563EB),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.tune_rounded, color: Colors.white, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Mulai & Setup Program',
                          style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ],
  ),
),
      );
    }

    final currentDay = _planData?['day'] ?? 1;
    double progressPercent = (currentDay / 90.0);
    if (progressPercent > 1) progressPercent = 1.0;

    // SEMENTARA DIBUKA: Semua hari bisa input gula darah untuk testing
    final isGlucoseDay = true; // [7, 14, 30, 60, 90].contains(currentDay);
    int nextGDay = 90;
    for (final d in [7, 14, 30, 60, 90]) {
      if (d > currentDay) {
        nextGDay = d;
        break;
      }
    }

    final targets = _planData?['targets'] ?? {};
    final sleepTarget = targets['sleep'] ?? 7;
    final walkTarget = targets['walking'] ?? 30;
    final nutritionGoalText = targets['nutrition']?.toString() ?? 'Seimbang';

    final userLevel = _planData?['level'] ?? 1;
    final userXp = _planData?['xp'] ?? 0;
    final userXpToNext = _planData?['xpToNextLevel'] ?? 500;

    // Shared task state
    final taskState = ref.watch(dailyTaskProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      body: SafeArea(
        child: Column(
          children: [
            // Custom Header like Analysis Screen
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              color: const Color(0xFFF8F9FB),
              child: Row(
                children: [
                  Text(
                    'Program 90 Hari',
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
            ),
            
            Expanded(
              child: RefreshIndicator(
                onRefresh: _fetchPlanData,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Minimalist Top Section
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Progres Anda',
                                      style: GoogleFonts.poppins(
                                        color: const Color(0xFF64748B),
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Hari ke-$currentDay',
                                      style: GoogleFonts.poppins(
                                        color: const Color(0xFF0F172A),
                                        fontSize: 32,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                // Badges inside a soft container
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.02),
                                        blurRadius: 8,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    children: [
                                      Image.asset(
                                        'assets/images/dashboard/badge_icon.png',
                                        width: 24,
                                        height: 24,
                                        errorBuilder: (context, error, stackTrace) => const Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 24),
                                      ),
                                      const SizedBox(width: 8),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Level $userLevel',
                                            style: GoogleFonts.poppins(
                                              color: const Color(0xFF0F172A),
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13,
                                            ),
                                          ),
                                          Text(
                                            '$userXp / $userXpToNext XP',
                                            style: GoogleFonts.poppins(
                                              color: const Color(0xFF3B82F6),
                                              fontWeight: FontWeight.w600,
                                              fontSize: 11,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            // Progress Bar
                            Row(
                              children: [
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: LinearProgressIndicator(
                                      value: progressPercent,
                                      backgroundColor: const Color(0xFFE2E8F0),
                                      valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF3B82F6)),
                                      minHeight: 8,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  '${(progressPercent * 100).toInt()}%',
                                  style: GoogleFonts.poppins(
                                    color: const Color(0xFF3B82F6),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      
                      // Glucose Tracking Reminder (Always visible, locked if not schedule)
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: isGlucoseDay ? const Color(0xFFFEF2F2) : const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: isGlucoseDay ? const Color(0xFFFECACA) : const Color(0xFFE2E8F0)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isGlucoseDay ? const Color(0xFFEF4444) : const Color(0xFF94A3B8),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.bloodtype_rounded, color: Colors.white, size: 24),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Pengingat Gula Darah',
                                    style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: isGlucoseDay ? const Color(0xFF991B1B) : const Color(0xFF475569),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    isGlucoseDay ? 'Hari ini adalah jadwal tes Anda!' : 'Jadwal tes pada hari ke-$nextGDay',
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      color: isGlucoseDay ? const Color(0xFFB91C1C) : const Color(0xFF64748B),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            ElevatedButton(
                              onPressed: isGlucoseDay ? () => _showGlucoseInputDialog(context, currentDay) : null,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFEF4444),
                                disabledBackgroundColor: const Color(0xFFE2E8F0),
                                foregroundColor: Colors.white,
                                disabledForegroundColor: const Color(0xFF94A3B8),
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                minimumSize: Size.zero,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (!isGlucoseDay) ...[
                                    const Icon(Icons.lock_rounded, size: 14),
                                    const SizedBox(width: 4),
                                  ],
                                  Text(isGlucoseDay ? 'Catat' : 'Terkunci', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 13)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Mission List Container
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.03),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            )
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                                Text(
                                  'Misi Hari Ini',
                                  style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFF0F172A),
                                  ),
                                ),
                                const SizedBox(height: 20),
                                
                                // Mission List
                                _buildTaskItem(
                                  title: 'Tidur $sleepTarget Jam',
                                  subtitle: taskState.sleep
                                      ? '$sleepTarget / $sleepTarget jam'
                                      : '0 / $sleepTarget jam',
                                  icon: Icons.bedtime_rounded,
                                  iconColor: const Color(0xFF8B5CF6),
                                  iconBgColor: const Color(0xFFF3E8FF),
                                  isDone: taskState.sleep,
                                  onTap: () => ref.read(dailyTaskProvider.notifier).toggleSleep(),
                                ),
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 12.0),
                                  child: Divider(color: Color(0xFFF1F5F9), height: 1),
                                ),
                                _buildTaskItem(
                                  title: 'Jalan Kaki $walkTarget Menit',
                                  subtitle: taskState.walk
                                      ? '$walkTarget / $walkTarget menit'
                                      : '0 / $walkTarget menit',
                                  icon: Icons.directions_walk_rounded,
                                  iconColor: const Color(0xFF10B981),
                                  iconBgColor: const Color(0xFFD1FAE5),
                                  isDone: taskState.walk,
                                  onTap: () => ref.read(dailyTaskProvider.notifier).toggleWalk(),
                                ),
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 12.0),
                                  child: Divider(color: Color(0xFFF1F5F9), height: 1),
                                ),
                                _buildTaskItem(
                                  title: 'Target Nutrisi',
                                  subtitle: taskState.nutrition
                                      ? nutritionGoalText
                                      : 'Belum selesai',
                                  icon: Icons.restaurant_rounded,
                                  iconColor: const Color(0xFFF59E0B),
                                  iconBgColor: const Color(0xFFFEF3C7),
                                  isDone: taskState.nutrition,
                                  onTap: () => ref.read(dailyTaskProvider.notifier).toggleNutrition(),
                                ),
                                
                                const SizedBox(height: 24),
                                
                                // Submit Button or Success Banner
                                if (!taskState.isSubmitted) ...[
                                  ElevatedButton(
                                    onPressed: (taskState.sleep || taskState.walk || taskState.nutrition) && !taskState.isSubmitting
                                        ? _submitDailyData
                                        : null,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF3B82F6),
                                      disabledBackgroundColor: const Color(0xFFE2E8F0),
                                      foregroundColor: Colors.white,
                                      disabledForegroundColor: const Color(0xFF94A3B8),
                                      minimumSize: const Size(double.infinity, 56),
                                      shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(16)),
                                      elevation: 0,
                                    ),
                                    child: taskState.isSubmitting
                                        ? const SizedBox(
                                            width: 24,
                                            height: 24,
                                            child: CircularProgressIndicator(
                                                color: Colors.white, strokeWidth: 2),
                                          )
                                        : Text(
                                            'Selesaikan Misi (+${taskState.xpEarned} XP)',
                                            style: GoogleFonts.poppins(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                          ),
                                  ),
                                ] else ...[
                                  Container(
                                    padding: const EdgeInsets.all(20),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF0FDF4),
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'Misi Hari Ini Selesai!',
                                                style: GoogleFonts.poppins(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.bold,
                                                  color: const Color(0xFF059669),
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                'Kamu luar biasa! 🎉',
                                                style: GoogleFonts.poppins(
                                                  fontSize: 12,
                                                  color: const Color(0xFF10B981),
                                                ),
                                              ),
                                              const SizedBox(height: 8),
                                              Text(
                                                '+${taskState.xpEarned} XP',
                                                style: GoogleFonts.poppins(
                                                  fontSize: 20,
                                                  fontWeight: FontWeight.bold,
                                                  color: const Color(0xFF059669),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.all(12),
                                          decoration: const BoxDecoration(
                                            color: Color(0xFF10B981),
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.check_rounded,
                                            color: Colors.white,
                                            size: 32,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskItem({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    required bool isDone,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: iconBgColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: const Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isDone ? const Color(0xFF10B981) : Colors.transparent,
              border: Border.all(
                color: isDone ? const Color(0xFF10B981) : const Color(0xFFD1D5DB),
                width: 2,
              ),
            ),
            child: isDone
                ? const Icon(Icons.check_rounded, color: Colors.white, size: 18)
                : null,
          ),
        ],
      ),
    );
  }
}
