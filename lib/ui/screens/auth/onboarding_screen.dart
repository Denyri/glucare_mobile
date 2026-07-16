import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:glucare_app/core/constants/app_colors.dart'; // Impor AppColors

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Map<String, String>> _pages = [
    {
      'image': 'assets/images/onboarding/onboarding1.png',
      'title': 'Cegah Prediabetes\nSebelum Terlambat',
      'subtitle':
          'Kenali risiko prediabetes lebih awal menggunakan AI dan mulai perjalanan hidup sehatmu',
    },
    {
      'image': 'assets/images/onboarding/onboarding2.png',
      'title': 'Belum Punya Hasil Lab?\nTidak Masalah',
      'subtitle':
          'Gunakan kuesioner gaya hidup atau masukkan hasil laboratorium untuk mendapatkan analisis yang lebih akurat.',
    },
    {
      'image': 'assets/images/onboarding/onboarding 3.png',
      'title': 'Bangun Kebiasaan\nSehat Setiap Hari',
      'subtitle':
          'Ikuti tantangan harian, catat aktivitasmu, dan lihat perkembangan kesehatan secara bertahap.',
    },
    {
      'image': 'assets/images/onboarding/onboarding 4.png',
      'title': 'Lihat Perubahan\nYang Nyata',
      'subtitle':
          'Pantau grafik kesehatan, tingkat risiko, dan pencapaianmu dalam satu dashboard',
    },
  ];

  void _onNext() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      Navigator.pushReplacementNamed(context, '/auth-choice');
    }
  }

  void _onBack() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    
    return Scaffold(
      backgroundColor: AppColors.surface, // Menggunakan AppColors.surface
      body: SafeArea(
        child: Column(
          children: [
            // Tombol Lewati di Kanan Atas
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(right: 24.0, top: 16.0),
                child: GestureDetector(
                  onTap: () {
                    Navigator.pushReplacementNamed(context, '/auth-choice');
                  },
                  child: Text(
                    'Lewati',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                itemCount: _pages.length,
                itemBuilder: (context, index) {
                  final page = _pages[index];
                  
                  final imageWidget = Expanded(
                    child: Image.asset(
                      page['image']!,
                      fit: BoxFit.contain,
                      width: double.infinity, // Paksa untuk selebar mungkin
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: double.infinity,
                          color: AppColors.background,
                          child: const Center(
                            child: Icon(Icons.image_not_supported,
                                size: 50, color: AppColors.textSecondary),
                          ),
                        );
                      },
                    ),
                  );

                  final textWidget = Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32.0),
                    child: Column(
                      children: [
                        Text(
                          page['title']!,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          page['subtitle']!,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w400,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  );

                  if (index == 0) {
                    // Layout Halaman 1: Gambar di atas, Teks di bawah
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 16),
                        imageWidget,
                        const SizedBox(height: 8),
                        textWidget,
                        const SizedBox(height: 48), // Jarak ke dots
                      ],
                    );
                  } else {
                    // Layout Halaman 2, 3, 4: Teks di atas, Gambar di bawah
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 48),
                        textWidget,
                        const SizedBox(height: 8), // Jarak diperkecil agar gambar lebih dekat dengan tulisan
                        imageWidget,
                        const SizedBox(height: 16), // Jarak ke dots agar gambar tidak terpotong dots
                      ],
                    );
                  }
                },
              ),
            ),
            // Dots
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _pages.length,
                (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 5),
                  width: _currentPage == index ? 24 : 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: _currentPage == index
                        ? AppColors.primary // Active Dot = Primary
                        : AppColors.primary.withValues(alpha: 0.2), // Inactive Dot = transparan primary
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 40),
            // Bottom Buttons
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              child: _currentPage == 0
                  ? SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: _onNext,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary, // Button Background
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          'Mulai',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    )
                  : Row(
                      children: [
                        Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.5), // Back button border
                              width: 1.5,
                            ),
                          ),
                          child: IconButton(
                            onPressed: _onBack,
                            icon: const Icon(
                              Icons.arrow_back,
                              color: AppColors.primary, // Back button icon color
                              size: 24,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: SizedBox(
                            height: 54,
                            child: ElevatedButton(
                              onPressed: _onNext,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary, // Button Background
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                elevation: 0,
                              ),
                              child: Text(
                                _currentPage == _pages.length - 1
                                    ? 'Mulai Sekarang'
                                    : 'Lanjut',
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
