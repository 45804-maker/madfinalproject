import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'animated_container_widget.dart';
import 'animated_cross_fade_widget.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await store.load();
  runApp(const QuranApp());
}

class QuranApp extends StatelessWidget {
  const QuranApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quran Learning App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: green, secondary: gold, surface: bg),
        scaffoldBackgroundColor: bg,
      ),
      home: const FrontScreen(),
    );
  }
}

// ======================= FRONT SCREEN =======================
// Ek hi screen mein: header + role choose karna + Login / Sign Up
class FrontScreen extends StatefulWidget {
  const FrontScreen({super.key});

  @override
  State<FrontScreen> createState() => _FrontScreenState();
}

class _FrontScreenState extends State<FrontScreen> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passController = TextEditingController();
  final confirmController = TextEditingController();

  bool isTeacher = false;
  bool showLogin = true;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passController.dispose();
    confirmController.dispose();
    super.dispose();
  }

  void submit() {
    final role = isTeacher ? 'Teacher' : 'Student';
    final email = emailController.text.trim().toLowerCase();

    if (showLogin) {
      // ----- Login -----
      final error = validateEmail(email) ?? (passController.text.isEmpty ? 'Please enter your password' : null);
      if (error != null) return showMessage(context, error);

      final loginError = store.login(email, passController.text, role);
      if (loginError != null) return showMessage(context, loginError);

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => isTeacher ? const TeacherHome() : const StudentHome()),
            (route) => false,
      );
    } else {
      // ----- Sign Up -----
      final error = validateName(nameController.text) ??
          validateEmail(email) ??
          validatePassword(passController.text) ??
          (confirmController.text != passController.text ? 'Passwords do not match' : null);
      if (error != null) return showMessage(context, error);

      final signUpError = store.signUp(AppUser(role, nameController.text.trim(), email, passController.text));
      if (signUpError != null) return showMessage(context, signUpError);

      showMessage(context, 'Account created! Please login.');
      setState(() {
        showLogin = true;
        passController.clear();
        confirmController.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final role = isTeacher ? 'Teacher' : 'Student';

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: grad),
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            child: Column(
              children: [
                // Sign Up se wapas Login par jane ka back button
                SizedBox(
                  height: 44,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: showLogin
                        ? null
                        : TapEffect(
                      onTap: () => setState(() => showLogin = true),
                      child: const Padding(
                        padding: EdgeInsets.all(12),
                        child: Icon(Icons.arrow_back, color: Colors.white),
                      ),
                    ),
                  ),
                ),

                // ---------- 1. HEADER ----------
                SizedBox(
                  height: 176,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        popIn(
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: gold, width: 2),
                            ),
                            child: const CircleAvatar(
                              radius: 38,
                              backgroundColor: Colors.white24,
                              child: Icon(Icons.menu_book_rounded, size: 40, color: Colors.white),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Quran Learning App',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Learn the Quran with qualified teachers, anywhere in the world.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ),

                // ---------- 2. ROLE + 3. LOGIN / SIGN UP ----------
                Container(
                  width: double.infinity,
                  constraints: BoxConstraints(minHeight: screenHeight - 260),
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 30),
                  decoration: const BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                  ),
                  child: Column(
                    children: [
                      const Text('Continue as', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: RoleCard('Student', Icons.school, !isTeacher, () => setState(() => isTeacher = false)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: RoleCard('Teacher', Icons.person_pin, isTeacher, () => setState(() => isTeacher = true)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 1500),
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: green),
                        child: Text('$role ${showLogin ? "Login" : "Sign Up"}'),
                      ),
                      const SizedBox(height: 14),

                      // AnimatedCrossFade: Login aur Sign Up form ek dusre mein fade hote hain
                      AuthCrossFade(
                        showLogin: showLogin,
                        name: nameController,
                        email: emailController,
                        pass: passController,
                        confirm: confirmController,
                      ),
                      const SizedBox(height: 14),
                      AnimatedButton(showLogin ? 'Login' : 'Create Account', submit),
                      const SizedBox(height: 8),
                      TapEffect(
                        onStart: () => setState(() => showLogin = !showLogin),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 1500),
                            style: const TextStyle(color: green, fontWeight: FontWeight.w600),
                            child: Text(
                              showLogin ? "Don't have an account? Sign up" : 'Already have an account? Login',
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ======================= MODELS =======================
class AppUser {
  final String role, name, email, password;
  AppUser(this.role, this.name, this.email, this.password);

  // User ko text mein badalna (save karne ke liye)
  String encode() => jsonEncode([role, name, email, password]);

  // Text se wapas User banana
  static AppUser decode(String text) {
    final list = jsonDecode(text) as List;
    return AppUser(list[0], list[1], list[2], list[3]);
  }
}

class Submission {
  final String student, email, note;
  int? marks;
  String? feedback;
  Submission(this.student, this.email, this.note, {this.marks, this.feedback});
}

class Assignment {
  final String title, course, dueDate;
  final List<Submission> submissions;
  Assignment(this.title, this.course, this.dueDate, this.submissions);
}

class Lesson {
  final String title, type, text; // type: lecture / pdf / lesson
  bool done;
  Lesson(this.title, this.type, {this.text = 'Lesson notes will appear here.', this.done = false});
}

class Course {
  final String title, teacher;
  final int students;
  final List<Lesson> lessons;
  final Color color1, color2; // book cover ke colours
  final IconData icon; // book cover ka icon
  final List<List<String>> pages; // book ke pages: [heading, arabic, text]

  Course(
      this.title,
      this.teacher,
      this.students,
      this.lessons, {
        required this.color1,
        required this.color2,
        required this.icon,
        required this.pages,
      });

  double get progress {
    if (lessons.isEmpty) return 0;
    final doneCount = lessons.where((l) => l.done).length;
    return doneCount / lessons.length;
  }
}

class Pupil {
  final String name;
  final int attendance;
  final double progress;
  Pupil(this.name, this.attendance, this.progress);
}

// ======================= STORE (app ka data) =======================
class Store extends ChangeNotifier {
  List<AppUser> users = [];
  AppUser? user; // jo abhi login hai
  SharedPreferences? prefs;

  Future<void> load() async {
    prefs = await SharedPreferences.getInstance();
    final saved = prefs!.getStringList('users') ?? [];
    users = saved.map(AppUser.decode).toList();
  }

  String? signUp(AppUser newUser) {
    if (users.any((u) => u.email == newUser.email)) {
      return 'This email is already registered. Please login.';
    }
    users.add(newUser);
    prefs?.setStringList('users', users.map((u) => u.encode()).toList());
    return null;
  }

  String? login(String email, String password, String role) {
    final matches = users.where((u) => u.email == email).toList();
    if (matches.isEmpty) return 'No account found. Please sign up first.';
    if (matches.first.role != role) return 'This email is registered as a ${matches.first.role}.';
    if (matches.first.password != password) return 'Incorrect password.';
    user = matches.first;
    return null;
  }

  void logout() => user = null;

  String get me => user?.name ?? '';
  String get email => user?.email ?? '';

  final courses = [
    Course(
      'Noorani Qaida',
      'Teacher Usman',
      24,
      [
        Lesson('Lesson 1: Huroof Mufradat', 'lecture',
            text: 'Single letters: learn the shape and sound of every Arabic letter.', done: true),
        Lesson('Lesson 2: Huroof Murakkabat', 'pdf',
            text: 'Joined letters: learn how letters change shape at the start, middle and end of a word.'),
        Lesson('Lesson 3: Harakat', 'lecture',
            text: 'Fatha, Kasra and Damma: the three short vowel signs.'),
      ],
      color1: green,
      color2: light,
      icon: Icons.auto_stories,
      pages: [
        ['Huroof Mufradat', 'ا ب ت ث ج ح خ د ذ ر ز', 'Arabic has 29 letters. Learn each letter by its shape and by the sound it makes.'],
        ['Harakat', 'بَ  بِ  بُ', 'Fatha gives an "a" sound, Kasra an "i" sound and Damma a "u" sound.'],
        ['Tanween', 'بً  بٍ  بٌ', 'Tanween is a double vowel that adds an "n" sound at the end of a word.'],
        ['Sukoon', 'اَبْ  اِبْ  اُبْ', 'Sukoon means the letter carries no vowel. Stop gently on it.'],
      ],
    ),
    Course(
      'Tajweed Basics',
      'Teacher Asim',
      18,
      [
        Lesson('Makharij al-Huroof', 'lecture',
            text: 'Makharij are the points of articulation of every letter.'),
        Lesson('Rules of Noon Sakinah', 'pdf',
            text: 'Four rules: Izhar, Idgham, Iqlab and Ikhfa. Practise each with your teacher.'),
        Lesson('Madd and its types', 'lesson',
            text: 'Madd means elongation. Natural Madd is held for two counts.'),
      ],
      color1: Color(0xFF1E3A8A),
      color2: Color(0xFF3B82F6),
      icon: Icons.record_voice_over,
      pages: [
        ['Makharij', 'ء ه ع ح غ خ', 'The throat has three places of articulation: the deep, the middle and the upper throat.'],
        ['Noon Sakinah', 'إِظْهَار  إِدْغَام  إِقْلَاب  إِخْفَاء', 'Four rules: Izhar, Idgham, Iqlab and Ikhfa. Each one depends on the letter that follows the noon.'],
        ['Madd', 'قَالَ  قِيلَ  يَقُولُ', 'Natural Madd is held for two counts. It comes from alif, ya and waw.'],
        ['Qalqalah', 'ق ط ب ج د', 'These five letters bounce slightly when they carry a sukoon.'],
      ],
    ),
    Course(
      'Surah Memorization',
      'Teacher Ayesha',
      12,
      [
        Lesson('Surah Al-Fatiha', 'lecture',
            text: 'Learn Surah Al-Fatiha verse by verse with correct pronunciation.'),
        Lesson('Surah Al-Ikhlas', 'lecture',
            text: 'Learn Surah Al-Ikhlas and revise it daily until it is memorized.'),
      ],
      color1: Color(0xFF7C2D12),
      color2: Color(0xFFEA580C),
      icon: Icons.bookmark,
      pages: [
        ['Surah Al-Fatiha', 'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ', 'The opening chapter of the Quran has 7 verses. Learn it verse by verse.'],
        ['Surah Al-Ikhlas', 'قُلْ هُوَ اللَّهُ أَحَدٌ', 'A short chapter of 4 verses about the oneness of Allah.'],
        ['How to memorize', '', 'Listen carefully, repeat after your teacher, revise daily and recite in your prayer.'],
      ],
    ),
  ];

  final pupils = [
    Pupil('Fatima Noor', 97, 0.85),
    Pupil('Bilal Hussain', 80, 0.45),
    Pupil('Maryam Ali', 88, 0.6),
    Pupil('Hamza Tariq', 91, 0.7),
  ];

  final assignments = [
    Assignment('Recite Surah Al-Fatiha', 'Tajweed Basics', '25/10/2026', [
      Submission('Fatima Noor', 'f@x.com', 'Recitation uploaded', marks: 92, feedback: 'Mashallah, beautiful!'),
      Submission('Bilal Hussain', 'b@x.com', 'Recitation uploaded'),
    ]),
    Assignment('Write Huroof Mufradat', 'Noorani Qaida', '28/10/2026', []),
    Assignment('Memorize Surah Al-Ikhlas', 'Surah Memorization', '02/11/2026', []),
  ];

  void addLesson(Course course, Lesson lesson) {
    course.lessons.add(lesson);
    notifyListeners();
  }

  void addAssignment(Assignment assignment) {
    assignments.insert(0, assignment);
    notifyListeners();
  }

  void submitAssignment(Assignment assignment, String note) {
    assignment.submissions.add(Submission(me, email, note));
    notifyListeners();
  }

  void gradeSubmission(Submission submission, int marks, String feedback) {
    submission.marks = marks;
    submission.feedback = feedback;
    notifyListeners();
  }

  void markDone(Lesson lesson) {
    if (!lesson.done) {
      lesson.done = true;
      notifyListeners();
    }
  }

  // Is student ki apni submission (agar di ho)
  Submission? mySubmission(Assignment assignment) {
    for (final s in assignment.submissions) {
      if (s.email == email) return s;
    }
    return null;
  }

  int get completedLessons {
    int total = 0;
    for (final course in courses) {
      total += course.lessons.where((l) => l.done).length;
    }
    return total;
  }
}

final store = Store();

// ======================= HELPER FUNCTIONS =======================

// Store change ho to ye widget dobara build hota hai
Widget listenToStore(Widget Function() build) {
  return ListenableBuilder(
    listenable: store,
    builder: (context, child) => build(),
  );
}

String lessonTypeName(String type) {
  if (type == 'lecture') return 'Lecture';
  if (type == 'pdf') return 'PDF notes';
  return 'Reading';
}

void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
  );
}

// ======================= VALIDATORS =======================
String? validateName(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return 'Please enter your full name';
  if (text.length < 3) return 'Name must be at least 3 characters';
  if (!RegExp(r"^[A-Za-z .'-]+$").hasMatch(text)) return 'Name can contain letters only';
  return null;
}

String? validateEmail(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return 'Please enter your email';
  if (!RegExp(r'^[\w.+-]+@gmail\.com$').hasMatch(text)) return 'Use a valid @gmail.com email';
  return null;
}

String? validatePassword(String? value) {
  final text = value ?? '';
  if (text.isEmpty) return 'Please enter a password';
  if (text.length < 8) return 'Password needs at least 8 characters';
  if (!RegExp(r'[A-Z]').hasMatch(text)) return 'Add at least one uppercase letter';
  if (!RegExp(r'[a-z]').hasMatch(text)) return 'Add at least one lowercase letter';
  if (!RegExp(r'[0-9]').hasMatch(text)) return 'Add at least one number';
  return null;
}

// ======================= SMALL WIDGETS =======================

/// Course ki book ki picture (har course ka alag rang aur icon).
class BookCover extends StatelessWidget {
  final Course course;
  final double size; // width

  const BookCover(this.course, {super.key, this.size = 100});

  @override
  Widget build(BuildContext context) {
    final isBig = size >= 90;

    return Container(
      width: size,
      height: size * 1.3,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [course.color1, course.color2],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(4),
          bottomLeft: Radius.circular(4),
          topRight: Radius.circular(12),
          bottomRight: Radius.circular(12),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(60),
            blurRadius: size * 0.12,
            offset: Offset(size * 0.04, size * 0.06),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // book ki spine
          Container(
            width: size * 0.09,
            decoration: BoxDecoration(
              color: Colors.black.withAlpha(60),
              borderRadius: const BorderRadius.horizontal(left: Radius.circular(4)),
            ),
          ),
          Expanded(
            child: Container(
              margin: EdgeInsets.all(size * 0.07),
              decoration: BoxDecoration(
                border: Border.all(color: gold, width: isBig ? 1.5 : 1),
                borderRadius: BorderRadius.circular(6),
              ),

              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(course.icon, color: gold, size: size * 0.28),
                  if (isBig) ...[
                    SizedBox(height: size * 0.06),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: size * 0.05),
                      child: Text(
                        course.title,
                        textAlign: TextAlign.center,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: size * 0.1,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    SizedBox(height: size * 0.05),
                    Container(width: size * 0.25, height: 2, color: gold),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Progress bar jo ahista ahista bharti hai.
class ProgressBar extends StatelessWidget {
  final double value;
  final double height;
  final Color color;

  const ProgressBar(this.value, this.color, {super.key, this.height = 8});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value),
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeOut,
      builder: (context, animatedValue, child) {
        return LinearProgressIndicator(
          value: animatedValue,
          minHeight: height,
          borderRadius: BorderRadius.circular(8),
          color: color,
          backgroundColor: color.withAlpha(30),
        );
      },
    );
  }
}

/// Screen khulte hi widget chhota se bada hokar aata hai.
Widget popIn(Widget child) {
  return TweenAnimationBuilder<double>(
    tween: Tween(begin: 0.6, end: 1),
    duration: const Duration(milliseconds: 600),
    curve: Curves.easeOutBack,
    builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
    child: child,
  );
}

// ======================= APP BAR + MAIN SHELL =======================
AppBar buildAppBar(
    BuildContext context,
    String title, {
      bool showBack = true,
      VoidCallback? onBack,
      Color color = green,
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
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
    backgroundColor: color,
    foregroundColor: Colors.white,
    actions: actions,
    bottom: bottom,
  );
}

// Bottom bar ka ek tab
class NavTab {
  final String label;
  final IconData icon;
  final Widget page;
  final Widget? fab;
  NavTab(this.label, this.icon, this.page, {this.fab});
}

class Shell extends StatefulWidget {
  final String title;
  final List<NavTab> tabs;
  const Shell({super.key, required this.title, required this.tabs});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int selectedTab = 0;

  void askLogout() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Logout'),
        content: Text('${store.me}\n${store.email}\n\nAre you sure you want to logout?'),
        actions: [
          AnimatedButton('Cancel', () => Navigator.pop(dialogContext), width: 100, height: 44),
          AnimatedButton('Logout', () {
            store.logout();
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const FrontScreen()),
                  (route) => false,
            );
          }, width: 100, height: 44),
        ],
      ),
    );
  }

  // Back dabane par: pehle pehle tab par wapas, phir logout ka sawal
  void goBack() {
    if (selectedTab != 0) {
      setState(() => selectedTab = 0);
    } else {
      askLogout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentTab = widget.tabs[selectedTab];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) goBack();
      },
      child: Scaffold(
        appBar: buildAppBar(
          context,
          widget.title,
          onBack: goBack,
          actions: [
            TapEffect(
              onTap: askLogout,
              child: CircleAvatar(
                backgroundColor: gold,
                child: Text(
                  store.me.isEmpty ? '?' : store.me[0].toUpperCase(),
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
        ),

        // Tab badalte waqt smooth fade
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: KeyedSubtree(key: ValueKey(selectedTab), child: currentTab.page),
        ),
        floatingActionButton: currentTab.fab,

        // Neeche ka navigation bar
        bottomNavigationBar: Container(
          color: Colors.white,
          padding: const EdgeInsets.all(8),
          child: SafeArea(
            top: false,
            child: Row(
              children: [
                for (int i = 0; i < widget.tabs.length; i++)
                  Expanded(
                    child: TapEffect(
                      onStart: () => setState(() => selectedTab = i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: i == selectedTab ? green.withAlpha(35) : Colors.transparent,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        // mainAxisSize.min: bar poori screen ki height nahi leti
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(widget.tabs[i].icon, color: i == selectedTab ? green : Colors.grey),
                            Text(
                              widget.tabs[i].label,
                              style: TextStyle(
                                fontSize: 11,
                                color: i == selectedTab ? green : Colors.grey,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class StudentHome extends StatelessWidget {
  const StudentHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Shell(
      title: 'Quran Learning',
      tabs: [
        NavTab('Courses', Icons.menu_book, const CoursesPage(isTeacher: false)),
        NavTab('Tasks', Icons.assignment, const StudentTasks()),
        NavTab('Record', Icons.bar_chart, const RecordPage()),
        NavTab('Alerts', Icons.notifications, const AlertsPage()),
      ],
    );
  }
}

class TeacherHome extends StatelessWidget {
  const TeacherHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Shell(
      title: 'Teacher Dashboard',
      tabs: [
        NavTab('Courses', Icons.menu_book, const CoursesPage(isTeacher: true)),
        NavTab(
          'Assignments',
          Icons.assignment,
          const TeacherTasks(),
          fab: Builder(
            builder: (context) => AnimatedButton(
              'New',
                  () => showNewAssignmentDialog(context),
              icon: Icons.add,
              width: 120,
              height: 48,
            ),
          ),
        ),
        NavTab('Students', Icons.groups, const StudentsPage()),
      ],
    );
  }
}

// ======================= COURSES PAGE =======================
class CoursesPage extends StatelessWidget {
  final bool isTeacher;
  const CoursesPage({super.key, required this.isTeacher});

  @override
  Widget build(BuildContext context) {
    return listenToStore(() {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Welcome box
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(gradient: grad, borderRadius: BorderRadius.circular(20)),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Assalamu Alaikum,', style: TextStyle(color: Colors.white70)),
                      Text(
                        store.me,
                        style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        isTeacher
                            ? '${store.courses.length} courses • ${store.pupils.length} students'
                            : '${store.completedLessons} lectures completed',
                        style: const TextStyle(color: gold, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.auto_stories, color: Colors.white24, size: 64),
              ],
            ),
          ),
          const SizedBox(height: 16),
          QuickButtonsRow(isTeacher ? teacherCourseButtons : studentCourseButtons),
          const SizedBox(height: 16),
          Text(
            isTeacher ? 'My Courses' : 'Enrolled Courses',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),

          // Course cards
          for (final course in store.courses)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: TapEffect(
                changeColor: true,
                radius: 18,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => BookScreen(course: course, isTeacher: isTeacher)),
                ),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(12),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      BookCover(course, size: 54),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(course.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
                            Text(
                              isTeacher
                                  ? '${course.students} students • ${course.lessons.length} lessons'
                                  : '${course.teacher} • ${course.lessons.length} lessons',
                              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                            ),
                            if (!isTeacher) ...[
                              const SizedBox(height: 10),
                              ProgressBar(course.progress, green),
                              const SizedBox(height: 4),
                              Text(
                                '${(course.progress * 100).round()}% complete',
                                style: const TextStyle(fontSize: 12),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                ),
              ),
            ),
        ],
      );
    });
  }
}

// ======================= QUICK BUTTONS + INFO PAGES =======================
// Har section mein 2-3 buttons hain. Click par related list wala page khulta hai.

class InfoItem {
  final String title, subtitle;
  final IconData icon;
  const InfoItem(this.title, this.subtitle, this.icon);
}

class QuickButton {
  final String label, title;
  final IconData icon;
  final List<InfoItem> Function() getItems;
  const QuickButton(this.label, this.title, this.icon, this.getItems);
}

class QuickButtonsRow extends StatelessWidget {
  final List<QuickButton> buttons;
  const QuickButtonsRow(this.buttons, {super.key});

  static const pageColors = [green, Color(0xFF1565C0), Color(0xFF8E24AA)];

  @override
  Widget build(BuildContext context) {
    final halfWidth = (MediaQuery.of(context).size.width - 32 - 10) / 2;

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (int i = 0; i < buttons.length; i++)
          AnimatedButton(
            buttons[i].label,
                () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => InfoScreen(buttons[i], pageColors[i % 3])),
            ),
            icon: buttons[i].icon,
            // teesra button (ya sirf ek button) poori width leta hai
            width: (i == 2 || buttons.length == 1) ? halfWidth * 2 + 10 : halfWidth,
            height: 48,
            startColor: i,
          ),
      ],
    );
  }
}

class InfoScreen extends StatelessWidget {
  final QuickButton button;
  final Color color;
  const InfoScreen(this.button, this.color, {super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppBar(context, button.title, color: color),
      body: listenToStore(() {
        final items = button.getItems();

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Upar wala rangeen box
            popIn(
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [color, color.withAlpha(170)]),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Icon(button.icon, color: Colors.white, size: 44),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            button.title,
                            style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                          Text('${items.length} items', style: const TextStyle(color: Colors.white70)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (items.isEmpty)
              const Padding(
                padding: EdgeInsets.all(30),
                child: Center(child: Text('Nothing here yet')),
              ),
            for (final item in items)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: TapEffect(
                  changeColor: true,
                  child: Card(
                    margin: EdgeInsets.zero,
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: color.withAlpha(30),
                        child: Icon(item.icon, color: color),
                      ),
                      title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(item.subtitle),
                    ),
                  ),
                ),
              ),
          ],
        );
      }),
    );
  }
}

// Saare lessons ki list (onlyPending true ho to sirf adhoore lessons)
List<InfoItem> lessonItems(bool onlyPending) {
  final items = <InfoItem>[];
  for (final course in store.courses) {
    for (final lesson in course.lessons) {
      if (!onlyPending || !lesson.done) {
        items.add(InfoItem(lesson.title, course.title, Icons.menu_book));
      }
    }
  }
  return items;
}

// Student ke tasks ki list (test se pata chalta hai konsa task dikhana hai)
List<InfoItem> taskItems(
    bool Function(Submission?) test,
    String Function(Assignment, Submission?) subtitle,
    IconData icon,
    ) {
  final items = <InfoItem>[];
  for (final assignment in store.assignments) {
    final mine = store.mySubmission(assignment);
    if (test(mine)) {
      items.add(InfoItem(assignment.title, subtitle(assignment, mine), icon));
    }
  }
  return items;
}

// ---------- Student ke buttons ----------
final studentCourseButtons = <QuickButton>[
  QuickButton('My Progress', 'My Progress', Icons.trending_up, () {
    return [
      for (final c in store.courses)
        InfoItem(
          c.title,
          '${c.lessons.where((l) => l.done).length}/${c.lessons.length} lectures • ${(c.progress * 100).round()}% complete',
          c.icon,
        ),
    ];
  }),
  QuickButton('Teachers', 'My Teachers', Icons.person, () {
    return [for (final c in store.courses) InfoItem(c.teacher, c.title, Icons.person)];
  }),
  QuickButton('Next Lessons', 'Next Lessons', Icons.play_lesson, () => lessonItems(true)),
];

final studentTaskButtons = <QuickButton>[
  QuickButton('Pending', 'Pending Tasks', Icons.pending_actions, () {
    return taskItems((s) => s == null, (a, s) => '${a.course} • Due ${a.dueDate}', Icons.pending_actions);
  }),
  QuickButton('Submitted', 'Submitted Tasks', Icons.upload_file, () {
    return taskItems(
          (s) => s != null && s.marks == null,
          (a, s) => 'Waiting for teacher to grade',
      Icons.upload_file,
    );
  }),
  QuickButton('Graded', 'Graded Tasks', Icons.grade, () {
    return taskItems(
          (s) => s?.marks != null,
          (a, s) => '${s!.marks}/100 • ${s.feedback ?? ""}',
      Icons.grade,
    );
  }),
];

final studentRecordButtons = <QuickButton>[
  QuickButton('Attendance', 'My Attendance', Icons.event_available, () {
    return [
      for (int week = 1; week <= 6; week++)
        InfoItem(
          'Week $week',
          week == 4 ? 'Absent' : 'Present',
          week == 4 ? Icons.cancel : Icons.check_circle,
        ),
    ];
  }),
  QuickButton('Certificates', 'Certificates', Icons.workspace_premium, () {
    return [
      const InfoItem('Arabic Alphabet', 'Completed • 91/100', Icons.verified),
      for (final c in store.courses)
        InfoItem(
          c.title,
          c.progress >= 1 ? 'Completed' : '${(c.progress * 100).round()}% done',
          c.progress >= 1 ? Icons.verified : Icons.hourglass_bottom,
        ),
    ];
  }),
  QuickButton('Teacher Notes', 'Teacher Notes', Icons.rate_review, () {
    return [
      const InfoItem('Teacher Asim', 'Excellent makharij.', Icons.comment),
      for (final a in store.assignments)
        if (store.mySubmission(a)?.feedback != null)
          InfoItem(a.title, store.mySubmission(a)!.feedback!, Icons.rate_review),
    ];
  }),
];

final studentAlertButtons = <QuickButton>[
  QuickButton('Announcements', 'Announcements', Icons.campaign, () {
    return const [
      InfoItem('New batch starting', 'Enrolment for the new Tajweed batch is open.', Icons.campaign),
      InfoItem('Eid holidays', 'Classes will be closed during Eid holidays.', Icons.celebration),
      InfoItem('Quran competition', 'Recitation competition next month. Register now!', Icons.emoji_events),
    ];
  }),
  QuickButton('Reminders', 'Reminders', Icons.alarm, () {
    return [for (final a in store.assignments) InfoItem(a.title, 'Due ${a.dueDate}', Icons.alarm)];
  }),
  QuickButton('Messages', 'Messages', Icons.message, () {
    return const [
      InfoItem('Teacher Usman', 'Please revise Lesson 2 before class.', Icons.message),
      InfoItem('Teacher Ayesha', 'Well done on Surah Al-Fatiha!', Icons.message),
    ];
  }),
];

// ---------- Teacher ke buttons ----------
final teacherCourseButtons = <QuickButton>[
  QuickButton('Schedule', 'Class Schedule', Icons.schedule, () {
    const slots = ['Mon & Wed • 4:00 PM', 'Tue & Thu • 5:00 PM', 'Sat • 10:00 AM'];
    return [
      for (int i = 0; i < store.courses.length; i++)
        InfoItem(store.courses[i].title, slots[i % slots.length], Icons.schedule),
    ];
  }),
  QuickButton('Reports', 'Course Reports', Icons.bar_chart, () {
    return [
      for (final c in store.courses)
        InfoItem(c.title, '${c.students} students • ${c.lessons.length} lectures', Icons.bar_chart),
    ];
  }),
  QuickButton('Lectures', 'All Lectures', Icons.menu_book, () => lessonItems(false)),
];

final teacherTaskButtons = <QuickButton>[
  QuickButton('To Grade', 'To Grade', Icons.pending_actions, () {
    return [
      for (final a in store.assignments)
        for (final s in a.submissions)
          if (s.marks == null) InfoItem(s.student, a.title, Icons.pending_actions),
    ];
  }),
  QuickButton('Graded', 'Graded Work', Icons.grade, () {
    return [
      for (final a in store.assignments)
        for (final s in a.submissions)
          if (s.marks != null) InfoItem(s.student, '${a.title} • ${s.marks}/100', Icons.grade),
    ];
  }),
  QuickButton('Deadlines', 'Deadlines', Icons.event, () {
    return [
      for (final a in store.assignments) InfoItem(a.title, '${a.course} • Due ${a.dueDate}', Icons.event),
    ];
  }),
];

final teacherStudentButtons = <QuickButton>[
  QuickButton('Attendance', 'Attendance Sheet', Icons.event_available, () {
    return [
      for (final p in store.pupils) InfoItem(p.name, '${p.attendance}% attendance', Icons.event_available),
    ];
  }),
  QuickButton('Top Students', 'Top Students', Icons.emoji_events, () {
    final sorted = [...store.pupils];
    sorted.sort((a, b) => b.progress.compareTo(a.progress));
    return [
      for (final p in sorted) InfoItem(p.name, 'Progress ${(p.progress * 100).round()}%', Icons.emoji_events),
    ];
  }),
  QuickButton('Needs Help', 'Needs Help', Icons.support_agent, () {
    return [
      for (final p in store.pupils)
        if (p.progress < 0.6)
          InfoItem(p.name, 'Progress ${(p.progress * 100).round()}% • needs extra practice', Icons.support_agent),
    ];
  }),
];

// ======================= BOOK SCREEN =======================
// Course par click karne se book khulti hai. Har course ke apne pages hain.
class BookScreen extends StatefulWidget {
  final Course course;
  final bool isTeacher;
  const BookScreen({super.key, required this.course, required this.isTeacher});

  @override
  State<BookScreen> createState() => _BookScreenState();
}

class _BookScreenState extends State<BookScreen> {
  final pageController = PageController(viewportFraction: 0.92);
  int currentPage = 0;

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }

  // Button se page badalna (drag karne ki zaroorat nahi)
  void changePage(int step) {
    final newPage = currentPage + step;
    if (newPage < 0 || newPage >= widget.course.pages.length) return;
    pageController.animateToPage(
      newPage,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  Widget buildBookPage(Course course, int index) {
    final page = course.pages[index]; // [heading, arabic, text]

    return Container(
      margin: const EdgeInsets.fromLTRB(6, 16, 6, 12),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBF0),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(40),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(width: 12, color: course.color1), // book ki spine
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(course.icon, color: course.color2, size: 28),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          page[0],
                          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: course.color1),
                        ),
                      ),
                    ],
                  ),
                  const Divider(color: gold, thickness: 1.5, height: 28),
                  if (page[1].isNotEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 12),
                      margin: const EdgeInsets.only(bottom: 20),
                      decoration: BoxDecoration(
                        color: course.color1.withAlpha(18),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        page[1],
                        textDirection: TextDirection.rtl,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 32, height: 1.9, color: course.color1),
                      ),
                    ),
                  Text(page[2], style: const TextStyle(fontSize: 16, height: 1.6)),
                  const SizedBox(height: 20),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      'Page ${index + 1} / ${course.pages.length}',
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final course = widget.course;
    final isLastPage = currentPage == course.pages.length - 1;

    return Scaffold(
      appBar: buildAppBar(context, course.title, color: course.color1),
      body: Column(
        children: [
          Expanded(
            // Book khulne ki animation (cover left se khulta hai)
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 1.4, end: 0),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutCubic,
              builder: (context, angle, child) {
                return Transform(
                  alignment: Alignment.centerLeft,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.001)
                    ..rotateY(-angle),
                  child: child,
                );
              },
              child: PageView.builder(
                controller: pageController,
                itemCount: course.pages.length,
                onPageChanged: (value) => setState(() => currentPage = value),
                itemBuilder: (_, index) => buildBookPage(course, index),
              ),
            ),
          ),
          DotsIndicator(
            count: course.pages.length,
            current: currentPage,
            active: course.color1,
            inactive: Colors.black26,
          ),

          // Previous / Next buttons
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Row(
              children: [
                Expanded(
                  child: Opacity(
                    opacity: currentPage > 0 ? 1 : 0.4,
                    child: AnimatedButton('Previous', () => changePage(-1), icon: Icons.arrow_back, height: 48),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Opacity(
                    opacity: isLastPage ? 0.4 : 1,
                    child: AnimatedButton('Next', () => changePage(1), icon: Icons.arrow_forward, height: 48, startColor: 1),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: AnimatedButton(
              'View lectures',
                  () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => CourseDetail(course: course, isTeacher: widget.isTeacher)),
              ),
              icon: Icons.menu_book,
            ),
          ),
        ],
      ),
    );
  }
}

// ======================= COURSE DETAIL + LESSON =======================
class CourseDetail extends StatelessWidget {
  final Course course;
  final bool isTeacher;
  const CourseDetail({super.key, required this.course, required this.isTeacher});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: isTeacher ? 2 : 1,
      child: Scaffold(
        appBar: buildAppBar(
          context,
          course.title,
          bottom: isTeacher
              ? const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: gold,
            tabs: [Tab(text: 'Lectures'), Tab(text: 'Students')],
          )
              : null,
        ),
        floatingActionButton: isTeacher
            ? AnimatedButton('Add lecture', () => showAddLessonDialog(context, course),
            icon: Icons.add, width: 160, height: 48)
            : null,
        body: TabBarView(
          children: [
            // Tab 1: lectures
            listenToStore(() {
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Center(child: popIn(BookCover(course, size: 120))),
                  const SizedBox(height: 16),
                  if (!isTeacher) ...[
                    ProgressBar(course.progress, green, height: 10),
                    const SizedBox(height: 16),
                  ],
                  for (final lesson in course.lessons)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: TapEffect(
                        changeColor: true,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => LessonScreen(course: course, lesson: lesson, isTeacher: isTeacher),
                          ),
                        ),
                        child: Card(
                          margin: EdgeInsets.zero,
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            leading: BookCover(course, size: 40),
                            title: Text(lesson.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                            subtitle: Text(lessonTypeName(lesson.type)),
                            trailing: Icon(
                              lesson.done ? Icons.check_circle : Icons.chevron_right,
                              color: lesson.done ? green : Colors.grey,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            }),

            // Tab 2: students (sirf teacher ko)
            if (isTeacher)
              ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  for (final pupil in store.pupils)
                    Card(
                      child: ListTile(
                        leading: CircleAvatar(child: Text(pupil.name[0])),
                        title: Text(pupil.name),
                        subtitle: Text('Attendance ${pupil.attendance}%'),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// Lecture screen: video ki jagah course ki book ki bari picture.
class LessonScreen extends StatelessWidget {
  final Course course;
  final Lesson lesson;
  final bool isTeacher;
  const LessonScreen({super.key, required this.course, required this.lesson, required this.isTeacher});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppBar(context, lesson.title),
      body: listenToStore(() {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: popIn(BookCover(course, size: 170))),
              const SizedBox(height: 22),
              Text(lesson.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text(
                '${course.title} • ${lessonTypeName(lesson.type)}',
                style: TextStyle(color: Colors.grey.shade600),
              ),
              const SizedBox(height: 14),
              Text(lesson.text, style: const TextStyle(fontSize: 16, height: 1.6)),
              const SizedBox(height: 24),
              if (!isTeacher)
                DoneCrossFade(
                  isDone: lesson.done,
                  onDone: () {
                    store.markDone(lesson);
                    showMessage(context, 'Lecture completed!');
                  },
                ),
            ],
          ),
        );
      }),
    );
  }
}

void showAddLessonDialog(BuildContext context, Course course) {
  final titleController = TextEditingController();
  final notesController = TextEditingController();
  String type = 'lecture';

  showDialog(
    context: context,
    builder: (_) => StatefulBuilder(
      builder: (dialogContext, setDialogState) => AlertDialog(
        title: const Text('Add lecture'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Lecture title'),
              ),
              const SizedBox(height: 12),
              DropdownButton<String>(
                isExpanded: true,
                value: type,
                items: const [
                  DropdownMenuItem(value: 'lecture', child: Text('Lecture')),
                  DropdownMenuItem(value: 'pdf', child: Text('PDF notes')),
                  DropdownMenuItem(value: 'lesson', child: Text('Reading')),
                ],
                onChanged: (value) {
                  if (value != null) setDialogState(() => type = value);
                },
              ),
              TextField(
                controller: notesController,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Notes (optional)'),
              ),
            ],
          ),
        ),
        actions: [
          AnimatedButton('Cancel', () => Navigator.pop(dialogContext), width: 100, height: 44),
          AnimatedButton('Add', () {
            if (titleController.text.trim().isEmpty) {
              return showMessage(dialogContext, 'Enter a lecture title');
            }
            final notes = notesController.text.trim();
            store.addLesson(
              course,
              Lesson(
                titleController.text.trim(),
                type,
                text: notes.isEmpty ? 'Lesson notes will appear here.' : notes,
              ),
            );
            Navigator.pop(dialogContext);
          }, width: 100, height: 44),
        ],
      ),
    ),
  ).whenComplete(() {
    titleController.dispose();
    notesController.dispose();
  });
}

// ======================= STUDENT PAGES =======================
class StudentTasks extends StatelessWidget {
  const StudentTasks({super.key});

  @override
  Widget build(BuildContext context) {
    return listenToStore(() {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          QuickButtonsRow(studentTaskButtons),
          const SizedBox(height: 14),
          for (final assignment in store.assignments) buildTaskCard(context, assignment),
        ],
      );
    });
  }

  Widget buildTaskCard(BuildContext context, Assignment assignment) {
    final mine = store.mySubmission(assignment);
    final isGraded = mine?.marks != null;

    final String label;
    final Color color;
    if (isGraded) {
      label = 'Graded ${mine!.marks}/100';
      color = green;
    } else if (mine != null) {
      label = 'Submitted';
      color = Colors.blue;
    } else {
      label = 'Pending';
      color = Colors.orange;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TapEffect(
        changeColor: true,
        onTap: () {
          if (mine == null) {
            showSubmitSheet(context, assignment);
          } else {
            showFeedbackDialog(context, assignment, mine);
          }
        },
        child: Card(
          margin: EdgeInsets.zero,
          child: ListTile(
            contentPadding: const EdgeInsets.all(14),
            leading: Icon(Icons.assignment, color: color, size: 32),
            title: Text(assignment.title, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text('${assignment.course}\nDue ${assignment.dueDate}'),
            isThreeLine: true,
            trailing: Chip(
              label: Text(label, style: TextStyle(color: color, fontSize: 12)),
              backgroundColor: color.withAlpha(25),
              side: BorderSide.none,
            ),
          ),
        ),
      ),
    );
  }
}

void showSubmitSheet(BuildContext context, Assignment assignment) {
  final noteController = TextEditingController();

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(sheetContext).viewInsets.bottom + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(assignment.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          TextField(
            controller: noteController,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Notes for teacher', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 12),
          AnimatedButton('Attach file / recording', () {}, icon: Icons.attach_file, height: 48),
          const SizedBox(height: 12),
          AnimatedButton('Submit assignment', () {
            if (noteController.text.trim().isEmpty) {
              return showMessage(sheetContext, 'Please write a note for your teacher');
            }
            store.submitAssignment(assignment, noteController.text.trim());
            Navigator.pop(sheetContext);
          }),
        ],
      ),
    ),
  ).whenComplete(noteController.dispose);
}

void showFeedbackDialog(BuildContext context, Assignment assignment, Submission submission) {
  showDialog(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(assignment.title),
      content: Text(
        submission.marks == null
            ? 'Submitted. Waiting for teacher to grade.'
            : 'Marks: ${submission.marks}/100\n\nFeedback: ${submission.feedback ?? "-"}',
      ),
      actions: [
        AnimatedButton('OK', () => Navigator.pop(dialogContext), width: 100, height: 44),
      ],
    ),
  );
}

class RecordPage extends StatelessWidget {
  const RecordPage({super.key});

  // Upar wale 3 chhote boxes (attendance, marks, lectures)
  Widget statBox(String value, String label, IconData icon) {
    return Expanded(
      child: TapEffect(
        changeColor: true,
        child: Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              children: [
                Icon(icon, color: gold),
                const SizedBox(height: 6),
                Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: green)),
                Text(label, style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return listenToStore(() {
      // Wo assignments jinke marks mil chuke hain
      final graded = <(Assignment, Submission)>[];
      for (final assignment in store.assignments) {
        final mine = store.mySubmission(assignment);
        if (mine?.marks != null) graded.add((assignment, mine!));
      }

      // Average marks
      int average = 0;
      if (graded.isNotEmpty) {
        int total = 0;
        for (final item in graded) {
          total += item.$2.marks!;
        }
        average = total ~/ graded.length;
      }

      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          QuickButtonsRow(studentRecordButtons),
          const SizedBox(height: 14),
          Row(
            children: [
              statBox('92%', 'Attendance', Icons.event_available),
              statBox('$average', 'Avg marks', Icons.grade),
              statBox('${store.completedLessons}', 'Lectures done', Icons.check_circle),
            ],
          ),
          const SizedBox(height: 8),
          const Text('Past courses', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const Card(
            child: ListTile(
              leading: Icon(Icons.verified, color: green),
              title: Text('Arabic Alphabet'),
              subtitle: Text('Completed • 91/100\n"Excellent makharij."'),
              isThreeLine: true,
            ),
          ),
          const SizedBox(height: 8),
          const Text('Marks & feedback', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          if (graded.isEmpty)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Center(child: Text('No graded assignments yet')),
            ),
          for (final item in graded)
            TapEffect(
              changeColor: true,
              child: Card(
                child: ListTile(
                  leading: const Icon(Icons.star, color: gold),
                  title: Text(item.$1.title),
                  subtitle: Text('${item.$2.marks}/100 • ${item.$2.feedback ?? ""}'),
                ),
              ),
            ),
        ],
      );
    });
  }
}

class AlertsPage extends StatelessWidget {
  const AlertsPage({super.key});

  @override
  Widget build(BuildContext context) {
    // (title, time, icon)
    final alerts = [
      ('New assignment: Memorize Surah Al-Ikhlas', '2 hours ago', Icons.assignment_add),
      ('New lecture added in Tajweed Basics', 'Yesterday', Icons.menu_book),
      ('Your assignment was graded', '2 days ago', Icons.grade),
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        QuickButtonsRow(studentAlertButtons),
        const SizedBox(height: 14),
        for (final alert in alerts)
          TapEffect(
            changeColor: true,
            child: Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: green.withAlpha(30),
                  child: Icon(alert.$3, color: green),
                ),
                title: Text(alert.$1),
                subtitle: Text(alert.$2),
              ),
            ),
          ),
      ],
    );
  }
}

// ======================= TEACHER PAGES =======================
class TeacherTasks extends StatelessWidget {
  const TeacherTasks({super.key});

  @override
  Widget build(BuildContext context) {
    return listenToStore(() {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          QuickButtonsRow(teacherTaskButtons),
          const SizedBox(height: 14),
          for (final assignment in store.assignments)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: TapEffect(
                changeColor: true,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => SubmissionsScreen(assignment: assignment)),
                ),
                child: Card(
                  margin: EdgeInsets.zero,
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(14),
                    leading: const Icon(Icons.assignment, color: green, size: 32),
                    title: Text(assignment.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(
                      '${assignment.course} • Due ${assignment.dueDate}\n${assignment.submissions.length} submissions',
                    ),
                    isThreeLine: true,
                    trailing: const Icon(Icons.chevron_right),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 70),
        ],
      );
    });
  }
}

void showNewAssignmentDialog(BuildContext context) {
  final titleController = TextEditingController();
  String course = store.courses.first.title;
  DateTime date = DateTime.now().add(const Duration(days: 7));

  showDialog(
    context: context,
    builder: (_) => StatefulBuilder(
      builder: (dialogContext, setDialogState) => AlertDialog(
        title: const Text('New assignment'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Title')),
            const SizedBox(height: 12),
            DropdownButton<String>(
              isExpanded: true,
              value: course,
              items: [
                for (final c in store.courses) DropdownMenuItem(value: c.title, child: Text(c.title)),
              ],
              onChanged: (value) => setDialogState(() => course = value!),
            ),
            TapEffect(
              onTap: () async {
                final picked = await showDatePicker(
                  context: dialogContext,
                  initialDate: date,
                  firstDate: DateTime.now(),
                  lastDate: DateTime(2030),
                );
                if (picked != null) setDialogState(() => date = picked);
              },
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.event),
                title: Text('Due: ${date.day}/${date.month}/${date.year}'),
              ),
            ),
          ],
        ),
        actions: [
          AnimatedButton('Cancel', () => Navigator.pop(dialogContext), width: 100, height: 44),
          AnimatedButton('Create', () {
            if (titleController.text.trim().isEmpty) {
              return showMessage(dialogContext, 'Enter assignment title');
            }
            store.addAssignment(
              Assignment(titleController.text.trim(), course, '${date.day}/${date.month}/${date.year}', []),
            );
            Navigator.pop(dialogContext);
          }, width: 100, height: 44),
        ],
      ),
    ),
  ).whenComplete(titleController.dispose);
}

class SubmissionsScreen extends StatelessWidget {
  final Assignment assignment;
  const SubmissionsScreen({super.key, required this.assignment});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppBar(context, assignment.title),
      body: listenToStore(() {
        if (assignment.submissions.isEmpty) {
          return const Center(child: Text('No submissions yet'));
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final submission in assignment.submissions)
              TapEffect(
                changeColor: true,
                onTap: () => showGradeDialog(context, submission),
                child: Card(
                  child: ListTile(
                    leading: CircleAvatar(child: Text(submission.student[0])),
                    title: Text(submission.student),
                    subtitle: Text(
                      submission.marks == null
                          ? submission.note
                          : '${submission.marks}/100 • ${submission.feedback ?? ""}',
                    ),
                    trailing: submission.marks == null
                        ? const Chip(
                      label: Text('Grade'),
                      backgroundColor: Color(0xFFFFF3D6),
                      side: BorderSide.none,
                    )
                        : const Icon(Icons.check_circle, color: green),
                  ),
                ),
              ),
          ],
        );
      }),
    );
  }
}

void showGradeDialog(BuildContext context, Submission submission) {
  final marksController = TextEditingController(text: submission.marks?.toString() ?? '');
  final feedbackController = TextEditingController(text: submission.feedback ?? '');

  showDialog(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text('Grade ${submission.student}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: marksController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Marks (0 - 100)'),
          ),
          TextField(
            controller: feedbackController,
            maxLines: 2,
            decoration: const InputDecoration(labelText: 'Feedback'),
          ),
        ],
      ),
      actions: [
        AnimatedButton('Cancel', () => Navigator.pop(dialogContext), width: 100, height: 44),
        AnimatedButton('Save', () {
          final marks = int.tryParse(marksController.text.trim());
          if (marks == null || marks < 0 || marks > 100) {
            return showMessage(dialogContext, 'Marks must be between 0 and 100');
          }
          store.gradeSubmission(submission, marks, feedbackController.text.trim());
          Navigator.pop(dialogContext);
        }, width: 100, height: 44),
      ],
    ),
  ).whenComplete(() {
    marksController.dispose();
    feedbackController.dispose();
  });
}

class StudentsPage extends StatelessWidget {
  const StudentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        QuickButtonsRow(teacherStudentButtons),
        const SizedBox(height: 14),
        for (final pupil in store.pupils)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: TapEffect(
              changeColor: true,
              child: Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: green.withAlpha(30),
                            child: Text(pupil.name[0], style: const TextStyle(color: green)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              pupil.name,
                              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                            ),
                          ),
                          Text('${pupil.attendance}% attendance', style: const TextStyle(fontSize: 12)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ProgressBar(pupil.progress, gold),
                      const SizedBox(height: 4),
                      Text(
                        'Progress ${(pupil.progress * 100).round()}%',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}