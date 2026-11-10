import 'package:flutter/material.dart';
import '../../models/app_user.dart';
import '../../services/app_state.dart';
import '../../services/quran_api_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/ui_helpers.dart';
import '../../widgets/animated_button.dart';
import '../../widgets/auth_cross_fade.dart';
import '../../widgets/role_card.dart';
import '../../widgets/tap_effect.dart';
import '../shell/main_shell.dart';

/// Entry screen handling role selection, login, and validated registration.
class AuthScreen extends StatefulWidget {
  final AppState appState;
  final QuranApiService quranApi;

  const AuthScreen({
    super.key,
    required this.appState,
    required this.quranApi,
  });

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passController = TextEditingController();
  final _confirmController = TextEditingController();

  UserRole _selectedRole = UserRole.student;
  bool _showLogin = true;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() => _isSubmitting = true);
    final email = _emailController.text.trim().toLowerCase();

    if (_showLogin) {
      final error = await widget.appState.login(
        email: email,
        password: _passController.text,
        expectedRole: _selectedRole,
      );
      if (!mounted) return;
      setState(() => _isSubmitting = false);

      if (error != null) {
        showAppMessage(context, error, isError: true);
        return;
      }

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => MainShell(
            appState: widget.appState,
            quranApi: widget.quranApi,
          ),
        ),
        (route) => false,
      );
    } else {
      final error = await widget.appState.signUp(
        role: _selectedRole,
        name: _nameController.text.trim(),
        email: email,
        password: _passController.text,
      );
      if (!mounted) return;
      setState(() => _isSubmitting = false);

      if (error != null) {
        showAppMessage(context, error, isError: true);
        return;
      }

      showAppMessage(context, 'Account created! Please login to continue.');
      setState(() {
        _showLogin = true;
        _passController.clear();
        _confirmController.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardSurface = isDark ? AppColors.darkSurface : AppColors.surfaceBg;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(
                  height: 44,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: _showLogin
                        ? null
                        : IconButton(
                            tooltip: 'Back to login',
                            icon: const Icon(Icons.arrow_back, color: Colors.white),
                            onPressed: () => setState(() => _showLogin = true),
                          ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 4, 24, 20),
                  child: Column(
                    children: [
                      popIn(
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.gold, width: 2),
                          ),
                          child: const CircleAvatar(
                            radius: 36,
                            backgroundColor: Colors.white24,
                            child: Icon(
                              Icons.menu_book_rounded,
                              size: 38,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Quran Learning App',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Interactive Qaida, Tajweed, Surah Explorer & Academy Management.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: double.infinity,
                  constraints: BoxConstraints(
                    minHeight: (screenHeight - 240).clamp(360, 1400),
                  ),
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 32),
                  decoration: BoxDecoration(
                    color: cardSurface,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(30),
                    ),
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 460),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            const Text(
                              'Continue as',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: RoleCard(
                                    title: 'Student',
                                    icon: Icons.school,
                                    selected: _selectedRole == UserRole.student,
                                    onTap: () => setState(
                                      () => _selectedRole = UserRole.student,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: RoleCard(
                                    title: 'Teacher',
                                    icon: Icons.person_pin,
                                    selected: _selectedRole == UserRole.teacher,
                                    onTap: () => setState(
                                      () => _selectedRole = UserRole.teacher,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            Text(
                              '${_selectedRole.label} ${_showLogin ? "Login" : "Sign Up"}',
                              style: const TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primaryGreen,
                              ),
                            ),
                            const SizedBox(height: 14),
                            AuthCrossFade(
                              showLogin: _showLogin,
                              name: _nameController,
                              email: _emailController,
                              pass: _passController,
                              confirm: _confirmController,
                            ),
                            const SizedBox(height: 14),
                            AnimatedButton(
                              _showLogin ? 'Login' : 'Create Account',
                              _submit,
                              isLoading: _isSubmitting,
                            ),
                            const SizedBox(height: 10),
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  _showLogin = !_showLogin;
                                  _formKey.currentState?.reset();
                                });
                              },
                              child: Text(
                                _showLogin
                                    ? "Don't have an account? Sign up"
                                    : 'Already have an account? Login',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
