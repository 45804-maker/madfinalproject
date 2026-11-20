import 'package:flutter/material.dart';
import '../../models/assignment.dart';
import '../../services/app_state.dart';
import '../../theme/app_theme.dart';
import '../../utils/ui_helpers.dart';
import '../../utils/validators.dart';
import '../../widgets/animated_button.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/quick_buttons_row.dart';
import '../../widgets/tap_effect.dart';

/// Student assignments view with status filtering, submission sheet, and feedback view.
class StudentTasksPage extends StatefulWidget {
  final AppState appState;

  const StudentTasksPage({super.key, required this.appState});

  @override
  State<StudentTasksPage> createState() => _StudentTasksPageState();
}

class _StudentTasksPageState extends State<StudentTasksPage> {
  String _statusFilter = 'All';

  List<QuickButton> _quickButtons() {
    final state = widget.appState;
    List<InfoItem> collect(
      bool Function(Submission?) predicate,
      String Function(Assignment, Submission?) subtitle,
      IconData icon,
    ) {
      return [
        for (final a in state.assignments)
          if (predicate(state.mySubmission(a)))
            InfoItem(a.title, subtitle(a, state.mySubmission(a)), icon),
      ];
    }

    return [
      QuickButton(
        'Pending',
        'Pending Tasks',
        Icons.pending_actions,
        () => collect(
          (s) => s == null,
          (a, _) => '${a.course} • Due ${a.dueDate}',
          Icons.pending_actions,
        ),
      ),
      QuickButton(
        'Submitted',
        'Submitted Tasks',
        Icons.upload_file,
        () => collect(
          (s) => s != null && !s.isGraded,
          (a, _) => '${a.course} • Waiting for teacher to grade',
          Icons.upload_file,
        ),
      ),
      QuickButton(
        'Graded',
        'Graded Tasks',
        Icons.grade,
        () => collect(
          (s) => s?.isGraded ?? false,
          (a, s) => '${s!.marks}/${a.maxMarks} • ${s.feedback ?? ""}',
          Icons.grade,
        ),
      ),
    ];
  }

  void _showSubmitSheet(Assignment assignment, Submission? existing) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _SubmitAssignmentSheet(
        appState: widget.appState,
        assignment: assignment,
        existing: existing,
        onSubmitted: () {
          if (mounted) {
            showAppMessage(context, 'Assignment submitted!');
          }
        },
      ),
    );
  }

  void _showFeedbackDialog(Assignment assignment, Submission submission) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(assignment.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Your note: ${submission.note}'),
            if (submission.attachmentName.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text('Attachment: ${submission.attachmentName}'),
            ],
            const Divider(height: 20),
            Text(
              submission.isGraded
                  ? 'Marks: ${submission.marks}/${assignment.maxMarks}\nFeedback: ${submission.feedback ?? "No remarks"}'
                  : 'Status: Submitted and awaiting teacher grading.',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
        actions: [
          if (!submission.isGraded)
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                _showSubmitSheet(assignment, submission);
              },
              child: const Text('Edit Submission'),
            ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.appState;
    final filtered = state.assignments.where((a) {
      final mine = state.mySubmission(a);
      if (_statusFilter == 'Pending') return mine == null;
      if (_statusFilter == 'Submitted') return mine != null && !mine.isGraded;
      if (_statusFilter == 'Graded') return mine?.isGraded ?? false;
      return true;
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        QuickButtonsRow(_quickButtons()),
        const SizedBox(height: 14),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final f in const ['All', 'Pending', 'Submitted', 'Graded'])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(f),
                    selected: _statusFilter == f,
                    onSelected: (_) => setState(() => _statusFilter = f),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (filtered.isEmpty)
          EmptyStateView(
            icon: Icons.assignment_turned_in_outlined,
            title: 'No $_statusFilter Assignments',
            subtitle: 'Check another filter or check back when your teacher posts tasks.',
            actionLabel: _statusFilter == 'All' ? null : 'Show All Tasks',
            onAction: _statusFilter == 'All'
                ? null
                : () => setState(() => _statusFilter = 'All'),
          )
        else
          for (final assignment in filtered)
            _buildTaskCard(assignment, state.mySubmission(assignment)),
      ],
    );
  }

  Widget _buildTaskCard(Assignment assignment, Submission? mine) {
    final String label;
    final Color color;
    if (mine?.isGraded ?? false) {
      label = 'Graded ${mine!.marks}/${assignment.maxMarks}';
      color = AppColors.primaryGreen;
    } else if (mine != null) {
      label = 'Submitted';
      color = AppColors.infoBlue;
    } else {
      label = 'Pending';
      color = AppColors.warningAmber;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TapEffect(
        changeColor: true,
        onTap: () {
          if (mine == null) {
            _showSubmitSheet(assignment, null);
          } else {
            _showFeedbackDialog(assignment, mine);
          }
        },
        child: Card(
          margin: EdgeInsets.zero,
          child: ListTile(
            contentPadding: const EdgeInsets.all(14),
            leading: Icon(Icons.assignment, color: color, size: 32),
            title: Text(
              assignment.title,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text('${assignment.course}\nDue ${assignment.dueDate}'),
            isThreeLine: true,
          trailing: Chip(
              label: Text(
                label,
                style: TextStyle(color: color, fontSize: 12),
              ),
              backgroundColor: color.withAlpha(25),
              side: BorderSide.none,
            ),
          ),
        ),
      ),
    );
  }
}

class _SubmitAssignmentSheet extends StatefulWidget {
  final AppState appState;
  final Assignment assignment;
  final Submission? existing;
  final VoidCallback onSubmitted;

  const _SubmitAssignmentSheet({
    required this.appState,
    required this.assignment,
    required this.existing,
    required this.onSubmitted,
  });

  @override
  State<_SubmitAssignmentSheet> createState() => _SubmitAssignmentSheetState();
}

class _SubmitAssignmentSheetState extends State<_SubmitAssignmentSheet> {
  static const _sampleRecordings = [
    'recitation_take1.m4a',
    'tajweed_practice_notes.pdf',
    'surah_memorization_audio.m4a',
  ];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _noteCtrl;
  late String _attachmentName;

  @override
  void initState() {
    super.initState();
    _noteCtrl = TextEditingController(text: widget.existing?.note ?? '');
    _attachmentName = widget.existing?.attachmentName ?? '';
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final assignment = widget.assignment;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              assignment.title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            if (assignment.description.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                assignment.description,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
              ),
            ],
            const SizedBox(height: 14),
            TextFormField(
              controller: _noteCtrl,
              maxLines: 3,
              validator: (v) => Validators.validateRequired(
                v,
                'Submission notes',
                minLength: 5,
              ),
              decoration: const InputDecoration(
                labelText: 'Recitation / Study Notes for Teacher',
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _attachmentName.isEmpty ? null : _attachmentName,
              decoration: const InputDecoration(
                labelText: 'Attach Recitation File (optional)',
                prefixIcon: Icon(Icons.attach_file),
              ),
              items: [
                for (final file in _sampleRecordings)
                  DropdownMenuItem(value: file, child: Text(file)),
              ],
              onChanged: (v) => setState(() => _attachmentName = v ?? ''),
            ),
            const SizedBox(height: 16),
            AnimatedButton(
              widget.existing == null
                  ? 'Submit Assignment'
                  : 'Update Submission',
              () async {
                if (!(_formKey.currentState?.validate() ?? false)) return;
                await widget.appState.submitAssignment(
                  assignment,
                  note: _noteCtrl.text,
                  attachmentName: _attachmentName,
                );
                if (!context.mounted) return;
                Navigator.pop(context);
                widget.onSubmitted();
              },
            ),
          ],
        ),
      ),
    );
  }
}
