// lib/widgets/glass_toast.dart
import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';

/// Show a premium glassmorphism toast that floats above the bottom CTA.
/// - message: text to display
/// - duration: seconds to show (default 2.0s)
/// - offsetFromBottom: distance in px from bottom of screen (default 90)
Future<void> showGlassToast(
  BuildContext context,
  String message, {
  double duration = 2.0,
  double offsetFromBottom = 90.0,
}) async {
  final overlay = Overlay.of(context);
  if (overlay == null) return;

  // Avoid stacking multiple identical toasts: optional simple guard
  // (you can improve this later with a queue if needed)
  final entry = OverlayEntry(
    builder: (context) => _GlassToastEntry(
      message: message,
      offsetFromBottom: offsetFromBottom,
    ),
  );

  overlay.insert(entry);

  // Keep for duration seconds then remove
  await Future<void>.delayed(Duration(milliseconds: (duration * 1000).round()));
  entry.remove();
}

class _GlassToastEntry extends StatefulWidget {
  final String message;
  final double offsetFromBottom;
  const _GlassToastEntry({
    Key? key,
    required this.message,
    required this.offsetFromBottom,
  }) : super(key: key);

  @override
  State<_GlassToastEntry> createState() => _GlassToastEntryState();
}

class _GlassToastEntryState extends State<_GlassToastEntry>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctr;
  late Animation<double> _fade;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctr = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );
    _fade = CurvedAnimation(parent: _ctr, curve: Curves.easeOut);
    _scale = Tween<double>(begin: 0.96, end: 1.0).animate(
      CurvedAnimation(parent: _ctr, curve: Curves.easeOutBack),
    );

    _ctr.forward();
  }

  @override
  void dispose() {
    _ctr.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Use MediaQuery so it floats above bottom CTA reliably
    final mq = MediaQuery.of(context);
    final bottomInset = mq.viewInsets.bottom; // keyboard height if present
    final bottom = widget.offsetFromBottom + bottomInset;

    return Positioned(
      left: 20,
      right: 20,
      bottom: bottom,
      child: IgnorePointer(
        child: FadeTransition(
          opacity: _fade,
          child: ScaleTransition(
            scale: _scale,
            child: _buildGlassToast(context, widget.message),
          ),
        ),
      ),
    );
  }

  Widget _buildGlassToast(BuildContext context, String message) {
    // Colors tuned for your dark background
    final backdrop = Colors.white.withOpacity(0.06);
    final border = Colors.white.withOpacity(0.08);

    return Center(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          // subtle blur for glassmorphism
          filter: ImageFilter.blur(sigmaX: 8.0, sigmaY: 8.0),
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            decoration: BoxDecoration(
              color: backdrop,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: border, width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.45),
                  blurRadius: 18,
                  spreadRadius: 1.0,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // small icon to the left (optional)
                Container(
                  margin: const EdgeInsets.only(right: 12),
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.04),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.info_outline,
                    size: 20,
                    color: Colors.white70,
                  ),
                ),
                Flexible(
                  child: Text(
                    message,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14.5,
                      height: 1.18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
