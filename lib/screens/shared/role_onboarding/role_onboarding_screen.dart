import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tailorpro/screens/shared/role_onboarding/role_onboarding_controller.dart';
import 'package:tailorpro/theme/app_colors.dart';
import 'package:tailorpro/theme/app_durations.dart';

class RoleOnboardingScreen extends StatefulWidget {
  final String role;
  const RoleOnboardingScreen({Key? key, required this.role}) : super(key: key);

  @override
  State<RoleOnboardingScreen> createState() => _RoleOnboardingScreenState();
}

class _RoleOnboardingScreenState extends State<RoleOnboardingScreen> {
  late final List<Map<String, String>> _slides;
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _slides = RoleOnboardingController.slidesForRole(widget.role);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finishOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboardingComplete', true);
    await prefs.setString('selectedRole', widget.role);

    if (!mounted) return;

    Navigator.pushReplacementNamed(
      context,
      '/register',
      arguments: {'role': widget.role},
    );
  }

  void _nextSlide() {
    if (_currentIndex < _slides.length - 1) {
      _pageController.nextPage(
        duration: AppDurations.medium,
        curve: Curves.easeInOut,
      );
    } else {
      _finishOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTailor = widget.role.toLowerCase() == 'tailor';
    final primaryColor =
        isTailor ? AppColors.primaryDark : AppColors.primaryGold;

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _slides.length,
                onPageChanged: (index) => setState(() => _currentIndex = index),
                itemBuilder: (context, index) {
                  final slide = _slides[index];
                  return Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      children: [
                        const SizedBox(height: 30),
                        Expanded(
                          child: Image.asset(
                            slide['image']!,
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          slide['title']!,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: primaryColor,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          slide['description']!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.white70,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            _buildIndicator(primaryColor),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: ElevatedButton(
                onPressed: _nextSlide,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: Text(
                  _currentIndex == _slides.length - 1 ? 'Get Started' : 'Next',
                  style: const TextStyle(fontSize: 18),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIndicator(Color primaryColor) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(
          _slides.length,
          (index) => AnimatedContainer(
            duration: AppDurations.short,
            margin: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 20),
            width: _currentIndex == index ? 16 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: _currentIndex == index ? primaryColor : Colors.grey[400],
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
      );
}
