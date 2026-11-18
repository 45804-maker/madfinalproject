import 'package:flutter/material.dart';
import '../../models/course.dart';
import '../../services/app_state.dart';
import '../../utils/ui_helpers.dart';
import '../../widgets/auth_cross_fade.dart';
import '../../widgets/book_cover.dart';
import '../../widgets/tap_effect.dart';

/// Displays individual lesson study material and completion controls.
class LessonScreen extends StatelessWidget {
  final AppState appState;
  final Course course;
  final Lesson lesson;

  const LessonScreen({
    super.key,
    required this.appState,
    required this.course,
    required this.lesson,
  });

  Future<void> _quickAddNote(BuildContext context) async {
    final text = await showDialog<String>(
      context: context,
      builder: (_) => const _QuickNoteDialog(),
    );
    if (text == null || text.isEmpty) return;

    await appState.addStudyNote(
      title: lesson.title,
      reference: course.title,
      content: text,
    );
    if (!context.mounted) return;
    showAppMessage(context, 'Saved to your Study Notes in Record tab.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppBar(
        context,
        lesson.title,
        color: course.color1,
        actions: [
          IconButton(
            tooltip: 'Bookmark study note',
            icon: const Icon(Icons.bookmark_add_outlined),
            onPressed: () => _quickAddNote(context),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: appState,
        builder: (context, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: popIn(BookCover(course, size: 156))),
                const SizedBox(height: 22),
                Text(
                  lesson.title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  children: [
                    Chip(
                      label: Text(course.title),
                      visualDensity: VisualDensity.compact,
                    ),
                    Chip(
                      avatar: Icon(lesson.type.icon, size: 16),
                      label: Text(lesson.type.label),
                      visualDensity: VisualDensity.compact,
                    ),
                    Chip(
                      avatar: const Icon(Icons.schedule, size: 16),
                      label: Text('${lesson.durationMinutes} min'),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      lesson.notes,
                      style: const TextStyle(fontSize: 16, height: 1.6),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                if (!appState.isTeacher)
                  DoneCrossFade(
                    isDone: lesson.done,
                    onToggle: () async {
                      await appState.toggleLessonDone(lesson);
                      if (!context.mounted) return;
                      showAppMessage(
                        context,
                        lesson.done
                            ? 'Lecture marked as completed!'
                            : 'Lecture marked as incomplete.',
                      );
                    },
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _QuickNoteDialog extends StatefulWidget {
  const _QuickNoteDialog();

  @override
  State<_QuickNoteDialog> createState() => _QuickNoteDialogState();
}

class _QuickNoteDialogState extends State<_QuickNoteDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Save Study Note'),
      content: TextField(
        controller: _controller,
        maxLines: 3,
        decoration: const InputDecoration(
          labelText: 'Key takeaway or Tajweed rule',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final text = _controller.text.trim();
            if (text.isEmpty) return;
            Navigator.pop(context, text);
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
