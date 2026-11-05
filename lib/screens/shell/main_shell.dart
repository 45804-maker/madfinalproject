import 'package:flutter/material.dart';
import '../../services/app_state.dart';
import '../../services/quran_api_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/ui_helpers.dart';
import '../common/profile_settings_screen.dart';
import '../home/courses_page.dart';
import '../quran/quran_explorer_screen.dart';
import '../student/alerts_page.dart';
import '../student/record_page.dart';
import '../student/student_tasks_page.dart';
import '../teacher/students_page.dart';
import '../teacher/teacher_tasks_page.dart';

class _NavDestinationItem {
  final String label;
  final IconData icon;
  final Widget page;
  final Widget? fab;

  const _NavDestinationItem({
    required this.label,
    required this.icon,
    required this.page,
    this.fab,
  });
}

/// Responsive navigation shell switching between mobile bottom bar and tablet/desktop rail.
class MainShell extends StatefulWidget {
  final AppState appState;
  final QuranApiService quranApi;

  const MainShell({
    super.key,
    required this.appState,
    required this.quranApi,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;

  List<_NavDestinationItem> _buildDestinations() {
    if (widget.appState.isTeacher) {
      return [
        _NavDestinationItem(
          label: 'Courses',
          icon: Icons.menu_book,
          page: CoursesPage(appState: widget.appState),
          fab: FloatingActionButton.extended(
            onPressed: () => showAddCourseDialog(context, widget.appState),
            icon: const Icon(Icons.add),
            label: const Text('New Course'),
          ),
        ),
        _NavDestinationItem(
          label: 'Quran',
          icon: Icons.auto_stories,
          page: QuranExplorerScreen(
            appState: widget.appState,
            quranApi: widget.quranApi,
          ),
        ),
        _NavDestinationItem(
          label: 'Assignments',
          icon: Icons.assignment,
          page: TeacherTasksPage(appState: widget.appState),
          fab: FloatingActionButton.extended(
            onPressed: () => showAssignmentFormDialog(context, widget.appState),
            icon: const Icon(Icons.add),
            label: const Text('New Task'),
          ),
        ),
        _NavDestinationItem(
          label: 'Students',
          icon: Icons.groups,
          page: StudentsPage(appState: widget.appState),
          fab: FloatingActionButton.extended(
            onPressed: () => showAddPupilDialog(context, widget.appState),
            icon: const Icon(Icons.person_add),
            label: const Text('Add Student'),
          ),
        ),
      ];
    }

    return [
      _NavDestinationItem(
        label: 'Courses',
        icon: Icons.menu_book,
        page: CoursesPage(appState: widget.appState),
      ),
      _NavDestinationItem(
        label: 'Quran',
        icon: Icons.auto_stories,
        page: QuranExplorerScreen(
          appState: widget.appState,
          quranApi: widget.quranApi,
        ),
      ),
      _NavDestinationItem(
        label: 'Tasks',
        icon: Icons.assignment,
        page: StudentTasksPage(appState: widget.appState),
      ),
      _NavDestinationItem(
        label: 'Record',
        icon: Icons.bar_chart,
        page: RecordPage(appState: widget.appState),
      ),
      _NavDestinationItem(
        label: 'Alerts',
        icon: Icons.notifications,
        page: AlertsPage(appState: widget.appState),
      ),
    ];
  }

  void _openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProfileSettingsScreen(
          appState: widget.appState,
          quranApi: widget.quranApi,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final destinations = _buildDestinations();
        if (_selectedIndex >= destinations.length) {
          _selectedIndex = 0;
        }
        final current = destinations[_selectedIndex];
        final isWide = MediaQuery.of(context).size.width >= 760;
        final unread = widget.appState.unreadAlertsCount;

        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) async {
            if (didPop) return;
            if (_selectedIndex != 0) {
              setState(() => _selectedIndex = 0);
            } else {
              _openProfile();
            }
          },
          child: Scaffold(
            appBar: buildAppBar(
              context,
              widget.appState.isTeacher
                  ? 'Teacher Dashboard'
                  : 'Quran Learning',
              showBack: false,
              actions: [
                if (!widget.appState.isTeacher)
                  IconButton(
                    tooltip: 'Alerts ($unread unread)',
                    onPressed: () => setState(() => _selectedIndex = 4),
                    icon: Badge(
                      isLabelVisible: unread > 0,
                      label: Text('$unread'),
                      child: const Icon(Icons.notifications_outlined),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: _openProfile,
                    child: CircleAvatar(
                      backgroundColor: AppColors.gold,
                      child: Text(
                        widget.appState.userName.isEmpty
                            ? '?'
                            : widget.appState.userName[0].toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            floatingActionButton: current.fab,
            body: Row(
              children: [
                if (isWide)
                  NavigationRail(
                    selectedIndex: _selectedIndex,
                    onDestinationSelected: (i) =>
                        setState(() => _selectedIndex = i),
                    labelType: NavigationRailLabelType.all,
                    destinations: [
                      for (final d in destinations)
                        NavigationRailDestination(
                          icon: Icon(d.icon),
                          label: Text(d.label),
                        ),
                    ],
                  ),
                if (isWide) const VerticalDivider(width: 1),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: KeyedSubtree(
                      key: ValueKey('${widget.appState.isTeacher}_$_selectedIndex'),
                      child: current.page,
                    ),
                  ),
                ),
              ],
            ),
            bottomNavigationBar: isWide
                ? null
                : NavigationBar(
                    selectedIndex: _selectedIndex,
                    onDestinationSelected: (i) =>
                        setState(() => _selectedIndex = i),
                    destinations: [
                      for (final d in destinations)
                        NavigationDestination(
                          icon: Icon(d.icon),
                          label: d.label,
                        ),
                    ],
                  ),
          ),
        );
      },
    );
  }
}
