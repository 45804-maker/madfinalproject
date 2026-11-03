import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'tap_effect.dart';

/// Selectable Student / Teacher role card with animated elevation and border transitions.
class RoleCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const RoleCard({
    super.key,
    required this.title,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final unselectedBg = isDark ? AppColors.darkCard : Colors.white;
    final unselectedText = isDark ? Colors.white70 : Colors.black87;

    return TapEffect(
      onStart: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeInOut,
        padding: EdgeInsets.symmetric(
          vertical: selected ? 20 : 14,
          horizontal: 10,
        ),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryGreen : unselectedBg,
          borderRadius: BorderRadius.circular(selected ? 24 : 14),
          border: Border.all(
            color: AppColors.primaryGreen,
            width: selected ? 0 : 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(selected ? 55 : 12),
              blurRadius: selected ? 14 : 4,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: selected ? 36 : 28,
              color: selected ? Colors.white : AppColors.primaryGreen,
            ),
            const SizedBox(height: 6),
            Text(
              "I'm a $title",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: selected ? Colors.white : unselectedText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
