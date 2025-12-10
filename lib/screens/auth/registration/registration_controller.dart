// lib/screens/auth/registration/registration_controller.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tailorpro/models/user_model.dart';
import 'package:tailorpro/screens/auth/registration/steps/registration_step_basic.dart';
import 'package:tailorpro/screens/auth/registration/steps/registration_step_contact.dart';
import 'package:tailorpro/screens/auth/registration/steps/registration_step_security.dart';
import 'package:tailorpro/screens/auth/registration/steps/registration_step_review.dart';
import 'package:tailorpro/screens/auth/registration/steps/registration_step_success.dart';
import 'package:tailorpro/theme/app_colors.dart';

class RegistrationController extends StatefulWidget {
  final String selectedRole;

  const RegistrationController({super.key, required this.selectedRole});

  @override
  State<RegistrationController> createState() => _RegistrationControllerState();
}

class _RegistrationControllerState extends State<RegistrationController> {
  int _currentStep = 0;
  late UserModel _userModel;

  @override
  void initState() {
    super.initState();

    // 🧱 Initialize user model with empty fields
    _userModel = UserModel(
      id: '',
      name: '',
      email: '',
      phone: '',
      password: '',
      role: widget.selectedRole.toLowerCase() == 'tailor'
          ? UserRole.tailor
          : UserRole.client,
      createdAt: DateTime.now(),
    );
  }

  void _nextStep(UserModel updatedUser) {
    setState(() {
      _userModel = updatedUser;
      _currentStep++;
    });
  }

  void _prevStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    }
  }

  Future<void> _completeRegistration() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('registrationComplete', true);
    await prefs.setString('selectedRole', widget.selectedRole);

    if (!mounted) return;
    final isTailor = widget.selectedRole.toLowerCase() == 'tailor';

    Navigator.pushReplacementNamed(
      context,
      isTailor ? '/tailorDashboard' : '/clientDashboard',
    );
  }

  @override
  Widget build(BuildContext context) {
    // 🔢 Define your 5 steps here
    final steps = [
      RegistrationStepBasic(
        onNext: (data) {
          // ✅ FIXED: Use dot notation since `data` is a UserModel, not a Map
          final updated = _userModel.copyWith(
            name: data.name,
            email: data.email,
            password: data.password,
            businessName: data.businessName,
            specialty: data.specialty,
          );
          _nextStep(updated);
        },
        role: widget.selectedRole,
        userModel: _userModel,
      ),
      RegistrationStepContact(
        userModel: _userModel,
        onNext: _nextStep,
      ),
      RegistrationStepSecurity(
        userModel: _userModel,
        onNext: _nextStep,
      ),
      RegistrationStepReview(
        userModel: _userModel,
        onConfirm: (updatedUser) async {
          setState(() {
            _userModel = updatedUser;
            _currentStep++;
          });
        },
        onBack: _prevStep,
      ),
      RegistrationStepSuccess(
        role: widget.selectedRole,
        onComplete: _completeRegistration,
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 600),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        child: steps[_currentStep],
      ),
    );
  }
}
