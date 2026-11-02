import 'package:flutter/material.dart';
import '../../models/course.dart';
import '../../services/app_state.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../utils/ui_helpers.dart';
import '../../utils/validators.dart';
import '../../widgets/book_cover.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/progress_bar.dart';
import '../../widgets/quick_buttons_row.dart';
import '../../widgets/tap_effect.dart';
import '../courses/book_reader_screen.dart';
import '../courses/course_detail_screen.dart';

/// Home courses dashboard with search, category filter, and role-specific actions.
class CoursesPage extends StatefulWidget {
  final AppState appState;

  const CoursesPage({super.key, required this.appState});

  @override
  State<CoursesPage> createState() => _CoursesPageState();
}

class _CoursesPageState extends State<CoursesPage> {
  final _searchController = TextEditingController();
  String _selectedCategory = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<QuickButton> _studentQuickButtons() {
    final state = widget.appState;
    return [
      QuickButton('My Progress', 'My Progress', Icons.trending_up, () {
        return [
          for (final c in state.courses)
            InfoItem(
              c.title,
              '${c.completedLessonsCount}/${c.lessons.length} lectures • ${Formatters.formatPercentage(c.progress)} complete',
              c.icon,
            ),
        ];
      }),
      QuickButton('Teachers', 'My Teachers', Icons.person, () {
        return [
          for (final c in state.courses)
            InfoItem(c.teacher, '${c.title} • ${c.category}', Icons.person),
        ];
      }),
      QuickButton('Next Lessons', 'Pending Lessons', Icons.play_lesson, () {
        return [
          for (final c in state.courses)
            for (final l in c.lessons)
              if (!l.done) InfoItem(l.title, '${c.title} • ${l.durationMinutes} min', Icons.menu_book),
        ];
      }),
    ];
  }

  List<QuickButton> _teacherQuickButtons() {
    final state = widget.appState;
    const slots = [
      'Mon & Wed • 4:00 PM',
      'Tue & Thu • 5:00 PM',
      'Sat • 10:00 AM',
    ];
    return [
      QuickButton('Schedule', 'Class Schedule', Icons.schedule, () {
        return [
          for (int i = 0; i < state.courses.length; i++)
            InfoItem(
              state.courses[i].title,
              slots[i % slots.length],
              Icons.schedule,
            ),
        ];
      }),
      QuickButton('Reports', 'Course Reports', Icons.bar_chart, () {
        return [
          for (final c in state.courses)
            InfoItem(
              c.title,
              '${c.students} students • ${c.lessons.length} lectures',
              Icons.bar_chart,
            ),
        ];
      }),
      QuickButton('Lectures', 'All Lectures', Icons.menu_book, () {
        return [
          for (final c in state.courses)
            for (final l in c.lessons)
              InfoItem(l.title, '${c.title} • ${l.type.label}', Icons.menu_book),
        ];
      }),
    ];
  }

  Future<void> _confirmDeleteCourse(Course course) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Delete Course',
      message: 'Remove "${course.title}" and all its lessons?',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!ok || !mounted) return;
    await widget.appState.deleteCourse(course);
    if (!mounted) return;
    showAppMessage(context, 'Deleted "${course.title}".');
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.appState;
    final isTeacher = state.isTeacher;
    final query = _searchController.text.trim().toLowerCase();

    final categories = <String>{
      'All',
      for (final c in state.courses) c.category,
    }.toList();

    final filteredCourses = state.courses.where((c) {
      final matchesCategory =
          _selectedCategory == 'All' || c.category == _selectedCategory;
      final matchesQuery = query.isEmpty ||
          c.title.toLowerCase().contains(query) ||
          c.teacher.toLowerCase().contains(query) ||
          c.category.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Assalamu Alaikum,',
                      style: TextStyle(color: Colors.white70),
                    ),
                    Text(
                      state.userName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isTeacher
                          ? '${state.courses.length} courses • ${state.pupils.length} students • ${state.pendingGradingTotal} to grade'
                          : '${state.completedLessonsCount}/${state.totalLessonsCount} lectures completed',
                      style: const TextStyle(
                        color: AppColors.gold,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.auto_stories, color: Colors.white24, size: 60),
            ],
          ),
        ),
        const SizedBox(height: 16),
        QuickButtonsRow(
          isTeacher ? _teacherQuickButtons() : _studentQuickButtons(),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _searchController,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Search courses or teachers...',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _searchController.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    icon: const Icon(Icons.clear),
                    onPressed: () => setState(() => _searchController.clear()),
                  ),
          ),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final cat in categories)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(cat),
                    selected: _selectedCategory == cat,
                    onSelected: (_) => setState(() => _selectedCategory = cat),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(
          isTeacher ? 'Managed Courses' : 'Enrolled Courses',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        if (filteredCourses.isEmpty)
          EmptyStateView(
            icon: Icons.search_off,
            title: 'No Matching Courses',
            subtitle: 'Try clearing your search filter or adding a new course.',
            actionLabel: 'Reset Filter',
            onAction: () {
              setState(() {
                _searchController.clear();
                _selectedCategory = 'All';
              });
            },
          )
        else
          for (final course in filteredCourses)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: TapEffect(
                changeColor: true,
                radius: 18,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BookReaderScreen(
                      appState: state,
                      course: course,
                    ),
                  ),
                ),
                child: Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        BookCover(course, size: 54),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      course.title,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                  Chip(
                                    label: Text(
                                      course.category,
                                      style: const TextStyle(fontSize: 11),
                                    ),
                                    visualDensity: VisualDensity.compact,
                                  ),
                                ],
                              ),
                              Text(
                                isTeacher
                                    ? '${course.students} students • ${course.lessons.length} lessons'
                                    : '${course.teacher} • ${course.lessons.length} lessons',
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 13,
                                ),
                              ),
                              if (!isTeacher) ...[
                                const SizedBox(height: 8),
                                ProgressBar(
                                  course.progress,
                                  AppColors.primaryGreen,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${Formatters.formatPercentage(course.progress)} complete',
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ],
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 8,
                                children: [
                                  TextButton.icon(
                                    style: TextButton.styleFrom(
                                      padding: EdgeInsets.zero,
                                      minimumSize: const Size(0, 30),
                                    ),
                                    onPressed: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => CourseDetailScreen(
                                          appState: state,
                                          course: course,
                                        ),
                                      ),
                                    ),
                                    icon: const Icon(Icons.list_alt, size: 16),
                                    label: const Text('Lectures'),
                                  ),
                                  if (isTeacher)
                                    TextButton.icon(
                                      style: TextButton.styleFrom(
                                        padding: EdgeInsets.zero,
                                        minimumSize: const Size(0, 30),
                                        foregroundColor: AppColors.errorRed,
                                      ),
                                      onPressed: () =>
                                          _confirmDeleteCourse(course),
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        size: 16,
                                      ),
                                      label: const Text('Delete'),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                  ),
                ),
              ),
            ),
      ],
    );
  }
}

/// Dialog allowing teachers to create and persist a new course.
void showAddCourseDialog(BuildContext context, AppState appState) {
  showDialog<void>(
    context: context,
    builder: (_) => _AddCourseDialog(appState: appState),
  );
}

class _AddCourseDialog extends StatefulWidget {
  final AppState appState;
  const _AddCourseDialog({required this.appState});

  @override
  State<_AddCourseDialog> createState() => _AddCourseDialogState();
}

class _AddCourseDialogState extends State<_AddCourseDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _studentsCtrl = TextEditingController(text: '15');
  final _overviewCtrl = TextEditingController();
  var _category = 'Tajweed';
  var _colorPreset = 0;

  static const _presets = [
    (AppColors.primaryGreen, AppColors.lightGreen, Icons.auto_stories),
    (Color(0xFF1E3A8A), Color(0xFF3B82F6), Icons.record_voice_over),
    (Color(0xFF7C2D12), Color(0xFFEA580C), Icons.bookmark),
    (Color(0xFF4A148C), Color(0xFF8E24AA), Icons.mosque),
  ];

  @override
  void dispose() {
    _titleCtrl.dispose();
    _studentsCtrl.dispose();
    _overviewCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Create New Course'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _titleCtrl,
                validator: (v) => Validators.validateRequired(
                  v,
                  'Course title',
                  minLength: 3,
                ),
                decoration: const InputDecoration(labelText: 'Course Title'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: const [
                  DropdownMenuItem(value: 'Foundation', child: Text('Foundation')),
                  DropdownMenuItem(value: 'Tajweed', child: Text('Tajweed')),
                  DropdownMenuItem(value: 'Hifz', child: Text('Hifz')),
                  DropdownMenuItem(value: 'Tafseer', child: Text('Tafseer')),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _category = v);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _studentsCtrl,
                keyboardType: TextInputType.number,
                validator: (v) => Validators.validatePositiveInt(
                  v,
                  'Students count',
                  min: 1,
                  max: 500,
                ),
                decoration:
                    const InputDecoration(labelText: 'Enrolled Students'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _overviewCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Book Intro Summary (optional)',
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  for (int i = 0; i < _presets.length; i++)
                    ChoiceChip(
                      label: Icon(_presets[i].$3, size: 18),
                      selected: _colorPreset == i,
                      selectedColor: _presets[i].$1.withAlpha(60),
                      onSelected: (_) => setState(() => _colorPreset = i),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () async {
            if (!(_formKey.currentState?.validate() ?? false)) return;
            final preset = _presets[_colorPreset];
            await widget.appState.addCourse(
              title: _titleCtrl.text,
              category: _category,
              studentsCount: int.parse(_studentsCtrl.text.trim()),
              color1: preset.$1,
              color2: preset.$2,
              icon: preset.$3,
              introExplanation: _overviewCtrl.text,
            );
            if (!context.mounted) return;
            Navigator.pop(context);
          },
          child: const Text('Create'),
        ),
      ],
    );
  }
}
