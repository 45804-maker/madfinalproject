import 'package:flutter/material.dart';
import '../../models/pupil.dart';
import '../../services/app_state.dart';
import '../../theme/app_theme.dart';
import '../../utils/ui_helpers.dart';
import '../../utils/validators.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/progress_bar.dart';
import '../../widgets/quick_buttons_row.dart';
import '../../widgets/stat_card.dart';

/// Teacher student roster with attendance marking, search, and progress updates.
class StudentsPage extends StatefulWidget {
  final AppState appState;

  const StudentsPage({super.key, required this.appState});

  @override
  State<StudentsPage> createState() => _StudentsPageState();
}

class _StudentsPageState extends State<StudentsPage> {
  final _searchController = TextEditingController();
  bool _onlyNeedsHelp = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<QuickButton> _quickButtons() {
    final state = widget.appState;
    return [
      QuickButton('Attendance', 'Attendance Sheet', Icons.event_available, () {
        return [
          for (final p in state.pupils)
            InfoItem(
              p.name,
              '${p.attendancePercent}% (${p.presentSessions}/${p.totalSessions} sessions)',
              Icons.event_available,
            ),
        ];
      }),
      QuickButton('Top Students', 'Top Performers', Icons.emoji_events, () {
        final sorted = [...state.pupils]
          ..sort((a, b) => b.progress.compareTo(a.progress));
        return [
          for (final p in sorted)
            InfoItem(
              p.name,
              'Progress ${(p.progress * 100).round()}%',
              Icons.emoji_events,
            ),
        ];
      }),
      QuickButton('Needs Help', 'Needs Extra Practice', Icons.support_agent, () {
        return [
          for (final p in state.pupils)
            if (p.needsSupport)
              InfoItem(
                p.name,
                'Progress ${(p.progress * 100).round()}% • Attendance ${p.attendancePercent}%',
                Icons.support_agent,
              ),
        ];
      }),
    ];
  }

  void _showEditPupilDialog(Pupil pupil) {
    showDialog<void>(
      context: context,
      builder: (_) => _EditPupilDialog(appState: widget.appState, pupil: pupil),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.appState;
    final query = _searchController.text.trim().toLowerCase();
    final filtered = state.pupils.where((p) {
      final matchesQuery = query.isEmpty ||
          p.name.toLowerCase().contains(query) ||
          p.email.toLowerCase().contains(query);
      final matchesHelp = !_onlyNeedsHelp || p.needsSupport;
      return matchesQuery && matchesHelp;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
      children: [
        QuickButtonsRow(_quickButtons()),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: StatCard(
                value: '${state.pupils.length}',
                label: 'Total Students',
                icon: Icons.groups,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: StatCard(
                value: '${state.averageClassAttendance}%',
                label: 'Avg Attendance',
                icon: Icons.event_available,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: StatCard(
                value: '${state.pupils.where((p) => p.needsSupport).length}',
                label: 'Need Support',
                icon: Icons.support_agent,
                accentColor: AppColors.warningAmber,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _searchController,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Search student by name or email...',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _searchController.text.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () => setState(() => _searchController.clear()),
                  ),
          ),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: FilterChip(
            label: const Text('Needs Extra Support Only'),
            selected: _onlyNeedsHelp,
            onSelected: (v) => setState(() => _onlyNeedsHelp = v),
          ),
        ),
        const SizedBox(height: 10),
        if (filtered.isEmpty)
          EmptyStateView(
            icon: Icons.person_search,
            title: 'No Matching Students',
            subtitle: 'Adjust your search filter or add a new student.',
            actionLabel: 'Clear Filter',
            onAction: () => setState(() {
              _searchController.clear();
              _onlyNeedsHelp = false;
            }),
          )
        else
          for (final pupil in filtered)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: AppColors.primaryGreen.withAlpha(30),
                          child: Text(
                            pupil.name.isEmpty ? '?' : pupil.name[0],
                            style: const TextStyle(
                              color: AppColors.primaryGreen,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                pupil.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                pupil.remarks,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${pupil.attendancePercent}%',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: pupil.attendancePercent < 75
                                ? AppColors.errorRed
                                : AppColors.primaryGreen,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ProgressBar(pupil.progress, AppColors.gold),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Progress ${(pupil.progress * 100).round()}%',
                          style: const TextStyle(fontSize: 12),
                        ),
                        Wrap(
                          spacing: 6,
                          children: [
                            OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                              ),
                              onPressed: () async {
                                await state.markPupilAttendance(
                                  pupil,
                                  present: true,
                                );
                                if (!context.mounted) return;
                                showAppMessage(
                                  context,
                                  'Marked ${pupil.name} Present.',
                                );
                              },
                              icon: const Icon(Icons.check, size: 16),
                              label: const Text('Present'),
                            ),
                            OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                                foregroundColor: AppColors.errorRed,
                              ),
                              onPressed: () async {
                                await state.markPupilAttendance(
                                  pupil,
                                  present: false,
                                );
                                if (!context.mounted) return;
                                showAppMessage(
                                  context,
                                  'Marked ${pupil.name} Absent.',
                                  isError: true,
                                );
                              },
                              icon: const Icon(Icons.close, size: 16),
                              label: const Text('Absent'),
                            ),
                            IconButton(
                              tooltip: 'Edit progress & remarks',
                              icon: const Icon(Icons.edit_outlined, size: 20),
                              onPressed: () => _showEditPupilDialog(pupil),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
      ],
    );
  }
}

/// Dialog allowing teachers to enroll a new student into the roster.
void showAddPupilDialog(BuildContext context, AppState appState) {
  showDialog<void>(
    context: context,
    builder: (_) => _AddPupilDialog(appState: appState),
  );
}

class _EditPupilDialog extends StatefulWidget {
  final AppState appState;
  final Pupil pupil;

  const _EditPupilDialog({required this.appState, required this.pupil});

  @override
  State<_EditPupilDialog> createState() => _EditPupilDialogState();
}

class _EditPupilDialogState extends State<_EditPupilDialog> {
  late final TextEditingController _remarksCtrl;
  late double _progress;

  @override
  void initState() {
    super.initState();
    _remarksCtrl = TextEditingController(text: widget.pupil.remarks);
    _progress = widget.pupil.progress;
  }

  @override
  void dispose() {
    _remarksCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Update ${widget.pupil.name}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Course Progress: ${(_progress * 100).round()}%'),
          Slider(
            value: _progress,
            min: 0.0,
            max: 1.0,
            divisions: 20,
            onChanged: (v) => setState(() => _progress = v),
          ),
          TextField(
            controller: _remarksCtrl,
            maxLines: 2,
            decoration: const InputDecoration(labelText: 'Teacher Remarks'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () async {
            await widget.appState.updatePupilProgressAndRemarks(
              widget.pupil,
              progress: _progress,
              remarks: _remarksCtrl.text,
            );
            if (!context.mounted) return;
            Navigator.pop(context);
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _AddPupilDialog extends StatefulWidget {
  final AppState appState;
  const _AddPupilDialog({required this.appState});

  @override
  State<_AddPupilDialog> createState() => _AddPupilDialogState();
}

class _AddPupilDialogState extends State<_AddPupilDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _remarksCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _remarksCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Student to Roster'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameCtrl,
              validator: Validators.validateName,
              decoration: const InputDecoration(labelText: 'Student Name'),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              validator: Validators.validateEmail,
              decoration: const InputDecoration(labelText: 'Student Email'),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _remarksCtrl,
              decoration: const InputDecoration(labelText: 'Remarks (optional)'),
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
            await widget.appState.addPupil(
              name: _nameCtrl.text,
              email: _emailCtrl.text,
              remarks: _remarksCtrl.text.trim().isEmpty
                  ? 'Enrolled in academy'
                  : _remarksCtrl.text,
            );
            if (!context.mounted) return;
            Navigator.pop(context);
          },
          child: const Text('Add Student'),
        ),
      ],
    );
  }
}
