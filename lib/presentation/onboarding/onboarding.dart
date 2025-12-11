import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tailorpro/theme/app_colors.dart';
import 'package:tailorpro/theme/app_text_styles.dart';
import 'package:tailorpro/theme/app_durations.dart';
import 'package:tailorpro/widgets/animated_gradient_background.dart';
import 'package:tailorpro/screens/shared/role_selection_screen.dart';

class OnboardingScreen extends StatefulWidget {
  final Widget nextScreen;

  const OnboardingScreen({super.key, required this.nextScreen});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  int currentIndex = 0;

  final List<Map<String, String>> onboardingData = [
    {
      'image': 'assets/onboarding/onboarding1.jpeg',
      'title': 'Welcome to TailorPro',
      'description': 'Digitalizing Tailoring Across Africa',
    },
    {
      'image': 'assets/onboarding/onboarding2.jpeg',
      'title': 'Book Seamlessly',
      'description': 'Find your tailor and place orders anytime, anywhere',
    },
    {
      'image': 'assets/onboarding/onboarding3.jpeg',
      'title': 'Track Your Orders',
      'description': 'Stay updated on your measurement and delivery status',
    },
    {
      'lottie': 'assets/animations/Grow.json',
      'title': 'Grow with TailorPro',
      'description':
          'Tailors can manage clients, orders, and payments all in one place. Join thousands of tailors boosting their business',
    },
  ];

  late AnimationController _textController;
  late Animation<Offset> _textSlideAnimation;
  late Animation<double> _textFadeAnimation;

  @override
  void initState() {
    super.initState();

    _textController = AnimationController(
      duration: AppDurations.medium,
      vsync: this,
    );

    _textSlideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
      CurvedAnimation(parent: _textController, curve: Curves.easeOut),
    );

    _textFadeAnimation =
        CurvedAnimation(parent: _textController, curve: Curves.easeIn);

    _pageController.addListener(() {
      final page = _pageController.page?.round() ?? 0;
      if (currentIndex != page) {
        setState(() {
          currentIndex = page;
        });
        _textController.forward(from: 0);
      }
    });

    _textController.forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _textController.dispose();
    super.dispose();
  }

  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboardingComplete', true);
    // ignore: use_build_context_synchronously
    await Navigator.of(context).pushReplacement<void, void>(
      PageRouteBuilder<void>(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const RoleSelectionScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final fadeAnimation =
              CurvedAnimation(parent: animation, curve: Curves.easeInOut);
          final slideAnimation = Tween<Offset>(
            begin: const Offset(0, 0.2),
            end: Offset.zero,
          ).animate(fadeAnimation);

          return FadeTransition(
            opacity: fadeAnimation,
            child: SlideTransition(
              position: slideAnimation,
              child: child,
            ),
          );
        },
        transitionDuration: AppDurations.long,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            PageView.builder(
              controller: _pageController,
              itemCount: onboardingData.length,
              itemBuilder: (context, index) {
                final data = onboardingData[index];
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    if (data.containsKey('image'))
                      Image.asset(
                        data['image']!,
                        fit: BoxFit.cover,
                      )
                    else if (data.containsKey('lottie'))
                      Stack(
                        fit: StackFit.expand,
                        children: [
                          const AnimatedGradientBackground(
                            startColor1: AppColors.gradientStart1,
                            endColor1: AppColors.gradientEnd1,
                            startColor2: AppColors.gradientStart2,
                            endColor2: AppColors.gradientEnd2,
                            duration: Duration(seconds: 4),
                          ),
                          Align(
                            alignment: Alignment.topCenter,
                            child: Lottie.asset(
                              data['lottie']!,
                              height: screenHeight * 0.85,
                              fit: BoxFit.contain,
                              repeat: true,
                            ),
                          ),
                        ],
                      ),

                    // Fade overlay for readability
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      height: screenHeight * 0.50,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.transparent,
                              AppColors.backgroundDark.withOpacity(0.98),
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                      ),
                    ),

                    // Onboarding text
                    Positioned(
                      left: 24,
                      right: 24,
                      bottom: 120,
                      child: SlideTransition(
                        position: _textSlideAnimation,
                        child: FadeTransition(
                          opacity: _textFadeAnimation,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                data['title']!,
                                style: AppTextStyles.heading1,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                data['description']!,
                                style: AppTextStyles.body,
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),

            // Page controls
            Positioned(
              bottom: 30,
              left: 20,
              right: 20,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (currentIndex > 0)
                    TextButton(
                      onPressed: () {
                        _pageController.previousPage(
                          duration: AppDurations.onboardingSlide,
                          curve: Curves.easeInOut,
                        );
                      },
                      child: const Text(
                        'Previous',
                        style: TextStyle(color: AppColors.textPrimary),
                      ),
                    )
                  else
                    const SizedBox.shrink(),

                  // Page Indicator
                  SmoothPageIndicator(
                    controller: _pageController,
                    count: onboardingData.length,
                    effect: const ExpandingDotsEffect(
                      activeDotColor: AppColors.buttonPrimary,
                      dotColor: AppColors.textMuted,
                      dotHeight: 10,
                      dotWidth: 10,
                      expansionFactor: 3,
                    ),
                  ),

                  // Next / Get Started Button
                  currentIndex == onboardingData.length - 1
                      ? ElevatedButton(
                          onPressed: _completeOnboarding,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.buttonPrimary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 24, vertical: 12),
                          ),
                          child:
                              Text('Get Started', style: AppTextStyles.button),
                        )
                      : TextButton(
                          onPressed: () {
                            _pageController.nextPage(
                              duration: AppDurations.onboardingSlide,
                              curve: Curves.easeInOut,
                            );
                          },
                          child: const Text(
                            'Next',
                            style: TextStyle(color: AppColors.textPrimary),
                          ),
                        ),
                ],
              ),
            ),

            // Skip button (only shows before last page)
            if (currentIndex != onboardingData.length - 1)
              Positioned(
                top: 10,
                right: 20,
                child: ElevatedButton(
                  onPressed: () {
                    _pageController.animateToPage(
                      onboardingData.length - 1,
                      duration: AppDurations.medium,
                      curve: Curves.easeInOut,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.buttonPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    elevation: 2,
                  ),
                  child: Text('Skip', style: AppTextStyles.button),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
