import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:glucare_app/logic/services/auth_service.dart';
import 'clinical_mode_screen.dart';
import 'questionnaire_screen.dart';
import 'analysis_history_screen.dart';

class AnalysisContent extends StatefulWidget {
  const AnalysisContent({super.key});

  @override
  State<AnalysisContent> createState() => _AnalysisContentState();
}

class _AnalysisContentState extends State<AnalysisContent> {
  final AuthService _authService = AuthService();
  List<Map<String, dynamic>> _history = [];
  bool _isLoading = true;
  ScrollController _scrollController = ScrollController();
  double _scrollOpacity = 0.0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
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
    _fetchHistory();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _fetchHistory() async {
    final history = await _authService.fetchAnalysisHistory();
    if (mounted) {
      setState(() {
        _history = history.take(3).toList(); // Ambil maksimal 3 untuk preview
        _isLoading = false;
      });
    }
  }

  int _extractScore(Map<String, dynamic> item) {
    try {
      if (item['aiResult'] != null) {
        final aiResult = item['aiResult'];
        final mode = item['mode'];
        if (mode == 'clinical') {
          if (aiResult['predict_proba'] != null) {
            final proba = aiResult['predict_proba'] as List;
            if (proba.length >= 3) {
              return (((proba[1] as num) + (proba[2] as num)) * 100).round();
            }
          }
        }
        
        // Fallback to risk level
        final riskLevel = aiResult['risk_level']?.toString().toLowerCase() ?? 'normal';
        if (riskLevel == 'diabetes' || riskLevel == 'high') return 85;
        if (riskLevel == 'prediabetes' || riskLevel == 'medium') return 55;
        return 25;
      }
    } catch (e) {
      debugPrint("Error extracting score for history item: $e");
    }
    return 0;
  }

  String _formatDate(String isoString) {
    if (isoString.isEmpty) return '';
    try {
      final date = DateTime.parse(isoString).toLocal();
      final dateStr = DateFormat('dd MMM yyyy').format(date);
      final timeStr = DateFormat('HH:mm').format(date);
      return '$dateStr  •  $timeStr';
    } catch (e) {
      return isoString.split('T').first;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          SafeArea(
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
              child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              
              // NEW BIG CARD FOR MODE ANALISIS
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFF1F5F9)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pilih Mode Analisis',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF0D1B54),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildModeCard(
                      context: context,
                      title: 'Data Lab (Klinis)',
                      description: 'Gunakan hasil pemeriksaan laboratorium untuk analisis risiko lebih akurat.',
                      imagePath: 'assets/images/lab.png',
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const ClinicalModeScreen()));
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildModeCard(
                      context: context,
                      title: 'Kuesioner',
                      description: 'Jawab beberapa pertanyaan sederhana tentang kesehatanmu.',
                      imagePath: 'assets/images/kuesioner.png',
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const QuestionnaireScreen()));
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // NEW BIG CARD FOR RIWAYAT ANALISIS
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFF1F5F9)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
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
                          'Riwayat Analisis',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF0D1B54),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.push(context, MaterialPageRoute(builder: (context) => const AnalysisHistoryScreen()));
                          },
                          child: Text(
                            'Lihat Semua',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF2563EB),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _isLoading
                        ? const Center(child: Padding(
                            padding: EdgeInsets.all(20.0),
                            child: CircularProgressIndicator(),
                          ))
                        : _history.isEmpty
                            ? Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(20.0),
                                  child: Text(
                                    'Belum ada riwayat',
                                    style: GoogleFonts.poppins(color: Colors.grey),
                                  ),
                                ),
                              )
                            : Column(
                                children: _history.map((item) {
                                  final score = _extractScore(item);
                                  final dateText = _formatDate(item['saved_at'] ?? '');
                                  
                                  Color scoreColor = const Color(0xFF10B981); // Rendah
                                  Color badgeBgColor = const Color(0xFFD1FAE5);
                                  String riskText = 'Risiko Rendah';
                                  String badgeText = 'Rendah';
                                  String iconPath = 'assets/images/analisis/baik.png';

                                  if (score >= 60) {
                                    scoreColor = const Color(0xFFEF4444); // Tinggi
                                    badgeBgColor = const Color(0xFFFEE2E2);
                                    riskText = 'Risiko Tinggi';
                                    badgeText = 'Tinggi';
                                    iconPath = 'assets/images/analisis/warning.png';
                                  } else if (score >= 30) {
                                    scoreColor = const Color(0xFFF59E0B); // Sedang
                                    badgeBgColor = const Color(0xFFFEF3C7);
                                    riskText = 'Risiko Sedang';
                                    badgeText = 'Sedang';
                                    iconPath = 'assets/images/analisis/sedang.png';
                                  }

                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 12.0),
                                    child: _buildHistoryCard(
                                      title: riskText,
                                      date: dateText,
                                      badgeText: badgeText,
                                      badgeColor: scoreColor,
                                      badgeBgColor: badgeBgColor,
                                      iconPath: iconPath,
                                    ),
                                  );
                                }).toList(),
                              ),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
              _buildFooterBanner(),
              const SizedBox(height: 100), // Padding untuk bottom navigation bar
            ],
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
                          Colors.white.withValues(alpha: 0.95 * _scrollOpacity),
                          Colors.white.withValues(alpha: 0.0),
                        ],
                        stops: const [0.3, 1.0],
                      ),
                    ),
                  ),
                ), // BackdropFilter
              ), // ClipRect
            ), // ShaderMask
          ), // IgnorePointer
        ), // Positioned
      ],
    ),
    );
  }

  Widget _buildHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Text(
                'Analisis',
                style: GoogleFonts.poppins(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF0D1B54),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Pilih cara analisis yang\npaling sesuai untukmu.',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF6B7280),
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
        // Menggunakan aset robot analisis
        Transform.translate(
          offset: const Offset(20, 30), // Geser ke kanan (20) dan ke bawah (30)
          child: Image.asset(
            'assets/images/analisis/robot analisis.png',
            width: 190,
            height: 190,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) => const SizedBox(width: 190, height: 190, child: Placeholder()),
          ),
        ),
      ],
    );
  }

  Widget _buildModeCard({
    required BuildContext context,
    required String title,
    required String description,
    required String imagePath,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: const Color(0xFFF4F8FF),
                borderRadius: BorderRadius.circular(16),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset(
                  imagePath,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => const Icon(Icons.image, color: Colors.grey),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0D1B54),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF6B7280),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right_rounded, color: Color(0xFF2563EB)),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryCard({
    required String title,
    required String date,
    required String badgeText,
    required Color badgeColor,
    required Color badgeBgColor,
    required String iconPath,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Image.asset(
            iconPath,
            width: 48,
            height: 48,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) => Icon(Icons.security, color: badgeColor, size: 48),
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
                    fontWeight: FontWeight.w600,
                    color: badgeColor, // Menyamakan warna title dengan badge/icon
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  date,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: badgeBgColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              badgeText,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: badgeColor,
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Icon(Icons.chevron_right_rounded, color: Color(0xFF2563EB), size: 20),
        ],
      ),
    );
  }

  Widget _buildFooterBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFF4F8FF), Color(0xFFE8F1FF)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Image.asset(
            'assets/images/analisis/robot analisis.png',
            width: 100,
            height: 100,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) => const SizedBox(width: 100, height: 100, child: Placeholder()),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mengapa Analisis Penting?',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0D1B54),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Deteksi dini membantu mencegah risiko komplikasi lebih serius.',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF6B7280),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: Color(0xFF2563EB)),
        ],
      ),
    );
  }
}
