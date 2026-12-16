# Quran Learning App (Flutter — Project 2)

A modular, multi-role **Quran Learning & Academy Management** mobile application built with **Flutter** and **Material 3**. It enables **Students** and **Teachers** to manage Quranic courses, study interactive Tajweed/Qaida books, browse all 114 Surahs via the **AlQuran Cloud REST API** with offline caching, submit and grade recitation assignments, track attendance, and maintain persistent personal study notes.

---

## Key Features

### Dual-Role Experience (Student & Teacher)
- **Validated Authentication & Session Persistence**: Role-based Sign Up and Login (`Student` / `Teacher`), deterministic password hashing, inline `Form` validation, and automatic session restoration across app restarts.
- **Interactive Digital Book Reader**: 3D perspective page-opening transition, swipeable `PageView`, adjustable Arabic script font size (`18–40 pt`), and direct navigation to course lectures.
- **Live Al-Quran Explorer (API + Offline Fallback)**: Integrates the public **AlQuran Cloud API** (`https://api.alquran.cloud/v1`) to fetch all 114 Surahs (`quran-uthmani` Arabic + `en.asad` English translation), search by name/number, filter by Meccan/Medinan revelation, cache responses locally in `SharedPreferences`, and fall back cleanly to built-in offline Surahs when disconnected.
- **Complete CRUD Workflows**:
  - **Teacher**: Create/delete courses, add/edit/delete lectures, create/edit/delete assignments with due-date picker, review student submissions & grade (`0–100`) with feedback, mark student attendance (`Present`/`Absent`), and update student remarks/progress.
  - **Student**: Track lecture completion, submit/edit assignments with recitation notes and attachment labels, inspect grades & teacher feedback, view attendance/certificates/analytics, and create/edit/pin/delete personal **Study Notes & Ayah Bookmarks**.
- **Cross-Module Alerts & Notifications**: Automatically generates unread notifications when courses, lectures, assignments, or grades are published.
- **Responsive & Accessible UI**: Adaptive Material 3 Light and Dark themes, mobile `NavigationBar` (< `760 px`) and tablet/desktop `NavigationRail` (>= `760 px`).

---

## Technologies & Packages Used

- **Framework**: Flutter `3.47.5` (Dart `3.13.4`, Material 3)
- **Local Persistence**: [`shared_preferences`](https://pub.dev/packages/shared_preferences) (`^2.2.2`)
- **HTTP Networking**: [`http`](https://pub.dev/packages/http) (`^1.7.0`)
- **External API**: [AlQuran Cloud API](https://alquran.cloud/api) (public, no API key required)
- **Icons**: `cupertino_icons` (`^1.0.8`) and Flutter Material Icons

---

## Project Architecture

```text
lib/
├── main.dart                                # App entry point, dependency wiring, theme switching
├── theme/
│   └── app_theme.dart                       # AppColors, lightTheme, darkTheme (Material 3)
├── models/
│   ├── alert_item.dart                      # Notification / alert model + JSON serialization
│   ├── app_user.dart                        # UserRole enum & AppUser model with password verification
│   ├── assignment.dart                      # Assignment & Submission models + JSON serialization
│   ├── course.dart                          # Course, Lesson, LessonType & BookPageContent models
│   ├── pupil.dart                           # Student roster & attendance model
│   ├── study_note.dart                      # Personal Quran study notes & bookmarks model
│   └── surah.dart                           # SurahSummary, AyahItem & SurahDetail API models
├── services/
│   ├── app_state.dart                       # ChangeNotifier managing auth, CRUD, analytics & state
│   ├── quran_api_service.dart               # AlQuran Cloud HTTP client + local cache & offline fallback
│   ├── seed_data.dart                       # Initial courses, pupils, assignments, alerts & fallback Surahs
│   └── storage_service.dart                 # SharedPreferences JSON storage wrapper
├── utils/
│   ├── formatters.dart                      # Date, relative-time, and percentage formatters
│   ├── ui_helpers.dart                      # Snackbars, confirmation dialogs, and AppBar builder
│   └── validators.dart                      # Form validators & deterministic password hash helper
├── widgets/
│   ├── animated_button.dart                 # Reusable animated CTA button with loading/disabled state
│   ├── auth_cross_fade.dart                 # AnimatedCrossFade auth forms & DoneCrossFade toggle
│   ├── book_cover.dart                      # Stylized course book cover component
│   ├── dots_indicator.dart                  # Animated page indicator dots
│   ├── empty_state.dart                     # Empty & offline-error state placeholder widget
│   ├── input_field.dart                     # Validated TextFormField with password visibility toggle
│   ├── progress_bar.dart                    # Tween-animated linear progress bar
│   ├── quick_buttons_row.dart               # Responsive quick-summary action wrap
│   ├── role_card.dart                       # Animated Student/Teacher role selector card
│   ├── stat_card.dart                       # Dashboard KPI metric card
│   └── tap_effect.dart                      # Scale tap feedback & popIn entrance animation
└── screens/
    ├── auth/auth_screen.dart                # Role selection, Login & Sign Up screen
    ├── common/
    │   ├── info_screen.dart                 # Filtered summary list screen
    │   └── profile_settings_screen.dart     # Profile edit, Dark Mode, Arabic font slider, reset & logout
    ├── courses/
    │   ├── book_reader_screen.dart          # 3D-opening digital book reader
    │   ├── course_detail_screen.dart        # Lectures & Students tabs + Teacher lesson CRUD
    │   └── lesson_screen.dart               # Lecture reader + completion toggle + quick study note
    ├── home/courses_page.dart               # Courses dashboard with search, category filter & Create Course
    ├── quran/
    │   ├── quran_explorer_screen.dart       # Live 114-Surah explorer with search & revelation filter
    │   └── surah_detail_screen.dart         # Arabic Uthmani + English Asad translation & bookmarking
    ├── shell/main_shell.dart                # Responsive NavigationBar / NavigationRail shell
    ├── student/
    │   ├── alerts_page.dart                 # Notification feed & read/unread tracking
    │   ├── record_page.dart                 # Student KPIs, Study Notes CRUD & graded marks
    │   └── student_tasks_page.dart          # Task filters, submission bottom sheet & feedback viewer
    └── teacher/
        ├── students_page.dart               # Roster search, attendance marking & progress updates
        ├── submissions_screen.dart          # Submission list & 0–100 grading dialog
        └── teacher_tasks_page.dart          # Assignment CRUD & submission counter
```

---

## Setup & Run Instructions

1. **Prerequisites**:
   - Flutter SDK (`>= 3.47.x`, Dart `>= 3.13.x`)
   - Android Studio / VS Code with an Android emulator, physical device, Chrome, or Windows desktop target.
2. **Install dependencies**:
   ```bash
   flutter pub get
   ```
3. **Run static analysis & tests**:
   ```bash
   flutter analyze
   flutter test
   ```
4. **Run the application**:
   ```bash
   flutter run
   ```

### Deploy to Vercel

The root `vercel.json` configures Vercel to build the Flutter web app and publish
`build/web`. The build script downloads the pinned Flutter SDK and verifies its
SHA-256 checksum before building.

Connect the repository to Vercel and deploy the `main` branch. Vercel will run
the configured build command on each deployment.

---

## Third-Party Acknowledgements

- **AlQuran Cloud REST API** (`https://api.alquran.cloud/v1`): Public Quran text (`quran-uthmani`) and English translation (`en.asad`) endpoints.
- **Flutter & Dart Packages**: `shared_preferences`, `http`, `cupertino_icons`, and `flutter_lints`.
- **UI Icons**: Material Design Icons bundled with Flutter.
