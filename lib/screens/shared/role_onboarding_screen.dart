import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:video_player/video_player.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:tailorpro/theme/app_colors.dart';
import 'package:tailorpro/theme/app_text_styles.dart';

enum SlideType { lottie, image, video }

class OnboardingSlide {
  final SlideType type;
  final String source; // asset path or url
  final String title;
  final String? subtitle;
  OnboardingSlide.lottie(this.source, {required this.title, this.subtitle})
      : type = SlideType.lottie;
  OnboardingSlide.image(this.source, {required this.title, this.subtitle})
      : type = SlideType.image;
  OnboardingSlide.video(this.source, {required this.title, this.subtitle})
      : type = SlideType.video;
}

class RoleOnboardingScreen extends StatefulWidget {
  final List<OnboardingSlide> slides;
  final VoidCallback onDone;
  const RoleOnboardingScreen(
      {Key? key, required this.slides, required this.onDone})
      : super(key: key);

  @override
  State<RoleOnboardingScreen> createState() => _RoleOnboardingScreenState();
}

class _RoleOnboardingScreenState extends State<RoleOnboardingScreen> {
  final PageController _pageController = PageController();
  int _index = 0;
  VideoPlayerController? _videoController;
  bool _videoInitialized = false;

  @override
  void initState() {
    super.initState();
    _maybeInitVideo();
  }

  @override
  void dispose() {
    _videoController?.dispose();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _maybeInitVideo() async {
    final slide = widget.slides[_index];
    if (slide.type == SlideType.video) {
      // Try to cache first
      try {
        final file = await DefaultCacheManager().getSingleFile(slide.source);
        _videoController = VideoPlayerController.file(file);
      } catch (_) {
        // fallback use network
        _videoController = VideoPlayerController.network(slide.source);
      }
      await _videoController!.initialize();
      setState(() => _videoInitialized = true);
      // don't autoplay heavy video on older devices; show play icon
    }
  }

  void _onPageChanged(int i) async {
    setState(() {
      _index = i;
      _videoInitialized = false;
    });
    // dispose old controller and init if new is video
    _videoController?.dispose();
    _videoController = null;
    await _maybeInitVideo();
  }

  Widget _buildSlide(OnboardingSlide slide) {
    switch (slide.type) {
      case SlideType.lottie:
        // Attempt to load from assets first, fallback to network if needed (distinguish by prefix)
        if (slide.source.startsWith('http')) {
          return Lottie.network(slide.source,
              repeat: true, fit: BoxFit.contain);
        }
        return Lottie.asset(slide.source, repeat: true, fit: BoxFit.contain);
      case SlideType.image:
        if (slide.source.startsWith('http')) {
          return CachedNetworkImage(
            imageUrl: slide.source,
            fit: BoxFit.cover,
            placeholder: (_, __) =>
                const Center(child: CircularProgressIndicator()),
            errorWidget: (BuildContext context, String url, dynamic error) =>
                const Icon(Icons.broken_image),
          );
        }
        return Image.asset(slide.source, fit: BoxFit.cover);
      case SlideType.video:
        if (_videoController == null || !_videoInitialized) {
          // Show poster or placeholder
          return Stack(
            alignment: Alignment.center,
            children: [
              Container(color: Colors.black12),
              const Icon(Icons.play_circle_outline,
                  size: 72, color: Colors.white70),
            ],
          );
        }
        return AspectRatio(
          aspectRatio: _videoController!.value.aspectRatio,
          child: Stack(
            children: [
              VideoPlayer(_videoController!),
              Positioned(
                bottom: 8,
                left: 8,
                child: IconButton(
                  icon: Icon(
                      _videoController!.value.isPlaying
                          ? Icons.pause
                          : Icons.play_arrow,
                      color: Colors.white),
                  onPressed: () {
                    setState(() {
                      _videoController!.value.isPlaying
                          ? _videoController!.pause()
                          : _videoController!.play();
                    });
                  },
                ),
              ),
            ],
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final slides = widget.slides;
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: slides.length,
                onPageChanged: _onPageChanged,
                itemBuilder: (context, idx) {
                  final s = slides[idx];
                  return Column(
                    children: [
                      Expanded(child: _buildSlide(s)),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.title, style: AppTextStyles.heading2),
                            if (s.subtitle != null) ...[
                              const SizedBox(height: 8),
                              Text(s.subtitle!, style: AppTextStyles.subtitle),
                            ],
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            // controls
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              child: Row(
                children: [
                  TextButton(
                      onPressed: widget.onDone, child: const Text('Skip')),
                  const Spacer(),
                  Row(
                    children: List.generate(
                        slides.length,
                        (i) => Container(
                              width: 8,
                              height: 8,
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: i == _index
                                    ? AppColors.primary
                                    : AppColors.textMuted,
                              ),
                            )),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: () {
                      if (_index == slides.length - 1) {
                        widget.onDone();
                        return;
                      }
                      _pageController.animateToPage(_index + 1,
                          duration: const Duration(milliseconds: 350),
                          curve: Curves.easeInOut);
                    },
                    style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.buttonPrimary),
                    child: Text(_index == slides.length - 1 ? 'Done' : 'Next',
                        style: AppTextStyles.button),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
