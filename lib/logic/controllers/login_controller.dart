import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:glucare_app/core/constants/api_config.dart';
import 'package:glucare_app/logic/providers/user_provider.dart';
import 'package:glucare_app/logic/providers/auth_provider.dart';
import 'package:glucare_app/logic/services/auth_service.dart';
import 'package:glucare_app/logic/services/plan_service.dart';

// State untuk mengatur status UI (loading, dll) di LoginScreen
class LoginState {
  final bool isLoading;
  final bool obscurePassword;
  final bool rememberMe;

  const LoginState({
    this.isLoading = false,
    this.obscurePassword = true,
    this.rememberMe = true,
  });

  LoginState copyWith({
    bool? isLoading,
    bool? obscurePassword,
    bool? rememberMe,
  }) {
    return LoginState(
      isLoading: isLoading ?? this.isLoading,
      obscurePassword: obscurePassword ?? this.obscurePassword,
      rememberMe: rememberMe ?? this.rememberMe,
    );
  }
}

// Controller (ViewModel) menggunakan Notifier seperti pada plan_service.dart
class LoginController extends Notifier<LoginState> {
  @override
  LoginState build() => const LoginState();

  AuthService get _authService => ref.read(authServiceProvider);

  void togglePasswordVisibility() {
    state = state.copyWith(obscurePassword: !state.obscurePassword);
  }

  void toggleRememberMe(bool? value) {
    state = state.copyWith(rememberMe: value ?? false);
  }

  Future<void> handleLogin({
    required BuildContext context,
    required String email,
    required String password,
  }) async {
    if (state.isLoading) return;

    state = state.copyWith(isLoading: true);

    try {
      final user = await _authService.signIn(
        email: email.trim(),
        password: password,
      );

      final userData = await _authService.fetchUserData();
      
      final gender = userData?['gender']?.toString().trim() ?? '';
      final birthDate = userData?['birth_date']?.toString().trim() ?? '';

      _updateProfile(user, userData);

      state = state.copyWith(isLoading: false);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Login berhasil!'),
            backgroundColor: Colors.green,
          ),
        );
        
        if (gender.isEmpty || birthDate.isEmpty) {
          Navigator.pushReplacementNamed(context, '/complete-profile');
        } else {
          try {
            await PlanService().getPlanData(user.uid);
            if (context.mounted) Navigator.pushReplacementNamed(context, '/dashboard');
          } catch (e) {
            if (context.mounted) Navigator.pushReplacementNamed(context, '/analysis-choice');
          }
        }
      }
    } catch (e) {
      state = state.copyWith(isLoading: false);
      if (context.mounted) _showError(context, _parseError(e));
    }
  }

  Future<void> handleGoogleLogin(BuildContext context) async {
    if (state.isLoading) return;
    state = state.copyWith(isLoading: true);

    try {
      final user = await _authService.signInWithGoogle();
      if (user != null) {
        final userData = await _authService.fetchUserData();
        
        final gender = userData?['gender']?.toString().trim() ?? '';
        final birthDate = userData?['birth_date']?.toString().trim() ?? '';

        _updateProfile(user, userData);

        state = state.copyWith(isLoading: false);

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Login dengan Google berhasil!'),
              backgroundColor: Colors.green,
            ),
          );
          
          if (gender.isEmpty || birthDate.isEmpty) {
            Navigator.pushReplacementNamed(context, '/complete-profile');
          } else {
            try {
              await PlanService().getPlanData(user.uid);
              if (context.mounted) Navigator.pushReplacementNamed(context, '/dashboard');
            } catch (e) {
              if (context.mounted) Navigator.pushReplacementNamed(context, '/analysis-choice');
            }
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

  void _updateProfile(dynamic user, Map<String, dynamic>? userData) async {
    UserProvider.clearProfile();
    UserProvider.updateProfile(
      name: userData?['fullname'] ?? user.displayName ?? 'User',
      email: user.email,
      gender: userData?['gender'] ?? '',
      phone: userData?['phone'] ?? '',
      birthDate: userData?['birth_date'] ?? '',
      profileImageUrl: userData?['profile_image'] != null && userData!['profile_image'].toString().isNotEmpty
          ? (userData['profile_image'].toString().startsWith('http')
              ? userData['profile_image']
              : '${ApiConfig.baseUrl}${userData['profile_image']}')
          : null,
    );
    await UserProvider.loadLocalProfileImage(user.uid);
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

// Provider untuk inject LoginController
final loginControllerProvider = NotifierProvider<LoginController, LoginState>(() {
  return LoginController();
});
