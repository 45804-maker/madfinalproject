import 'package:flutter/material.dart';
import '../../models/assignment.dart';
import '../../services/app_state.dart';
import '../../theme/app_theme.dart';
import '../../utils/ui_helpers.dart';
import '../../utils/validators.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/tap_effect.dart';

/// Displays student submissions for an [Assignment] and allows teachers to grade them.
class SubmissionsScreen extends StatelessWidget {
  final AppState appState;
  final Assignment assignment;

  const SubmissionsScreen({
    super.key,
    required this.appState,
    required this.assignment,
  });

  void _showGradeDialog(BuildContext context, Submission submission) {
    showDialog<void>(
      context: context,
      builder: (_) => _GradeSubmissionDialog(
        appState: appState,
        assignment: assignment,
        submission: submission,
        onSaved: () {
          if (context.mounted) {
            showAppMessage(context, 'Saved grade for ${submission.student}.');
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppBar(context, assignment.title),
      body: ListenableBuilder(
        listenable: appState,
        builder: (context, _) {
          if (assignment.submissions.isEmpty) {
            return const EmptyStateView(
              icon: Icons.inbox_outlined,
              title: 'No Submissions Yet',
              subtitle:
                  'When students submit this assignment, you can review and grade them here.',
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final submission in assignment.submissions)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: TapEffect(
                    changeColor: true,
                    onTap: () => _showGradeDialog(context, submission),
                    child: Card(
                      margin: EdgeInsets.zero,
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppColors.primaryGreen.withAlpha(25),
                          child: Text(
                            submission.student.isEmpty
                                ? '?'
                                : submission.student[0].toUpperCase(),
                            style: const TextStyle(color: AppColors.primaryGreen),
                          ),
                        ),
                        title: Text(
                          submission.student,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          submission.isGraded
                              ? '${submission.marks}/${assignment.maxMarks} • ${submission.feedback ?? ""}'
                              : '${submission.note}${submission.attachmentName.isNotEmpty ? "\nAttachment: ${submission.attachmentName}" : ""}',
                        ),
                        isThreeLine: submission.attachmentName.isNotEmpty &&
                            !submission.isGraded,
                        trailing: submission.isGraded
                            ? const Icon(
                                Icons.check_circle,
                                color: AppColors.primaryGreen,
                              )
                            : const Chip(
                                label: Text('Grade'),
                                backgroundColor: Color(0xFFFFF3D6),
                                side: BorderSide.none,
                              ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _GradeSubmissionDialog extends StatefulWidget {
  final AppState appState;
  final Assignment assignment;
  final Submission submission;
  final VoidCallback onSaved;

  const _GradeSubmissionDialog({
    required this.appState,
    required this.assignment,
    required this.submission,
    required this.onSaved,
  });

  @override
  State<_GradeSubmissionDialog> createState() => _GradeSubmissionDialogState();
}

class _GradeSubmissionDialogState extends State<_GradeSubmissionDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _marksCtrl;
  late final TextEditingController _feedbackCtrl;

  @override
  void initState() {
    super.initState();
    _marksCtrl = TextEditingController(
      text: widget.submission.marks?.toString() ?? '',
    );
    _feedbackCtrl =
        TextEditingController(text: widget.submission.feedback ?? '');
  }

  @override
  void dispose() {
    _marksCtrl.dispose();
    _feedbackCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Grade ${widget.submission.student}'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _marksCtrl,
              keyboardType: TextInputType.number,
              validator: (v) => Validators.validateMarks(
                v,
                maxMarks: widget.assignment.maxMarks,
              ),
              decoration: InputDecoration(
                labelText: 'Marks (0 - ${widget.assignment.maxMarks})',
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _feedbackCtrl,
              maxLines: 3,
              validator: (v) =>
                  Validators.validateRequired(v, 'Feedback', minLength: 2),
              decoration: const InputDecoration(labelText: 'Teacher Feedback'),
            ),
          ],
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
            final marks = int.parse(_marksCtrl.text.trim());
            await widget.appState.gradeSubmission(
              widget.assignment,
              widget.submission,
              marks: marks,
              feedback: _feedbackCtrl.text,
            );
            if (!context.mounted) return;
            Navigator.pop(context);
            widget.onSaved();
          },
          child: const Text('Save Grade'),
        ),
      ],
    );
  }
}
