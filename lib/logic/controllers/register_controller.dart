import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:glucare_app/logic/providers/user_provider.dart';
import 'package:glucare_app/logic/providers/auth_provider.dart';
import 'package:glucare_app/logic/services/auth_service.dart';

// State untuk mengatur status UI (loading, dll) di RegisterScreen
class RegisterState {
  final bool isLoading;
  final bool obscurePassword;
  final bool obscureConfirmPassword;
  final bool agreeTerms;

  const RegisterState({
    this.isLoading = false,
    this.obscurePassword = true,
    this.obscureConfirmPassword = true,
    this.agreeTerms = false,
  });

  RegisterState copyWith({
    bool? isLoading,
    bool? obscurePassword,
    bool? obscureConfirmPassword,
    bool? agreeTerms,
  }) {
    return RegisterState(
      isLoading: isLoading ?? this.isLoading,
      obscurePassword: obscurePassword ?? this.obscurePassword,
      obscureConfirmPassword: obscureConfirmPassword ?? this.obscureConfirmPassword,
      agreeTerms: agreeTerms ?? this.agreeTerms,
    );
  }
}

// Controller (ViewModel) menggunakan Notifier
class RegisterController extends Notifier<RegisterState> {
  @override
  RegisterState build() => const RegisterState();

  AuthService get _authService => ref.read(authServiceProvider);

  void togglePasswordVisibility() {
    state = state.copyWith(obscurePassword: !state.obscurePassword);
  }

  void toggleConfirmPasswordVisibility() {
    state = state.copyWith(obscureConfirmPassword: !state.obscureConfirmPassword);
  }

  void toggleAgreeTerms(bool? value) {
    state = state.copyWith(agreeTerms: value ?? false);
  }

  Future<void> handleRegister({
    required BuildContext context,
    required String fullName,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    if (state.isLoading) return;

    if (!state.agreeTerms) {
      _showError(context, 'Anda harus menyetujui Syarat & Ketentuan');
      return;
    }

    state = state.copyWith(isLoading: true);

    try {
      // Panggil signUp tanpa gender dan birthDate (disimpan untuk Complete Profile)
      final user = await _authService.signUp(
        fullName: fullName.trim(),
        email: email.trim(),
        password: password,
      );

      // Simpan profile ke local state
      UserProvider.clearProfile();
      UserProvider.updateProfile(
        name: fullName.trim(),
        email: email.trim(),
      );

      state = state.copyWith(isLoading: false);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Registrasi berhasil! Silakan lengkapi profil Anda.'),
            backgroundColor: Colors.green,
          ),
        );
        // Langsung arahkan ke Complete Profile (alur baru)
        Navigator.pushNamedAndRemoveUntil(context, '/complete-profile', (route) => false);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false);
      if (context.mounted) _showError(context, _parseError(e));
    }
  }

  Future<void> handleGoogleRegister(BuildContext context) async {
    if (state.isLoading) return;
    state = state.copyWith(isLoading: true);

    try {
      final user = await _authService.signInWithGoogle();
      if (user != null) {
        final userData = await _authService.fetchUserData();
        
        final gender = userData?['gender']?.toString().trim() ?? '';
        final birthDate = userData?['birth_date']?.toString().trim() ?? '';

        UserProvider.clearProfile();
        UserProvider.updateProfile(
          name: userData?['fullname'] ?? user.displayName ?? 'User',
          email: user.email,
          gender: userData?['gender'] ?? '',
          phone: userData?['phone'] ?? '',
          birthDate: userData?['birth_date'] ?? '',
          profileImageUrl: userData?['profile_image'],
        );

        state = state.copyWith(isLoading: false);

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Registrasi dengan Google berhasil!'),
              backgroundColor: Colors.green,
            ),
          );
          
          if (gender.isEmpty || birthDate.isEmpty) {
            Navigator.pushNamedAndRemoveUntil(context, '/complete-profile', (route) => false);
          } else {
            Navigator.pushNamedAndRemoveUntil(context, '/dashboard', (route) => false);
          }
        }
      } else {
        state = state.copyWith(isLoading: false);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false);
      if (context.mounted) _showError(context, _parseError(e));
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

// Provider untuk inject RegisterController
final registerControllerProvider = NotifierProvider<RegisterController, RegisterState>(() {
  return RegisterController();
});
