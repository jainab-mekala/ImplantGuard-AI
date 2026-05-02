import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:implantguard_ai/screens/splash_screen.dart';
import 'package:implantguard_ai/screens/onboarding_screen.dart';
import 'package:implantguard_ai/screens/diagnostic_wizard_screen.dart';
import 'package:implantguard_ai/screens/result_screen.dart';
import 'package:implantguard_ai/screens/auth/login_screen.dart';
import 'package:implantguard_ai/screens/auth/register_screen.dart';
import 'package:implantguard_ai/screens/dashboard/dashboard_screen.dart';
import 'package:implantguard_ai/screens/patients/patients_list_screen.dart';
import 'package:implantguard_ai/screens/patients/add_patient_screen.dart';
import 'package:implantguard_ai/screens/patients/patient_detail_screen.dart';
import 'package:implantguard_ai/screens/implants/add_implant_screen.dart';
import 'package:implantguard_ai/screens/implants/implant_detail_screen.dart';
import 'package:implantguard_ai/screens/monitoring/monitoring_screen.dart';
import 'package:implantguard_ai/screens/monitoring/add_assessment_screen.dart';
import 'package:implantguard_ai/screens/reports/reports_screen.dart';
import 'package:implantguard_ai/screens/reports/report_detail_screen.dart';
import 'package:implantguard_ai/screens/ai/ai_prediction_screen.dart';
import 'package:implantguard_ai/screens/public_analyzer_screen.dart';
import 'package:implantguard_ai/screens/settings/settings_screen.dart';
import 'package:implantguard_ai/screens/settings/profile_edit_screen.dart';
import 'package:implantguard_ai/screens/settings/terms_screen.dart';
import 'package:implantguard_ai/screens/settings/about_screen.dart';
import 'package:implantguard_ai/screens/settings/privacy_screen.dart';
import 'package:implantguard_ai/screens/settings/change_password_screen.dart';
import 'package:implantguard_ai/screens/settings/suggestions_screen.dart';
import 'package:implantguard_ai/models/prediction_result.dart';

class ImplantGuardApp extends ConsumerWidget {
  const ImplantGuardApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(path: '/', builder: (c, s) => const SplashScreen()),
        GoRoute(path: '/onboarding', builder: (c, s) => const OnboardingScreen()),
        GoRoute(path: '/wizard', builder: (c, s) => const DiagnosticWizardScreen()),
        GoRoute(path: '/result', builder: (c, s) => ResultScreen(result: s.extra as PredictionResult)),
        
        // Auth
        GoRoute(path: '/auth/login', builder: (c, s) => const LoginScreen()),
        GoRoute(path: '/auth/register', builder: (c, s) => const RegisterScreen()),
        
        // Dashboard
        GoRoute(path: '/dashboard', builder: (c, s) => const DashboardScreen()),
        
        // Patients
        GoRoute(path: '/patients', builder: (c, s) => const PatientsListScreen()),
        GoRoute(path: '/patients/add', builder: (c, s) => const AddPatientScreen()),
        GoRoute(path: '/patients/:id', builder: (c, s) => PatientDetailScreen(patientId: s.pathParameters['id']!)),
        
        // Implants
        GoRoute(path: '/implants/add', builder: (c, s) => AddImplantScreen(patientId: s.uri.queryParameters['patientId']!)),
        GoRoute(path: '/implants/:id', builder: (c, s) => ImplantDetailScreen(implantId: s.pathParameters['id']!)),
        
        // Monitoring & Reports
        GoRoute(path: '/monitoring', builder: (c, s) => const MonitoringScreen()),
        GoRoute(path: '/monitoring/add/:implantId', builder: (c, s) => AddAssessmentScreen(implantId: s.pathParameters['implantId']!)),
        GoRoute(path: '/reports', builder: (c, s) => const ReportsScreen()),
        GoRoute(
          path: '/reports/detail',
          builder: (c, s) => ReportDetailScreen(report: s.extra as Map<String, dynamic>),
        ),
        
        // AI
        GoRoute(path: '/ai-prediction/:implantId', builder: (c, s) => AIPredictionScreen(implantId: s.pathParameters['implantId']!)),
        GoRoute(path: '/public-analyzer', builder: (c, s) => const PublicAnalyzerScreen()),
        
        // Settings
        GoRoute(path: '/settings', builder: (c, s) => const SettingsScreen()),
        GoRoute(path: '/settings/profile', builder: (c, s) => const ProfileEditScreen()),
        GoRoute(path: '/settings/terms', builder: (c, s) => const TermsScreen()),
        GoRoute(path: '/settings/about', builder: (c, s) => const AboutScreen()),
        GoRoute(path: '/settings/privacy', builder: (c, s) => const PrivacyScreen()),
        GoRoute(path: '/settings/change-password', builder: (c, s) => const ChangePasswordScreen()),
        GoRoute(path: '/suggestions', builder: (c, s) => const SuggestionsScreen()),
      ],
    );

    return MaterialApp.router(
      title: 'ImplantGuard AI™',
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(),
      routerConfig: router,
    );
  }

  ThemeData _buildTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF0D0720),
      textTheme: GoogleFonts.outfitTextTheme(
        ThemeData.dark().textTheme,
      ).apply(
        bodyColor: Colors.white,
        displayColor: Colors.white,
      ),
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFF00F0FF),
        secondary: Color(0xFFFF007A),
        tertiary: Color(0xFFAA55FF),
        surface: Color(0xFF1A0D3A),
        onSurface: Colors.white,
        onPrimary: Color(0xFF0D0720),
        error: Color(0xFFFF4444),
      ),
      cardTheme: const CardThemeData(
        color: Color(0xFF1E1040),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF1E1040),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.08)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.08)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF00F0FF), width: 1.5),
        ),
        labelStyle: TextStyle(color: Colors.white.withOpacity(0.55)),
        hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF00F0FF),
          foregroundColor: const Color(0xFF0D0720),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1.0),
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }
}
