// lib/widgets/progress_bar.dart
import 'package:flutter/material.dart';

class AnimatedProgressBar extends StatelessWidget {
  final double value; // 0.0 - 1.0
  final Color accent;
  const AnimatedProgressBar(
      {super.key, required this.value, required this.accent});

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 8,
          color: Colors.white.withOpacity(0.08),
          child: Stack(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                width: MediaQuery.of(context).size.width * value - 40,
                height: 8,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [
                    accent.withOpacity(0.95),
                    accent.withOpacity(0.6)
                  ]),
                  borderRadius: BorderRadius.circular(12),
                ),
              )
            ],
          ),
        ),
      );
}
