// import 'package:flutter/material.dart';
// import 'package:lottie/lottie.dart';

// class ClientOnboarding extends StatefulWidget {
//   const ClientOnboarding({super.key});

//   @override
//   State<ClientOnboarding> createState() => _ClientOnboardingState();
// }

// class _ClientOnboardingState extends State<ClientOnboarding> {
//   final PageController _controller = PageController();
//   int _currentIndex = 0;

//   final List<Map<String, String>> pages = [
//     {
//       'title': 'Find Trusted Tailors',
//       'desc': 'Browse verified professionals ready to make your designs real.',
//       'anim': 'assets/lottie/client_find.json'
//     },
//     {
//       'title': 'Book with Ease',
//       'desc': 'Place orders, make payments, and track progress seamlessly.',
//       'anim': 'assets/lottie/client_book.json'
//     },
//     {
//       'title': 'Express Your Style',
//       'desc': 'Work with tailors who understand your unique fashion taste.',
//       'anim': 'assets/lottie/client_style.json'
//     },
//   ];

//   void _nextPage() {
//     if (_currentIndex < pages.length - 1) {
//       _controller.nextPage(
//           duration: const Duration(milliseconds: 400), curve: Curves.ease);
//     } else {
//       Navigator.pushReplacementNamed(context, '/register');
//     }
//   }

//   @override
//   Widget build(BuildContext context) => Scaffold(
//         backgroundColor: Colors.white,
//         body: SafeArea(
//           child: Column(
//             children: [
//               Expanded(
//                 child: PageView.builder(
//                   controller: _controller,
//                   onPageChanged: (i) => setState(() => _currentIndex = i),
//                   itemCount: pages.length,
//                   itemBuilder: (context, index) {
//                     final page = pages[index];
//                     return Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Lottie.asset(page['anim']!, width: 250, height: 250),
//                         const SizedBox(height: 30),
//                         Text(page['title']!,
//                             style: const TextStyle(
//                                 fontSize: 24, fontWeight: FontWeight.bold)),
//                         const SizedBox(height: 10),
//                         Padding(
//                           padding: const EdgeInsets.symmetric(horizontal: 40),
//                           child: Text(page['desc']!,
//                               textAlign: TextAlign.center,
//                               style: const TextStyle(
//                                   color: Colors.black54, fontSize: 16)),
//                         ),
//                       ],
//                     );
//                   },
//                 ),
//               ),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: List.generate(
//                   pages.length,
//                   (index) => AnimatedContainer(
//                     duration: const Duration(milliseconds: 300),
//                     margin: const EdgeInsets.symmetric(horizontal: 4),
//                     width: _currentIndex == index ? 12 : 8,
//                     height: 8,
//                     decoration: BoxDecoration(
//                       color: _currentIndex == index
//                           ? Colors.blueAccent
//                           : Colors.grey,
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 20),
//               ElevatedButton(
//                 onPressed: _nextPage,
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.blueAccent,
//                   padding:
//                       const EdgeInsets.symmetric(horizontal: 80, vertical: 14),
//                   shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(30)),
//                 ),
//                 child: Text(
//                     _currentIndex == pages.length - 1 ? 'Get Started' : 'Next'),
//               ),
//               const SizedBox(height: 40),
//             ],
//           ),
//         ),
//       );
// }
