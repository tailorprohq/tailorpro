import 'package:flutter/material.dart';
import 'client_onboarding_screen.dart';
import 'tailor_onboarding_screen.dart';

class RoleOnboardingScreen extends StatelessWidget {
  final String role;

  const RoleOnboardingScreen({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    if (role.toLowerCase() == 'tailor') {
      return const TailorOnboardingScreen();
    } else {
      return const ClientOnboardingScreen();
    }
  }
}
