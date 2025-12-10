// 📄 lib/screens/auth/registration/registration_flow.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tailorpro/models/user_model.dart';
import 'package:tailorpro/screens/auth/fake_auth_service.dart';

// 🪞 Registration Steps
import 'package:tailorpro/screens/auth/registration/steps/registration_step_basic.dart';
import 'package:tailorpro/screens/auth/registration/steps/registration_step_contact.dart';
import 'package:tailorpro/screens/auth/registration/steps/registration_step_security.dart';
import 'package:tailorpro/screens/auth/registration/steps/registration_step_review.dart';
import 'package:tailorpro/screens/auth/registration/steps/registration_step_success.dart';

// 🎨 Widgets
import 'package:tailorpro/screens/auth/widgets/progress_bar.dart';
import 'package:tailorpro/screens/auth/widgets/next_button.dart';

/// 🔥 TailorPro Registration Flow (Centralized Navigation + Clean UI)
class RegistrationFlow extends StatefulWidget {
  final String role; // "tailor" or "client"

  const RegistrationFlow({super.key, required this.role});

  @override
  State<RegistrationFlow> createState() => _RegistrationFlowState();
}

class _RegistrationFlowState extends State<RegistrationFlow> {
  final PageController _pageController = PageController();
  final FakeAuthService _authService = FakeAuthService();

  bool _loading = false;
  int _current = 0;
  final int _totalSteps = 5;

  late UserModel _user;

  // 🎨 Role-based theme
  Color get accentColor => widget.role.toLowerCase() == 'tailor'
      ? const Color(0xFFD4A017)
      : const Color(0xFF00C6FF);

  List<Color> get backgroundGradient => widget.role.toLowerCase() == 'tailor'
      ? [const Color(0xFF0F1720), const Color(0xFF2F2102)]
      : [const Color(0xFF001F3F), const Color(0xFF003A6B)];

  @override
  void initState() {
    super.initState();
    _user = UserModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: '',
      email: '',
      phone: '',
      password: '',
      role: widget.role.toLowerCase() == 'tailor'
          ? UserRole.tailor
          : UserRole.client,
      createdAt: DateTime.now(),
    );
  }

  // ──────────────────────────────────────────────
  // ✅ Step Navigation
  Future<void> _next(UserModel updatedUser) async {
    setState(() => _user = updatedUser);

    if (_current < 3) {
      setState(() => _current++);
      await _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      await _submit();
    }
  }

  void _prev() async {
    if (_current > 0) {
      setState(() => _current--);
      await _pageController.previousPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOut,
      );
    } else {
      Navigator.pop(context);
    }
  }

  // ──────────────────────────────────────────────
  // 🔐 Submit Registration (FakeAuthService for Emulator)
  Future<void> _submit() async {
    setState(() => _loading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      await _authService.registerUser(_user);

      await prefs.setBool('registrationComplete', true);
      await prefs.setString('selectedRole', _user.role.name);

      if (!mounted) return;

      setState(() {
        _current = 4; // Move to success screen
        _loading = false;
      });

      // 🎉 Transition to success
      _pageController.jumpToPage(4);
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Registration failed: $e')),
      );
    }
  }

  // ──────────────────────────────────────────────
  // 🧭 Unified Navigation Handler
  void _handleNextAction() {
    switch (_current) {
      case 0:
        _basicKey.currentState?.validateAndNext();
        break;
      case 1:
        _contactKey.currentState?.validateAndNext();
        break;
      case 2:
        _securityKey.currentState?.validateAndNext();
        break;
      case 3:
        _reviewKey.currentState?.validateAndNext();
        break;
      default:
        break;
    }
  }

  // 🔑 Keys for external validation control
  final GlobalKey<RegistrationStepBasicState> _basicKey =
      GlobalKey<RegistrationStepBasicState>();
  final GlobalKey<RegistrationStepContactState> _contactKey =
      GlobalKey<RegistrationStepContactState>();
  final GlobalKey<RegistrationStepSecurityState> _securityKey =
      GlobalKey<RegistrationStepSecurityState>();
  final GlobalKey<RegistrationStepReviewState> _reviewKey =
      GlobalKey<RegistrationStepReviewState>();

  // ──────────────────────────────────────────────
  @override
  Widget build(BuildContext context) => Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: backgroundGradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 18),

                // 🔙 Header
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: _prev,
                        icon: const Icon(Icons.arrow_back_ios,
                            color: Colors.white70, size: 20),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          widget.role.toLowerCase() == 'tailor'
                              ? 'Join as a Tailor'
                              : 'Join as a Client',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 40),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // 🧭 Progress Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: AnimatedProgressBar(
                    value: (_current + 1) / _totalSteps,
                    accent: accentColor,
                  ),
                ),
                const SizedBox(height: 18),

                // 📜 Steps
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      RegistrationStepBasic(
                        key: _basicKey,
                        role: widget.role,
                        userModel: _user,
                        onNext: _next,
                      ),
                      RegistrationStepContact(
                        key: _contactKey,
                        userModel: _user,
                        onNext: _next,
                      ),
                      RegistrationStepSecurity(
                        key: _securityKey,
                        userModel: _user,
                        onNext: _next,
                      ),
                      RegistrationStepReview(
                        key: _reviewKey,
                        userModel: _user,
                        onConfirm: (updatedUser) async {
                          setState(() => _user = updatedUser);
                          await _submit();
                        },
                        onBack: _prev,
                      ),
                      RegistrationStepSuccess(
                        role: widget.role,
                        onComplete: () {
                          Navigator.pop(context);
                        },
                      ),
                    ],
                  ),
                ),

                // ⚡ Bottom “Next” Button
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                  child: Row(
                    children: [
                      Expanded(
                        child: NextButton(
                          text: _current == 3
                              ? 'Create Account'
                              : (_current == 4 ? 'Finish' : 'Next'),
                          accent: accentColor,
                          loading: _loading,
                          onPressed: _current == 4
                              ? () => Navigator.pop(context)
                              : _handleNextAction,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}
