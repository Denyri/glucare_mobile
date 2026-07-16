import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:glucare_app/core/constants/app_colors.dart';
import 'package:glucare_app/logic/services/auth_service.dart';

class AnalysisHistoryScreen extends StatefulWidget {
  const AnalysisHistoryScreen({super.key});

  @override
  State<AnalysisHistoryScreen> createState() => _AnalysisHistoryScreenState();
}

class _AnalysisHistoryScreenState extends State<AnalysisHistoryScreen> {
  final AuthService _authService = AuthService();
  List<Map<String, dynamic>> _history = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchHistory();
  }

  Future<void> _fetchHistory() async {
    final history = await _authService.fetchAnalysisHistory();
    if (mounted) {
      setState(() {
        _history = history;
        _isLoading = false;
      });
    }
  }

  String _formatDate(String isoString) {
    try {
      final date = DateTime.parse(isoString);
      return DateFormat('dd MMM yyyy, HH:mm').format(date);
    } catch (e) {
      return isoString;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text(
          'Riwayat Analisis',
          style: GoogleFonts.poppins(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _history.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.history_rounded, size: 64, color: AppColors.border),
                      const SizedBox(height: 16),
                      Text(
                        'Belum ada riwayat analisis',
                        style: GoogleFonts.poppins(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(24),
                  itemCount: _history.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 16),
                  itemBuilder: (context, index) {
                    final item = _history[index];
                    final mode = item['mode'] == 'clinical' ? 'Lab/Klinis' : 'Kuesioner';
                    final date = _formatDate(item['saved_at'] ?? '');
                    final score = _extractScore(item);
                    
                    Color scoreColor = const Color(0xFF10B981); // Rendah
                    String riskText = 'Risiko Rendah';
                    if (score >= 60) {
                      scoreColor = const Color(0xFFEF4444); // Tinggi
                      riskText = 'Risiko Tinggi';
                    } else if (score >= 30) {
                      scoreColor = const Color(0xFFF59E0B); // Sedang
                      riskText = 'Risiko Sedang';
                    }

                    return GestureDetector(
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          '/analysis-result',
                          arguments: {
                            'isHistoryItem': true,
                            'historyData': item,
                          },
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.02),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: scoreColor.withValues(alpha: 0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                item['mode'] == 'clinical' 
                                  ? Icons.science_rounded 
                                  : Icons.assignment_rounded,
                                color: scoreColor,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Tes $mode',
                                    style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    date,
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '$score%',
                                  style: GoogleFonts.poppins(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: scoreColor,
                                  ),
                                ),
                                Text(
                                  riskText,
                                  style: GoogleFonts.poppins(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: scoreColor,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
