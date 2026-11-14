import 'package:flutter/material.dart';
import '../../models/course.dart';
import '../../services/app_state.dart';
import '../../theme/app_theme.dart';
import '../../utils/ui_helpers.dart';
import '../../utils/validators.dart';
import '../../widgets/book_cover.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/progress_bar.dart';
import '../../widgets/tap_effect.dart';
import 'lesson_screen.dart';

/// Displays course lectures (with Teacher CRUD) and enrolled students tab.
class CourseDetailScreen extends StatelessWidget {
  final AppState appState;
  final Course course;

  const CourseDetailScreen({
    super.key,
    required this.appState,
    required this.course,
  });

  @override
  Widget build(BuildContext context) {
    final isTeacher = appState.isTeacher;

    return DefaultTabController(
      length: isTeacher ? 2 : 1,
      child: Scaffold(
        appBar: buildAppBar(
          context,
          course.title,
          color: course.color1,
          bottom: isTeacher
              ? const TabBar(
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.white70,
                  indicatorColor: AppColors.gold,
                  tabs: [
                    Tab(text: 'Lectures'),
                    Tab(text: 'Students'),
                  ],
                )
              : null,
        ),
        floatingActionButton: isTeacher
            ? FloatingActionButton.extended(
                onPressed: () => _showLessonDialog(context, appState, course),
                icon: const Icon(Icons.add),
                label: const Text('Add Lecture'),
              )
            : null,
        body: ListenableBuilder(
          listenable: appState,
          builder: (context, _) {
            return TabBarView(
              children: [
                _LessonsTab(appState: appState, course: course),
                if (isTeacher)
                  ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      if (appState.pupils.isEmpty)
                        const EmptyStateView(
                          icon: Icons.groups_outlined,
                          title: 'No Students Enrolled',
                          subtitle: 'Students added to the roster will show here.',
                        )
                      else
                        for (final pupil in appState.pupils)
                          Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor:
                                    AppColors.primaryGreen.withAlpha(30),
                                child: Text(
                                  pupil.name.isEmpty ? '?' : pupil.name[0],
                                  style: const TextStyle(
                                    color: AppColors.primaryGreen,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              title: Text(pupil.name),
                              subtitle: Text(
                                'Attendance ${pupil.attendancePercent}% • Progress ${(pupil.progress * 100).round()}%',
                              ),
                            ),
                          ),
                    ],
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _LessonsTab extends StatelessWidget {
  final AppState appState;
  final Course course;

  const _LessonsTab({required this.appState, required this.course});

  Future<void> _deleteLesson(BuildContext context, Lesson lesson) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Delete Lecture',
      message: 'Remove "${lesson.title}" from ${course.title}?',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!ok || !context.mounted) return;
    await appState.deleteLesson(course, lesson);
    if (!context.mounted) return;
    showAppMessage(context, 'Lecture deleted.');
  }

  @override
  Widget build(BuildContext context) {
    final isTeacher = appState.isTeacher;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
      children: [
        Center(child: popIn(BookCover(course, size: 112))),
        const SizedBox(height: 16),
        if (!isTeacher) ...[
          ProgressBar(course.progress, AppColors.primaryGreen, height: 10),
          const SizedBox(height: 6),
          Text(
            '${course.completedLessonsCount} of ${course.lessons.length} lectures completed',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 14),
        ],
        if (course.lessons.isEmpty)
          EmptyStateView(
            icon: Icons.video_library_outlined,
            title: 'No Lectures Added Yet',
            subtitle: isTeacher
                ? 'Tap "Add Lecture" to publish your first lesson.'
                : 'Your teacher has not added lectures to this course yet.',
          )
        else
          for (final lesson in course.lessons)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: TapEffect(
                changeColor: true,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => LessonScreen(
                      appState: appState,
                      course: course,
                      lesson: lesson,
                    ),
                  ),
                ),
                child: Card(
                  margin: EdgeInsets.zero,
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    leading: CircleAvatar(
                      backgroundColor: course.color1.withAlpha(25),
                      child: Icon(lesson.type.icon, color: course.color1),
                    ),
                    title: Text(
                      lesson.title,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      '${lesson.type.label} • ${lesson.durationMinutes} min',
                    ),
                    trailing: isTeacher
                        ? PopupMenuButton<String>(
                            onSelected: (action) {
                              if (action == 'edit') {
                                _showLessonDialog(
                                  context,
                                  appState,
                                  course,
                                  existing: lesson,
                                );
                              } else if (action == 'delete') {
                                _deleteLesson(context, lesson);
                              }
                            },
                            itemBuilder: (_) => const [
                              PopupMenuItem(value: 'edit', child: Text('Edit')),
                              PopupMenuItem(
                                value: 'delete',
                                child: Text('Delete'),
                              ),
                            ],
                          )
                        : Icon(
                            lesson.done
                                ? Icons.check_circle
                                : Icons.chevron_right,
                            color: lesson.done
                                ? AppColors.primaryGreen
                                : Colors.grey,
                          ),
                  ),
                ),
              ),
            ),
      ],
    );
  }
}

void _showLessonDialog(
  BuildContext context,
  AppState appState,
  Course course, {
  Lesson? existing,
}) {
  showDialog<void>(
    context: context,
    builder: (_) => _LessonFormDialog(
      appState: appState,
      course: course,
      existing: existing,
    ),
  );
}

class _LessonFormDialog extends StatefulWidget {
  final AppState appState;
  final Course course;
  final Lesson? existing;

  const _LessonFormDialog({
    required this.appState,
    required this.course,
    this.existing,
  });

  @override
  State<_LessonFormDialog> createState() => _LessonFormDialogState();
}

class _LessonFormDialogState extends State<_LessonFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _notesCtrl;
  late final TextEditingController _durationCtrl;
  late LessonType _selectedType;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.existing?.title ?? '');
    _notesCtrl = TextEditingController(text: widget.existing?.notes ?? '');
    _durationCtrl = TextEditingController(
      text: (widget.existing?.durationMinutes ?? 15).toString(),
    );
    _selectedType = widget.existing?.type ?? LessonType.lecture;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _notesCtrl.dispose();
    _durationCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final existing = widget.existing;
    return AlertDialog(
      title: Text(existing == null ? 'Add Lecture' : 'Edit Lecture'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _titleCtrl,
                textCapitalization: TextCapitalization.sentences,
                validator: (v) =>
                    Validators.validateRequired(v, 'Lecture title', minLength: 3),
                decoration: const InputDecoration(labelText: 'Lecture Title'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<LessonType>(
                initialValue: _selectedType,
                decoration: const InputDecoration(labelText: 'Content Type'),
                items: [
                  for (final t in LessonType.values)
                    DropdownMenuItem(value: t, child: Text(t.label)),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _selectedType = v);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _durationCtrl,
                keyboardType: TextInputType.number,
                validator: (v) => Validators.validatePositiveInt(
                  v,
                  'Duration (min)',
                  min: 1,
                  max: 240,
                ),
                decoration:
                    const InputDecoration(labelText: 'Duration (minutes)'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notesCtrl,
                maxLines: 3,
                decoration:
                    const InputDecoration(labelText: 'Lesson Notes (optional)'),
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
            final duration = int.parse(_durationCtrl.text.trim());
            final notes = _notesCtrl.text.trim().isEmpty
                ? 'Lesson notes will appear here.'
                : _notesCtrl.text.trim();

            if (existing == null) {
              await widget.appState.addLesson(
                widget.course,
                Lesson(
                  id: 'les_${DateTime.now().microsecondsSinceEpoch}',
                  title: _titleCtrl.text.trim(),
                  type: _selectedType,
                  notes: notes,
                  durationMinutes: duration,
                ),
              );
            } else {
              await widget.appState.updateLesson(
                existing,
                title: _titleCtrl.text,
                type: _selectedType,
                notes: notes,
                durationMinutes: duration,
              );
            }
            if (!context.mounted) return;
            Navigator.pop(context);
          },
          child: Text(existing == null ? 'Add' : 'Save'),
        ),
      ],
    );
  }
}
