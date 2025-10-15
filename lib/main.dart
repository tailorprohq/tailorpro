import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// 🌈 Core Screens
import 'package:tailorpro/screens/shared/animated_splash_screen.dart';
import 'package:tailorpro/screens/shared/onboarding.dart';
import 'package:tailorpro/screens/auth/login_screen.dart';
import 'package:tailorpro/screens/shared/role_selection_screen.dart';

// 🎨 TailorPro Global Theme
import 'package:tailorpro/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 🧩 Toggle between test mode and production mode
  const bool isTestMode = true; // 🔁 Change to `true` during testing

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

        // 🎨 Use centralized global theme
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.light,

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
