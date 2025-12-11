// import 'dart:async';
// import 'dart:ui';
// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:tailorpro/screens/shared/role_onboarding/role_onboarding_controller.dart';
// import 'package:tailorpro/theme/app_colors.dart';
// import 'package:tailorpro/theme/app_durations.dart';
// import 'package:tailorpro/screens/auth/registration_placeholder.dart';

// class RoleOnboardingScreen extends StatefulWidget {
//   final String role;
//   const RoleOnboardingScreen({Key? key, required this.role}) : super(key: key);

//   @override
//   State<RoleOnboardingScreen> createState() => _RoleOnboardingScreenState();
// }

// class _RoleOnboardingScreenState extends State<RoleOnboardingScreen>
//     with SingleTickerProviderStateMixin {
//   final PageController _pageController = PageController();
//   int _currentIndex = 0;
//   double _pageOffset = 0.0;
//   late final List<Map<String, String>> _slides;
//   late AnimationController _shimmerController;

//   @override
//   void initState() {
//     super.initState();
//     _slides = RoleOnboardingController.slidesForRole(widget.role);

//     _pageController.addListener(() {
//       setState(() {
//         _pageOffset = _pageController.page ?? 0.0;
//       });
//     });

//     _shimmerController = AnimationController(
//       vsync: this,
//       duration: const Duration(seconds: 3),
//     )..repeat(reverse: true);
//   }

//   @override
//   void dispose() {
//     _pageController.dispose();
//     _shimmerController.dispose();
//     super.dispose();
//   }

//   Future<void> _finishOnboarding() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setBool('onboardingComplete', true);
//     await prefs.setString('selectedRole', widget.role);

//     if (!mounted) return;
//     unawaited(
//       Navigator.of(context).pushReplacement(
//         PageRouteBuilder(
//           transitionDuration: const Duration(milliseconds: 800),
//           pageBuilder: (_, __, ___) =>
//               const RegistrationTransitionPlaceholder(),
//           transitionsBuilder: (_, animation, __, child) => FadeTransition(
//             opacity:
//                 CurvedAnimation(parent: animation, curve: Curves.easeInOut),
//             child: SlideTransition(
//               position: Tween(
//                 begin: const Offset(0.0, 0.2),
//                 end: Offset.zero,
//               ).animate(CurvedAnimation(
//                 parent: animation,
//                 curve: Curves.easeInOutCubic,
//               )),
//               child: child,
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   void _nextSlide() {
//     if (_currentIndex < _slides.length - 1) {
//       _pageController.nextPage(
//         duration: AppDurations.medium,
//         curve: Curves.easeInOutCubic,
//       );
//     } else {
//       _finishOnboarding();
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final isTailor = widget.role.toLowerCase() == 'tailor';

//     // Use same background style for both roles
//     final primaryColor =
//         isTailor ? AppColors.primaryDark : const Color(0xFF00C6FF);

//     return Scaffold(
//       backgroundColor: AppColors.backgroundDark,
//       body: Stack(
//         children: [
//           // 🌈 Premium gradient background (now unified for both roles)
//           AnimatedContainer(
//             duration: const Duration(seconds: 1),
//             curve: Curves.easeInOut,
//             decoration: BoxDecoration(
//               gradient: LinearGradient(
//                 colors: isTailor
//                     ? [
//                         const Color(0xFF0A1F44).withOpacity(0.8),
//                         Colors.black.withOpacity(0.9),
//                       ]
//                     : [
//                         const Color(0xFF0A1F44).withOpacity(0.8),
//                         Colors.black.withOpacity(0.9),
//                       ],
//                 begin: Alignment.topLeft,
//                 end: Alignment.bottomRight,
//               ),
//             ),
//           ),

//           // ✨ Light overlay for glow
//           Positioned.fill(
//             child: IgnorePointer(
//               child: Container(
//                 decoration: BoxDecoration(
//                   gradient: RadialGradient(
//                     center: Alignment.topCenter,
//                     radius: 1.2,
//                     colors: [
//                       Colors.white.withOpacity(isTailor ? 0.06 : 0.1),
//                       Colors.transparent,
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ),

//           SafeArea(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.stretch,
//               children: [
//                 // Skip button
//                 Align(
//                   alignment: Alignment.topRight,
//                   child: Padding(
//                     padding: const EdgeInsets.only(right: 16, top: 8),
//                     child: TextButton(
//                       onPressed: _finishOnboarding,
//                       child: const Text(
//                         'Skip',
//                         style: TextStyle(
//                           color: Colors.white70,
//                           fontSize: 16,
//                           fontWeight: FontWeight.w500,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),

//                 // 📜 Slides
//                 Expanded(
//                   child: PageView.builder(
//                     controller: _pageController,
//                     itemCount: _slides.length,
//                     onPageChanged: (index) =>
//                         setState(() => _currentIndex = index),
//                     itemBuilder: (context, index) {
//                       final slide = _slides[index];
//                       final isActive = _currentIndex == index;
//                       final parallax = (_pageOffset - index).clamp(-1.0, 1.0);

//                       return AnimatedOpacity(
//                         duration: const Duration(milliseconds: 500),
//                         opacity: isActive ? 1.0 : 0.6,
//                         child: Transform.translate(
//                           offset: Offset(0, isActive ? 0 : 30),
//                           child: Padding(
//                             padding: const EdgeInsets.all(20.0),
//                             child: Column(
//                               mainAxisAlignment: MainAxisAlignment.center,
//                               children: [
//                                 const SizedBox(height: 20),

//                                 // 🖼️ Clean image without blur
//                                 Expanded(
//                                   child: Transform.translate(
//                                     offset: Offset(parallax * 60, 0),
//                                     child: AnimatedScale(
//                                       duration: AppDurations.medium,
//                                       scale: isActive ? 1.0 : 0.95,
//                                       curve: Curves.easeOut,
//                                       child: ClipRRect(
//                                         borderRadius: BorderRadius.circular(20),
//                                         child: Image.asset(
//                                           slide['image']!,
//                                           fit: BoxFit.contain,
//                                         ),
//                                       ),
//                                     ),
//                                   ),
//                                 ),

//                                 const SizedBox(height: 30),

//                                 // ✨ Shimmer text
//                                 Transform.translate(
//                                   offset: Offset(parallax * -20, 0),
//                                   child: AnimatedBuilder(
//                                     animation: _shimmerController,
//                                     builder: (context, _) {
//                                       final shimmerGradient = LinearGradient(
//                                         colors: isTailor
//                                             ? [
//                                                 Colors.amberAccent,
//                                                 Colors.white,
//                                                 Colors.amberAccent,
//                                               ]
//                                             : [
//                                                 const Color(0xFF00E5FF),
//                                                 Colors.white,
//                                                 const Color(0xFF00E5FF),
//                                               ],
//                                         stops: const [0.2, 0.5, 0.8],
//                                         begin: Alignment(
//                                             -1 + _shimmerController.value * 2,
//                                             0),
//                                         end: Alignment(
//                                             1 + _shimmerController.value * 2,
//                                             0),
//                                       );

//                                       return ShaderMask(
//                                         shaderCallback: (bounds) =>
//                                             shimmerGradient
//                                                 .createShader(bounds),
//                                         child: Text(
//                                           slide['title']!,
//                                           textAlign: TextAlign.center,
//                                           style: const TextStyle(
//                                             fontSize: 26,
//                                             fontWeight: FontWeight.bold,
//                                             color: Colors.white,
//                                             letterSpacing: 0.4,
//                                           ),
//                                         ),
//                                       );
//                                     },
//                                   ),
//                                 ),

//                                 const SizedBox(height: 12),
//                                 Transform.translate(
//                                   offset: Offset(parallax * -40, 0),
//                                   child: Padding(
//                                     padding: const EdgeInsets.symmetric(
//                                         horizontal: 20),
//                                     child: Text(
//                                       slide['description']!,
//                                       textAlign: TextAlign.center,
//                                       style: const TextStyle(
//                                         fontSize: 16,
//                                         color: Colors.white70,
//                                         height: 1.5,
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                       );
//                     },
//                   ),
//                 ),

//                 // 🔵 Indicator
//                 _buildPremiumIndicator(
//                     isTailor ? Colors.amberAccent : const Color(0xFF00C6FF)),

//                 // 🟣 CTA Button
//                 Padding(
//                   padding: const EdgeInsets.symmetric(
//                       horizontal: 24.0, vertical: 16.0),
//                   child: AnimatedSwitcher(
//                     duration: AppDurations.medium,
//                     transitionBuilder: (child, animation) => ScaleTransition(
//                       scale: CurvedAnimation(
//                         parent: animation,
//                         curve: Curves.easeInOutBack,
//                       ),
//                       child: child,
//                     ),
//                     child: ElevatedButton(
//                       key: ValueKey(_currentIndex),
//                       onPressed: _nextSlide,
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: isTailor
//                             ? Colors.amberAccent
//                             : const Color(0xFF00C6FF),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(14),
//                         ),
//                         minimumSize: const Size(double.infinity, 55),
//                         elevation: 10,
//                         shadowColor:
//                             (isTailor ? Colors.amber : Colors.blueAccent)
//                                 .withOpacity(0.6),
//                       ),
//                       child: Text(
//                         _currentIndex == _slides.length - 1
//                             ? 'Get Started'
//                             : 'Next',
//                         style: const TextStyle(
//                           fontSize: 18,
//                           fontWeight: FontWeight.bold,
//                           color: Colors.white,
//                           letterSpacing: 0.5,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // 🌟 Indicator
//   Widget _buildPremiumIndicator(Color primaryColor) => Row(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: List.generate(
//           _slides.length,
//           (index) {
//             final isActive = index == _currentIndex;
//             return AnimatedContainer(
//               duration: const Duration(milliseconds: 350),
//               margin:
//                   const EdgeInsets.symmetric(horizontal: 6.0, vertical: 18.0),
//               width: isActive ? 22 : 8,
//               height: 8,
//               decoration: BoxDecoration(
//                 borderRadius: BorderRadius.circular(4),
//                 color: isActive
//                     ? primaryColor.withOpacity(0.95)
//                     : Colors.white.withOpacity(0.3),
//                 boxShadow: isActive
//                     ? [
//                         BoxShadow(
//                           color: primaryColor.withOpacity(0.9),
//                           blurRadius: 10,
//                           spreadRadius: 1.5,
//                         ),
//                       ]
//                     : [],
//               ),
//             );
//           },
//         ),
//       );
// }
