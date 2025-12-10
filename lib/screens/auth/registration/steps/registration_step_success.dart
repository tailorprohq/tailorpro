import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lottie/lottie.dart';
import 'package:tailorpro/theme/app_colors.dart';

class RegistrationStepSuccess extends StatefulWidget {
  final String role;
  final VoidCallback onComplete;

  const RegistrationStepSuccess({
    Key? key,
    required this.role,
    required this.onComplete,
  }) : super(key: key);

  @override
  State<RegistrationStepSuccess> createState() =>
      _RegistrationStepSuccessState();
}

class _RegistrationStepSuccessState extends State<RegistrationStepSuccess>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeInAnim;
  late Animation<Offset> _slideAnim;
  bool _isNavigating = false;

  bool get isTailor => widget.role.toLowerCase() == 'tailor';

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _fadeInAnim = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _goToDashboard() async {
    if (_isNavigating) return;
    _isNavigating = true;

    HapticFeedback.mediumImpact();
    await Future<void>.delayed(const Duration(milliseconds: 400));

    widget.onComplete(); // 🧭 Navigate to dashboard
  }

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

          // ✨ Ambient Glow
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedContainer(
                duration: const Duration(seconds: 1),
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.topCenter,
                    radius: 1.1,
                    colors: [accentColor.withOpacity(0.12), Colors.transparent],
                  ),
                ),
              ),
            ),
          ),

          SafeArea(
            child: FadeTransition(
              opacity: _fadeInAnim,
              child: SlideTransition(
                position: _slideAnim,
                child: LayoutBuilder(
                  builder: (context, constraints) => SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    physics: const BouncingScrollPhysics(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: IntrinsicHeight(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(height: 40),

                            // ✅ Success Animation
                            TweenAnimationBuilder<double>(
                              duration: const Duration(milliseconds: 700),
                              curve: Curves.easeOutBack,
                              tween: Tween(begin: 0.8, end: 1.0),
                              builder: (context, scale, child) =>
                                  Transform.scale(scale: scale, child: child),
                              child: SizedBox(
                                height: 180,
                                child: Lottie.asset(
                                  'assets/animations/success_check.json',
                                  repeat: false,
                                  fit: BoxFit.contain,
                                  onLoaded: (_) =>
                                      debugPrint('✅ Success animation loaded'),
                                  errorBuilder: (_, __, ___) => const Icon(
                                    Icons.check_circle_outline,
                                    color: Colors.greenAccent,
                                    size: 120,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),

                            // 🎉 Title
                            Text(
                              isTailor
                                  ? 'Your workshop is ready — let’s design something beautiful!'
                                  : 'Your fashion journey begins — find your perfect tailor!',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 14),

                            // 📝 Subtitle
                            const Text(
                              'Your account has been created successfully.\nYou’re all set to get started!',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 15,
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: 36),

                            // 🚀 Go to Dashboard
                            ElevatedButton(
                              onPressed: _goToDashboard,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: accentColor,
                                foregroundColor: Colors.black,
                                minimumSize: const Size(double.infinity, 55),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                elevation: 10,
                                shadowColor: accentColor.withOpacity(0.4),
                              ),
                              child: const Text(
                                'Go to Dashboard',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(height: 28),

                            // 🌱 Footer Tip
                            Text(
                              isTailor
                                  ? 'We’re excited to see your designs shine ✨'
                                  : 'Discover creativity and craftsmanship 👗',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.6),
                                fontSize: 13,
                              ),
                            ),

                            const SizedBox(height: 40),
                          ],
                        ),
                      ),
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
}
