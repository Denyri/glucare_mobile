import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:glucare_app/core/constants/app_colors.dart';

class AuthChoiceScreen extends StatelessWidget {
  const AuthChoiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // ── Gelombang Biru Bawah ──
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _WaveBackground(width: size.width),
          ),

          // ── Konten Utama ──
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Logo atas kiri
                  const Spacer(flex: 1),
                  Align(
                    alignment: Alignment.center,
                    child: Image.asset(
                      'assets/images/logo/logo glucare.png',
                      width: 100,
                      height: 100,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.water_drop,
                        color: AppColors.primary,
                        size: 100,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Judul
                  Text(
                    'Selamat Datang',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 32, // Ukuran teks dibesarkan
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF15224F),
                    ),
                  ),
                  RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      text: 'Di ',
                      style: GoogleFonts.poppins(
                        fontSize: 32, // Ukuran teks dibesarkan
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF15224F),
                      ),
                      children: [
                        TextSpan(
                          text: 'GluCare',
                          style: GoogleFonts.poppins(
                            fontSize: 32, // Ukuran teks dibesarkan
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Silahkan masuk atau daftar\nuntuk melanjutkan',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.grey.shade500,
                      height: 1.6,
                    ),
                  ),

                  const Spacer(flex: 3),

                  // ── Tombol Masuk ──
                  SizedBox(
                    width: double.infinity,
                    height: 58,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pushNamed(context, '/login'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(50),
                        ),
                      ),
                      child: Text(
                        'Masuk',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ── Tombol Daftar ──
                  SizedBox(
                    width: double.infinity,
                    height: 58,
                    child: OutlinedButton(
                      onPressed: () => Navigator.pushNamed(context, '/register'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.primary, width: 1.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(50),
                        ),
                      ),
                      child: Text(
                        'Daftar',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),

                  // ── Divider ──
                  Row(
                    children: [
                      Expanded(
                        child: Divider(color: Colors.grey.shade300, thickness: 1),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          'atau masuk dengan',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Divider(color: Colors.grey.shade300, thickness: 1),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // ── Tombol Sosial ──
                  Row(
                    children: [
                      // Google
                      Expanded(
                        child: _SocialButton(
                          onPressed: () {
                            // TODO: Google Sign In
                          },
                          icon: SvgPicture.asset(
                            'assets/images/google_logo.svg',
                            width: 22,
                          ),
                          label: 'Google',
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Apple
                      Expanded(
                        child: _SocialButton(
                          onPressed: () {
                            // TODO: Apple Sign In
                          },
                          icon: const Icon(
                            Icons.apple,
                            size: 26,
                            color: Colors.black87,
                          ),
                          label: 'Apple',
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 140), // Ruang untuk gelombang bawah
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Tombol Sosial Reusable ──
class _SocialButton extends StatelessWidget {
  final VoidCallback onPressed;
  final Widget icon;
  final String label;

  const _SocialButton({
    required this.onPressed,
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          side: BorderSide(color: Colors.grey.shade200, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            icon,
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── CustomPainter: Gelombang Biru di Bawah ──
class _WaveBackground extends StatelessWidget {
  final double width;
  const _WaveBackground({required this.width});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(width, 170),
      painter: _WavePainterBottom(),
    );
  }
}

class _WavePainterBottom extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Gradient memudar dari putih (menyatu background) ke biru muda
    final gradientBack = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Colors.white.withValues(alpha: 0.1),
        const Color(0xFF90CAF9),
      ],
    );

    final gradientFront = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Colors.white.withValues(alpha: 0.1),
        const Color(0xFF64B5F6),
      ],
    );

    // Layer 1: Gelombang belakang (2 layer saja)
    final pathBack = Path();
    pathBack.moveTo(0, size.height * 0.45);
    pathBack.cubicTo(
      size.width * 0.25, size.height * 0.1,
      size.width * 0.55, size.height * 0.7,
      size.width, size.height * 0.35,
    );
    pathBack.lineTo(size.width, size.height);
    pathBack.lineTo(0, size.height);
    pathBack.close();
    
    final paintBack = Paint()
      ..shader = gradientBack.createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;
    canvas.drawPath(pathBack, paintBack);

    // Layer 2: Gelombang depan
    final pathFront = Path();
    pathFront.moveTo(0, size.height * 0.65);
    pathFront.cubicTo(
      size.width * 0.3, size.height * 0.3,
      size.width * 0.65, size.height * 0.85,
      size.width, size.height * 0.5,
    );
    pathFront.lineTo(size.width, size.height);
    pathFront.lineTo(0, size.height);
    pathFront.close();
    
    final paintFront = Paint()
      ..shader = gradientFront.createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;
    canvas.drawPath(pathFront, paintFront);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
