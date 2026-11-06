import 'package:flutter/material.dart';
import '../screens/common/info_screen.dart';
import '../theme/app_theme.dart';
import 'animated_button.dart';

/// Data item rendered inside [InfoScreen].
class InfoItem {
  final String title;
  final String subtitle;
  final IconData icon;

  const InfoItem(this.title, this.subtitle, this.icon);
}

/// Quick-action summary button opening a filtered [InfoScreen].
class QuickButton {
  final String label;
  final String title;
  final IconData icon;
  final List<InfoItem> Function() getItems;

  const QuickButton(this.label, this.title, this.icon, this.getItems);
}

/// Responsive grid/row of quick-action summary buttons.
class QuickButtonsRow extends StatelessWidget {
  final List<QuickButton> buttons;

  const QuickButtonsRow(this.buttons, {super.key});

  static const List<Color> _palette = [
    AppColors.primaryGreen,
    AppColors.infoBlue,
    AppColors.accentPurple,
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        final isWide = maxWidth >= 560;
        final halfWidth = (maxWidth - 10) / 2;
        final thirdWidth = (maxWidth - 20) / 3;

        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (int i = 0; i < buttons.length; i++)
              AnimatedButton(
                buttons[i].label,
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => InfoScreen(
                      button: buttons[i],
                      color: _palette[i % _palette.length],
                    ),
                  ),
                ),
                icon: buttons[i].icon,
                width: isWide
                    ? thirdWidth
                    : ((i == 2 || buttons.length == 1) ? maxWidth : halfWidth),
                height: 46,
                color: _palette[i % _palette.length],
              ),
          ],
        );
      },
    );
  }
}
