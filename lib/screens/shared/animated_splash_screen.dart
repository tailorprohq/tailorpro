import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// 🧩 Additions start here
import 'package:tailorpro/screens/shared/onboarding.dart';
import 'package:tailorpro/screens/shared/role_selection_screen.dart';
import 'package:tailorpro/screens/dashboards/dashboard_router.dart';
import 'package:tailorpro/services/auth_service.dart';
// 🧩 Additions end

import 'package:tailorpro/theme/app_colors.dart';
import 'package:tailorpro/theme/app_text_styles.dart';
import 'package:tailorpro/theme/app_durations.dart';

class AnimatedSplashScreen extends StatefulWidget {
  final Widget nextScreen;

  const AnimatedSplashScreen({Key? key, required this.nextScreen})
      : super(key: key);

  @override
  State<AnimatedSplashScreen> createState() => _AnimatedSplashScreenState();
}

class _AnimatedSplashScreenState extends State<AnimatedSplashScreen>
    with TickerProviderStateMixin {
  // Animation controllers
  late AnimationController _logoController;
  late AnimationController _threadController;
  late AnimationController _shimmerController;
  late AnimationController _needleController;
  late AnimationController _fadeOutController;

  late Animation<double> _logoFadeScale;
  late Animation<double> _threadProgress;
  late Animation<double> _shimmerProgress;
  late Animation<double> _needleDrop;
  late Animation<double> _fadeOut;

  // Typewriter
  final String _fullText = 'Empowering Tailors • Connecting Africa';
  String _visibleText = '';
  bool _showCursor = false;
  Timer? _cursorTimer;

  bool _hapticFired = false;
  bool _skipped = false;

  // 🧩 Added: Auth service instance
  final _auth = AuthService();

  @override
  void initState() {
    super.initState();

    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: AppColors.primaryDark,
        systemNavigationBarColor: AppColors.primaryDark,
      ),
    );

    _logoController = AnimationController(
      duration: AppDurations.logo,
      vsync: this,
    );
    _logoFadeScale =
        CurvedAnimation(parent: _logoController, curve: Curves.easeOutBack);

    _threadController = AnimationController(
      duration: AppDurations.thread,
      vsync: this,
    );
    _threadProgress =
        CurvedAnimation(parent: _threadController, curve: Curves.easeInOut);

    _shimmerController = AnimationController(
      duration: AppDurations.shimmer,
      vsync: this,
    );
    _shimmerProgress =
        CurvedAnimation(parent: _shimmerController, curve: Curves.easeInOut);

    _needleController = AnimationController(
      duration: AppDurations.needle,
      vsync: this,
    );
    _needleDrop =
        CurvedAnimation(parent: _needleController, curve: Curves.easeInOut);

    _fadeOutController = AnimationController(
      duration: AppDurations.fadeOut,
      vsync: this,
    );
    _fadeOut =
        CurvedAnimation(parent: _fadeOutController, curve: Curves.easeInOut);

    _startTypewriter();

    _logoController.forward().whenComplete(() async {
      await _threadController.forward();
      await _needleController.forward();
      await _shimmerController.forward();
    });

    _shimmerController.addListener(() {
      if (_shimmerProgress.value > 0.45 &&
          _shimmerProgress.value < 0.55 &&
          !_hapticFired) {
        HapticFeedback.lightImpact();
        _hapticFired = true;
      }
    });
  }

  Future<void> _startTypewriter() async {
    _showCursor = true;

    _cursorTimer = Timer.periodic(AppDurations.cursorBlink, (Timer t) {
      if (!mounted) return;
      setState(() => _showCursor = !_showCursor);
    });

    for (int i = 0; i < _fullText.length; i++) {
      if (_skipped) return;
      await Future<void>.delayed(AppDurations.typewriterDelay);
      if (!mounted) return;
      setState(() {
        _visibleText = _fullText.substring(0, i + 1);
      });
    }

    _cursorTimer?.cancel();
    _showCursor = false;
    setState(() {});

    if (!_skipped) {
      await Future<void>.delayed(const Duration(milliseconds: 500));
      await _fadeOutController.forward();
      if (mounted) {
        // 🧩 NEW: Instead of blindly using nextScreen, route smartly
        await _navigateBasedOnAuth();
      }
    }
  }

  void _skipSplash() async {
    if (_skipped) return;
    _skipped = true;

    HapticFeedback.mediumImpact();
    _cursorTimer?.cancel();
    _fadeOutController.forward();

    if (mounted) {
      await _navigateBasedOnAuth(); // 🧩 NEW: same navigation logic used
    }
  }

  // 🧭 Smart routing logic integrated
  Future<void> _navigateBasedOnAuth() async {
    final user = await _auth.getUserData();
    final isLoggedIn = await _auth.isLoggedIn();

    Widget next;

    if (!isLoggedIn) {
      next = const OnboardingScreen(nextScreen: RoleSelectionScreen());
    } else if (user['role'] == null) {
      next = const RoleSelectionScreen();
    } else {
      next = const DashboardRouter();
    }

    if (mounted) {
      await Navigator.of(context).pushReplacement<void, void>(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 900),
          pageBuilder: (_, __, ___) => next,
          transitionsBuilder: (_, animation, __, child) {
            final curved =
                CurvedAnimation(parent: animation, curve: Curves.easeInOut);
            final fade = Tween<double>(begin: 0.0, end: 1.0).animate(curved);
            final scale = Tween<double>(begin: 1.05, end: 1.0).animate(curved);

            return FadeTransition(
              opacity: fade,
              child: ScaleTransition(scale: scale, child: child),
            );
          },
        ),
      );
    }
  }

  PageRouteBuilder<void> _createPremiumRoute() => PageRouteBuilder<void>(
        opaque: true,
        barrierColor: AppColors.transparent,
        transitionDuration: const Duration(milliseconds: 900),
        reverseTransitionDuration: const Duration(milliseconds: 600),
        pageBuilder: (context, animation, secondaryAnimation) =>
            widget.nextScreen,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curved =
              CurvedAnimation(parent: animation, curve: Curves.easeInOut);
          final fade = Tween<double>(begin: 0.0, end: 1.0).animate(curved);
          final scale = Tween<double>(begin: 1.05, end: 1.0).animate(curved);

          return FadeTransition(
            opacity: fade,
            child: ScaleTransition(
              scale: scale,
              child: child,
            ),
          );
        },
      );

  @override
  void dispose() {
    _cursorTimer?.cancel();
    _logoController.dispose();
    _threadController.dispose();
    _shimmerController.dispose();
    _needleController.dispose();
    _fadeOutController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.primaryDark,
        body: FadeTransition(
          opacity: ReverseAnimation(_fadeOut),
          child: Stack(
            children: [
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FadeTransition(
                      opacity: _logoFadeScale,
                      child: ScaleTransition(
                        scale: _logoFadeScale,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: 200,
                              height: 200,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    Color(0x33FFD700),
                                    AppColors.transparent,
                                  ],
                                ),
                              ),
                            ),
                            Hero(
                              tag: 'app_logo',
                              child: Image.asset(
                                'assets/icons/app_icon.png',
                                width: 160,
                                height: 160,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    FadeTransition(
                      opacity: _logoFadeScale,
                      child: const Text(
                        'TailorPro',
                        style: AppTextStyles.appTitle,
                      ),
                    ),
                    SizedBox(
                      width: 240,
                      height: 30,
                      child: AnimatedBuilder(
                        animation: Listenable.merge(
                            [_threadProgress, _shimmerProgress]),
                        builder: (context, _) => CustomPaint(
                          painter: StitchedThreadPainter(
                            progress: _threadProgress.value,
                            shimmer: _shimmerController.isAnimating ||
                                    _shimmerController.isCompleted
                                ? _shimmerProgress.value
                                : 0.0,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(_visibleText, style: AppTextStyles.tagline),
                        AnimatedOpacity(
                          opacity: _showCursor ? 1.0 : 0.0,
                          duration: const Duration(milliseconds: 300),
                          child: Text('|', style: AppTextStyles.cursor),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Positioned(
                bottom: 30,
                right: 20,
                child: ElevatedButton(
                  onPressed: _skipSplash,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.buttonBackground,
                    foregroundColor: AppColors.buttonText,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 10),
                  ),
                  child: const Text('Skip', style: AppTextStyles.skipButton),
                ),
              ),
            ],
          ),
        ),
      );
}

/// Custom stitched thread painter
class StitchedThreadPainter extends CustomPainter {
  final double progress;
  final double shimmer;

  const StitchedThreadPainter({
    required this.progress,
    required this.shimmer,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const gradient = LinearGradient(
      colors: [
        AppColors.accentGold,
        AppColors.primaryGold,
        AppColors.accentOrange,
      ],
    );

    final basePaint = Paint()
      ..shader =
          gradient.createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();
    final y = size.height / 2;
    path.moveTo(0, y);
    path.cubicTo(
      size.width * 0.2,
      y - 10,
      size.width * 0.8,
      y + 10,
      size.width,
      y,
    );

    final metrics = path.computeMetrics().first;
    final length = metrics.length * progress.clamp(0.0, 1.0);
    final visiblePath = metrics.extractPath(0, length);

    final dashArray = [12.0, 6.0];
    double distance = 0.0;
    for (final metric in visiblePath.computeMetrics()) {
      while (distance < metric.length) {
        final next = distance + dashArray[0];
        final segment = metric.extractPath(
          distance,
          next.clamp(0.0, metric.length),
        );
        canvas.drawPath(segment, basePaint);
        distance += dashArray[0] + dashArray[1];
      }
    }

    if (progress > 0.0 && shimmer > 0.0) {
      final shimmerLen = length * shimmer;
      const window = 40.0;
      final start = (shimmerLen - window / 2).clamp(0.0, length);
      final end = (shimmerLen + window / 2).clamp(0.0, length);

      if (end > start) {
        final highlightPath = metrics.extractPath(start, end);
        final highlightPaint = Paint()
          ..shader = const LinearGradient(
            colors: [
              Color(0x00FFFFFF),
              Color(0xFFFFFFFF),
              Color(0x00FFFFFF),
            ],
            stops: [0.0, 0.5, 1.0],
          ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
          ..strokeWidth = 4.2
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round;
        canvas.drawPath(highlightPath, highlightPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant StitchedThreadPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.shimmer != shimmer;
}
