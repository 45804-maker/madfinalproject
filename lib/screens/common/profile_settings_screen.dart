import 'package:flutter/material.dart';
import '../../services/app_state.dart';
import '../../services/quran_api_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/ui_helpers.dart';
import '../../utils/validators.dart';
import '../../widgets/animated_button.dart';
import '../auth/auth_screen.dart';

/// User profile editing, display preferences, and data management screen.
class ProfileSettingsScreen extends StatefulWidget {
  final AppState appState;
  final QuranApiService quranApi;

  const ProfileSettingsScreen({
    super.key,
    required this.appState,
    required this.quranApi,
  });

  @override
  State<ProfileSettingsScreen> createState() => _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends State<ProfileSettingsScreen> {
  final _nameFormKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.appState.userName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _saveName() async {
    if (!(_nameFormKey.currentState?.validate() ?? false)) return;
    await widget.appState.updateProfileName(_nameController.text);
    if (!mounted) return;
    showAppMessage(context, 'Profile name updated.');
  }

  Future<void> _confirmResetData() async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Reset Academy Demo Data',
      message:
          'This restores default courses, assignments, student roster, and alerts. Your account and study notes remain saved.',
      confirmLabel: 'Reset',
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;
    await widget.appState.resetAcademyDemoData();
    if (!mounted) return;
    showAppMessage(context, 'Default academy records restored.');
  }

  Future<void> _logout() async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Logout',
      message:
          '${widget.appState.userName}\n${widget.appState.userEmail}\n\nAre you sure you want to logout?',
      confirmLabel: 'Logout',
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;
    await widget.appState.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => AuthScreen(
          appState: widget.appState,
          quranApi: widget.quranApi,
        ),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppBar(context, 'Profile & Settings'),
      body: ListenableBuilder(
        listenable: widget.appState,
        builder: (context, _) {
          final state = widget.appState;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: AppColors.primaryGreen,
                        child: Text(
                          state.userName.isEmpty
                              ? '?'
                              : state.userName[0].toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              state.userName,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              state.userEmail,
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                            const SizedBox(height: 4),
                            Chip(
                              label: Text(state.userRole.label),
                              visualDensity: VisualDensity.compact,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _nameFormKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Edit Display Name',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _nameController,
                          validator: Validators.validateName,
                          decoration: const InputDecoration(
                            labelText: 'Full Name',
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                        ),
                        const SizedBox(height: 12),
                        AnimatedButton('Save Name', _saveName, height: 44),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      secondary: const Icon(Icons.dark_mode_outlined),
                      title: const Text('Dark Theme'),
                      subtitle: const Text('Easier reading during night study'),
                      value: state.isDarkMode,
                      onChanged: (v) => state.setDarkMode(v),
                    ),
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Arabic Script Font Size',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                              Text('${state.arabicFontSize.round()} pt'),
                            ],
                          ),
                          Slider(
                            min: 18,
                            max: 40,
                            divisions: 11,
                            value: state.arabicFontSize,
                            onChanged: (v) => state.setArabicFontSize(v),
                          ),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.primaryGreen.withAlpha(18),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                              textDirection: TextDirection.rtl,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: state.arabicFontSize,
                                height: 1.7,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.restore, color: AppColors.warningAmber),
                  title: const Text('Restore Default Academy Data'),
                  subtitle: const Text(
                    'Reset sample courses, assignments, and roster records',
                  ),
                  onTap: _confirmResetData,
                ),
              ),
              const SizedBox(height: 20),
              AnimatedButton(
                'Logout',
                _logout,
                icon: Icons.logout,
                color: AppColors.errorRed,
              ),
            ],
          );
        },
      ),
    );
  }
}
