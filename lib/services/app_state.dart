import 'package:flutter/material.dart';
import '../models/alert_item.dart';
import '../models/app_user.dart';
import '../models/assignment.dart';
import '../models/course.dart';
import '../models/pupil.dart';
import '../models/study_note.dart';
import 'seed_data.dart';
import 'storage_service.dart';

/// Central reactive application store backed by [StorageService].
class AppState extends ChangeNotifier {
  final StorageService _storage;

  List<AppUser> _users = [];
  AppUser? _currentUser;
  List<Course> _courses = [];
  List<Assignment> _assignments = [];
  List<Pupil> _pupils = [];
  List<StudyNote> _studyNotes = [];
  List<AlertItem> _alerts = [];

  bool _isDarkMode = false;
  double _arabicFontSize = 26.0;
  bool _initialized = false;

  AppState({StorageService? storage})
      : _storage = storage ?? StorageService();

  bool get isInitialized => _initialized;
  AppUser? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isTeacher => _currentUser?.role == UserRole.teacher;
  String get userName => _currentUser?.name ?? '';
  String get userEmail => _currentUser?.email ?? '';
  UserRole get userRole => _currentUser?.role ?? UserRole.student;

  List<Course> get courses => List.unmodifiable(_courses);
  List<Assignment> get assignments => List.unmodifiable(_assignments);
  List<Pupil> get pupils => List.unmodifiable(_pupils);
  List<AlertItem> get alerts => List.unmodifiable(_alerts);

  bool get isDarkMode => _isDarkMode;
  double get arabicFontSize => _arabicFontSize;

  /// Study notes visible to the currently signed-in user, pinned notes first.
  List<StudyNote> get myStudyNotes {
    final notes = _studyNotes
        .where((n) => n.userEmail == userEmail || n.userEmail.isEmpty)
        .toList();
    notes.sort((a, b) {
      if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
      return b.updatedAt.compareTo(a.updatedAt);
    });
    return notes;
  }

  int get unreadAlertsCount => _alerts.where((a) => !a.isRead).length;

  int get totalLessonsCount {
    var total = 0;
    for (final c in _courses) {
      total += c.lessons.length;
    }
    return total;
  }

  int get completedLessonsCount {
    var total = 0;
    for (final c in _courses) {
      total += c.completedLessonsCount;
    }
    return total;
  }

  double get overallCourseProgress {
    if (totalLessonsCount == 0) return 0;
    return completedLessonsCount / totalLessonsCount;
  }

  int get averageStudentMarks {
    final graded = <int>[];
    for (final a in _assignments) {
      final sub = mySubmission(a);
      if (sub?.marks != null) {
        graded.add(sub!.marks!);
      }
    }
    if (graded.isEmpty) return 0;
    return graded.reduce((a, b) => a + b) ~/ graded.length;
  }

  int get pendingGradingTotal {
    var count = 0;
    for (final a in _assignments) {
      count += a.pendingGradingCount;
    }
    return count;
  }

  int get averageClassAttendance {
    if (_pupils.isEmpty) return 0;
    final sum = _pupils.fold<int>(0, (acc, p) => acc + p.attendancePercent);
    return sum ~/ _pupils.length;
  }

  /// Loads persisted data from disk into memory.
  Future<void> initialize() async {
    final data = await _storage.loadAll();
    _users = data.users;
    _courses = data.courses;
    _assignments = data.assignments;
    _pupils = data.pupils;
    _studyNotes = data.studyNotes;
    _alerts = data.alerts;
    _isDarkMode = data.isDarkMode;
    _arabicFontSize = data.arabicFontSize;

    if (data.sessionEmail != null) {
      final match = _users.where((u) => u.email == data.sessionEmail).toList();
      if (match.isNotEmpty) {
        _currentUser = match.first;
      }
    }

    _initialized = true;
    notifyListeners();
  }

  // -------------------- AUTHENTICATION --------------------

  /// Registers a new user and persists to storage. Returns an error message or null.
  Future<String?> signUp({
    required UserRole role,
    required String name,
    required String email,
    required String password,
  }) async {
    final normalized = email.trim().toLowerCase();
    if (_users.any((u) => u.email == normalized)) {
      return 'This email is already registered. Please login.';
    }

    final newUser = AppUser.create(
      role: role,
      name: name,
      email: normalized,
      rawPassword: password,
    );
    _users.add(newUser);
    await _storage.saveUsers(_users);

    // Ensure a student user also appears in the academy roster if not already present.
    if (role == UserRole.student &&
        !_pupils.any((p) => p.email.toLowerCase() == normalized)) {
      _pupils.add(
        Pupil(
          id: 'pup_${DateTime.now().microsecondsSinceEpoch}',
          name: name.trim(),
          email: normalized,
          presentSessions: 1,
          totalSessions: 1,
          progress: overallCourseProgress,
          remarks: 'Newly enrolled student',
        ),
      );
      await _storage.savePupils(_pupils);
    }

    notifyListeners();
    return null;
  }

  /// Validates credentials against stored users and creates an active session.
  Future<String?> login({
    required String email,
    required String password,
    required UserRole expectedRole,
  }) async {
    final normalized = email.trim().toLowerCase();
    final matches = _users.where((u) => u.email == normalized).toList();
    if (matches.isEmpty) {
      return 'No account found for this email. Please sign up first.';
    }
    final user = matches.first;
    if (user.role != expectedRole) {
      return 'This account is registered as a ${user.role.label}. Switch role to continue.';
    }
    if (!user.verifyPassword(password)) {
      return 'Incorrect password. Please try again.';
    }

    _currentUser = user;
    await _storage.saveSessionEmail(user.email);
    notifyListeners();
    return null;
  }

  Future<void> updateProfileName(String newName) async {
    if (_currentUser == null) return;
    final trimmed = newName.trim();
    if (trimmed.isEmpty) return;

    final updated = _currentUser!.copyWith(name: trimmed);
    _currentUser = updated;
    final idx = _users.indexWhere((u) => u.email == updated.email);
    if (idx != -1) {
      _users[idx] = updated;
      await _storage.saveUsers(_users);
    }
    notifyListeners();
  }

  Future<void> logout() async {
    _currentUser = null;
    await _storage.saveSessionEmail(null);
    notifyListeners();
  }

  // -------------------- COURSES & LESSONS CRUD --------------------

  Future<void> addCourse({
    required String title,
    required String category,
    required int studentsCount,
    required Color color1,
    required Color color2,
    required IconData icon,
    String? introHeading,
    String? introArabic,
    String? introExplanation,
  }) async {
    final course = Course(
      id: 'crs_${DateTime.now().microsecondsSinceEpoch}',
      title: title.trim(),
      teacher: userName.isEmpty ? 'Academy Teacher' : userName,
      category: category,
      students: studentsCount,
      color1Value: color1.toARGB32(),
      color2Value: color2.toARGB32(),
      iconCodePoint: icon.codePoint,
      lessons: [],
      pages: [
        BookPageContent(
          heading: (introHeading?.trim().isNotEmpty ?? false)
              ? introHeading!.trim()
              : title.trim(),
          arabicText: introArabic?.trim() ?? 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
          explanation: (introExplanation?.trim().isNotEmpty ?? false)
              ? introExplanation!.trim()
              : 'Course overview and foundational study guide for ${title.trim()}.',
        ),
      ],
    );
    _courses.insert(0, course);
    _pushAlert(
      title: 'New Course Published',
      message: '${course.title} (${course.category}) is now available.',
      category: 'lecture',
    );
    await _storage.saveCourses(_courses);
    await _storage.saveAlerts(_alerts);
    notifyListeners();
  }

  Future<void> deleteCourse(Course course) async {
    _courses.removeWhere((c) => c.id == course.id);
    await _storage.saveCourses(_courses);
    notifyListeners();
  }

  Future<void> addLesson(Course course, Lesson lesson) async {
    course.lessons.add(lesson);
    _pushAlert(
      title: 'New Lecture in ${course.title}',
      message: '${lesson.title} (${lesson.type.label}) has been added.',
      category: 'lecture',
    );
    await _storage.saveCourses(_courses);
    await _storage.saveAlerts(_alerts);
    notifyListeners();
  }

  Future<void> updateLesson(
    Lesson lesson, {
    required String title,
    required LessonType type,
    required String notes,
    required int durationMinutes,
  }) async {
    lesson.title = title.trim();
    lesson.type = type;
    lesson.notes = notes.trim();
    lesson.durationMinutes = durationMinutes;
    await _storage.saveCourses(_courses);
    notifyListeners();
  }

  Future<void> deleteLesson(Course course, Lesson lesson) async {
    course.lessons.removeWhere((l) => l.id == lesson.id);
    await _storage.saveCourses(_courses);
    notifyListeners();
  }

  Future<void> toggleLessonDone(Lesson lesson) async {
    lesson.done = !lesson.done;
    await _storage.saveCourses(_courses);
    notifyListeners();
  }

  // -------------------- ASSIGNMENTS & GRADING CRUD --------------------

  Submission? mySubmission(Assignment assignment) {
    for (final s in assignment.submissions) {
      if (s.email == userEmail) return s;
    }
    return null;
  }

  Future<void> addAssignment({
    required String title,
    required String course,
    required String description,
    required String dueDate,
  }) async {
    final assignment = Assignment(
      id: 'asg_${DateTime.now().microsecondsSinceEpoch}',
      title: title.trim(),
      course: course,
      description: description.trim(),
      dueDate: dueDate,
      submissions: [],
    );
    _assignments.insert(0, assignment);
    _pushAlert(
      title: 'New Assignment: ${assignment.title}',
      message: '${assignment.course} • Due ${assignment.dueDate}',
      category: 'assignment',
    );
    await _storage.saveAssignments(_assignments);
    await _storage.saveAlerts(_alerts);
    notifyListeners();
  }

  Future<void> updateAssignment(
    Assignment assignment, {
    required String title,
    required String course,
    required String description,
    required String dueDate,
  }) async {
    assignment.title = title.trim();
    assignment.course = course;
    assignment.description = description.trim();
    assignment.dueDate = dueDate;
    await _storage.saveAssignments(_assignments);
    notifyListeners();
  }

  Future<void> deleteAssignment(Assignment assignment) async {
    _assignments.removeWhere((a) => a.id == assignment.id);
    await _storage.saveAssignments(_assignments);
    notifyListeners();
  }

  Future<void> submitAssignment(
    Assignment assignment, {
    required String note,
    String attachmentName = '',
  }) async {
    final existing = mySubmission(assignment);
    if (existing != null) {
      existing.note = note.trim();
      existing.attachmentName = attachmentName.trim();
    } else {
      assignment.submissions.add(
        Submission(
          id: 'sub_${DateTime.now().microsecondsSinceEpoch}',
          student: userName,
          email: userEmail,
          note: note.trim(),
          attachmentName: attachmentName.trim(),
        ),
      );
    }
    await _storage.saveAssignments(_assignments);
    notifyListeners();
  }

  Future<void> gradeSubmission(
    Assignment assignment,
    Submission submission, {
    required int marks,
    required String feedback,
  }) async {
    submission.marks = marks;
    submission.feedback = feedback.trim();
    submission.gradedAt = DateTime.now();

    _pushAlert(
      title: 'Assignment Graded: ${assignment.title}',
      message:
          '${submission.student} scored $marks/${assignment.maxMarks}. ${feedback.trim()}',
      category: 'grade',
    );

    await _storage.saveAssignments(_assignments);
    await _storage.saveAlerts(_alerts);
    notifyListeners();
  }

  // -------------------- STUDENTS / PUPILS CRUD --------------------

  Future<void> addPupil({
    required String name,
    required String email,
    String remarks = 'Enrolled in academy',
  }) async {
    _pupils.add(
      Pupil(
        id: 'pup_${DateTime.now().microsecondsSinceEpoch}',
        name: name.trim(),
        email: email.trim().toLowerCase(),
        presentSessions: 1,
        totalSessions: 1,
        progress: 0.1,
        remarks: remarks.trim(),
      ),
    );
    await _storage.savePupils(_pupils);
    notifyListeners();
  }

  Future<void> markPupilAttendance(Pupil pupil, {required bool present}) async {
    pupil.recordSession(present: present);
    await _storage.savePupils(_pupils);
    notifyListeners();
  }

  Future<void> updatePupilProgressAndRemarks(
    Pupil pupil, {
    required double progress,
    required String remarks,
  }) async {
    pupil.progress = progress.clamp(0.0, 1.0);
    pupil.remarks = remarks.trim();
    await _storage.savePupils(_pupils);
    notifyListeners();
  }

  // -------------------- STUDY NOTES CRUD --------------------

  Future<void> addStudyNote({
    required String title,
    required String reference,
    required String content,
    bool isPinned = false,
  }) async {
    _studyNotes.insert(
      0,
      StudyNote(
        id: 'note_${DateTime.now().microsecondsSinceEpoch}',
        userEmail: userEmail,
        title: title.trim(),
        reference: reference.trim(),
        content: content.trim(),
        isPinned: isPinned,
      ),
    );
    await _storage.saveStudyNotes(_studyNotes);
    notifyListeners();
  }

  Future<void> updateStudyNote(
    StudyNote note, {
    required String title,
    required String reference,
    required String content,
    bool? isPinned,
  }) async {
    note.title = title.trim();
    note.reference = reference.trim();
    note.content = content.trim();
    if (isPinned != null) note.isPinned = isPinned;
    note.updatedAt = DateTime.now();
    await _storage.saveStudyNotes(_studyNotes);
    notifyListeners();
  }

  Future<void> togglePinNote(StudyNote note) async {
    note.isPinned = !note.isPinned;
    note.updatedAt = DateTime.now();
    await _storage.saveStudyNotes(_studyNotes);
    notifyListeners();
  }

  Future<void> deleteStudyNote(StudyNote note) async {
    _studyNotes.removeWhere((n) => n.id == note.id);
    await _storage.saveStudyNotes(_studyNotes);
    notifyListeners();
  }

  // -------------------- ALERTS & SETTINGS --------------------

  void _pushAlert({
    required String title,
    required String message,
    required String category,
  }) {
    _alerts.insert(
      0,
      AlertItem(
        id: 'al_${DateTime.now().microsecondsSinceEpoch}',
        title: title,
        message: message,
        category: category,
      ),
    );
  }

  Future<void> markAlertRead(AlertItem alert) async {
    if (!alert.isRead) {
      alert.isRead = true;
      await _storage.saveAlerts(_alerts);
      notifyListeners();
    }
  }

  Future<void> markAllAlertsRead() async {
    for (final a in _alerts) {
      a.isRead = true;
    }
    await _storage.saveAlerts(_alerts);
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    _isDarkMode = value;
    await _storage.savePreferences(
      isDarkMode: _isDarkMode,
      arabicFontSize: _arabicFontSize,
    );
    notifyListeners();
  }

  Future<void> setArabicFontSize(double size) async {
    _arabicFontSize = size.clamp(18.0, 40.0);
    await _storage.savePreferences(
      isDarkMode: _isDarkMode,
      arabicFontSize: _arabicFontSize,
    );
    notifyListeners();
  }

  Future<void> resetAcademyDemoData() async {
    _courses = SeedData.defaultCourses();
    _assignments = SeedData.defaultAssignments();
    _pupils = SeedData.defaultPupils();
    _alerts = SeedData.defaultAlerts();
    await _storage.saveCourses(_courses);
    await _storage.saveAssignments(_assignments);
    await _storage.savePupils(_pupils);
    await _storage.saveAlerts(_alerts);
    notifyListeners();
  }
}
