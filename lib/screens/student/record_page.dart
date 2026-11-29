import 'package:flutter/material.dart';
import '../../models/assignment.dart';
import '../../models/study_note.dart';
import '../../services/app_state.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../utils/ui_helpers.dart';
import '../../utils/validators.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/quick_buttons_row.dart';
import '../../widgets/stat_card.dart';

/// Student progress analytics, grades breakdown, and personal Study Notes CRUD manager.
class RecordPage extends StatelessWidget {
  final AppState appState;

  const RecordPage({super.key, required this.appState});

  List<QuickButton> _quickButtons() {
    return [
      QuickButton('Attendance', 'My Attendance', Icons.event_available, () {
        return [
          for (int week = 1; week <= 6; week++)
            InfoItem(
              'Week $week',
              week == 4 ? 'Absent (Excused)' : 'Present',
              week == 4 ? Icons.cancel : Icons.check_circle,
            ),
        ];
      }),
      QuickButton('Certificates', 'Certificates', Icons.workspace_premium, () {
        return [
          const InfoItem(
            'Arabic Alphabet Mastery',
            'Completed • 91/100',
            Icons.verified,
          ),
          for (final c in appState.courses)
            InfoItem(
              c.title,
              c.progress >= 1
                  ? 'Completed'
                  : '${Formatters.formatPercentage(c.progress)} done',
              c.progress >= 1 ? Icons.verified : Icons.hourglass_bottom,
            ),
        ];
      }),
      QuickButton('Teacher Notes', 'Teacher Feedback', Icons.rate_review, () {
        return [
          const InfoItem('Teacher Asim', 'Excellent makharij.', Icons.comment),
          for (final a in appState.assignments)
            if (appState.mySubmission(a)?.feedback != null)
              InfoItem(
                a.title,
                appState.mySubmission(a)!.feedback!,
                Icons.rate_review,
              ),
        ];
      }),
    ];
  }

  void _showNoteDialog(BuildContext context, {StudyNote? existing}) {
    showDialog<void>(
      context: context,
      builder: (_) => _StudyNoteDialog(appState: appState, existing: existing),
    );
  }

  Future<void> _deleteNote(BuildContext context, StudyNote note) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Delete Study Note',
      message: 'Delete "${note.title}"?',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!ok || !context.mounted) return;
    await appState.deleteStudyNote(note);
    if (!context.mounted) return;
    showAppMessage(context, 'Study note deleted.');
  }

  @override
  Widget build(BuildContext context) {
    final graded = <(Assignment, Submission)>[];
    for (final assignment in appState.assignments) {
      final mine = appState.mySubmission(assignment);
      if (mine?.isGraded ?? false) {
        graded.add((assignment, mine!));
      }
    }
    final notes = appState.myStudyNotes;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        QuickButtonsRow(_quickButtons()),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: StatCard(
                value: '92%',
                label: 'Attendance',
                icon: Icons.event_available,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: StatCard(
                value: '${appState.averageStudentMarks}',
                label: 'Avg Marks',
                icon: Icons.grade,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: StatCard(
                value: '${appState.completedLessonsCount}',
                label: 'Lectures Done',
                icon: Icons.check_circle,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'My Study Notes & Bookmarks',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            TextButton.icon(
              onPressed: () => _showNoteDialog(context),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add Note'),
            ),
          ],
        ),
        if (notes.isEmpty)
          EmptyStateView(
            icon: Icons.bookmark_border,
            title: 'No Study Notes Yet',
            subtitle:
                'Tap "Add Note" or bookmark any Ayah in the Quran tab to save study reflections.',
            actionLabel: 'Create First Note',
            onAction: () => _showNoteDialog(context),
          )
        else
          for (final note in notes)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: IconButton(
                  tooltip: note.isPinned ? 'Unpin note' : 'Pin note',
                  icon: Icon(
                    note.isPinned ? Icons.push_pin : Icons.push_pin_outlined,
                    color: note.isPinned ? AppColors.gold : Colors.grey,
                  ),
                  onPressed: () => appState.togglePinNote(note),
                ),
                title: Text(
                  note.title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  '${note.reference.isNotEmpty ? "${note.reference} • " : ""}${note.content}',
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'edit') {
                      _showNoteDialog(context, existing: note);
                    } else if (value == 'delete') {
                      _deleteNote(context, note);
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'edit', child: Text('Edit')),
                    PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
              ),
            ),
        const SizedBox(height: 14),
        const Text(
          'Marks & Teacher Feedback',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 8),
        if (graded.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(18),
              child: Center(child: Text('No graded assignments yet')),
            ),
          )
        else
          for (final item in graded)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: const Icon(Icons.star, color: AppColors.gold),
                title: Text(item.$1.title),
                subtitle: Text(
                  '${item.$2.marks}/${item.$1.maxMarks} • ${item.$2.feedback ?? ""}',
                ),
              ),
            ),
      ],
    );
  }
}

class _StudyNoteDialog extends StatefulWidget {
  final AppState appState;
  final StudyNote? existing;

  const _StudyNoteDialog({required this.appState, this.existing});

  @override
  State<_StudyNoteDialog> createState() => _StudyNoteDialogState();
}

class _StudyNoteDialogState extends State<_StudyNoteDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _refCtrl;
  late final TextEditingController _contentCtrl;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.existing?.title ?? '');
    _refCtrl = TextEditingController(text: widget.existing?.reference ?? '');
    _contentCtrl = TextEditingController(text: widget.existing?.content ?? '');
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _refCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final existing = widget.existing;
    return AlertDialog(
      title: Text(existing == null ? 'Add Study Note' : 'Edit Study Note'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _titleCtrl,
                validator: (v) =>
                    Validators.validateRequired(v, 'Title', minLength: 2),
                decoration: const InputDecoration(labelText: 'Note Title'),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _refCtrl,
                decoration: const InputDecoration(
                  labelText: 'Surah / Lesson Reference (optional)',
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _contentCtrl,
                maxLines: 3,
                validator: (v) =>
                    Validators.validateRequired(v, 'Note content', minLength: 3),
                decoration: const InputDecoration(labelText: 'Study Details'),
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
              await widget.appState.addStudyNote(
                title: _titleCtrl.text,
                reference: _refCtrl.text,
                content: _contentCtrl.text,
              );
            } else {
              await widget.appState.updateStudyNote(
                existing,
                title: _titleCtrl.text,
                reference: _refCtrl.text,
                content: _contentCtrl.text,
              );
            }
            if (!context.mounted) return;
            Navigator.pop(context);
          },
          child: Text(existing == null ? 'Save' : 'Update'),
        ),
      ],
    );
  }
}
