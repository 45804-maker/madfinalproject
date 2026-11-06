import 'package:flutter/material.dart';

/// Smoothly animated linear progress indicator.
class ProgressBar extends StatelessWidget {
  final double value;
  final double height;
  final Color color;

  const ProgressBar(this.value, this.color, {super.key, this.height = 8});

  @override
  Widget build(BuildContext context) {
    final target = value.clamp(0.0, 1.0);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: target),
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOut,
      builder: (context, animatedValue, _) {
        return LinearProgressIndicator(
          value: animatedValue,
          minHeight: height,
          borderRadius: BorderRadius.circular(8),
          color: color,
          backgroundColor: color.withAlpha(35),
        );
      },
    );
  }
}
