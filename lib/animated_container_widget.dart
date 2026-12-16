import 'package:flutter/material.dart';

// ======================= COLORS =======================
const green = Color(0xFF0F5C3F);
const light = Color(0xFF1B8A5E);
const gold = Color(0xFFD4A937);
const bg = Color(0xFFF4F7F5);
const grad = LinearGradient(
  colors: [green, light],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

// =====================================================================
//  ANIMATED CONTAINER WIDGETS
//  Is file mein AnimatedContainer aur AnimatedScale use hue hain.
// =====================================================================

/// Click karne par widget thora sa bara hota hai aur phir normal ho jata hai.
/// onStart = click shuru hote hi chalta hai
/// onTap = animation khatam hone ke baad chalta hai
class TapEffect extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onStart;
  final bool changeColor; // true ho to click par card ka colour badalta hai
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

class _TapEffectState extends State<TapEffect> {
  static const tintColors = [
    Color(0xFF1565C0),
    Color(0xFF8E24AA),
    Color(0xFFE65100),
    Color(0xFFC62828),
    Color(0xFF00897B),
    Color(0xFF0F5C3F),
  ];

  double scale = 1;
  bool isBusy = false;
  int colorIndex = -1;

  Future<void> onPressed() async {
    if (isBusy) return;
    isBusy = true;

    widget.onStart?.call();

    setState(() {
      scale = 1.1; // thora bara
      if (widget.changeColor) {
        colorIndex = (colorIndex + 1) % tintColors.length;
      }
    });

    await Future.delayed(const Duration(milliseconds: 220));
    if (!mounted) return;

    setState(() => scale = 1.0); // wapas normal

    await Future.delayed(const Duration(milliseconds: 180));
    isBusy = false;

    if (mounted) widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    Widget content = widget.child;

    // Agar changeColor true hai to child ke upar colour ki layer lagao
    if (widget.changeColor) {
      final overlayColor = colorIndex < 0
          ? tintColors[0].withAlpha(0)
          : tintColors[colorIndex].withAlpha(70);

      content = Stack(
        clipBehavior: Clip.none,
        children: [
          widget.child,
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 400),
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
      onTap: onPressed,
      child: AnimatedScale(
        scale: scale,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        child: content,
      ),
    );
  }
}

/// Button: har click par thora bara hota hai aur colour badal jata hai.
class AnimatedButton extends StatefulWidget {
  final String text;
  final VoidCallback onTap;
  final IconData? icon;
  final double width;
  final double height;
  final int startColor; // shuru ka colour (alag buttons ke liye alag)

  const AnimatedButton(
      this.text,
      this.onTap, {
        super.key,
        this.icon,
        this.width = double.infinity,
        this.height = 54,
        this.startColor = 0,
      });

  @override
  State<AnimatedButton> createState() => _AnimatedButtonState();
}

class _AnimatedButtonState extends State<AnimatedButton> {
  static const buttonColors = [
    green,
    Color(0xFF1565C0),
    Color(0xFF8E24AA),
    Color(0xFFE65100),
    Color(0xFFC62828),
    Color(0xFF00897B),
  ];

  late int colorIndex = widget.startColor % buttonColors.length;

  @override
  Widget build(BuildContext context) {
    final color = buttonColors[colorIndex];

    return TapEffect(
      onStart: () => setState(() => colorIndex = (colorIndex + 1) % buttonColors.length),
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
        width: widget.width,
        height: widget.height,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: color.withAlpha(90),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.icon != null) ...[
              Icon(widget.icon, color: Colors.white, size: 20),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Text(
                widget.text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Student / Teacher ka card.
/// Select hone par size, colour, radius aur shadow smoothly badalte hain.
class RoleCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const RoleCard(this.title, this.icon, this.selected, this.onTap, {super.key});

  @override
  Widget build(BuildContext context) {
    return TapEffect(
      onStart: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
        padding: EdgeInsets.symmetric(vertical: selected ? 24 : 14, horizontal: 10),
        decoration: BoxDecoration(
          color: selected ? green : Colors.white,
          borderRadius: BorderRadius.circular(selected ? 30 : 14),
          border: Border.all(color: green, width: selected ? 0 : 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(selected ? 60 : 10),
              blurRadius: selected ? 16 : 5,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: selected ? 40 : 28, color: selected ? Colors.white : green),
            const SizedBox(height: 4),
            Text(
              "I'm a $title",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: selected ? Colors.white : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pages ke neeche wale dots. Active dot lamba ho jata hai.
class DotsIndicator extends StatelessWidget {
  final int count;
  final int current;
  final Color active;
  final Color inactive;

  const DotsIndicator({
    super.key,
    required this.count,
    required this.current,
    this.active = gold,
    this.inactive = Colors.white38,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (int i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.all(4),
            width: i == current ? 26 : 8,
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

/// Text field. Password field par eye icon bhi hota hai.
class InputField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool isPassword;
  final TextInputType? keyboardType;

  const InputField(
      this.controller,
      this.label,
      this.icon, {
        super.key,
        this.isPassword = false,
        this.keyboardType,
      });

  @override
  State<InputField> createState() => _InputFieldState();
}

class _InputFieldState extends State<InputField> {
  bool hidePassword = true;

  OutlineInputBorder makeBorder(Color color, [double width = 1]) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget? eyeIcon;
    if (widget.isPassword) {
      eyeIcon = TapEffect(
        onTap: () => setState(() => hidePassword = !hidePassword),
        child: Icon(hidePassword ? Icons.visibility_off : Icons.visibility),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: widget.controller,
        keyboardType: widget.keyboardType,
        obscureText: widget.isPassword && hidePassword,
        decoration: InputDecoration(
          labelText: widget.label,
          prefixIcon: Icon(widget.icon, color: green),
          suffixIcon: eyeIcon,
          filled: true,
          fillColor: Colors.white,
          border: makeBorder(Colors.grey.shade300),
          enabledBorder: makeBorder(Colors.grey.shade300),
          focusedBorder: makeBorder(green, 2),
        ),
      ),
    );
  }
}