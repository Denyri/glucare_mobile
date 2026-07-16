import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:glucare_app/core/constants/app_colors.dart';
import 'package:glucare_app/core/widgets/common/primary_button.dart';
import 'clinical_mode_screen.dart';
import 'questionnaire_screen.dart';

class AnalysisChoiceScreen extends StatefulWidget {
  const AnalysisChoiceScreen({super.key});

  @override
  State<AnalysisChoiceScreen> createState() => _AnalysisChoiceScreenState();
}

class _AnalysisChoiceScreenState extends State<AnalysisChoiceScreen> {
  // 0 untuk belum memilih, 1 untuk Lab, 2 untuk Kuesioner
  int _selectedOption = 0; 

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1F2937)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Apakah kamu memiliki hasil pemeriksaan lab?',
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1E3A8A), // Dark blue
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Pilih opsi yang sesuai dengan kondisimu. Kamu bisa mengubahnya nanti.',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: const Color(0xFF4B5563),
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 32),

              // Option 1: Punya Hasil Lab
              _buildOptionCard(
                value: 1,
                title: 'Ya, saya punya hasil lab',
                subtitle: 'Masukkan hasil pemeriksaan laboratorium dari dokter.',
                imagePath: 'assets/images/lab.png',
              ),
              const SizedBox(height: 16),

              // Option 2: Belum Cek / Kuesioner
              _buildOptionCard(
                value: 2,
                title: 'Belum, saya belum cek ke dokter',
                subtitle: 'Isi kuesioner gaya hidup untuk estimasi risiko.',
                imagePath: 'assets/images/kuesioner.png',
              ),

              const Spacer(),

              // Button Lanjut
              PrimaryButton(
                text: 'Lanjut',
                onPressed: _selectedOption == 0
                    ? null // Disabled if nothing is selected
                    : () {
                        if (_selectedOption == 1) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const ClinicalModeScreen(isOnboarding: true),
                            ),
                          );
                        } else if (_selectedOption == 2) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const QuestionnaireScreen(isOnboarding: true),
                            ),
                          );
                        }
                      },
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOptionCard({
    required int value,
    required String title,
    required String subtitle,
    required String imagePath,
  }) {
    final isSelected = _selectedOption == value;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedOption = value;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withValues(alpha: 0.05) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primary : const Color(0xFFE5E7EB),
            width: isSelected ? 2.0 : 1.5,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    blurRadius: 15,
                    spreadRadius: 2,
                    offset: const Offset(0, 8),
                  )
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  )
                ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: 100,
              height: 100,
              child: Image.asset(
                imagePath,
                fit: BoxFit.contain,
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
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                      color: isSelected ? const Color(0xFF1E3A8A) : const Color(0xFF111827),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: const Color(0xFF6B7280),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? AppColors.primary : const Color(0xFFD1D5DB),
                  width: isSelected ? 7.0 : 1.5,
                ),
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
