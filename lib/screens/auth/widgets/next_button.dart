// lib/widgets/next_button.dart
import 'package:flutter/material.dart';

class NextButton extends StatelessWidget {
  final String text;
  final Color accent;
  final VoidCallback onPressed;
  final bool loading;
  const NextButton(
      {super.key,
      required this.text,
      required this.onPressed,
      required this.accent,
      this.loading = false});

  @override
  Widget build(BuildContext context) => ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: accent,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: loading
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                    color: Colors.white, strokeWidth: 2))
            : Text(text,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700)),
      );
}
