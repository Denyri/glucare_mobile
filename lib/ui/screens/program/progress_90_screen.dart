import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:glucare_app/core/constants/app_colors.dart';
import 'package:glucare_app/ui/screens/progress/tabs/hari_90_tab.dart';

class Progress90Screen extends StatelessWidget {
  const Progress90Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Progress 90 Hari',
          style: GoogleFonts.poppins(
            color: const Color(0xFF1F2937),
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: const SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Hari90Tab(),
        ),
      ),
    );
  }
}
