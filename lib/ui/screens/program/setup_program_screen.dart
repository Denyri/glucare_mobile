import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:glucare_app/logic/services/plan_service.dart';
import 'package:glucare_app/logic/services/auth_service.dart';
import 'package:glucare_app/core/widgets/app_toast.dart';

class SetupProgramScreen extends ConsumerStatefulWidget {
  const SetupProgramScreen({super.key});

  @override
  ConsumerState<SetupProgramScreen> createState() => _SetupProgramScreenState();
}

class _SetupProgramScreenState extends ConsumerState<SetupProgramScreen> {
  final PlanService _planService = PlanService();
  bool _isSubmitting = false;

  double _sleepTarget = 7.0;
  int _walkTarget = 30;
  String _nutritionGoal = 'Seimbang';

  final List<double> _sleepOptions = [6.0, 7.0, 8.0, 9.0];
  final List<int> _walkOptions = [15, 20, 30, 45, 60];
  final List<Map<String, dynamic>> _nutritionOptions = [
    {
      'title': 'Seimbang',
      'subtitle': 'Kombinasi nutrisi seimbang gizi makro & mikro',
      'icon': Icons.restaurant_rounded,
      'color': const Color(0xFF10B981),
    },
    {
      'title': 'Rendah Karbohidrat',
      'subtitle': 'Fokus mengurangi gula & karbohidrat olahan',
      'icon': Icons.set_meal_rounded,
      'color': const Color(0xFFEF4444),
    },
    {
      'title': 'Tinggi Serat',
      'subtitle': 'Memperbanyak sayuran utuh & serat glikemik rendah',
      'icon': Icons.eco_rounded,
      'color': const Color(0xFFF59E0B),
    },
  ];

  Future<void> _handleEnroll() async {
    final user = AuthService().currentUser;
    if (user == null) {
      AppToast.show(context, 'Anda belum login', type: ToastType.error);
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await _planService.enrollPlan(
        userId: user.uid,
        sleepTargetHours: _sleepTarget,
        walkingTargetMinutes: _walkTarget,
        nutritionGoal: _nutritionGoal,
      );

      ref.invalidate(planDataProvider);
      ref.invalidate(dailyTrackingProvider);
      ref.invalidate(glucoseTrackingProvider);

      if (mounted) {
        AppToast.show(context, 'Selamat datang di Program 90 Hari GluCare!', type: ToastType.success);
        Navigator.pushNamedAndRemoveUntil(context, '/dashboard', (route) => false);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        AppToast.show(context, e.toString().replaceAll('Exception: ', ''), type: ToastType.error);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      body: SafeArea(
        child: Column(
          children: [
            // Custom Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              color: const Color(0xFFF8F9FB),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF0F172A)),
                    onPressed: () => Navigator.maybePop(context),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Setup Program 90 Hari',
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
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
              // Header Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF2563EB), Color(0xFF3B82F6)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF2563EB).withOpacity(0.25),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    )
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.tune_rounded, color: Colors.white, size: 28),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Kustomisasi Target Harian',
                            style: GoogleFonts.poppins(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Tentukan target tidur, jalan kaki, dan nutrisi untuk memulai perjalanan 90 hari Anda.',
                            style: GoogleFonts.poppins(color: Colors.white.withOpacity(0.9), fontSize: 12, height: 1.4),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // 1. Target Tidur
              Text(
                '1. Target Tidur Harian',
                style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: const Color(0xFF1F2937)),
              ),
              const SizedBox(height: 6),
              Text(
                'Rekomendasi klinis untuk regulasi insulin adalah 7-8 jam/malam.',
                style: GoogleFonts.poppins(fontSize: 12, color: const Color(0xFF6B7280)),
              ),
              const SizedBox(height: 14),
              Row(
                children: _sleepOptions.map((hours) {
                  final isSelected = _sleepTarget == hours;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _sleepTarget = hours),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: EdgeInsets.only(right: hours == _sleepOptions.last ? 0 : 10),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFFEFF6FF) : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: isSelected ? const Color(0xFF3B82F6).withValues(alpha: 0.5) : Colors.transparent, width: 1.5),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.02),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            )
                          ],
                        ),
                        child: Column(
                          children: [
                            Text(
                              '${hours.toInt()} Jam',
                              style: GoogleFonts.poppins(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: isSelected ? const Color(0xFF2563EB) : const Color(0xFF1E293B),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 28),

              // 2. Target Jalan Kaki
              Text(
                '2. Target Jalan Kaki (Menit/Hari)',
                style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: const Color(0xFF1F2937)),
              ),
              const SizedBox(height: 6),
              Text(
                'Jalan kaki ringan setelah makan efektif menurunkan lonjakan glukosa.',
                style: GoogleFonts.poppins(fontSize: 12, color: const Color(0xFF6B7280)),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: _walkOptions.map((minutes) {
                  final isSelected = _walkTarget == minutes;
                  return GestureDetector(
                    onTap: () => setState(() => _walkTarget = minutes),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      decoration: BoxDecoration(
                        color: isSelected ? const Color(0xFFF0FDF4) : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: isSelected ? const Color(0xFF10B981).withValues(alpha: 0.5) : Colors.transparent, width: 1.5),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.02),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          )
                        ],
                      ),
                      child: Text(
                        '$minutes Menit',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? const Color(0xFF059669) : const Color(0xFF1E293B),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 28),

              // 3. Tujuan Nutrisi
              Text(
                '3. Tujuan & Fokus Nutrisi',
                style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: const Color(0xFF1F2937)),
              ),
              const SizedBox(height: 6),
              Text(
                'Pilih pendekatan pola makan utama yang ingin Anda jalani.',
                style: GoogleFonts.poppins(fontSize: 12, color: const Color(0xFF6B7280)),
              ),
              const SizedBox(height: 14),
              ..._nutritionOptions.map((opt) {
                final title = opt['title'] as String;
                final subtitle = opt['subtitle'] as String;
                final icon = opt['icon'] as IconData;
                final iconColor = opt['color'] as Color;
                final isSelected = _nutritionGoal == title;

                return GestureDetector(
                  onTap: () => setState(() => _nutritionGoal = title),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFFEFF6FF) : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: isSelected ? const Color(0xFF3B82F6).withValues(alpha: 0.5) : Colors.transparent, width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.02),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        )
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: isSelected ? Colors.white : const Color(0xFFF9FAFB),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(child: Icon(icon, color: iconColor, size: 24)),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: GoogleFonts.poppins(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: isSelected ? const Color(0xFF1E40AF) : const Color(0xFF1F2937),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                subtitle,
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: isSelected ? const Color(0xFF3B82F6) : const Color(0xFF6B7280),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Icon(
                          isSelected ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded,
                          color: isSelected ? const Color(0xFF2563EB) : const Color(0xFFD1D5DB),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 36),

              // CTA Button
              SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _handleEnroll,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    disabledBackgroundColor: const Color(0xFF93C5FD),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Mulai Program',
                              style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 20),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    ],
  ),
),
    );
  }
}
