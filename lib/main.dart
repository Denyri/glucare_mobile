import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Core
import 'core/constants/app_colors.dart';
import 'core/widgets/main_nav_shell.dart';
import 'core/widgets/network_banner_wrapper.dart';

// Auth Screens
import 'screens/auth/splash_screen.dart';
import 'screens/auth/onboarding_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/auth/complete_profile_screen.dart';
import 'screens/auth/auth_choice_screen.dart';
import 'screens/auth/forgot_password_screen.dart';

// Analysis Screens (untuk push dari dalam tab)
import 'screens/analysis/clinical_mode_screen.dart';
import 'screens/analysis/analysis_result_screen.dart';
import 'screens/analysis/questionnaire_screen.dart';

// Profile sub-screens (untuk push dari dalam tab)
import 'screens/profile/edit_profile_screen.dart';
import 'screens/profile/settings/settings_screen.dart';


import 'package:google_fonts/google_fonts.dart';

import 'core/services/notification_service.dart';

final ProviderContainer globalProviderContainer = ProviderContainer();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await NotificationService().init();

  runApp(UncontrolledProviderScope(
    container: globalProviderContainer,
    child: const GluCareApp(),
  ));
}
class GluCareApp extends ConsumerWidget {
  const GluCareApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {


    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'GluCare',
      builder: (context, child) => NetworkBannerWrapper(child: child!),
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.mainBlue),
        useMaterial3: true,
        textTheme: GoogleFonts.plusJakartaSansTextTheme(
          Theme.of(context).textTheme,
        ),
      ),
      home: const SplashScreen(),
        routes: {
        '/splash': (context) => const SplashScreen(),
        '/onboarding': (context) => const OnboardingScreen(),

         '/login': (context) => const LoginScreen(),
         '/forgot-password': (context) => const ForgotPasswordScreen(),
         '/auth-choice': (context) => const AuthChoiceScreen(),
        '/register': (context) => const RegisterScreen(),
        '/complete-profile': (context) => const CompleteProfileScreen(),

         '/dashboard': (context) => const MainNavShell(initialIndex: 0),
         '/analysis': (context) => const MainNavShell(initialIndex: 1),
         '/recommendation': (context) => const MainNavShell(initialIndex: 2),
         '/progress': (context) => const MainNavShell(initialIndex: 3),
         '/profile': (context) => const MainNavShell(initialIndex: 4),

           '/clinical-mode': (context) => const ClinicalModeScreen(),

           '/analysis-result': (context) =>
               const AnalysisResultScreen(
                  gulaDarah: 0,
                     berat: 0.0,
                       tinggi: 1.0,
             ),

          '/questionnaire': (context) => const QuestionnaireScreen(),
           '/settings': (context) => const SettingsScreen(),
           '/edit-profile': (context) => const EditProfileScreen(),
       },
    );
  }
}