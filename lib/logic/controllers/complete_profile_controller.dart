import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:glucare_app/logic/providers/user_provider.dart';
import 'package:glucare_app/logic/providers/auth_provider.dart';
import 'package:glucare_app/logic/services/auth_service.dart';

// State untuk mengatur status UI di CompleteProfileScreen
class CompleteProfileState {
  final bool isLoading;
  final String? gender;
  final String? birthDate;

  const CompleteProfileState({
    this.isLoading = false,
    this.gender,
    this.birthDate,
  });

  CompleteProfileState copyWith({
    bool? isLoading,
    String? gender,
    String? birthDate,
  }) {
    return CompleteProfileState(
      isLoading: isLoading ?? this.isLoading,
      gender: gender ?? this.gender,
      birthDate: birthDate ?? this.birthDate,
    );
  }
}

// Controller (ViewModel) menggunakan Notifier
class CompleteProfileController extends Notifier<CompleteProfileState> {
  @override
  CompleteProfileState build() {
    // Inisialisasi dari profil user jika ada
    final currentUser = UserProvider.userNotifier.value;
    return CompleteProfileState(
      gender: currentUser.gender.isEmpty ? null : currentUser.gender,
      birthDate: currentUser.birthDate.isEmpty ? null : currentUser.birthDate,
    );
  }

  AuthService get _authService => ref.read(authServiceProvider);

  void setGender(String? value) {
    state = state.copyWith(gender: value);
  }

  void setBirthDate(String? value) {
    state = state.copyWith(birthDate: value);
  }

  String? _formatBirthDateForDb(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return null;
    if (RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(dateStr)) {
      return dateStr;
    }
    try {
      final parts = dateStr.split('-');
      if (parts.length == 3) {
        final day = parts[0];
        final month = parts[1];
        final year = parts[2];
        if (day.length <= 2 && year.length == 4) {
          return '$year-$month-${day.padLeft(2, '0')}';
        }
      }
    } catch (e) {
      debugPrint("Error formatting date for DB: $e");
    }
    return dateStr;
  }

  Future<void> saveProfile({
    required BuildContext context,
    required String fullName,
  }) async {
    if (fullName.trim().isEmpty || state.gender == null || state.birthDate == null) {
      _showError(context, 'Pastikan nama lengkap, jenis kelamin, dan tanggal lahir sudah terisi');
      return;
    }

    if (state.isLoading) return;
    state = state.copyWith(isLoading: true);

    try {
      final birthDateDb = _formatBirthDateForDb(state.birthDate);
      final currentUser = UserProvider.userNotifier.value;

      // Update backend
      await _authService.updateProfile(
        fullName: fullName.trim(),
        gender: state.gender,
        phone: currentUser.phone,
        birthDate: birthDateDb,
      );

      // Update local state
      UserProvider.updateProfile(
        name: fullName.trim(),
        email: currentUser.email,
        gender: state.gender ?? '',
        phone: currentUser.phone,
        birthDate: state.birthDate ?? '',
        profileImageUrl: currentUser.profileImageUrl,
      );

      ref.invalidate(userProfileProvider);

      state = state.copyWith(isLoading: false);
      
      if (context.mounted) {
        // Alur selanjutnya: Menuju halaman Pilihan Analisis
        Navigator.pushReplacementNamed(context, '/analysis-choice');
      }
    } catch (e) {
      state = state.copyWith(isLoading: false);
      if (context.mounted) {
        _showError(context, _parseError(e));
      }
    }
  }

  String _parseError(dynamic e) {
    String errorMessage = e.toString();
    if (errorMessage.startsWith('Exception: ')) {
      errorMessage = errorMessage.replaceFirst('Exception: ', '');
    }
    return errorMessage;
  }

  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
      ),
    );
  }
}

final completeProfileControllerProvider = NotifierProvider<CompleteProfileController, CompleteProfileState>(() {
  return CompleteProfileController();
});
