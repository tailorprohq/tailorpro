import 'package:flutter/material.dart';

class AnimatedGradientBackground extends StatefulWidget {
  final Color startColor1;
  final Color endColor1;
  final Color startColor2;
  final Color endColor2;
  final Duration duration;
  final Alignment begin;
  final Alignment end;

  const AnimatedGradientBackground({
    super.key,
    required this.startColor1,
    required this.endColor1,
    required this.startColor2,
    required this.endColor2,
    this.duration = const Duration(seconds: 6),
    this.begin = Alignment.topCenter,
    this.end = Alignment.bottomCenter,
  });

  @override
  State<AnimatedGradientBackground> createState() =>
      _AnimatedGradientBackgroundState();
}

class _AnimatedGradientBackgroundState extends State<AnimatedGradientBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Color?> _color1;
  late Animation<Color?> _color2;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: widget.duration, vsync: this)
      ..repeat(reverse: true);

    _color1 = ColorTween(begin: widget.startColor1, end: widget.endColor1)
        .animate(_controller);
    _color2 = ColorTween(begin: widget.startColor2, end: widget.endColor2)
        .animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _controller,
        builder: (context, child) => Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                _color1.value ?? widget.startColor1,
                _color2.value ?? widget.startColor2
              ],
              begin: widget.begin,
              end: widget.end,
            ),
          ),
        ),
      );
}
