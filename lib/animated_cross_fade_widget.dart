import 'package:flutter/material.dart';
import 'animated_container_widget.dart';

// =====================================================================
//  ANIMATED CROSSFADE WIDGETS
//  Is file mein AnimatedCrossFade use hua hai.
// =====================================================================

/// Login form aur Sign Up form ek dusre mein smoothly fade hote hain.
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
    // Pehli state: Login form
    final loginForm = Column(
      children: [
        InputField(email, 'Email', Icons.email, keyboardType: TextInputType.emailAddress),
        InputField(pass, 'Password', Icons.lock, isPassword: true),
      ],
    );

    // Dusri state: Sign Up form
    final signupForm = Column(
      children: [
        InputField(name, 'Full name', Icons.person),
        InputField(email, 'Email (@gmail.com)', Icons.email, keyboardType: TextInputType.emailAddress),
        InputField(pass, 'Password', Icons.lock, isPassword: true),
        InputField(confirm, 'Confirm password', Icons.lock_outline, isPassword: true),
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'Min 8 characters with uppercase, lowercase and a number.',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
          ),
        ),
      ],
    );

    return AnimatedCrossFade(
      duration: const Duration(milliseconds: 400),
      crossFadeState: showLogin ? CrossFadeState.showFirst : CrossFadeState.showSecond,
      firstChild: loginForm,
      secondChild: signupForm,
    );
  }
}

/// Lecture screen: "Mark as completed" button fade hokar "Completed" chip ban jata hai.
class DoneCrossFade extends StatelessWidget {
  final bool isDone;
  final VoidCallback onDone;

  const DoneCrossFade({super.key, required this.isDone, required this.onDone});

  @override
  Widget build(BuildContext context) {
    return AnimatedCrossFade(
      duration: const Duration(milliseconds: 500),
      crossFadeState: isDone ? CrossFadeState.showSecond : CrossFadeState.showFirst,
      firstChild: AnimatedButton('Mark as completed', onDone),
      secondChild: const Chip(
        label: Text('Completed'),
        avatar: Icon(Icons.check, size: 16, color: green),
      ),
    );
  }
}