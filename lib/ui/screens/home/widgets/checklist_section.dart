import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:glucare_app/logic/services/plan_service.dart';
import 'package:glucare_app/logic/services/auth_service.dart';
import 'package:glucare_app/logic/providers/network_provider.dart';

class ChecklistSection extends ConsumerStatefulWidget {
  final VoidCallback? onGoToProgram;
  const ChecklistSection({super.key, this.onGoToProgram});

  @override
  ConsumerState<ChecklistSection> createState() => _ChecklistSectionState();
}

class _ChecklistSectionState extends ConsumerState<ChecklistSection> {
  bool _isLoading = true;
  bool _isEnrolled = false;
  Map<String, dynamic>? _planData;

  @override
  void initState() {
    super.initState();
    _fetchAndInit();
  }

  Future<void> _fetchAndInit() async {
    final user = AuthService().currentUser;
    if (user == null || user.uid.isEmpty) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }
    try {
      final data = await PlanService().getPlanData(user.uid);
      if (mounted) {
        setState(() {
          _planData = data;
          _isEnrolled = data['enrolled'] ?? false;
          _isLoading = false;
        });
        // Init shared state from backend data
        ref
            .read(dailyTaskProvider.notifier)
            .initFromBackend(data['todayTracking']);
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(networkProvider, (previous, next) {
      if (previous == NetworkStatus.offline && next == NetworkStatus.online) {
        if (!mounted) return;
        setState(() => _isLoading = true);
        _fetchAndInit();
      }
    });

    final isOffline = ref.watch(networkProvider) == NetworkStatus.offline;
    if (_isLoading || !_isEnrolled || isOffline) return const SizedBox.shrink();

    final taskState = ref.watch(dailyTaskProvider);
    final targets = _planData?['targets'] ?? {};
    final sleepTarget = targets['sleep'] ?? 7;
    final walkTarget = targets['walking'] ?? 30;
    final nutritionGoalText = targets['nutrition']?.toString() ?? 'Seimbang';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Misi Hari Ini',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1F2937),
                ),
              ),
              GestureDetector(
                onTap: () => widget.onGoToProgram?.call(),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      taskState.isSubmitted ? 'Selesai' : 'Isi di Program',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: taskState.isSubmitted ? const Color(0xFF10B981) : const Color(0xFF3B82F6),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      taskState.isSubmitted ? Icons.check_circle_rounded : Icons.arrow_forward_rounded,
                      size: 16,
                      color: taskState.isSubmitted ? const Color(0xFF10B981) : const Color(0xFF3B82F6),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildTaskItem(
            title: 'Tidur $sleepTarget Jam',
            subtitle: taskState.sleep
                ? '$sleepTarget / $sleepTarget jam'
                : '0 / $sleepTarget jam',
            icon: Icons.bedtime_rounded,
            iconColor: const Color(0xFF8B5CF6),
            iconBgColor: const Color(0xFFEDE9FE),
            isDone: taskState.sleep,
            onTap: () => widget.onGoToProgram?.call(),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8.0),
            child: Divider(color: Color(0xFFF3F4F6), height: 1),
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
            onTap: () => widget.onGoToProgram?.call(),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8.0),
            child: Divider(color: Color(0xFFF3F4F6), height: 1),
          ),
          _buildTaskItem(
            title: 'Target Nutrisi',
            subtitle: taskState.nutrition ? nutritionGoalText : 'Belum selesai',
            icon: Icons.restaurant_rounded,
            iconColor: const Color(0xFFF59E0B),
            iconBgColor: const Color(0xFFFEF3C7),
            isDone: taskState.nutrition,
            onTap: () => widget.onGoToProgram?.call(),
          ),

          // Selesai Banner
          if (taskState.isSubmitted) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDF4),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_rounded,
                      color: Color(0xFF10B981), size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Semua misi hari ini selesai! 🎉',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF065F46),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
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
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconBgColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1F2937),
                  ),
                ),
                Text(
                  subtitle,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: const Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isDone ? const Color(0xFF10B981) : Colors.transparent,
              border: Border.all(
                color: isDone
                    ? const Color(0xFF10B981)
                    : const Color(0xFFD1D5DB),
                width: 2,
              ),
            ),
            child: isDone
                ? const Icon(Icons.check_rounded,
                    color: Colors.white, size: 14)
                : null,
          ),
        ],
      ),
    );
  }
}
