import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:madproject/models/app_user.dart';
import 'package:madproject/models/course.dart';
import 'package:madproject/models/surah.dart';
import 'package:madproject/services/app_state.dart';
import 'package:madproject/services/quran_api_service.dart';
import 'package:madproject/services/storage_service.dart';
import 'package:madproject/utils/validators.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Validators', () {
    test('validates names, emails, passwords, and marks accurately', () {
      expect(Validators.validateName(''), isNotNull);
      expect(Validators.validateName('Ab'), isNotNull);
      expect(Validators.validateName('Ali123'), isNotNull);
      expect(Validators.validateName('Fatima Noor'), isNull);

      expect(Validators.validateEmail('invalid-email'), isNotNull);
      expect(Validators.validateEmail('student@riphah.edu.pk'), isNull);

      expect(Validators.validatePassword('short'), isNotNull);
      expect(Validators.validatePassword('alllowercase1'), isNotNull);
      expect(Validators.validatePassword('ALLUPPERCASE1'), isNotNull);
      expect(Validators.validatePassword('NoDigitsHere'), isNotNull);
      expect(Validators.validatePassword('StrongPass1'), isNull);

      expect(
        Validators.validateConfirmPassword('Mismatch1', 'StrongPass1'),
        isNotNull,
      );
      expect(
        Validators.validateConfirmPassword('StrongPass1', 'StrongPass1'),
        isNull,
      );

      expect(Validators.validateMarks('-1'), isNotNull);
      expect(Validators.validateMarks('101'), isNotNull);
      expect(Validators.validateMarks('abc'), isNotNull);
      expect(Validators.validateMarks('95'), isNull);
    });

    test('hashes passwords deterministically without storing plaintext', () {
      final hash1 = Validators.hashPassword('Secret123');
      final hash2 = Validators.hashPassword('Secret123');
      expect(hash1, equals(hash2));
      expect(hash1, isNot(contains('Secret123')));
    });
  });

  group('AppState & StorageService Persistence', () {
    test('persists auth session, courses, assignments, grading, and notes across restarts',
        () async {
      final storage = StorageService();
      final state1 = AppState(storage: storage);
      await state1.initialize();

      // Register and login Teacher
      final signupErr = await state1.signUp(
        role: UserRole.teacher,
        name: 'Ustadha Zara',
        email: 'zara@academy.com',
        password: 'Password1',
      );
      expect(signupErr, isNull);

      final loginErr = await state1.login(
        email: 'zara@academy.com',
        password: 'Password1',
        expectedRole: UserRole.teacher,
      );
      expect(loginErr, isNull);
      expect(state1.isLoggedIn, isTrue);
      expect(state1.isTeacher, isTrue);

      // Role mismatch check
      final wrongRoleErr = await state1.login(
        email: 'zara@academy.com',
        password: 'Password1',
        expectedRole: UserRole.student,
      );
      expect(wrongRoleErr, isNotNull);

      // Create course & lesson
      final initialCourses = state1.courses.length;
      await state1.addCourse(
        title: 'Rules of Waqf',
        category: 'Tajweed',
        studentsCount: 20,
        color1: const Color(0xFF0F5C3F),
        color2: const Color(0xFF1B8A5E),
        icon: Icons.auto_stories,
      );
      expect(state1.courses.length, initialCourses + 1);
      final addedCourse = state1.courses.first;
      await state1.addLesson(
        addedCourse,
        Lesson(
          id: 'les_custom',
          title: 'Stop Signs in Mushaf',
          type: LessonType.lecture,
          durationMinutes: 20,
        ),
      );

      // Add assignment & study note
      await state1.addAssignment(
        title: 'Practice Stopping Rules',
        course: addedCourse.title,
        description: 'Recite Surah Al-Mulk verses 1-5',
        dueDate: '30/12/2026',
      );
      await state1.addStudyNote(
        title: 'Meem Sakinah Note',
        reference: 'Lesson 1',
        content: 'Idgham Shafawi occurs when Meem follows Meem.',
      );
      await state1.setDarkMode(true);

      // Simulate app restart with fresh AppState instance
      final state2 = AppState(storage: StorageService());
      await state2.initialize();

      expect(state2.isLoggedIn, isTrue);
      expect(state2.userEmail, equals('zara@academy.com'));
      expect(state2.isDarkMode, isTrue);
      expect(state2.courses.first.title, equals('Rules of Waqf'));
      expect(state2.courses.first.lessons.length, equals(1));
      expect(state2.assignments.first.title, equals('Practice Stopping Rules'));
      expect(state2.myStudyNotes.length, equals(1));
    });

    test('computes grading, alerts, and pupil attendance accurately', () async {
      final state = AppState(storage: StorageService());
      await state.initialize();

      await state.signUp(
        role: UserRole.student,
        name: 'Ahmad Ali',
        email: 'ahmad@academy.com',
        password: 'Password1',
      );
      await state.login(
        email: 'ahmad@academy.com',
        password: 'Password1',
        expectedRole: UserRole.student,
      );

      final assignment = state.assignments.first;
      await state.submitAssignment(
        assignment,
        note: 'Uploaded my recitation recording.',
        attachmentName: 'ahmad_recitation.m4a',
      );
      final sub = state.mySubmission(assignment);
      expect(sub, isNotNull);
      expect(sub!.isGraded, isFalse);

      final alertsBefore = state.alerts.length;
      await state.gradeSubmission(
        assignment,
        sub,
        marks: 94,
        feedback: 'Clear articulation!',
      );
      expect(sub.isGraded, isTrue);
      expect(state.averageStudentMarks, equals(94));
      expect(state.alerts.length, equals(alertsBefore + 1));

      final pupil = state.pupils.first;
      final beforeTotal = pupil.totalSessions;
      await state.markPupilAttendance(pupil, present: false);
      expect(pupil.totalSessions, equals(beforeTotal + 1));
    });
  });

  group('QuranApiService', () {
    test('parses live Surah list and falls back to cache when offline', () async {
      final storage = StorageService();
      final mockClient = MockClient((request) async {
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
                ],
              }),
            ),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }
        return http.Response('Not found', 404);
      });

      final api = QuranApiService(client: mockClient, storage: storage);
      final onlineResult = await api.fetchSurahs();
      expect(onlineResult.isFromNetwork, isTrue);
      expect(onlineResult.data.length, equals(1));
      expect(onlineResult.data.first.englishName, equals('Al-Faatiha'));

      // Now simulate offline failure; should read from cache
      final offlineApi = QuranApiService(
        client: MockClient((_) async => throw Exception('No network')),
        storage: storage,
      );
      final offlineResult = await offlineApi.fetchSurahs();
      expect(offlineResult.isFromNetwork, isFalse);
      expect(offlineResult.data.length, equals(1));
      expect(offlineResult.warningMessage, isNotNull);
    });

    test('fetches Surah detail editions and falls back to built-in offline data',
        () async {
      final storage = StorageService();
      final offlineApi = QuranApiService(
        client: MockClient((_) async => http.Response('Error', 500)),
        storage: storage,
      );

      const fatiha = SurahSummary(
        number: 1,
        arabicName: 'سُورَةُ ٱلْفَاتِحَةِ',
        englishName: 'Al-Faatiha',
        englishTranslation: 'The Opening',
        numberOfAyahs: 7,
        revelationType: 'Meccan',
      );

      final result = await offlineApi.fetchSurahDetail(fatiha);
      expect(result.isFromNetwork, isFalse);
      expect(result.data.ayahs.length, equals(7));
      expect(result.data.ayahs.first.numberInSurah, equals(1));
    });
  });
}
