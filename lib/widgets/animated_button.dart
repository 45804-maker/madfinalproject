import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'tap_effect.dart';

/// Primary animated button with consistent sizing, optional icon, and disabled/loading support.
class AnimatedButton extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;
  final IconData? icon;
  final double width;
  final double height;
  final Color? color;
  final bool isLoading;

  const AnimatedButton(
    this.text,
    this.onTap, {
    super.key,
    this.icon,
    this.width = double.infinity,
    this.height = 50,
    this.color,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = color ?? AppColors.primaryGreen;
    final enabled = onTap != null && !isLoading;

    final box = AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      width: width,
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: enabled ? bgColor : bgColor.withAlpha(110),
        borderRadius: BorderRadius.circular(14),
        boxShadow: enabled
            ? [
                BoxShadow(
                  color: bgColor.withAlpha(75),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ]
            : null,
      ),
      child: isLoading
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                color: Colors.white,
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, color: Colors.white, size: 19),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
    );

    if (!enabled) return box;
    return TapEffect(onTap: onTap, child: box);
  }
}
