// 📄 lib/screens/auth/registration/steps/registration_step_security.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tailorpro/models/user_model.dart';
import 'package:tailorpro/theme/app_colors.dart';

class RegistrationStepSecurity extends StatefulWidget {
  final Function(UserModel) onNext;
  final UserModel userModel;

  const RegistrationStepSecurity({
    super.key,
    required this.onNext,
    required this.userModel,
  });

  @override
  State<RegistrationStepSecurity> createState() =>
      RegistrationStepSecurityState();
}

class RegistrationStepSecurityState extends State<RegistrationStepSecurity>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  bool _isPasswordVisible = false;
  bool _isConfirmVisible = false;
  double _strength = 0.0;
  String _strengthLabel = 'Too Weak';

  late AnimationController _controller;
  late Animation<double> _fadeInAnim;
  late Animation<Offset> _slideAnim;

  bool get isTailor => widget.userModel.role == UserRole.tailor;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fadeInAnim = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _controller.forward();

    // Prefill if coming back from review
    _passwordCtrl.text = widget.userModel.password;
  }

  @override
  void dispose() {
    _controller.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  // ──────────────────────────────────────────────
  /// 🔥 Called externally from the global Next button
  void validateAndNext() {
    HapticFeedback.mediumImpact();

    if (_formKey.currentState?.validate() ?? false) {
      final updatedUser = widget.userModel.copyWith(
        password: _passwordCtrl.text.trim(),
      );
      widget.onNext(updatedUser);
    }
  }

  // ──────────────────────────────────────────────
  void _onPasswordChanged(String value) {
    double strength = 0;
    if (value.isEmpty) {
      strength = 0;
    } else {
      if (value.length >= 8) strength += 0.25;
      if (RegExp(r'[A-Z]').hasMatch(value)) strength += 0.25;
      if (RegExp(r'[a-z]').hasMatch(value)) strength += 0.25;
      if (RegExp(r'[0-9!@#\$%^&*(),.?":{}|<>]').hasMatch(value)) {
        strength += 0.25;
      }
    }

    String label;
    if (strength < 0.25) {
      label = 'Too Weak 😩';
    } else if (strength < 0.5) {
      label = 'Weak 🙁';
    } else if (strength < 0.75) {
      label = 'Good 🙂';
    } else {
      label = 'Strong 💪';
    }

    setState(() {
      _strength = strength;
      _strengthLabel = label;
    });
  }

  // ──────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final accentColor = isTailor ? Colors.amberAccent : const Color(0xFF00C6FF);

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: Stack(
        children: [
          // 🌈 Gradient Background
          AnimatedContainer(
            duration: const Duration(seconds: 1),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  isTailor ? const Color(0xFF1A0F00) : const Color(0xFF001A33),
                  Colors.black.withOpacity(0.9),
                ],
              ),
            ),
          ),

          // ✨ Glow Overlay
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedContainer(
                duration: const Duration(seconds: 1),
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.topCenter,
                    radius: 1.2,
                    colors: [accentColor.withOpacity(0.1), Colors.transparent],
                  ),
                ),
              ),
            ),
          ),

          // 🧱 Main Form
          SafeArea(
            child: FadeTransition(
              opacity: _fadeInAnim,
              child: SlideTransition(
                position: _slideAnim,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 24),
                        Text(
                          'Step 3 of 5',
                          style: TextStyle(
                            color: accentColor.withOpacity(0.8),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Security Setup',
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Secure your account with a strong password.',
                          style: TextStyle(color: Colors.white70, fontSize: 15),
                        ),
                        const SizedBox(height: 28),

                        // 🔐 Password Field
                        _passwordField(
                          label: 'Password',
                          controller: _passwordCtrl,
                          onChanged: _onPasswordChanged,
                          obscureText: !_isPasswordVisible,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _isPasswordVisible
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                              color: Colors.white70,
                            ),
                            onPressed: () => setState(() {
                              _isPasswordVisible = !_isPasswordVisible;
                            }),
                          ),
                        ),
                        const SizedBox(height: 10),

                        // 🔋 Strength Indicator
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          height: 8,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color: Colors.white.withOpacity(0.1),
                          ),
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: _strength,
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                color: _strength < 0.5
                                    ? Colors.redAccent
                                    : _strength < 0.75
                                        ? Colors.orangeAccent
                                        : Colors.greenAccent,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _strengthLabel,
                          style: TextStyle(
                            color: _strength < 0.5
                                ? Colors.redAccent
                                : _strength < 0.75
                                    ? Colors.orangeAccent
                                    : Colors.greenAccent,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 24),

                        // 🔁 Confirm Password
                        _passwordField(
                          label: 'Confirm Password',
                          controller: _confirmCtrl,
                          obscureText: !_isConfirmVisible,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _isConfirmVisible
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                              color: Colors.white70,
                            ),
                            onPressed: () => setState(() {
                              _isConfirmVisible = !_isConfirmVisible;
                            }),
                          ),
                          validator: (v) {
                            if (v != _passwordCtrl.text) {
                              return 'Passwords do not match';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 60),

                        // 🟡 NOTE:
                        // No "Continue" button here — handled globally in RegistrationFlow
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ──────────────────────────────────────────────
  Widget _passwordField({
    required String label,
    required TextEditingController controller,
    bool obscureText = false,
    Widget? suffixIcon,
    void Function(String)? onChanged,
    String? Function(String?)? validator,
  }) =>
      TextFormField(
        controller: controller,
        obscureText: obscureText,
        onChanged: onChanged,
        validator: validator ??
            (v) {
              if (v == null || v.isEmpty) return 'Enter password';
              if (v.length < 8) return 'Minimum 8 characters required';
              if (!RegExp(r'[A-Z]').hasMatch(v)) {
                return 'Include at least one uppercase letter';
              }
              if (!RegExp(r'[a-z]').hasMatch(v)) {
                return 'Include at least one lowercase letter';
              }
              if (!RegExp(r'[0-9]').hasMatch(v)) {
                return 'Include at least one number';
              }
              if (!RegExp(r'[!@#\$%^&*(),.?":{}|<>]').hasMatch(v)) {
                return 'Include at least one special character';
              }
              return null;
            },
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.lock_outline, color: Colors.white70),
          suffixIcon: suffixIcon,
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white70),
          filled: true,
          fillColor: Colors.white.withOpacity(0.06),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.white.withOpacity(0.08)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.white.withOpacity(0.18)),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Colors.redAccent, width: 1.3),
          ),
        ),
      );
}
