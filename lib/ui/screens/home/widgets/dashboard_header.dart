import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:glucare_app/logic/providers/user_provider.dart';

class DashboardHeader extends StatelessWidget {
  const DashboardHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.topRight,
          radius: 1.2,
          colors: [
            const Color(0xFF93C5FD).withValues(alpha: 0.25),
            Colors.transparent,
          ],
        ),
      ),
      padding: EdgeInsets.fromLTRB(24, MediaQuery.of(context).padding.top + 20, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Greeting & Illustration
          SizedBox(
            height: 180,
            width: double.infinity,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  right: -26,
                  bottom: -35,
                  child: Image.asset(
                    'assets/images/dashboard/header_character.png',
                    height: 200,
                    fit: BoxFit.contain,
                  ),
                ),
                Positioned(
                  left: 0,
                  bottom: 40,
                  child: SizedBox(
                    width: 200, // Constrain width so text wraps nicely
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ValueListenableBuilder<UserData>(
                          valueListenable: UserProvider.userNotifier,
                          builder: (context, userData, child) {
                            final name = userData.name.isNotEmpty ? userData.name.split(' ')[0] : 'Pengguna';
                            return RichText(
                              text: TextSpan(
                                style: GoogleFonts.poppins(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF1F2937),
                                ),
                                children: [
                                  const TextSpan(text: 'Halo, '),
                                  TextSpan(
                                    text: '$name!',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF2563EB),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Langkah kecil hari ini,\nperubahan besar untuk\nmasa depanmu.',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: const Color(0xFF6B7280),
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
