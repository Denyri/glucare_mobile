import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum ToastType { success, error, info, warning }

class AppToast {
  static void show(BuildContext context, String message, {ToastType type = ToastType.info}) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    
    Color bgColor;
    Color iconColor;
    IconData icon;
    
    switch (type) {
      case ToastType.success:
        bgColor = const Color(0xFFECFDF5);
        iconColor = const Color(0xFF10B981);
        icon = Icons.check_circle_rounded;
        break;
      case ToastType.error:
        bgColor = const Color(0xFFFEF2F2);
        iconColor = const Color(0xFFEF4444);
        icon = Icons.error_rounded;
        break;
      case ToastType.warning:
        bgColor = const Color(0xFFFFFBEB);
        iconColor = const Color(0xFFF59E0B);
        icon = Icons.warning_rounded;
        break;
      case ToastType.info:
      default:
        bgColor = const Color(0xFFEFF6FF);
        iconColor = const Color(0xFF3B82F6);
        icon = Icons.info_rounded;
        break;
    }

    final snackBar = SnackBar(
      elevation: 0,
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.transparent,
      margin: const EdgeInsets.only(bottom: 24, left: 24, right: 24),
      duration: const Duration(seconds: 3),
      content: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 20,
              offset: const Offset(0, 10),
            )
          ],
          border: Border.all(color: bgColor, width: 2),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: bgColor,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                message,
                style: GoogleFonts.poppins(
                  color: const Color(0xFF1F2937),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  static void showSuccess(BuildContext context, String message) => show(context, message, type: ToastType.success);
  static void showError(BuildContext context, String message) => show(context, message, type: ToastType.error);
  static void showWarning(BuildContext context, String message) => show(context, message, type: ToastType.warning);
  static void showInfo(BuildContext context, String message) => show(context, message, type: ToastType.info);
}
