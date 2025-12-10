import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// 🌈 Core Screens
import 'package:tailorpro/screens/shared/animated_splash_screen.dart';
import 'package:tailorpro/screens/shared/onboarding.dart';
import 'package:tailorpro/screens/auth/login_screen.dart';
import 'package:tailorpro/screens/shared/role_selection_screen.dart';
import 'package:tailorpro/screens/shared/role_onboarding/role_onboarding_screen.dart';

// 🧭 Dashboards
import 'package:tailorpro/screens/dashboards/dashboard_router.dart';
import 'package:tailorpro/screens/dashboards/tailor_dashboard.dart';
import 'package:tailorpro/screens/dashboards/customer_dashboard.dart';

// 🎨 TailorPro Global Theme
import 'package:tailorpro/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 🧩 Toggle between test mode and production mode
  const bool isTestMode = true; // 🔁 Change to `false` for production

  final prefs = await SharedPreferences.getInstance();

  if (isTestMode) {
    // 🧹 Reset preferences during testing to re-trigger onboarding flow
    await prefs.clear();
  }

  final onboardingComplete = prefs.getBool('onboardingComplete') ?? false;
  final registrationComplete = prefs.getBool('registrationComplete') ?? false;

  runApp(
    TailorProApp(
      onboardingComplete: onboardingComplete,
      registrationComplete: registrationComplete,
      isTestMode: isTestMode,
    ),
  );
}

class TailorProApp extends StatelessWidget {
  final bool onboardingComplete;
  final bool registrationComplete;
  final bool isTestMode;

  const TailorProApp({
    super.key,
    required this.onboardingComplete,
    required this.registrationComplete,
    required this.isTestMode,
  });

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'TailorPro',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.light,

        // ✅ Add named routes for navigation
        routes: {
          '/roleOnboarding': (context) {
            final args = ModalRoute.of(context)?.settings.arguments
                as Map<String, dynamic>?;
            final String role = (args?['role'] as String?) ?? 'client';
            return RoleOnboardingScreen(role: role);
          },
          '/register': (context) => const LoginScreen(),

          // 🧭 New dashboard routes
          '/dashboardRouter': (_) => const DashboardRouter(),
          '/tailorDashboard': (_) => const TailorDashboard(),
          '/customerDashboard': (_) => const CustomerDashboard(),
        },

        // 🧭 Launch logic
        home: AnimatedSplashScreen(
          nextScreen: _getNextScreen(),
        ),
      );

  /// 🧭 Controls app launch navigation
  Widget _getNextScreen() {
    if (isTestMode) {
      return const OnboardingScreen(nextScreen: RoleSelectionScreen());
    }

    if (!onboardingComplete) {
      return const OnboardingScreen(nextScreen: RoleSelectionScreen());
    } else if (!registrationComplete) {
      return const RoleSelectionScreen();
    } else {
      return const LoginScreen();
    }
  }
}
