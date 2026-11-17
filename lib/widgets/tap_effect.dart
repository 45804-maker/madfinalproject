import 'package:flutter/material.dart';

/// Wraps a child with a crisp press scale animation and optional tint overlay.
class TapEffect extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onStart;
  final bool changeColor;
  final double radius;

  const TapEffect({
    super.key,
    required this.child,
    this.onTap,
    this.onStart,
    this.changeColor = false,
    this.radius = 14,
  });

  @override
  State<TapEffect> createState() => _TapEffectState();
}

class _TapEffectState extends State<TapEffect>
    with SingleTickerProviderStateMixin {
  static const List<Color> _tintColors = [
    Color(0xFF1565C0),
    Color(0xFF8E24AA),
    Color(0xFFE65100),
    Color(0xFFC62828),
    Color(0xFF00897B),
    Color(0xFF0F5C3F),
  ];

  late final AnimationController _controller;
  late final Animation<double> _scaleAnim;
  int _colorIndex = -1;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 90),
      reverseDuration: const Duration(milliseconds: 90),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.97).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handlePress() {
    widget.onStart?.call();
    if (widget.changeColor && mounted) {
      setState(() {
        _colorIndex = (_colorIndex + 1) % _tintColors.length;
      });
    }
    _controller.forward().then((_) {
      if (mounted) _controller.reverse();
    });
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    Widget content = widget.child;

    if (widget.changeColor) {
      final overlayColor = _colorIndex < 0
          ? _tintColors[0].withAlpha(0)
          : _tintColors[_colorIndex].withAlpha(32);

      content = Stack(
        clipBehavior: Clip.none,
        children: [
          widget.child,
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                decoration: BoxDecoration(
                  color: overlayColor,
                  borderRadius: BorderRadius.circular(widget.radius),
                ),
              ),
            ),
          ),
        ],
      );
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _handlePress,
      child: ScaleTransition(
        scale: _scaleAnim,
        child: content,
      ),
    );
  }
}

/// Wraps a widget with a smooth entrance pop-in scale animation.
Widget popIn(Widget child) {
  return TweenAnimationBuilder<double>(
    tween: Tween(begin: 0.85, end: 1.0),
    duration: const Duration(milliseconds: 450),
    curve: Curves.easeOutBack,
    builder: (context, scale, animatedChild) =>
        Transform.scale(scale: scale, child: animatedChild),
    child: child,
  );
}
