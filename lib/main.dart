import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Core
import 'core/constants/app_colors.dart';
import 'core/widgets/layout/main_nav_shell.dart';
import 'core/widgets/layout/network_banner_wrapper.dart';

// Auth Screens
import 'package:glucare_app/ui/screens/auth/splash_screen.dart';
import 'package:glucare_app/ui/screens/auth/onboarding_screen.dart';
import 'package:glucare_app/ui/screens/auth/login_screen.dart';
import 'package:glucare_app/ui/screens/auth/register_screen.dart';
import 'package:glucare_app/ui/screens/auth/complete_profile_screen.dart';
import 'package:glucare_app/ui/screens/auth/auth_choice_screen.dart';
import 'package:glucare_app/ui/screens/auth/forgot_password_screen.dart';

// Analysis Screens (untuk push dari dalam tab)
import 'package:glucare_app/ui/screens/analysis/analysis_choice_screen.dart';
import 'package:glucare_app/ui/screens/analysis/clinical_mode_screen.dart';
import 'package:glucare_app/ui/screens/analysis/analysis_result_screen.dart';
import 'package:glucare_app/ui/screens/analysis/questionnaire_screen.dart';
import 'package:glucare_app/ui/screens/analysis/analysis_history_screen.dart';

// Recommendation Onboarding
import 'package:glucare_app/ui/screens/recommendation/recommendation_onboarding_screen.dart';

// Intervention Program Intro
import 'package:glucare_app/ui/screens/program/intervention_program_intro_screen.dart';
import 'package:glucare_app/ui/screens/program/setup_program_screen.dart';
import 'package:glucare_app/ui/screens/program/glucose_tracking_screen.dart';

// Profile sub-screens (untuk push dari dalam tab)
import 'package:glucare_app/ui/screens/profile/edit_profile_screen.dart';
import 'package:glucare_app/ui/screens/profile/settings/settings_screen.dart';
import 'package:glucare_app/ui/screens/profile/notification_history_screen.dart';


import 'package:google_fonts/google_fonts.dart';

import 'package:glucare_app/logic/services/notification_service.dart';

final ProviderContainer globalProviderContainer = ProviderContainer();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await NotificationService().init();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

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
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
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

           '/analysis-choice': (context) => const AnalysisChoiceScreen(),
           '/clinical-mode': (context) => const ClinicalModeScreen(),

           '/analysis-result': (context) =>
               const AnalysisResultScreen(
                  gulaDarah: 0,
                     berat: 0.0,
                       tinggi: 1.0,
             ),

          '/questionnaire': (context) => const QuestionnaireScreen(),
           '/analysis-history': (context) => const AnalysisHistoryScreen(),
           
           '/recommendation-onboarding': (context) => const RecommendationOnboardingScreen(),
           '/intervention-intro': (context) => const InterventionProgramIntroScreen(),
           '/setup-program': (context) => const SetupProgramScreen(),
           '/glucose-tracking': (context) => const GlucoseTrackingScreen(),

           '/settings': (context) => const SettingsScreen(),
           '/edit-profile': (context) => const EditProfileScreen(),
           '/notifications': (context) => const NotificationHistoryScreen(),
       },
    );
  }
}