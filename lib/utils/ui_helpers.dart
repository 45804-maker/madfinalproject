import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/tap_effect.dart';

/// Displays a floating feedback snackbar using standard semantics.
void showAppMessage(
  BuildContext context,
  String message, {
  bool isError = false,
}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: isError ? AppColors.errorRed : AppColors.primaryGreen,
      ),
    );
}

/// Prompts the user to confirm destructive or irreversible actions.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Confirm',
  bool isDestructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor:
                isDestructive ? AppColors.errorRed : AppColors.primaryGreen,
          ),
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Builds a uniform AppBar across screens with optional custom back handler.
AppBar buildAppBar(
  BuildContext context,
  String title, {
  bool showBack = true,
  VoidCallback? onBack,
  Color color = AppColors.primaryGreen,
  List<Widget>? actions,
  PreferredSizeWidget? bottom,
}) {
  return AppBar(
    automaticallyImplyLeading: false,
    leading: showBack
        ? Center(
            child: TapEffect(
              onTap: onBack ?? () => Navigator.pop(context),
              child: const Padding(
                padding: EdgeInsets.all(10),
                child: Icon(Icons.arrow_back),
              ),
            ),
          )
        : null,
    title: Text(
      title,
      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
    ),
    backgroundColor: color,
    foregroundColor: Colors.white,
    actions: actions,
    bottom: bottom,
  );
}
