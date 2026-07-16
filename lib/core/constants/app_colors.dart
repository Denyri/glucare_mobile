import 'package:flutter/material.dart';

/// Kumpulan warna yang digunakan di seluruh aplikasi GluCare.
/// Mengadopsi standar Visual Design System terbaru.
class AppColors {
  AppColors._(); // Tidak bisa diinstansiasi

  // Brand Colors (Berdasarkan Design System UI Kit)
  static const Color primary = Color(0xFF2563EB);    // Primary Blue
  static const Color teal = Color(0xFF14B8A6);       // Teal (Secondary/Accent)
  static const Color success = Color(0xFF22C55E);    // Green (Success/Good)
  static const Color warning = Color(0xFFF59E0B);    // Orange (Warning/Accent)
  
  // Background & Surface
  static const Color background = Color(0xFFF1F5F9); // Light Gray Background
  static const Color surface = Color(0xFFFFFFFF);    // White Surface

  // Typography Colors (Asumsi berdasarkan standar)
  static const Color textPrimary = Color(0xFF1F2937);   // Dark Slate
  static const Color textSecondary = Color(0xFF64748B); // Slate Gray

  // Border & Dividers
  static const Color border = Color(0xFFE2E8F0);
  
  // Additional States
  static const Color error = Color(0xFFEF4444);      // Red (Danger)
}
