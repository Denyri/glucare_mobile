import 'dart:async';
import 'dart:math' show sin;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:glucare_app/logic/services/auth_service.dart';
import 'package:glucare_app/core/constants/api_config.dart';
import 'package:glucare_app/logic/providers/user_provider.dart';
import 'package:glucare_app/core/constants/app_colors.dart';
import 'package:glucare_app/logic/services/plan_service.dart';

// ─────────────────────────────────────────────────────────────
// CustomPainter: Efek gelombang BIRU (Statis lalu naik ke atas)
// ─────────────────────────────────────────────────────────────
class _WavePainter extends CustomPainter {
  final double opacity;
  // progress: 0.0 = gelombang statis di bawah, 1.0 = menutupi seluruhnya
  final double progress;

  _WavePainter({required this.opacity, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    // Posisi awal di 82% layar (saat intro).
    final double startY = size.height * 0.82;
    final double waveTopY = startY - ((startY + 150) * progress);

    // Amplitudo mengecil saat hampir menutupi layar agar ujungnya rata
    final double amplitude = (14 + (10 * progress)) * (1.0 - progress);

    // ── Gradient: SAMA dengan warna background splash screen ──
    // Background: #0043AC (atas) → #1E88E5 (tengah) → #1565C0 (bawah)
    // Gelombang memakai warna yang identik agar terasa menyatu
    final gradientBack = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        const Color(0xFF1E88E5).withValues(alpha: opacity * 0.6), // sesuai warna tengah bg
        const Color(0xFF0043AC).withValues(alpha: opacity * 0.8), // sesuai warna atas bg
      ],
    );

    final gradientFront = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        const Color(0xFF1E88E5).withValues(alpha: opacity),       // biru tengah bg
        const Color(0xFF0043AC).withValues(alpha: opacity),       // biru tua atas bg
      ],
    );

    // ── Layer belakang dengan gradient ──
    final pathBack = Path();
    pathBack.moveTo(0, waveTopY + 20);
    for (double x = 0; x <= size.width; x++) {
      pathBack.lineTo(
        x,
        waveTopY + 20 + amplitude * sin((x / size.width) * 2 * 3.14159),
      );
    }
    pathBack.lineTo(size.width, size.height);
    pathBack.lineTo(0, size.height);
    pathBack.close();

    final Rect backRect = Rect.fromLTWH(0, waveTopY, size.width, size.height - waveTopY);
    final paintBack = Paint()
      ..shader = gradientBack.createShader(backRect)
      ..style = PaintingStyle.fill;
    canvas.drawPath(pathBack, paintBack);

    // ── Layer depan dengan gradient ──
    final pathFront = Path();
    pathFront.moveTo(0, waveTopY + 45);
    for (double x = 0; x <= size.width; x++) {
      pathFront.lineTo(
        x,
        waveTopY + 45 + (amplitude * 0.8) * sin((x / size.width) * 2 * 3.14159 + 1.0),
      );
    }
    pathFront.lineTo(size.width, size.height);
    pathFront.lineTo(0, size.height);
    pathFront.close();

    final Rect frontRect = Rect.fromLTWH(0, waveTopY + 45, size.width, size.height - waveTopY - 45);
    final paintFront = Paint()
      ..shader = gradientFront.createShader(frontRect)
      ..style = PaintingStyle.fill;
    canvas.drawPath(pathFront, paintFront);
  }

  @override
  bool shouldRepaint(_WavePainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.opacity != opacity;
}

// ─────────────────────────────────────────────────────────────
// SplashScreen utama
// ─────────────────────────────────────────────────────────────
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _introController;
  late AnimationController _outroController;

  late Animation<double> _logoScaleAnim;
  late Animation<double> _logoFadeAnim;
  late Animation<double> _textFadeAnim;
  late Animation<Offset> _textSlideAnim;
  late Animation<double> _waveProgressAnim;

  bool _isNavigating = false;

  @override
  void initState() {
    super.initState();

    // ─── Intro ───────────────────────────────────────
    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800), // Diperpanjang agar lebih smooth
    );

    _logoScaleAnim = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(
          parent: _introController, 
          curve: const ElasticOutCurve(0.8)), // Efek membal (bouncy) yang smooth
    );
    _logoFadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
          parent: _introController,
          curve: const Interval(0.0, 0.5, curve: Curves.easeIn)),
    );
    _textFadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
          parent: _introController,
          curve: const Interval(0.3, 1.0, curve: Curves.easeIn)),
    );
    _textSlideAnim =
        Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero).animate(
      CurvedAnimation(
          parent: _introController,
          curve: const Interval(0.3, 1.0, curve: Curves.easeOutCubic)),
    );

    // ─── Outro ───────────────────────────────────────
    _outroController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    // 0.0 = gelombang di bawah layar, 1.0 = menutupi seluruhnya
    _waveProgressAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _outroController, curve: Curves.easeInOut),
    );

    _introController.forward();
    _checkAuthAndNavigate();
  }

  Future<void> _checkAuthAndNavigate({bool manual = false}) async {
    if (_isNavigating) return;

    if (!manual) {
      await Future.delayed(const Duration(milliseconds: 2500));
    }

    if (!mounted || _isNavigating) return;
    _isNavigating = true;

    // Jalankan animasi gelombang menutup
    await _outroController.forward();

    if (!mounted) return;

    final authService = AuthService();
    final user = await authService.checkCurrentUser();

    if (user != null) {
      final userData = await authService.fetchUserData();
      final gender = userData?['gender']?.toString().trim() ?? '';
      final birthDate = userData?['birth_date']?.toString().trim() ?? '';

      UserProvider.clearProfile();
      UserProvider.updateProfile(
        name: userData?['fullname'] ?? user.displayName ?? 'User',
        email: user.email,
        gender: gender,
        phone: userData?['phone'] ?? '',
        birthDate: birthDate,
        profileImageUrl: userData?['profile_image'] != null &&
                userData!['profile_image'].toString().isNotEmpty
            ? (userData['profile_image'].toString().startsWith('http')
                ? userData['profile_image']
                : '${ApiConfig.baseUrl}${userData['profile_image']}')
            : null,
      );
      await UserProvider.loadLocalProfileImage(user.uid);
      if (mounted) {
        if (gender.isEmpty || birthDate.isEmpty) {
          // Paksa logout jika belum melengkapi profil
          await authService.signOut();
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    const Icon(Icons.info_outline, color: Colors.white, size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Sesi berakhir karena profil belum lengkap. Silakan login kembali.',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
                backgroundColor: const Color(0xFFF57C00),
                behavior: SnackBarBehavior.floating,
                margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                duration: const Duration(seconds: 4),
                elevation: 4,
              ),
            );
            Navigator.pushReplacementNamed(context, '/auth-choice');
          }
        } else {
          // Periksa apakah pengguna sudah terdaftar di program (sudah melewati analisis)
          try {
            await PlanService().getPlanData(user.uid);
            // Jika berhasil mengambil data plan, berarti sudah enroll
            if (mounted) {
              Navigator.pushReplacementNamed(context, '/dashboard');
            }
          } catch (e) {
            // Jika gagal (belum enroll atau belum analisis)
            if (mounted) {
              Navigator.pushReplacementNamed(context, '/analysis-choice');
            }
          }
        }
      }
    } else {
      if (mounted) Navigator.pushReplacementNamed(context, '/onboarding');
    }
  }

  @override
  void dispose() {
    _introController.dispose();
    _outroController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _checkAuthAndNavigate(manual: true),
        child: Stack(
          children: [
            // ── 1. Background Gradient ──
            Container(
              width: double.infinity,
              height: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.0, 0.7, 1.0],
                  colors: [
                    Color(0xFF0043AC),
                    Color(0xFF1E88E5),
                    AppColors.primary,
                  ],
                ),
              ),
            ),

            // ── 2. Bintang kanan atas ──
            Positioned(
              top: size.height * 0.10,
              right: size.width * 0.12,
              child: FadeTransition(
                opacity: _logoFadeAnim,
                child: Image.asset('assets/images/bintang.png', width: 36),
              ),
            ),

            // ── 3. Bintang kiri atas ──
            Positioned(
              top: size.height * 0.08,
              left: size.width * 0.15,
              child: FadeTransition(
                opacity: _logoFadeAnim,
                child: Image.asset('assets/images/bintang.png', width: 22),
              ),
            ),

            // ── 4. Awan kiri ──
            Positioned(
              top: size.height * 0.18,
              left: -12,
              child: FadeTransition(
                opacity: _logoFadeAnim,
                child: Opacity(
                  opacity: 0.6,
                  child: Image.asset('assets/images/awan.png', width: 110),
                ),
              ),
            ),

            // ── 5. Awan kanan ──
            Positioned(
              top: size.height * 0.12,
              right: -8,
              child: FadeTransition(
                opacity: _logoFadeAnim,
                child: Opacity(
                  opacity: 0.5,
                  child: Image.asset('assets/images/awan.png', width: 130),
                ),
              ),
            ),

            // ── 6. Konten utama: Logo + Teks ──
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FadeTransition(
                    opacity: _logoFadeAnim,
                    child: ScaleTransition(
                      scale: _logoScaleAnim,
                      child: Image.asset(
                        'assets/images/logo/logo glucare.png',
                        width: 280, // Logo diperbesar dari 220
                        height: 280,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => Container(
                          width: 280,
                          height: 280,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.water_drop,
                              size: 100, color: Colors.white),
                        ),
                      ),
                    ),
                  ),

                  // Menggeser posisi teks ke atas agar benar-benar menempel dengan logo
                  Transform.translate(
                    offset: const Offset(0, -40), // Geser 40 pixel ke atas mendekati logo
                    child: FadeTransition(
                      opacity: _textFadeAnim,
                      child: SlideTransition(
                        position: _textSlideAnim,
                        child: Column(
                          children: [
                          Text(
                            'GluCare',
                            style: GoogleFonts.poppins(
                              fontSize: 48,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              letterSpacing: 1.5,
                              shadows: [
                                Shadow(
                                  color: Colors.black.withValues(alpha: 0.15),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Teman Sehatmu',
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.w400,
                              color: Colors.white.withValues(alpha: 0.92),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Cegah Prediabetes Lebih Awal',
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.w400,
                              color: Colors.white.withValues(alpha: 0.92),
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

            // ── 7. GELOMBANG BIRU (Awalnya statis di bawah, lalu naik menutupi layar) ──
            AnimatedBuilder(
              animation: Listenable.merge([_introController, _outroController]),
              builder: (context, child) {
                return CustomPaint(
                  painter: _WavePainter(
                    opacity: _introController.value,
                    progress: _waveProgressAnim.value,
                  ),
                  size: size,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
