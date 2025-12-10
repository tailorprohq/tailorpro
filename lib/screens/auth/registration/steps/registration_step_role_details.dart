// lib/screens/auth/registration/steps/registration_step_review.dart
import 'package:flutter/material.dart';
import 'package:tailorpro/models/user_model.dart';

class RegistrationStepReview extends StatelessWidget {
  final UserModel userModel;
  final VoidCallback onConfirm;
  final VoidCallback onBack;

  const RegistrationStepReview({
    super.key,
    required this.userModel,
    required this.onConfirm,
    required this.onBack,
  });

  bool get isTailor => userModel.role == UserRole.tailor;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🔙 Back Button
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios,
                      color: Colors.white70, size: 18),
                  onPressed: onBack,
                ),
                const SizedBox(width: 8),
                Text(
                  'Review Your Details',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Colors.white, fontWeight: FontWeight.w700),
                ),
              ],
            ),

            const SizedBox(height: 16),
            const Text(
              'Please review your information before creating your account.',
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 18),

            // 🧾 Review Card
            Card(
              color: Colors.white.withOpacity(0.05),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _infoRow('Full Name', userModel.name),
                    const Divider(color: Colors.white10),
                    if (isTailor && userModel.businessName != null) ...[
                      _infoRow('Business Name', userModel.businessName!),
                      const Divider(color: Colors.white10),
                    ],
                    if (isTailor && userModel.specialty != null) ...[
                      _infoRow('Specialty', userModel.specialty!),
                      const Divider(color: Colors.white10),
                    ],
                    _infoRow('Email', userModel.email),
                    const Divider(color: Colors.white10),
                    _infoRow('Phone', userModel.phone),
                    const Divider(color: Colors.white10),
                    _infoRow('City', userModel.city ?? '-'),
                    const SizedBox(height: 10),
                    const Text(
                      'By creating an account, you agree to our Terms & Privacy Policy.',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),

            const Spacer(),

            // 🔘 Create Account Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onConfirm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD4A017),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Create Account',
                  style: TextStyle(
                    color: Colors.black87,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
      );

  // ──────────────────────────────────────────────
  Widget _infoRow(String title, String? value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ),
            Expanded(
              child: Text(
                value?.isNotEmpty == true ? value! : '-',
                textAlign: TextAlign.right,
                style: const TextStyle(color: Colors.white, fontSize: 14),
              ),
            ),
          ],
        ),
      );
}
