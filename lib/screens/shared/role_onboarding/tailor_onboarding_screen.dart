import 'package:flutter/material.dart';
import 'package:tailorpro/widgets/onboarding_slide.dart';

class TailorOnboardingScreen extends StatefulWidget {
  const TailorOnboardingScreen({super.key});

  @override
  State<TailorOnboardingScreen> createState() => _TailorOnboardingScreenState();
}

class _TailorOnboardingScreenState extends State<TailorOnboardingScreen> {
  final PageController _controller = PageController();
  int _pageIndex = 0;

  final List<Map<String, String>> slides = [
    {
      'image': 'assets/onboarding/tailor/slide1.png',
      'title': 'Manage Clients',
      'description':
          'Track clients and manage orders easily from your dashboard.'
    },
    {
      'image': 'assets/onboarding/tailor/slide2.png',
      'title': 'Track Payments',
      'description': 'Keep records of all your transactions in one place.'
    },
    {
      'image': 'assets/onboarding/tailor/slide3.png',
      'title': 'Grow Your Brand',
      'description':
          'Showcase your portfolio and attract more clients effortlessly.'
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView.builder(
        controller: _controller,
        onPageChanged: (index) => setState(() => _pageIndex = index),
        itemCount: slides.length,
        itemBuilder: (_, i) => OnboardingSlide(
          imagePath: slides[i]['image']!,
          title: slides[i]['title']!,
          description: slides[i]['description']!,
        ),
      ),
      bottomSheet: _pageIndex == slides.length - 1
          ? TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Get Started'),
            )
          : Container(
              padding: const EdgeInsets.all(16),
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  _controller.nextPage(
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeInOut,
                  );
                },
                child: const Text('Next'),
              ),
            ),
    );
  }
}
