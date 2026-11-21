import 'package:flutter/material.dart';
import '../../models/alert_item.dart';
import '../../services/app_state.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/quick_buttons_row.dart';

/// Displays academy notifications, reminders, and announcements with read-state tracking.
class AlertsPage extends StatelessWidget {
  final AppState appState;

  const AlertsPage({super.key, required this.appState});

  IconData _iconForCategory(String category) {
    switch (category) {
      case 'assignment':
        return Icons.assignment_add;
      case 'grade':
        return Icons.grade;
      case 'lecture':
        return Icons.menu_book;
      default:
        return Icons.campaign;
    }
  }

  List<QuickButton> _quickButtons() {
    return [
      QuickButton('Announcements', 'Announcements', Icons.campaign, () {
        return const [
          InfoItem(
            'New Batch Starting',
            'Enrolment for the new Tajweed batch is open.',
            Icons.campaign,
          ),
          InfoItem(
            'Quran Competition',
            'Recitation competition next month. Register now!',
            Icons.emoji_events,
          ),
        ];
      }),
      QuickButton('Reminders', 'Upcoming Deadlines', Icons.alarm, () {
        return [
          for (final a in appState.assignments)
            InfoItem(a.title, '${a.course} • Due ${a.dueDate}', Icons.alarm),
        ];
      }),
      QuickButton('Messages', 'Teacher Messages', Icons.message, () {
        return const [
          InfoItem(
            'Teacher Usman',
            'Please revise Lesson 2 before class.',
            Icons.message,
          ),
          InfoItem(
            'Teacher Ayesha',
            'Well done on Surah Al-Fatiha!',
            Icons.message,
          ),
        ];
      }),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final alerts = appState.alerts;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        QuickButtonsRow(_quickButtons()),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Updates (${appState.unreadAlertsCount} unread)',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            if (appState.unreadAlertsCount > 0)
              TextButton(
                onPressed: appState.markAllAlertsRead,
                child: const Text('Mark all read'),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (alerts.isEmpty)
          const EmptyStateView(
            icon: Icons.notifications_none,
            title: 'All Caught Up',
            subtitle: 'New course, assignment, and grade alerts will appear here.',
          )
        else
          for (final AlertItem alert in alerts)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                onTap: () => appState.markAlertRead(alert),
                leading: CircleAvatar(
                  backgroundColor: alert.isRead
                      ? Colors.grey.withAlpha(30)
                      : AppColors.primaryGreen.withAlpha(30),
                  child: Icon(
                    _iconForCategory(alert.category),
                    color: alert.isRead ? Colors.grey : AppColors.primaryGreen,
                  ),
                ),
                title: Text(
                  alert.title,
                  style: TextStyle(
                    fontWeight:
                        alert.isRead ? FontWeight.normal : FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  '${alert.message}\n${Formatters.formatRelativeTime(alert.createdAt)}',
                ),
                isThreeLine: true,
                trailing: alert.isRead
                    ? null
                    : const Icon(
                        Icons.circle,
                        size: 10,
                        color: AppColors.primaryGreen,
                      ),
              ),
            ),
      ],
    );
  }
}
