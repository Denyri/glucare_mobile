import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glucare_app/logic/providers/network_provider.dart';
import 'package:glucare_app/logic/services/plan_service.dart';
import 'package:glucare_app/logic/providers/auth_provider.dart';

// Import our new widgets
import 'widgets/dashboard_header.dart';
import 'widgets/stats_card.dart';
import 'widgets/risk_card.dart';
import 'widgets/program_progress_card.dart';
import 'widgets/checklist_section.dart';
import 'widgets/tips_card.dart';
import 'widgets/motivation_card.dart';

int _calculateKuesionerScore(Map<String, dynamic> data) {
  int score = 0;
  
  final usia = data['usia']?.toString();
  if (usia == '30-39 tahun') {
    score += 10;
  } else if (usia == '40+ tahun') score += 20;
  
  final riwayatKeluarga = data['riwayat_keluarga']?.toString();
  if (riwayatKeluarga == 'Ya, kakek/nenek') {
    score += 5;
  } else if (riwayatKeluarga == 'Ya, orang tua' || riwayatKeluarga == 'Ya, saudara kandung') score += 10;
  
  final berat = data['lingkar_pinggang']?.toString();
  if (berat == 'Sedikit kelebihan') {
    score += 10;
  } else if (berat == 'Kelebihan berat badan') score += 15;
  else if (berat == 'Obesitas') score += 20;
  
  final olahraga = data['olahraga']?.toString();
  if (olahraga == '1–2x per minggu') {
    score += 5;
  } else if (olahraga == 'Jarang sekali') score += 10;
  else if (olahraga == 'Tidak pernah') score += 15;
  
  final makanan = data['makanan_manis']?.toString();
  if (makanan == 'Cukup sehat') {
    score += 5;
  } else if (makanan == 'Sering makan cepat saji') score += 10;
  else if (makanan == 'Banyak gula & gorengan') score += 15;
  
  final tidur = data['jam_tidur']?.toString();
  if (tidur == '5–6 jam') {
    score += 5;
  } else if (tidur == 'Kurang dari 5 jam' || tidur == 'Tidak teratur') score += 10;
  
  final stress = data['tingkat_stress']?.toString();
  if (stress == 'Ya') score += 10;
  
  final gejala = data['gejala_diabetes']?.toString();
  if (gejala == 'Kadang-kadang') {
    score += 5;
  } else if (gejala == 'Salah satu rutin') score += 10;
  else if (gejala == 'Keduanya rutin') score += 15;
  
  int finalScore = ((score / 115) * 100).round();
  return finalScore > 100 ? 100 : finalScore;
}

class DashboardContent extends ConsumerStatefulWidget {
  static final ValueNotifier<bool> hasRiskDataNotifier = ValueNotifier<bool>(false);
  static final ValueNotifier<Map<String, dynamic>?> analysisDataNotifier = ValueNotifier<Map<String, dynamic>?>(null);

  static void clearAnalysisData() {
    hasRiskDataNotifier.value = false;
    analysisDataNotifier.value = null;
  }

  final VoidCallback? onGoToProgram;
  const DashboardContent({super.key, this.onGoToProgram});

  @override
  ConsumerState<DashboardContent> createState() => _DashboardContentState();
}

class _DashboardContentState extends ConsumerState<DashboardContent> {
  late ScrollController _scrollController;
  double _scrollOpacity = 0.0;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(() {
      double offset = _scrollController.offset;
      if (offset < 0) offset = 0;
      double opacity = offset / 30.0; // Fully blurred after 30px
      if (opacity > 1.0) opacity = 1.0;
      if (_scrollOpacity != opacity) {
        setState(() {
          _scrollOpacity = opacity;
        });
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(networkProvider, (previous, next) {
      if (previous == NetworkStatus.offline && next == NetworkStatus.online) {
        ref.invalidate(latestAnalysisProvider);
        ref.invalidate(planDataProvider);
      }
    });

    final isOffline = ref.watch(networkProvider) == NetworkStatus.offline;
    final latestAnalysisAsync = ref.watch(latestAnalysisProvider);
    final planDataAsync = ref.watch(planDataProvider);
    final planData = planDataAsync.value;

    latestAnalysisAsync.when(
      data: (analysis) {
        if (analysis != null) {
          final type = analysis['type'];
          final data = analysis['data'] as Map<String, dynamic>;
          
          int score = 0;
          
          if (type == 'lab') {
            final gulaDarah = (data['gula_darah_puasa'] as num?)?.toInt() ?? 108;
            final double berat = (data['berat_badan'] as num?)?.toDouble() ?? 72.0;
            final double tinggi = (data['tinggi_badan'] as num?)?.toDouble() ?? 168.0;
            final bool riwayatKeluarga = data['riwayat_keluarga'] == 'Ya';

            final tinggiM = tinggi / 100;
            final bmi = berat / (tinggiM * tinggiM);

            if (gulaDarah >= 126) {
              score += 40;
            } else if (gulaDarah >= 100) score += 20;

            if (bmi >= 27.5) {
              score += 20;
            } else if (bmi >= 23) score += 10;

            if (riwayatKeluarga) score += 10;
            if (score > 100) score = 100;
          } else {
            if (data.containsKey('score')) {
              score = (data['score'] as num).toInt();
            } else if (data.containsKey('bmi_category')) {
              final bmiCat = data['bmi_category'] as int? ?? 0;
              final waistCat = data['waist_category'] as int? ?? 0;
              final hyper = data['hypertension'] as int? ?? 0;
              final history = data['overweight_history'] as int? ?? 0;
              if (bmiCat == 1) score += 15;
              if (bmiCat == 2) score += 30;
              if (waistCat == 1) score += 20;
              if (hyper == 1) score += 25;
              if (history == 1) score += 25;
            } else {
              score = _calculateKuesionerScore(data);
            }
          }

          String riskStatus = 'Normal';
          if (score >= 60) {
            riskStatus = 'Tinggi';
          } else if (score >= 30) {
            riskStatus = 'Sedang';
          }

          final aiResultEnvelope = analysis['ai_result'];
          if (aiResultEnvelope != null && aiResultEnvelope['aiResult'] != null) {
            final aiRes = aiResultEnvelope['aiResult'];
            final proba = aiRes['predict_proba'] as List<dynamic>? ?? [0, 0, 0];
            double p1 = (proba.length > 1) ? (proba[1] as num).toDouble() : 0.0;
            double p2 = (proba.length > 2) ? (proba[2] as num).toDouble() : 0.0;
            
            score = ((p1 + p2) * 100).round();
            
            final String aiRiskLevel = (aiRes['risk_level']?.toString() ?? "diabetes").toLowerCase();
            
            if (aiRiskLevel == "normal" || aiRiskLevel == "low") {
              riskStatus = 'Normal';
            } else if (aiRiskLevel == "prediabetes" || aiRiskLevel == "medium" || aiRiskLevel == "sedang") {
              riskStatus = 'Sedang';
            } else if (aiRiskLevel == "high" || aiRiskLevel == "diabetes" || aiRiskLevel == "tinggi") {
              riskStatus = 'Tinggi';
            }

            if (aiResultEnvelope['mode'] == 'questionnaire') {
              if (aiRiskLevel == "normal" || aiRiskLevel == "low") score = 25;
              else if (aiRiskLevel == "prediabetes" || aiRiskLevel == "medium" || aiRiskLevel == "sedang") score = 55;
              else if (aiRiskLevel == "high" || aiRiskLevel == "diabetes" || aiRiskLevel == "tinggi") score = 85;
            }

            // Final fallback to ensure riskStatus strictly matches the score ranges
            // This mirrors the logic in analysis_result_screen.dart
            if (score >= 60) {
              riskStatus = 'Tinggi';
            } else if (score >= 30) {
              riskStatus = 'Sedang';
            } else {
              riskStatus = 'Normal';
            }
          }

          WidgetsBinding.instance.addPostFrameCallback((_) {
            DashboardContent.hasRiskDataNotifier.value = true;
            DashboardContent.analysisDataNotifier.value = {
              'score': score,
              'riskStatus': riskStatus,
              'type': type,
            };
          });
        } else {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            DashboardContent.clearAnalysisData();
          });
        }
      },
      loading: () {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          DashboardContent.clearAnalysisData();
        });
      },
      error: (err, stack) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          DashboardContent.clearAnalysisData();
        });
      },
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      body: Stack(
        children: [
          SafeArea(
            top: false,
            bottom: false,
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(latestAnalysisProvider);
                ref.invalidate(planDataProvider);
                await Future.delayed(const Duration(seconds: 1));
              },
              child: SingleChildScrollView(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(parent: ClampingScrollPhysics()),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const DashboardHeader(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    const StatsCard(),
                    const SizedBox(height: 16),
                    ValueListenableBuilder<bool>(
                      valueListenable: DashboardContent.hasRiskDataNotifier,
                      builder: (context, hasRiskData, child) {
                        return ValueListenableBuilder<Map<String, dynamic>?>(
                          valueListenable: DashboardContent.analysisDataNotifier,
                          builder: (context, analysisData, child) {
                            final score = analysisData?['score'] as int? ?? 28;
                            final status = analysisData?['riskStatus'] as String? ?? 'Rendah';
                            return RiskCard(
                              riskStatus: status,
                              riskScore: score,
                            );
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    Builder(
                      builder: (context) {
                        int day = 1; // Default untuk akun baru / belum enroll
                        if (planData != null && planData['enrolled'] == true) {
                          day = planData['day'] ?? 1;
                        }
                        return ProgramProgressCard(day: day);
                      },
                    ),
                    const SizedBox(height: 24),
                    ChecklistSection(onGoToProgram: widget.onGoToProgram),
                    const SizedBox(height: 24),
                    const TipsCard(),
                    const SizedBox(height: 16),
                    const MotivationCard(),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ],
          ),
        ),
        ),
      ),
      if (_scrollOpacity > 0)
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: IgnorePointer(
            child: ShaderMask(
              shaderCallback: (bounds) {
                return const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.black, Colors.transparent],
                  stops: [0.5, 1.0],
                ).createShader(bounds);
              },
              blendMode: BlendMode.dstIn,
              child: ClipRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 15 * _scrollOpacity, sigmaY: 15 * _scrollOpacity),
                  child: Container(
                    height: MediaQuery.of(context).padding.top + 40,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          const Color(0xFFF9FAFB).withValues(alpha: 0.95 * _scrollOpacity),
                          const Color(0xFFF9FAFB).withValues(alpha: 0.0),
                        ],
                        stops: const [0.3, 1.0],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
    );
  }
}
