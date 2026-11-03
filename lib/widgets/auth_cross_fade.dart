import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';
import 'animated_button.dart';
import 'input_field.dart';

/// Smoothly cross-fades between Login and Sign Up form fields.
class AuthCrossFade extends StatelessWidget {
  final bool showLogin;
  final TextEditingController name;
  final TextEditingController email;
  final TextEditingController pass;
  final TextEditingController confirm;

  const AuthCrossFade({
    super.key,
    required this.showLogin,
    required this.name,
    required this.email,
    required this.pass,
    required this.confirm,
  });

  @override
  Widget build(BuildContext context) {
    final loginForm = Column(
      children: [
        InputField(
          controller: email,
          label: 'Email',
          icon: Icons.email,
          keyboardType: TextInputType.emailAddress,
          validator: Validators.validateEmail,
        ),
        InputField(
          controller: pass,
          label: 'Password',
          icon: Icons.lock,
          isPassword: true,
          validator: (v) =>
              Validators.validateRequired(v, 'Password'),
        ),
      ],
    );

    final signupForm = Column(
      children: [
        InputField(
          controller: name,
          label: 'Full Name',
          icon: Icons.person,
          validator: Validators.validateName,
        ),
        InputField(
          controller: email,
          label: 'Email Address',
          icon: Icons.email,
          keyboardType: TextInputType.emailAddress,
          validator: Validators.validateEmail,
        ),
        InputField(
          controller: pass,
          label: 'Password',
          icon: Icons.lock,
          isPassword: true,
          validator: Validators.validatePassword,
        ),
        InputField(
          controller: confirm,
          label: 'Confirm Password',
          icon: Icons.lock_outline,
          isPassword: true,
          validator: (v) =>
              Validators.validateConfirmPassword(v, pass.text),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'Min 8 characters with uppercase, lowercase, and a number.',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
          ),
        ),
      ],
    );

    return AnimatedCrossFade(
      duration: const Duration(milliseconds: 350),
      crossFadeState:
          showLogin ? CrossFadeState.showFirst : CrossFadeState.showSecond,
      firstChild: showLogin ? loginForm : const SizedBox.shrink(),
      secondChild: showLogin ? const SizedBox.shrink() : signupForm,
    );
  }
}

/// Smoothly transitions between "Mark as completed" button and "Completed" badge.
class DoneCrossFade extends StatelessWidget {
  final bool isDone;
  final VoidCallback onToggle;

  const DoneCrossFade({
    super.key,
    required this.isDone,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedCrossFade(
      duration: const Duration(milliseconds: 350),
      crossFadeState:
          isDone ? CrossFadeState.showSecond : CrossFadeState.showFirst,
      firstChild: AnimatedButton(
        'Mark as Completed',
        onToggle,
        icon: Icons.check_circle_outline,
      ),
      secondChild: Wrap(
        spacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          const Chip(
            label: Text('Completed'),
            avatar: Icon(Icons.check_circle, size: 18, color: AppColors.primaryGreen),
          ),
          TextButton.icon(
            onPressed: onToggle,
            icon: const Icon(Icons.undo, size: 18),
            label: const Text('Mark Incomplete'),
          ),
        ],
      ),
    );
  }
}
