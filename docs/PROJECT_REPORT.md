# Final Semester Project Report — Mobile Application Development (Project 2)

**Project Title:** Quran Learning App (Multi-Role Digital Madrasah & Al-Quran Explorer)  
**Framework & Language:** Flutter (`3.47.5`) / Dart (`3.13.4`)  
**Institution:** Riphah International University — Mobile Application Development

---

## 1. Project Title and Introduction

**Quran Learning App** is a cross-platform Flutter mobile application designed to modernize structured Quranic education for students and teachers. Building upon the initial Part 1 UI prototype, Project 2 transforms the application into a fully modular, persistent, API-connected educational platform supporting interactive Qaida & Tajweed books, lecture tracking, live Surah exploration via the **AlQuran Cloud API** with offline caching, end-to-end assignment submission and grading, attendance management, and personal study notes.

---

## 2. Problem Statement, Objectives, and Target Users

### 2.1 Problem Statement
Traditional online and hybrid Quran classes frequently rely on disconnected tools—PDFs shared over messaging apps, manual paper attendance registers, and unorganized voice-note submissions—making it difficult for students to track progress and for teachers to grade recitations and identify learners needing extra support.

### 2.2 Objectives
- Provide a unified mobile platform with dedicated **Student** and **Teacher** workflows.
- Deliver interactive digital course books and structured lecture checklists.
- Integrate a live Quran REST API with reliable offline caching so students can study even without continuous internet connectivity.
- Enable complete Create, Read, Update, and Delete (CRUD) data persistence across app restarts.
- Enforce strict client-side input validation, responsive layouts, and clear user feedback.

### 2.3 Target Users & Expected Benefits
- **Quran Students (Children & Adults):** Track lecture completion, read Qaida/Tajweed pages, explore Surahs with English translation, bookmark Ayahs into personal study notes, submit assignments, and view marks/feedback.
- **Quran Teachers / Instructors:** Publish courses and lectures, create assignments with deadlines, review and grade student submissions (`0–100`), mark session attendance, and flag students requiring extra practice.

---

## 3. Functional Requirements and Feature List

### 3.1 Core Features
1. **Role-Based Authentication (`AuthScreen`)**: Sign Up & Login for `Student` and `Teacher` roles with full form validation (`Validators`), deterministic password hashing, and persisted active session.
2. **Courses & Interactive Book Reader (`CoursesPage`, `BookReaderScreen`)**: Search and filter courses by category (`Foundation`, `Tajweed`, `Hifz`, `Tafseer`), open a 3D-animated book reader with adjustable Arabic font size, and navigate page by page.
3. **Course Lectures Management (`CourseDetailScreen`, `LessonScreen`)**: View lectures, mark completion (`DoneCrossFade`) for students, and add/edit/delete lectures for teachers.
4. **Live Al-Quran Explorer (`QuranExplorerScreen`, `SurahDetailScreen`)**: Fetch all 114 Surahs from `api.alquran.cloud/v1`, search by Surah name/number, filter Meccan/Medinan, inspect Arabic Uthmani + English Asad Ayahs, and bookmark verses into Study Notes.
5. **Assignments & Grading Workflow (`StudentTasksPage`, `TeacherTasksPage`, `SubmissionsScreen`)**: Teacher creates/edits/deletes assignments; student filters (`All`, `Pending`, `Submitted`, `Graded`) and submits/edits recitation notes; teacher grades (`0–100`) with feedback.
6. **Student Roster & Attendance (`StudentsPage`, `RecordPage`)**: Teacher marks `Present`/`Absent` attendance (dynamically recalculating percentages) and updates progress/remarks; student views attendance, average marks, and manages personal **Study Notes** (CRUD + pin/unpin).
7. **Automated Notifications (`AlertsPage`)**: Generates alerts automatically when new courses, lectures, assignments, or grades are saved, with unread badges and mark-as-read actions.
8. **Profile & Preferences (`ProfileSettingsScreen`)**: Edit display name, toggle Dark/Light theme, adjust Arabic script font size (`18–40 pt`), restore demo data, and logout safely.

---

## 4. Application Screen-Flow and Architecture Diagram

### 4.1 Screen-Flow Navigation Diagram
```mermaid
flowchart TD
    Auth["AuthScreen (Login / Sign Up + Role Card)"] -->|"Student Login"| ShellS["MainShell (Student: 5 Tabs)"]
    Auth -->|"Teacher Login"| ShellT["MainShell (Teacher: 4 Tabs)"]

    ShellS --> Courses["CoursesPage (Search & Filter)"]
    ShellS --> Quran["QuranExplorerScreen (Live API / Cache)"]
    ShellS --> STasks["StudentTasksPage (Pending / Submitted / Graded)"]
    ShellS --> Record["RecordPage (Analytics + Study Notes CRUD)"]
    ShellS --> Alerts["AlertsPage (Notifications)"]

    ShellT --> Courses
    ShellT --> Quran
    ShellT --> TTasks["TeacherTasksPage (Create / Edit / Delete)"]
    ShellT --> Roster["StudentsPage (Attendance & Support Flags)"]

    Courses -->|"Tap Card"| Book["BookReaderScreen (3D PageView)"]
    Book -->|"View Lectures"| Detail["CourseDetailScreen (Lectures / Students)"]
    Courses -->|"Lectures Button"| Detail
    Detail --> Lesson["LessonScreen (Notes + Complete + Bookmark)"]

    Quran -->|"Tap Surah"| Surah["SurahDetailScreen (Arabic + English + Bookmark)"]
    TTasks -->|"Tap Task"| Subs["SubmissionsScreen (Grade 0-100 & Feedback)"]

    ShellS -->|"Avatar Icon"| Profile["ProfileSettingsScreen (Theme / Font / Logout)"]
    ShellT -->|"Avatar Icon"| Profile
    Courses -->|"Quick Buttons"| Info["InfoScreen (Filtered Summary)"]
```

### 4.2 Layered Software Architecture
```mermaid
flowchart LR
    UI["Screens & Reusable Widgets (lib/screens, lib/widgets)"] --> State["AppState ChangeNotifier (lib/services/app_state.dart)"]
    UI --> API["QuranApiService (lib/services/quran_api_service.dart)"]
    State --> Storage["StorageService (lib/services/storage_service.dart)"]
    API --> Storage
    API --> Remote["AlQuran Cloud REST API"]
    Storage --> Prefs["SharedPreferences (JSON Persistence)"]
```

---

## 5. Complex Computing Problem Characteristics (CCPCs)

In accordance with **Section 6A**, three CCPCs are genuinely integrated into the problem analysis, architecture, implementation, and verification of this project:

### 5.1 CCPC1 — Range of Conflicting Requirements
- **Challenge:** The app must simultaneously provide instant offline availability, rich interactive animations (3D book reader, cross-fades), live external Quran data (114 Surahs with dual Arabic/English editions), and a clean uncluttered interface usable on both narrow mobile screens and wide tablets/desktops.
- **Analysis & Design Decision:** Evaluated requiring an always-online connection vs. bundling the entire 6,236-verse Quran JSON inside the APK (which bloats binary size and prevents live updates). Selected a hybrid **cache-first-on-failure** strategy (`QuranApiService` + `StorageService`) paired with responsive `LayoutBuilder` / breakpoint-driven navigation (`NavigationBar` vs. `NavigationRail`).
- **Implementation:** `QuranApiService` requests live data with a 10-second timeout, caches every fetched Surah list/detail in `SharedPreferences`, and falls back seamlessly to cached data or built-in `SeedData.fallbackSurahSummaries()` with a clear Retry banner. `MainShell` and `QuickButtonsRow` adapt dynamically to screen width.

### 5.2 CCPC3 — Depth of Knowledge Required
- **Challenge:** Designing reliable multi-entity local persistence, safe authentication without storing plaintext passwords, asynchronous HTTP error recovery, and 3D perspective transformations requires solid engineering principles beyond basic widget composition.
- **Analysis & Design Decision:** Separated concerns into Models (`toJson`/`fromJson`), Services (`StorageService`, `QuranApiService`, `AppState`), Utilities (`Validators` with FNV/DJB2 deterministic password hashing), and Presentation (`screens/`, `widgets/`). Added defensive JSON decoding in `StorageService._decodeList` so corrupted storage never crashes app startup.
- **Implementation:** `Validators.hashPassword` hashes credentials before `AppUser` persistence; `AppState` guarantees atomic state updates followed by asynchronous `SharedPreferences` writes; `BookReaderScreen` applies `Matrix4.identity()..setEntry(3, 2, 0.001)..rotateY(-angle)` inside `TweenAnimationBuilder`.

### 5.3 CCPC8 — Interdependence
- **Challenge:** Student and Teacher workflows share interdependent state: a teacher creating a course/lecture/assignment or grading a submission must immediately update student task statuses, average marks, progress percentages, attendance metrics, and unread notifications; similarly, bookmarking an Ayah in the Quran API Explorer must persist into the student's Study Notes.
- **Analysis & Design Decision:** Implemented a single reactive source of truth (`AppState extends ChangeNotifier`) wired via `ListenableBuilder` across all shells and detail screens, eliminating stale state between tabs.
- **Implementation:** `AppState.gradeSubmission` updates `Submission`, triggers `_pushAlert`, saves both assignments and alerts to `StorageService`, and calls `notifyListeners()`, updating `SubmissionsScreen`, `StudentTasksPage`, `RecordPage` average marks, and `MainShell` unread alert badge simultaneously.

### 5.4 CCPC Implementation and Evidence Matrix (Section 6A.3)

| Selected CCPC | Problem / Challenge | Analysis / Design Decision | Implementation in the Application | Evidence |
| :--- | :--- | :--- | :--- | :--- |
| **CCPC1 – Range of Conflicting Requirements** | Balancing live 114-Surah API access against offline reliability, binary size, and responsive mobile/tablet usability. | Chose remote AlQuran Cloud API with local JSON caching + minimal curated offline fallback + adaptive `NavigationBar`/`NavigationRail`. | `lib/services/quran_api_service.dart`, `lib/screens/quran/quran_explorer_screen.dart`, `lib/screens/shell/main_shell.dart` | Unit tests in `test/unit_test.dart` (`QuranApiService` live + offline cache fallback); `MainShell` responsive layout. |
| **CCPC3 – Depth of Knowledge Required** | Multi-entity JSON persistence, non-plaintext password storage, async HTTP timeout/error handling, and 3D page transforms. | Separated Models, Storage, API, Validators, and Reactive State; added defensive JSON fallback and `http.Client` DI for testing. | `lib/utils/validators.dart`, `lib/services/storage_service.dart`, `lib/models/*.dart`, `lib/screens/courses/book_reader_screen.dart` | `Validators` & `StorageService` persistence roundtrip unit tests in `test/unit_test.dart`; zero `flutter analyze` issues. |
| **CCPC8 – Interdependence** | Synchronizing dual-role state across courses, lectures, assignment submissions, grading, attendance, study notes, and alerts. | Centralized reactive `AppState` (`ChangeNotifier`) emitting cross-module updates and persisting every mutation atomically. | `lib/services/app_state.dart`, `lib/screens/teacher/submissions_screen.dart`, `lib/screens/student/record_page.dart`, `lib/screens/quran/surah_detail_screen.dart` | Widget tests in `test/widget_test.dart` verifying Ayah bookmark -> Study Notes & Teacher assignment creation -> UI sync; grading alert unit test. |

---

## 6. Description of Main Screens and Code Components

| Layer | Key Files | Responsibility |
| :--- | :--- | :--- |
| **Entry & Theme** | `lib/main.dart`, `lib/theme/app_theme.dart` | Initializes `StorageService`, `AppState`, and `QuranApiService`; applies Material 3 light/dark themes. |
| **Models** | `app_user.dart`, `course.dart`, `assignment.dart`, `pupil.dart`, `surah.dart`, `study_note.dart`, `alert_item.dart` | Strongly typed domain entities with `toJson()` / `fromJson()` serialization. |
| **Services** | `app_state.dart`, `storage_service.dart`, `quran_api_service.dart`, `seed_data.dart` | State management, JSON persistence, AlQuran Cloud REST client, and initial academic seed records. |
| **Utilities** | `validators.dart`, `formatters.dart`, `ui_helpers.dart` | Form validation rules, password hashing, date/percentage formatting, snackbars & confirmation dialogs. |
| **Widgets** | `animated_button.dart`, `auth_cross_fade.dart`, `book_cover.dart`, `dots_indicator.dart`, `empty_state.dart`, `input_field.dart`, `progress_bar.dart`, `quick_buttons_row.dart`, `role_card.dart`, `stat_card.dart`, `tap_effect.dart` | Reusable UI components eliminating duplication across Student and Teacher views. |
| **Screens** | `auth/`, `shell/`, `home/`, `courses/`, `quran/`, `student/`, `teacher/`, `common/` | 16 cohesive screens covering onboarding, navigation, learning, API reading, tasks, grading, attendance, and settings. |

---

## 7. Data Storage, CRUD Operations, and External Integration

- **Local Persistence (`SharedPreferences`)**: All user accounts, active session email, courses, lessons, assignments, student submissions, grades, pupil attendance, personal study notes, alerts, dark mode preference, Arabic font size, and cached Quran Surahs are serialized as JSON and restored automatically on startup.
- **Complete CRUD Coverage**:
  - **Create:** Sign up users, create courses, add lectures, create assignments, submit assignments, add students, create study notes/bookmarks.
  - **Read:** Load persisted academy data, filter/search courses/Surahs/students/tasks, view graded feedback, inspect live or cached Surahs.
  - **Update:** Edit profile name, edit lectures, edit assignments, update assignment submission notes, grade submissions (`0–100`), mark attendance, toggle lesson completion, pin/edit study notes, toggle dark mode & font size.
  - **Delete:** Delete courses, lectures, assignments, and study notes (each protected by a confirmation dialog).
- **External API Integration**: Uses the **AlQuran Cloud REST API** (`GET /v1/surah` and `GET /v1/surah/{number}/editions/quran-uthmani,en.asad`) with a 10-second timeout, automatic local caching, and offline fallback.

---

## 8. Testing Approach, Test Cases, and Results

Automated unit and widget tests were authored in `test/unit_test.dart` and `test/widget_test.dart` using `flutter_test`, `SharedPreferences.setMockInitialValues`, and `http/testing.dart` (`MockClient`).

| Test ID | Scope | Test Scenario | Expected Outcome | Status |
| :--- | :--- | :--- | :--- | :--- |
| **TC-01** | Unit (`Validators`) | Invalid & valid names, emails, strong passwords, confirmation match, marks `0–100`, password hashing | Invalid inputs rejected with clear messages; valid inputs return `null`; hash hides plaintext | Passed |
| **TC-02** | Unit (`AppState` + `StorageService`) | Sign up Teacher, login, role mismatch rejection, create course/lesson/assignment/note, toggle dark mode, re-initialize fresh `AppState` | All records and active session persist across simulated restart | Passed |
| **TC-03** | Unit (`AppState` Interdependence) | Student submits assignment -> Teacher grades `94` -> Teacher marks pupil absent | Average marks update to `94`, alert generated, pupil `totalSessions` increments | Passed |
| **TC-04** | Unit (`QuranApiService`) | Mock HTTP 200 `/surah` fetch followed by offline exception; HTTP 500 on Surah 1 detail | Network result caches Surahs; offline falls back to cache & built-in Al-Fatiha (7 ayahs) | Passed |
| **TC-05** | Widget (Student End-to-End) | Form validation on Sign Up -> Registration -> Login -> Dashboard -> Quran Explorer -> Ayah Bookmark -> Record Study Notes -> Tasks | All screens render without overflow, bookmark persists to Record tab, Tasks displays pending items | Passed |
| **TC-06** | Widget (Teacher End-to-End) | Login as Teacher -> Assignments tab -> Create Assignment -> Students tab -> Mark Present | New assignment appears immediately; attendance snackbar confirmation displayed | Passed |

### Verification Commands
- `flutter analyze`: **No issues found**.
- `flutter test`: **All 8 tests passed** (6 unit tests in `test/unit_test.dart` and 2 end-to-end widget tests in `test/widget_test.dart`).

---

## 9. Known Limitations and Future Enhancements

- **Audio Recording Upload:** Attachment selection currently stores metadata labels (`recitation_take1.m4a`, etc.) rather than recording live microphone audio via native audio plugins; integrating live audio recording and playback is planned for future work.
- **Cloud Multi-Device Sync:** Data currently persists locally per device using `SharedPreferences`; adding a cloud backend (such as Firebase Firestore / Cloud Storage) would allow real-time synchronization between separate Student and Teacher devices.

---

## 10. Screenshots Checklist (For Final Submission PDF/Report)

Attach screenshots captured from emulator/device for:
1. `AuthScreen` (Student/Teacher Login & Sign Up validation)
2. `CoursesPage` & `BookReaderScreen` (3D page view)
3. `QuranExplorerScreen` & `SurahDetailScreen`
4. `StudentTasksPage` & `RecordPage` (Study Notes)
5. `TeacherTasksPage`, `SubmissionsScreen` (Grading), & `StudentsPage` (Attendance)
6. `ProfileSettingsScreen` (Dark Mode & Arabic Font Size preview)

---

## 11. References and Acknowledgements

1. **Flutter Documentation:** https://docs.flutter.dev/
2. **AlQuran Cloud Public REST API:** https://alquran.cloud/api
3. **shared_preferences Package:** https://pub.dev/packages/shared_preferences
4. **http Package:** https://pub.dev/packages/http
5. **Riphah International University — Final Semester Project Guidelines (MAD Project 2)**
