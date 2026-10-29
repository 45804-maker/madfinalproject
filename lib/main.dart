import 'package:flutter/material.dart';
import 'screens/auth/auth_screen.dart';
import 'screens/shell/main_shell.dart';
import 'services/app_state.dart';
import 'services/quran_api_service.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = StorageService();
  final appState = AppState(storage: storage);
  final quranApi = QuranApiService(storage: storage);
  await appState.initialize();
  runApp(QuranLearningApp(appState: appState, quranApi: quranApi));
}

/// Root application widget configuring themes, state listener, and initial route.
class QuranLearningApp extends StatelessWidget {
  final AppState appState;
  final QuranApiService quranApi;

  const QuranLearningApp({
    super.key,
    required this.appState,
    required this.quranApi,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        return MaterialApp(
          title: 'Quran Learning App',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: appState.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          home: appState.isLoggedIn
              ? MainShell(appState: appState, quranApi: quranApi)
              : AuthScreen(appState: appState, quranApi: quranApi),
        );
      },
    );
  }
}
