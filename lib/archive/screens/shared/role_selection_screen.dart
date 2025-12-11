// // lib/screens/shared/role_selection_screen.dart
// import 'package:flutter/material.dart';
// import 'package:tailorpro/screens/shared/role_onboarding/role_onboarding_screen.dart';
// import 'package:video_player/video_player.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:flutter/services.dart';
// import 'package:tailorpro/theme/app_colors.dart';
// import 'package:tailorpro/theme/app_text_styles.dart';
// import 'package:tailorpro/theme/app_durations.dart';
// import 'package:tailorpro/theme/role_constants.dart';

// class RoleSelectionScreen extends StatefulWidget {
//   const RoleSelectionScreen({super.key});

//   @override
//   State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
// }

// class _RoleSelectionScreenState extends State<RoleSelectionScreen>
//     with WidgetsBindingObserver, TickerProviderStateMixin {
//   late final VideoPlayerController _defaultController;
//   late final VideoPlayerController _roleController;

//   bool _showRoleVideo = false;
//   bool _showVideoLoader = false;
//   String? _selectedRole;

//   final String _selectionMode = 'segmented';
//   final double _videoPlaybackSpeed = 0.6;

//   Alignment _rolePanAlign = Alignment.center;
//   Alignment _rolePanPrevAlign = Alignment.center;

//   late final AnimationController _ctaController;
//   late final Animation<double> _ctaAnimation;

//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addObserver(this);

//     _ctaController = AnimationController(
//       vsync: this,
//       duration: AppDurations.medium,
//     );
//     _ctaAnimation =
//         CurvedAnimation(parent: _ctaController, curve: Curves.easeOut);

//     _defaultController = VideoPlayerController.asset(
//       RoleConstants.defaultVideo,
//       videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
//     )..initialize().then((_) {
//         if (!mounted) return;
//         setState(() {});
//         _defaultController
//           ..setLooping(true)
//           ..setVolume(0)
//           ..setPlaybackSpeed(_videoPlaybackSpeed)
//           ..play();
//       });

//     _roleController = VideoPlayerController.asset(
//       RoleConstants.roleVideo,
//       videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
//     )..initialize().then((_) async {
//         await _roleController.seekTo(Duration.zero);
//         if (!mounted) return;
//         setState(() {});
//         _roleController
//           ..setLooping(true)
//           ..setVolume(0)
//           ..setPlaybackSpeed(_videoPlaybackSpeed);
//       }).catchError((Object e, StackTrace st) {
//         debugPrint("⚠️ Role video failed to load: $e");
//         debugPrint("Stack trace: $st");
//       });

//     Future.delayed(const Duration(milliseconds: 700), () {
//       if (mounted) _ctaController.forward();
//     });
//   }

//   @override
//   void dispose() {
//     WidgetsBinding.instance.removeObserver(this);
//     _defaultController.dispose();
//     _roleController.dispose();
//     _ctaController.dispose();
//     super.dispose();
//   }

//   @override
//   void didChangeAppLifecycleState(AppLifecycleState state) {
//     if (state == AppLifecycleState.inactive ||
//         state == AppLifecycleState.paused) {
//       _defaultController.pause();
//       _roleController.pause();
//     } else if (state == AppLifecycleState.resumed) {
//       if (_showRoleVideo) {
//         if (_roleController.value.isInitialized) _roleController.play();
//       } else {
//         if (_defaultController.value.isInitialized) _defaultController.play();
//       }
//     }
//   }

//   Future<void> _selectRole(String role) async {
//     await HapticFeedback.selectionClick();
//     final nextAlign = RoleConstants.roles[role]!['alignment'] as Alignment;

//     setState(() {
//       _selectedRole = role;
//       _showRoleVideo = true;
//       _rolePanPrevAlign = _rolePanAlign;
//       _rolePanAlign = nextAlign;
//     });

//     if (_defaultController.value.isPlaying) await _defaultController.pause();

//     if (!_roleController.value.isInitialized) {
//       Future.delayed(AppDurations.fast, () {
//         if (mounted && !_roleController.value.isInitialized) {
//           setState(() => _showVideoLoader = true);
//         }
//       });
//       try {
//         await _roleController.initialize();
//         await _roleController.seekTo(Duration.zero);
//       } catch (e) {
//         debugPrint('⚠️ Failed to initialize role video: $e');
//         return;
//       }
//       if (!mounted) return;
//       setState(() => _showVideoLoader = false);
//     }

//     _ctaController.forward();
//     _roleController.play();
//   }

//   Future<void> _onCreateAccount() async {
//     if (_selectedRole == null) return;

//     await HapticFeedback.lightImpact();
//     await Future<void>.delayed(const Duration(milliseconds: 150));

//     if (!mounted) return;

//     Navigator.of(context).push(PageRouteBuilder<void>(
//       transitionDuration: const Duration(milliseconds: 700),
//       reverseTransitionDuration: const Duration(milliseconds: 400),
//       pageBuilder: (_, animation, secondaryAnimation) => FadeTransition(
//         opacity: CurvedAnimation(parent: animation, curve: Curves.easeInOut),
//         child: SlideTransition(
//           position: Tween<Offset>(
//             begin: const Offset(0, 0.08),
//             end: Offset.zero,
//           ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
//           child: RoleOnboardingScreen(role: _selectedRole!),
//         ),
//       ),
//     ));
//   }

//   @override
//   Widget build(BuildContext context) => Scaffold(
//         backgroundColor: AppColors.primaryDark,
//         body: Stack(
//           fit: StackFit.expand,
//           children: [
//             _buildVideoArea(),
//             _buildBottomGradient(),
//             Align(
//               alignment: Alignment.bottomCenter,
//               child: SafeArea(
//                 child: Padding(
//                   padding: const EdgeInsets.only(bottom: 36),
//                   child: Column(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       _buildHeader(),
//                       const SizedBox(height: 30),
//                       _buildRoleSelection(),
//                       const SizedBox(height: 30),
//                       FadeTransition(
//                         opacity: _ctaAnimation,
//                         child: SlideTransition(
//                           position: Tween<Offset>(
//                                   begin: const Offset(0, 0.08),
//                                   end: Offset.zero)
//                               .animate(_ctaAnimation),
//                           child: _buildCTAButton(),
//                         ),
//                       ),
//                       const SizedBox(height: 20),
//                       _buildLoginLink(),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       );

//   Widget _buildHeader() {
//     String text;
//     if (_selectedRole == null) {
//       text = 'Your fashion journey starts here.';
//     } else if (_selectedRole == 'tailor') {
//       text =
//           'Showcase your work, grow clients, manage orders & grow your tailoring business.';
//     } else {
//       text =
//           'Find expert tailors to bring your fashion ideas to life, book services & track orders.';
//     }

//     return LayoutBuilder(
//       builder: (context, constraints) {
//         double fontSize = constraints.maxWidth < 360
//             ? 18
//             : constraints.maxWidth < 480
//                 ? 20
//                 : 26;

//         return AnimatedSwitcher(
//           duration: AppDurations.medium,
//           switchInCurve: Curves.easeOut,
//           switchOutCurve: Curves.easeIn,
//           transitionBuilder: (child, animation) {
//             final fade = FadeTransition(opacity: animation, child: child);
//             final slide = SlideTransition(
//               position: Tween<Offset>(
//                       begin: const Offset(0.0, 0.25), end: Offset.zero)
//                   .animate(CurvedAnimation(
//                       parent: animation, curve: Curves.easeOut)),
//               child: fade,
//             );
//             return slide;
//           },
//           child: Container(
//             key: ValueKey(text),
//             padding: const EdgeInsets.symmetric(horizontal: 30),
//             constraints: const BoxConstraints(maxWidth: 600),
//             child: Text(
//               text,
//               textAlign: TextAlign.center,
//               style:
//                   RoleSelectionTextStyles.header.copyWith(fontSize: fontSize),
//             ),
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildBottomGradient() => Align(
//         alignment: Alignment.bottomCenter,
//         child: Container(
//           height: 340,
//           decoration: const BoxDecoration(
//             gradient: LinearGradient(
//               begin: Alignment.bottomCenter,
//               end: Alignment.topCenter,
//               colors: [
//                 RoleSelectionColors.gradientBottom,
//                 RoleSelectionColors.gradientMid,
//                 RoleSelectionColors.gradientMid,
//                 RoleSelectionColors.gradientTop,
//               ],
//               stops: [0.0, 0.28, 0.62, 1.0],
//             ),
//           ),
//         ),
//       );

//   Widget _buildRoleSelection() => Column(
//         children: [
//           if (_selectionMode == 'cards' || _selectionMode == 'both')
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//               children: [
//                 _roleCard(role: 'tailor'),
//                 _roleCard(role: 'client'),
//               ],
//             ),
//           if (_selectionMode == 'cards' || _selectionMode == 'both')
//             const SizedBox(height: 20),
//           if (_selectionMode == 'segmented' || _selectionMode == 'both')
//             _buildSegmentedRoleSelector(),
//         ],
//       );

//   Widget _buildSegmentedRoleSelector() => Container(
//         margin: const EdgeInsets.symmetric(horizontal: 40),
//         padding: const EdgeInsets.all(3),
//         decoration: BoxDecoration(
//           color: AppColors.primaryDark.withOpacity(0.24),
//           borderRadius: BorderRadius.circular(40),
//           border: Border.all(color: AppColors.textMuted.withOpacity(0.18)),
//         ),
//         child: Row(
//           children: [
//             _segmentedRoleButton(
//                 'tailor', RoleConstants.roles['tailor']!['title'] as String),
//             _segmentedRoleButton(
//                 'client', RoleConstants.roles['client']!['title'] as String),
//           ],
//         ),
//       );

//   Widget _segmentedRoleButton(String role, String label) {
//     final isSelected = _selectedRole == role;
//     return Expanded(
//       child: GestureDetector(
//         onTap: () => _selectRole(role),
//         child: AnimatedContainer(
//           duration: const Duration(milliseconds: 300),
//           curve: Curves.easeInOut,
//           padding: const EdgeInsets.symmetric(vertical: 12),
//           decoration: BoxDecoration(
//             color: isSelected ? AppColors.textPrimary : Colors.transparent,
//             borderRadius: BorderRadius.circular(36),
//           ),
//           child: Center(
//             child: Text(
//               label,
//               semanticsLabel: 'Select $role role',
//               style: TextStyle(
//                 color:
//                     isSelected ? AppColors.primaryDark : AppColors.textPrimary,
//                 fontWeight: FontWeight.w600,
//                 fontSize: 15,
//                 shadows: [
//                   Shadow(
//                     offset: const Offset(0, 2),
//                     blurRadius: 6,
//                     color: Colors.black.withOpacity(0.6),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildCTAButton() {
//     if (_selectedRole == null) return const SizedBox.shrink();

//     return GestureDetector(
//       onTapDown: (_) => HapticFeedback.lightImpact(),
//       child: AnimatedScale(
//         scale: 1.0,
//         duration: AppDurations.fast,
//         curve: Curves.easeOut,
//         child: ElevatedButton(
//           style: ElevatedButton.styleFrom(
//             backgroundColor: RoleSelectionColors.buttonActive,
//             padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(30),
//             ),
//             elevation: 8,
//             shadowColor: Colors.black54,
//             textStyle: RoleSelectionTextStyles.button,
//           ),
//           onPressed: () async {
//             await HapticFeedback.selectionClick();
//             await Future<void>.delayed(const Duration(milliseconds: 120));
//             await _onCreateAccount();
//           },
//           child: AnimatedSwitcher(
//             duration: const Duration(milliseconds: 400),
//             child: Text(
//               'Create account as ${_selectedRole == 'tailor' ? 'Tailor' : 'Client'}',
//               key: ValueKey(_selectedRole),
//               style: RoleSelectionTextStyles.button
//                   .copyWith(color: AppColors.textPrimary),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildLoginLink() => Row(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Text(
//             'Already have an account? ',
//             style: RoleSelectionTextStyles.cardDescription
//                 .copyWith(color: AppColors.textSecondary),
//           ),
//           GestureDetector(
//             onTap: () => Navigator.pushNamed(context, '/login'),
//             child: Text('Log in',
//                 style: RoleSelectionTextStyles.link
//                     .copyWith(color: AppColors.primaryGold)),
//           ),
//         ],
//       );

//   Widget _buildVideoArea() {
//     if (!_defaultController.value.isInitialized) {
//       return Image.asset(
//         RoleConstants.fallbackDefaultImage,
//         fit: BoxFit.cover,
//         width: double.infinity,
//         height: double.infinity,
//       );
//     }

//     return AnimatedCrossFade(
//       duration: AppDurations.medium,
//       crossFadeState:
//           _showRoleVideo ? CrossFadeState.showSecond : CrossFadeState.showFirst,
//       firstChild: _buildIntroVideo(),
//       secondChild: _buildRoleVideo(),
//     );
//   }

//   Widget _buildIntroVideo() {
//     if (!_defaultController.value.isInitialized) {
//       return Image.asset(
//         RoleConstants.fallbackDefaultImage,
//         fit: BoxFit.cover,
//         width: double.infinity,
//         height: double.infinity,
//       );
//     }

//     return Stack(
//       fit: StackFit.expand,
//       children: [
//         SizedBox.expand(
//           child: FittedBox(
//             fit: BoxFit.cover,
//             child: SizedBox(
//               width: _defaultController.value.size.width.toDouble(),
//               height: _defaultController.value.size.height.toDouble(),
//               child: VideoPlayer(_defaultController),
//             ),
//           ),
//         ),
//         Container(color: Colors.black.withOpacity(0.18)),
//         Positioned(
//           left: -60,
//           top: -60,
//           child: IgnorePointer(
//             child: Container(
//               width: 220,
//               height: 220,
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 gradient: RadialGradient(
//                   colors: [
//                     AppColors.primaryGold.withOpacity(0.14),
//                     AppColors.transparent,
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildRoleVideo() {
//     if (!_roleController.value.isInitialized) {
//       if (_showVideoLoader) {
//         return const Center(
//           child: CircularProgressIndicator(
//             valueColor: AlwaysStoppedAnimation<Color>(Colors.white70),
//           ),
//         );
//       }
//       return Image.asset(
//         RoleConstants.fallbackRoleImage,
//         fit: BoxFit.cover,
//         width: double.infinity,
//         height: double.infinity,
//       );
//     }

//     return SizedBox.expand(
//       child: ClipRect(
//         child: TweenAnimationBuilder<Alignment>(
//           tween: AlignmentTween(begin: _rolePanPrevAlign, end: _rolePanAlign),
//           duration: AppDurations.slow,
//           curve: Curves.easeInOut,
//           builder: (context, align, _) => FittedBox(
//             fit: BoxFit.cover,
//             alignment: align,
//             child: SizedBox(
//               width: _roleController.value.size.width.toDouble(),
//               height: _roleController.value.size.height.toDouble(),
//               child: VideoPlayer(_roleController),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _roleCard({required String role}) {
//     final isSelected = _selectedRole == role;
//     final title = RoleConstants.roles[role]!['title'] as String;
//     final description = RoleConstants.roles[role]!['description'] as String;
//     final icon = role == 'tailor' ? Icons.cut : Icons.person;

//     return GestureDetector(
//       onTap: () => _selectRole(role),
//       child: AnimatedContainer(
//         duration: AppDurations.medium,
//         curve: Curves.easeOut,
//         width: 160,
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: isSelected
//               ? RoleSelectionColors.cardActiveFill.withOpacity(0.9)
//               : RoleSelectionColors.cardInactive,
//           borderRadius: BorderRadius.circular(16),
//           border: Border.all(
//             color: isSelected
//                 ? RoleSelectionColors.cardActiveBorder
//                 : Colors.white24,
//             width: 2,
//           ),
//           boxShadow: isSelected
//               ? [
//                   BoxShadow(
//                     color: AppColors.primaryGold.withOpacity(0.12),
//                     blurRadius: 18,
//                     offset: const Offset(0, 8),
//                   )
//                 ]
//               : null,
//         ),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             AnimatedScale(
//               duration: AppDurations.fast,
//               scale: isSelected ? 1.08 : 1.0,
//               curve: Curves.easeOut,
//               child: Icon(icon, size: 40, color: Colors.white),
//             ),
//             const SizedBox(height: 12),
//             Text(title,
//                 textAlign: TextAlign.center,
//                 style: RoleSelectionTextStyles.cardTitle),
//             const SizedBox(height: 8),
//             Text(description,
//                 textAlign: TextAlign.center,
//                 style: RoleSelectionTextStyles.cardDescription),
//           ],
//         ),
//       ),
//     );
//   }
// }
