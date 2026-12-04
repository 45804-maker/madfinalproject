import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:madproject/main.dart';
import 'package:madproject/models/app_user.dart';
import 'package:madproject/services/app_state.dart';
import 'package:madproject/services/quran_api_service.dart';
import 'package:madproject/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

QuranApiService _createMockQuranApi(StorageService storage) {
  return QuranApiService(
    storage: storage,
    client: MockClient((request) async {
      if (request.url.path.endsWith('/surah')) {
        return http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'code': 200,
              'data': [
                {
                  'number': 1,
                  'name': 'سُورَةُ ٱلْفَاتِحَةِ',
                  'englishName': 'Al-Faatiha',
                  'englishNameTranslation': 'The Opening',
                  'numberOfAyahs': 7,
                  'revelationType': 'Meccan',
                },
                {
                  'number': 112,
                  'name': 'سُورَةُ الإِخْلَاصِ',
                  'englishName': 'Al-Ikhlaas',
                  'englishNameTranslation': 'Sincerity',
                  'numberOfAyahs': 4,
                  'revelationType': 'Meccan',
                },
              ],
            }),
          ),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      if (request.url.path.contains('/editions/')) {
        return http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'code': 200,
              'data': [
                {
                  'ayahs': [
                    {
                      'numberInSurah': 1,
                      'text': 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                    },
                  ],
                },
                {
                  'ayahs': [
                    {
                      'numberInSurah': 1,
                      'text': 'In the name of God, the Most Gracious.',
                    },
                  ],
                },
              ],
            }),
          ),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      return http.Response('Not found', 404);
    }),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Full Student Sign Up, Login, Courses, Quran API, and Tasks flow',
      (WidgetTester tester) async {
    final storage = StorageService();
    final appState = AppState(storage: storage);
    await appState.initialize();
    final quranApi = _createMockQuranApi(storage);

    await tester.pumpWidget(
      QuranLearningApp(appState: appState, quranApi: quranApi),
    );
    await tester.pumpAndSettle();

    // Verify Auth Screen renders
    expect(find.text('Quran Learning App'), findsOneWidget);
    expect(find.text('Student Login'), findsOneWidget);

    // Switch to Sign Up and test validation first
    final signupToggle = find.text("Don't have an account? Sign up");
    await tester.ensureVisible(signupToggle);
    await tester.tap(signupToggle);
    await tester.pumpAndSettle();
    expect(find.text('Student Sign Up'), findsOneWidget);

    await tester.ensureVisible(find.text('Create Account'));
    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter full name'), findsOneWidget);

    // Enter valid registration details
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full Name'),
      'Amina Siddiqui',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email Address'),
      'amina@gmail.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'QuranApp1',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Confirm Password'),
      'QuranApp1',
    );
    await tester.ensureVisible(find.text('Create Account'));
    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();

    // Should switch back to Login screen
    expect(find.text('Student Login'), findsOneWidget);

    // Login
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'QuranApp1',
    );
    await tester.ensureVisible(find.text('Login'));
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    // Student Dashboard checks
    expect(find.text('Quran Learning'), findsOneWidget);
    expect(find.text('Amina Siddiqui'), findsOneWidget);
    expect(find.text('Noorani Qaida'), findsOneWidget);

    // Navigate to Quran Explorer tab
    await tester.tap(find.text('Quran'));
    await tester.pumpAndSettle();
    expect(find.text('Al-Quran Explorer'), findsOneWidget);
    expect(find.text('Al-Faatiha'), findsOneWidget);

    // Open Surah detail & bookmark Ayah 1
    await tester.tap(find.text('Al-Faatiha'));
    await tester.pumpAndSettle();
    expect(find.text('In the name of God, the Most Gracious.'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.bookmark_add_outlined).first);
    await tester.pumpAndSettle();

    // Navigate back and open Record tab to confirm Study Note saved
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Record'));
    await tester.pumpAndSettle();
    expect(find.text('Al-Faatiha (1:1)'), findsOneWidget);

    // Navigate to Tasks tab
    await tester.tap(find.text('Tasks'));
    await tester.pumpAndSettle();
    expect(find.text('Recite Surah Al-Fatiha'), findsOneWidget);
  });

  testWidgets('Teacher Dashboard assignment creation and student attendance',
      (WidgetTester tester) async {
    final storage = StorageService();
    final appState = AppState(storage: storage);
    await appState.initialize();
    await appState.signUp(
      role: UserRole.teacher,
      name: 'Teacher Bilal',
      email: 'bilal@teacher.com',
      password: 'Password1',
    );
    await appState.login(
      email: 'bilal@teacher.com',
      password: 'Password1',
      expectedRole: UserRole.teacher,
    );

    await tester.pumpWidget(
      QuranLearningApp(
        appState: appState,
        quranApi: _createMockQuranApi(storage),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Teacher Dashboard'), findsOneWidget);
    expect(find.text('Teacher Bilal'), findsOneWidget);

    // Switch to Assignments tab and create an assignment
    await tester.tap(find.text('Assignments'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New Task'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Title'),
      'Memorize Surah Al-Asr',
    );
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();
    expect(find.text('Memorize Surah Al-Asr'), findsOneWidget);

    // Switch to Students tab and mark Present
    await tester.tap(find.text('Students'));
    await tester.pumpAndSettle();
    expect(find.text('Fatima Noor'), findsOneWidget);
    await tester.tap(find.text('Present').first);
    await tester.pumpAndSettle();
    expect(find.text('Marked Fatima Noor Present.'), findsOneWidget);
  });
}
