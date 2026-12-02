import 'package:flutter/material.dart';
import '../../models/assignment.dart';
import '../../services/app_state.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../utils/ui_helpers.dart';
import '../../utils/validators.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/quick_buttons_row.dart';
import '../../widgets/tap_effect.dart';
import 'submissions_screen.dart';

/// Teacher assignment management screen with create, edit, delete, and grading access.
class TeacherTasksPage extends StatelessWidget {
  final AppState appState;

  const TeacherTasksPage({super.key, required this.appState});

  List<QuickButton> _quickButtons() {
    return [
      QuickButton('To Grade', 'Pending Grading', Icons.pending_actions, () {
        return [
          for (final a in appState.assignments)
            for (final s in a.submissions)
              if (!s.isGraded) InfoItem(s.student, a.title, Icons.pending_actions),
        ];
      }),
      QuickButton('Graded', 'Graded Work', Icons.grade, () {
        return [
          for (final a in appState.assignments)
            for (final s in a.submissions)
              if (s.isGraded)
                InfoItem(
                  s.student,
                  '${a.title} • ${s.marks}/${a.maxMarks}',
                  Icons.grade,
                ),
        ];
      }),
      QuickButton('Deadlines', 'Active Deadlines', Icons.event, () {
        return [
          for (final a in appState.assignments)
            InfoItem(a.title, '${a.course} • Due ${a.dueDate}', Icons.event),
        ];
      }),
    ];
  }

  Future<void> _deleteAssignment(
    BuildContext context,
    Assignment assignment,
  ) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Delete Assignment',
      message:
          'Delete "${assignment.title}" and its ${assignment.submissions.length} submissions?',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!ok || !context.mounted) return;
    await appState.deleteAssignment(assignment);
    if (!context.mounted) return;
    showAppMessage(context, 'Assignment deleted.');
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
      children: [
        QuickButtonsRow(_quickButtons()),
        const SizedBox(height: 14),
        if (appState.assignments.isEmpty)
          EmptyStateView(
            icon: Icons.assignment_outlined,
            title: 'No Assignments Created',
            subtitle: 'Tap "New Task" to publish an assignment for students.',
            actionLabel: 'Create Assignment',
            onAction: () => showAssignmentFormDialog(context, appState),
          )
        else
          for (final assignment in appState.assignments)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: TapEffect(
                changeColor: true,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SubmissionsScreen(
                      appState: appState,
                      assignment: assignment,
                    ),
                  ),
                ),
                child: Card(
                  margin: EdgeInsets.zero,
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(14),
                    leading: const Icon(
                      Icons.assignment,
                      color: AppColors.primaryGreen,
                      size: 32,
                    ),
                    title: Text(
                      assignment.title,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      '${assignment.course} • Due ${assignment.dueDate}\n${assignment.submissions.length} submissions (${assignment.pendingGradingCount} pending)',
                    ),
                    isThreeLine: true,
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'open') {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => SubmissionsScreen(
                                appState: appState,
                                assignment: assignment,
                              ),
                            ),
                          );
                        } else if (value == 'edit') {
                          showAssignmentFormDialog(
                            context,
                            appState,
                            existing: assignment,
                          );
                        } else if (value == 'delete') {
                          _deleteAssignment(context, assignment);
                        }
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(
                          value: 'open',
                          child: Text('View Submissions'),
                        ),
                        PopupMenuItem(value: 'edit', child: Text('Edit')),
                        PopupMenuItem(value: 'delete', child: Text('Delete')),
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

/// Dialog for creating or updating an [Assignment] with date picker and validation.
void showAssignmentFormDialog(
  BuildContext context,
  AppState appState, {
  Assignment? existing,
}) {
  if (appState.courses.isEmpty) {
    showAppMessage(
      context,
      'Create at least one course before adding an assignment.',
      isError: true,
    );
    return;
  }

  showDialog<void>(
    context: context,
    builder: (_) => _AssignmentFormDialog(
      appState: appState,
      existing: existing,
    ),
  );
}

class _AssignmentFormDialog extends StatefulWidget {
  final AppState appState;
  final Assignment? existing;

  const _AssignmentFormDialog({required this.appState, this.existing});

  @override
  State<_AssignmentFormDialog> createState() => _AssignmentFormDialogState();
}

class _AssignmentFormDialogState extends State<_AssignmentFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;
  late String _selectedCourse;
  late DateTime _dueDate;
  late String _dueDateLabel;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _titleCtrl = TextEditingController(text: existing?.title ?? '');
    _descCtrl = TextEditingController(text: existing?.description ?? '');
    _selectedCourse = existing != null &&
            widget.appState.courses.any((c) => c.title == existing.course)
        ? existing.course
        : widget.appState.courses.first.title;
    _dueDate = DateTime.now().add(const Duration(days: 7));
    _dueDateLabel = existing?.dueDate ?? Formatters.formatDate(_dueDate);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final existing = widget.existing;
    return AlertDialog(
      title: Text(existing == null ? 'New Assignment' : 'Edit Assignment'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _titleCtrl,
                validator: (v) =>
                    Validators.validateRequired(v, 'Title', minLength: 3),
                decoration: const InputDecoration(labelText: 'Title'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _selectedCourse,
                decoration: const InputDecoration(labelText: 'Course'),
                items: [
                  for (final c in widget.appState.courses)
                    DropdownMenuItem(value: c.title, child: Text(c.title)),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _selectedCourse = v);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Instructions (optional)',
                ),
              ),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.event),
                title: Text('Due: $_dueDateLabel'),
                trailing: const Text('Change'),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _dueDate,
                    firstDate: DateTime.now(),
                    lastDate: DateTime(2032),
                  );
                  if (picked != null && mounted) {
                    setState(() {
                      _dueDate = picked;
                      _dueDateLabel = Formatters.formatDate(picked);
                    });
                  }
                },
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
            if (existing == null) {
              await widget.appState.addAssignment(
                title: _titleCtrl.text,
                course: _selectedCourse,
                description: _descCtrl.text,
                dueDate: _dueDateLabel,
              );
            } else {
              await widget.appState.updateAssignment(
                existing,
                title: _titleCtrl.text,
                course: _selectedCourse,
                description: _descCtrl.text,
                dueDate: _dueDateLabel,
              );
            }
            if (!context.mounted) return;
            Navigator.pop(context);
          },
          child: Text(existing == null ? 'Create' : 'Save'),
        ),
      ],
    );
  }
}
