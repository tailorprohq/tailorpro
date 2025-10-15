import 'package:flutter/material.dart';
import 'package:tailorpro/screens/onboarding/tailor_onboarding.dart';
import 'package:tailorpro/screens/onboarding/client_onboarding.dart';

class RoleOnboardingRouter extends StatelessWidget {
  final String role;
  const RoleOnboardingRouter({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    if (role == 'tailor') {
      return const TailorOnboarding();
    } else {
      return const ClientOnboarding();
    }
  }
}
