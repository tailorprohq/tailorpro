import 'package:flutter/material.dart';
import 'package:tailorpro/config/theme.dart';

import 'package:tailorpro/presentation/screens/splash/animated_splash_screen.dart';
import 'package:tailorpro/presentation/screens/auth/register_screen.dart';
import 'package:tailorpro/presentation/dashboard/tailor_dashboard.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TailorProApp());
}

class TailorProApp extends StatelessWidget {
  const TailorProApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TailorPro',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,
      routes: {
        '/register': (context) => const RegisterScreen(),
        '/dashboard': (context) => const DashboardScreen(),
      },
      home: AnimatedSplashScreen(
        nextScreen: const RegisterScreen(),
      ),
    );
  }
}
