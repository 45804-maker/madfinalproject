import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Animated page indicator dots for book/onboarding carousels.
class DotsIndicator extends StatelessWidget {
  final int count;
  final int current;
  final Color active;
  final Color inactive;

  const DotsIndicator({
    super.key,
    required this.count,
    required this.current,
    this.active = AppColors.gold,
    this.inactive = Colors.black26,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (int i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 260),
            margin: const EdgeInsets.all(4),
            width: i == current ? 24 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: i == current ? active : inactive,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
      ],
    );
  }
}
