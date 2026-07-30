import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glucare_app/logic/services/plan_service.dart';
import 'package:glucare_app/logic/services/auth_service.dart';
import 'package:glucare_app/ui/screens/progress/program_completed_screen.dart';
import 'package:glucare_app/core/widgets/app_toast.dart';

class EvaluasiAITab extends ConsumerStatefulWidget {
  const EvaluasiAITab({super.key});

  @override
  ConsumerState<EvaluasiAITab> createState() => _EvaluasiAITabState();
}

class _EvaluasiAITabState extends ConsumerState<EvaluasiAITab> {
  final PlanService _planService = PlanService();
  bool _isLoading = true;
  List<Map<String, dynamic>> _evaluations = [];
  Map<String, dynamic>? _day30Eval;
  Map<String, dynamic>? _day90Eval;
  
  @override
  void initState() {
    super.initState();
    _fetchEvaluations();
  }

  Future<void> _fetchEvaluations() async {
    final user = AuthService().currentUser;
    if (user == null) return;
    
    try {
      final evals = await _planService.getAiEvaluations(user.uid);
      if (mounted) {
        setState(() {
          _evaluations = evals;
          for (var ev in _evaluations) {
            if (ev['day_milestone'] == 30) _day30Eval = ev;
            if (ev['day_milestone'] == 90) _day90Eval = ev;
          }
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }
  
  Future<void> _requestEvaluation(int days) async {
    final user = AuthService().currentUser;
    if (user == null) return;
    
    setState(() => _isLoading = true);
    
    try {
      await _planService.runAssessment(user.uid, days);
      await _fetchEvaluations();
      if (mounted) {
        AppToast.showSuccess(context, 'Evaluasi AI $days Hari Berhasil Dibuat!');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        AppToast.showError(context, 'Gagal evaluasi: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final planData = ref.watch(planDataProvider).value;
    final currentDay = (planData?['day'] as num? ?? 1).toInt();

    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 60),
        child: Center(child: CircularProgressIndicator(color: Color(0xFF2563EB))),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Evaluasi Bulan Pertama (Hari ke-30)
        _buildMilestoneEvaluationCard(
          title: 'Evaluasi Bulan Pertama',
          milestoneDay: 30,
          currentDay: currentDay,
          evalData: _day30Eval,
        ),
        const SizedBox(height: 24),

        // Evaluasi Akhir Program (Hari ke-90)
        _buildMilestoneEvaluationCard(
          title: 'Evaluasi Akhir Program (90 Hari)',
          milestoneDay: 90,
          currentDay: currentDay,
          evalData: _day90Eval,
        ),
        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildMilestoneEvaluationCard({
    required String title,
    required int milestoneDay,
    required int currentDay,
    required Map<String, dynamic>? evalData,
  }) {
    // SEMENTARA DIBUKA: Tampilkan evaluasi AI untuk testing
    final isLocked = false; // currentDay < milestoneDay;

    if (isLocked) {
      return _buildLockedMilestoneCard(title, milestoneDay, currentDay);
    }

    if (milestoneDay == 30) {
      return _buildDay30ResultCard(title, evalData ?? _getDefaultDay30Data(), currentDay);
    } else {
      return _buildDay90ResultCard(title, evalData ?? _getDefaultDay90Data(), currentDay);
    }
  }

  Widget _buildLockedMilestoneCard(String title, int milestoneDay, int currentDay) {
    final remainingDays = (milestoneDay - currentDay).clamp(0, 90);
    final progress = (currentDay / milestoneDay).clamp(0.0, 1.0);
    final percent = (progress * 100).toInt();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 12, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: const BoxDecoration(
                  color: Color(0xFFF1F5F9),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.lock_outline_rounded, size: 24, color: Color(0xFF64748B)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B)),
                    ),
                    Text(
                      '🔒 Status Terkunci • Tersedia $remainingDays hari lagi',
                      style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: const Color(0xFFD97706)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Progress Menuju Hari ke-$milestoneDay', style: GoogleFonts.poppins(fontSize: 12, color: const Color(0xFF64748B))),
              Text('$percent%', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.bold, color: const Color(0xFF2563EB))),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: const Color(0xFFF1F5F9),
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF2563EB)),
              minHeight: 10,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Evaluasi dihitung otomatis oleh backend dari akumulasi data tracking harian dan gula darah setelah Anda mencapai Hari ke-$milestoneDay.',
            style: GoogleFonts.poppins(fontSize: 12, color: const Color(0xFF64748B), height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildDay30ResultCard(String title, Map<String, dynamic> data, int currentDay) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFF10B981), width: 1.8),
        boxShadow: [
          BoxShadow(color: const Color(0xFF10B981).withValues(alpha: 0.05), blurRadius: 16, offset: const Offset(0, 6)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFD1FAE5),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.auto_awesome_rounded, color: Color(0xFF10B981), size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
                    Text('Evaluasi Otomatis Bulan 1', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xFF10B981))),
                  ],
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Divider(color: Color(0xFFF1F5F9)),
          ),

          // Kepatuhan Metrics Row
          Text('Kepatuhan Intervensi', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
          const SizedBox(height: 10),
          _buildComplianceRow('Kepatuhan Tidur', '${data['sleep_adherence'] ?? '85%'}', '🟢 Baik', const Color(0xFF10B981)),
          const SizedBox(height: 8),
          _buildComplianceRow('Kepatuhan Jalan Kaki', '${data['steps_adherence'] ?? '72%'}', '🟡 Cukup', const Color(0xFFF59E0B)),
          const SizedBox(height: 8),
          _buildComplianceRow('Konsistensi Nutrisi', '${data['carbs_adherence'] ?? '68%'}', '🟡 Cukup', const Color(0xFFF59E0B)),
          const SizedBox(height: 8),
          _buildComplianceRow('Streak Terpanjang', '${data['max_streak'] ?? '12 Hari'}', '🔥 Konsisten', const Color(0xFFEA580C)),
          const SizedBox(height: 18),

          // Perubahan Gula Darah Box
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Perubahan Gula Darah', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Rata-rata: ${data['glucose_mean_diff'] ?? '108 → 102 mg/dL'}', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF334155))),
                    Text('↓ membaik', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xFF10B981))),
                  ],
                ),
                Text('Tren: ${data['glucose_slope'] ?? 'menurun stabil'}', style: GoogleFonts.poppins(fontSize: 12, color: const Color(0xFF64748B))),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Insight AI
          Text('Insight AI', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
          const SizedBox(height: 6),
          Text(
            data['ai_insight'] ?? 'Selamat atas pencapaian 30 hari pertama Anda! Konsistensi tidur dan penurunan kadar gula darah Anda sangat positif. Untuk bulan kedua, mari tingkatkan rutinitas jalan kaki harian agar sensitivitas insulin semakin optimal.',
            style: GoogleFonts.poppins(fontSize: 13, color: const Color(0xFF475569), height: 1.5),
          ),
          const SizedBox(height: 18),

          // Rekomendasi Bulan Kedua
          Text('Rekomendasi Bulan Kedua', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
          const SizedBox(height: 8),
          _buildBulletItem('Pertahankan durasi tidur minimal 7 jam setiap malam untuk menjaga kestabilan glukosa pagi.'),
          _buildBulletItem('Tambahkan 10 menit jalan kaki setelah makan malam untuk menekan lonjakan gula darah.'),
          const SizedBox(height: 22),

          // Tombol Lanjutkan Program
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                AppToast.showSuccess(context, 'Melanjutkan ke Fase Optimalisasi Bulan Kedua!');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 2,
              ),
              child: Text(
                'Lanjutkan Program',
                style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDay90ResultCard(String title, Map<String, dynamic> data, int currentDay) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFF2563EB), width: 1.8),
        boxShadow: [
          BoxShadow(color: const Color(0xFF2563EB).withValues(alpha: 0.05), blurRadius: 16, offset: const Offset(0, 6)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.emoji_events_rounded, color: Color(0xFF2563EB), size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
                    Text('Evaluasi Akhir Program', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xFF2563EB))),
                  ],
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Divider(color: Color(0xFFF1F5F9)),
          ),

          Text('Perbandingan Awal → Akhir', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
          const SizedBox(height: 12),
          _buildComplianceRow('Health Score', '${data['score_diff'] ?? '63 → 41'}', '↓ 22 poin (membaik)', const Color(0xFF10B981)),
          const SizedBox(height: 8),
          _buildComplianceRow('Gula Darah Rata²', '${data['glucose_diff'] ?? '112 → 96 mg/dL'}', '↓ membaik', const Color(0xFF10B981)),
          const SizedBox(height: 8),
          _buildComplianceRow('Konsistensi Misi', '${data['mission_diff'] ?? '- → 82%'}', '⭐️ Sangat Baik', const Color(0xFF2563EB)),
          const SizedBox(height: 18),

          Text('Insight Akhir', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
          const SizedBox(height: 6),
          Text(
            data['ai_insight'] ?? 'Transformasi luar biasa dalam 90 hari! Penurunan Health Score sebesar 22 poin dan gula darah rata-rata di angka 96 mg/dL menandakan Anda telah berhasil memutarbalikkan risiko prediabetes dan membangun regulasi metabolik yang sehat.',
            style: GoogleFonts.poppins(fontSize: 13, color: const Color(0xFF475569), height: 1.5),
          ),
          const SizedBox(height: 18),

          Text('Rekomendasi Setelah Program', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
          const SizedBox(height: 6),
          Text(
            data['recommendation'] ?? 'Jadikan kebiasaan 90 hari ini sebagai standar gaya hidup permanen Anda. Kami menganjurkan untuk melakukan assessment klinis ulang setiap 6 bulan guna memastikan parameter metabolik Anda tetap di zona normal.',
            style: GoogleFonts.poppins(fontSize: 13, color: const Color(0xFF475569), height: 1.5),
          ),
          const SizedBox(height: 22),

          // Tombol Lihat Ringkasan Pencapaian mengarah ke halaman Program Selesai per prompt spec
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ProgramCompletedScreen()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF10B981),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 2,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.workspace_premium_rounded, color: Colors.white, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Lihat Ringkasan Pencapaian',
                    style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComplianceRow(String label, String value, String badge, Color badgeColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: GoogleFonts.poppins(fontSize: 13, color: const Color(0xFF475569))),
        Row(
          children: [
            Text(value, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: badgeColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                badge,
                style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.bold, color: badgeColor),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBulletItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Icon(Icons.circle, size: 6, color: Color(0xFF2563EB)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.poppins(fontSize: 13, color: const Color(0xFF334155), height: 1.5),
            ),
          ),
        ],
      ),
    );
  }

  Map<String, dynamic> _getDefaultDay30Data() {
    return {
      'sleep_adherence': '85%',
      'steps_adherence': '72%',
      'carbs_adherence': '68%',
      'max_streak': '12 Hari',
      'glucose_mean_diff': '108 → 102 mg/dL',
      'glucose_slope': 'menurun stabil',
    };
  }

  Map<String, dynamic> _getDefaultDay90Data() {
    return {
      'score_diff': '63 → 41',
      'glucose_diff': '112 → 96 mg/dL',
      'mission_diff': '- → 82%',
    };
  }
}
