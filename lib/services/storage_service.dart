import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/alert_item.dart';
import '../models/app_user.dart';
import '../models/assignment.dart';
import '../models/course.dart';
import '../models/pupil.dart';
import '../models/study_note.dart';
import '../models/surah.dart';
import 'seed_data.dart';

/// Snapshot of persisted local application state.
class PersistedData {
  final List<AppUser> users;
  final String? sessionEmail;
  final List<Course> courses;
  final List<Assignment> assignments;
  final List<Pupil> pupils;
  final List<StudyNote> studyNotes;
  final List<AlertItem> alerts;
  final bool isDarkMode;
  final double arabicFontSize;

  const PersistedData({
    required this.users,
    required this.sessionEmail,
    required this.courses,
    required this.assignments,
    required this.pupils,
    required this.studyNotes,
    required this.alerts,
    required this.isDarkMode,
    required this.arabicFontSize,
  });
}

/// Manages JSON serialization and retrieval against [SharedPreferences].
class StorageService {
  static const String _keyUsers = 'qa_users_v2';
  static const String _keySessionEmail = 'qa_session_email_v2';
  static const String _keyCourses = 'qa_courses_v2';
  static const String _keyAssignments = 'qa_assignments_v2';
  static const String _keyPupils = 'qa_pupils_v2';
  static const String _keyNotes = 'qa_study_notes_v2';
  static const String _keyAlerts = 'qa_alerts_v2';
  static const String _keyDarkMode = 'qa_dark_mode_v2';
  static const String _keyArabicSize = 'qa_arabic_size_v2';
  static const String _keySurahsCache = 'qa_surahs_cache_v2';
  static const String _keySurahDetailPrefix = 'qa_surah_detail_v2_';

  SharedPreferences? _prefs;

  Future<SharedPreferences> _getPrefs() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  /// Loads all persisted state, falling back cleanly to seed defaults on first launch.
  Future<PersistedData> loadAll() async {
    final prefs = await _getPrefs();

    final users = _decodeList(
      prefs.getString(_keyUsers),
      AppUser.fromJson,
      fallback: () => <AppUser>[],
    );

    final courses = _decodeList(
      prefs.getString(_keyCourses),
      Course.fromJson,
      fallback: SeedData.defaultCourses,
    );

    final assignments = _decodeList(
      prefs.getString(_keyAssignments),
      Assignment.fromJson,
      fallback: SeedData.defaultAssignments,
    );

    final pupils = _decodeList(
      prefs.getString(_keyPupils),
      Pupil.fromJson,
      fallback: SeedData.defaultPupils,
    );

    final studyNotes = _decodeList(
      prefs.getString(_keyNotes),
      StudyNote.fromJson,
      fallback: () => <StudyNote>[],
    );

    final alerts = _decodeList(
      prefs.getString(_keyAlerts),
      AlertItem.fromJson,
      fallback: SeedData.defaultAlerts,
    );

    return PersistedData(
      users: users,
      sessionEmail: prefs.getString(_keySessionEmail),
      courses: courses,
      assignments: assignments,
      pupils: pupils,
      studyNotes: studyNotes,
      alerts: alerts,
      isDarkMode: prefs.getBool(_keyDarkMode) ?? false,
      arabicFontSize: prefs.getDouble(_keyArabicSize) ?? 26.0,
    );
  }

  List<T> _decodeList<T>(
    String? rawJson,
    T Function(Map<String, dynamic>) fromJson, {
    required List<T> Function() fallback,
  }) {
    if (rawJson == null || rawJson.isEmpty) return fallback();
    try {
      final decoded = jsonDecode(rawJson) as List<dynamic>;
      return decoded
          .map((item) => fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return fallback();
    }
  }

  Future<void> saveUsers(List<AppUser> users) async {
    final prefs = await _getPrefs();
    await prefs.setString(
      _keyUsers,
      jsonEncode(users.map((u) => u.toJson()).toList()),
    );
  }

  Future<void> saveSessionEmail(String? email) async {
    final prefs = await _getPrefs();
    if (email == null) {
      await prefs.remove(_keySessionEmail);
    } else {
      await prefs.setString(_keySessionEmail, email);
    }
  }

  Future<void> saveCourses(List<Course> courses) async {
    final prefs = await _getPrefs();
    await prefs.setString(
      _keyCourses,
      jsonEncode(courses.map((c) => c.toJson()).toList()),
    );
  }

  Future<void> saveAssignments(List<Assignment> assignments) async {
    final prefs = await _getPrefs();
    await prefs.setString(
      _keyAssignments,
      jsonEncode(assignments.map((a) => a.toJson()).toList()),
    );
  }

  Future<void> savePupils(List<Pupil> pupils) async {
    final prefs = await _getPrefs();
    await prefs.setString(
      _keyPupils,
      jsonEncode(pupils.map((p) => p.toJson()).toList()),
    );
  }

  Future<void> saveStudyNotes(List<StudyNote> notes) async {
    final prefs = await _getPrefs();
    await prefs.setString(
      _keyNotes,
      jsonEncode(notes.map((n) => n.toJson()).toList()),
    );
  }

  Future<void> saveAlerts(List<AlertItem> alerts) async {
    final prefs = await _getPrefs();
    await prefs.setString(
      _keyAlerts,
      jsonEncode(alerts.map((a) => a.toJson()).toList()),
    );
  }

  Future<void> savePreferences({
    required bool isDarkMode,
    required double arabicFontSize,
  }) async {
    final prefs = await _getPrefs();
    await prefs.setBool(_keyDarkMode, isDarkMode);
    await prefs.setDouble(_keyArabicSize, arabicFontSize);
  }

  Future<void> cacheSurahList(List<SurahSummary> surahs) async {
    final prefs = await _getPrefs();
    await prefs.setString(
      _keySurahsCache,
      jsonEncode(surahs.map((s) => s.toJson()).toList()),
    );
  }

  Future<List<SurahSummary>?> getCachedSurahList() async {
    final prefs = await _getPrefs();
    final raw = prefs.getString(_keySurahsCache);
    if (raw == null || raw.isEmpty) return null;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => SurahSummary.fromApiJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> cacheSurahDetail(SurahDetail detail) async {
    final prefs = await _getPrefs();
    await prefs.setString(
      '$_keySurahDetailPrefix${detail.summary.number}',
      jsonEncode(detail.toJson()),
    );
  }

  Future<SurahDetail?> getCachedSurahDetail(int number) async {
    final prefs = await _getPrefs();
    final raw = prefs.getString('$_keySurahDetailPrefix$number');
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return SurahDetail.fromJson(map, fromCacheOrOffline: true);
    } catch (_) {
      return null;
    }
  }
}
