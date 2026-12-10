import 'package:flutter/material.dart';
import '../../utils/ui_helpers.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/quick_buttons_row.dart';
import '../../widgets/tap_effect.dart';

/// Displays filtered summary lists launched from dashboard [QuickButton] cards.
class InfoScreen extends StatelessWidget {
  final QuickButton button;
  final Color color;

  const InfoScreen({
    super.key,
    required this.button,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final items = button.getItems();

    return Scaffold(
      appBar: buildAppBar(context, button.title, color: color),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          popIn(
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [color, color.withAlpha(180)],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Icon(button.icon, color: Colors.white, size: 42),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          button.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${items.length} ${items.length == 1 ? 'item' : 'items'}',
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (items.isEmpty)
            const EmptyStateView(
              icon: Icons.inbox_outlined,
              title: 'Nothing Here Yet',
              subtitle: 'Records matching this category will appear automatically.',
            )
          else
            for (final item in items)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  margin: EdgeInsets.zero,
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: color.withAlpha(30),
                      child: Icon(item.icon, color: color),
                    ),
                    title: Text(
                      item.title,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(item.subtitle),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
