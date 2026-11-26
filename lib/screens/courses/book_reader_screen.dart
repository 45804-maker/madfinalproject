import 'package:flutter/material.dart';
import '../../models/course.dart';
import '../../services/app_state.dart';
import '../../theme/app_theme.dart';
import '../../utils/ui_helpers.dart';
import '../../widgets/animated_button.dart';
import '../../widgets/dots_indicator.dart';
import '../../widgets/empty_state.dart';
import 'course_detail_screen.dart';

/// Interactive 3D-opening digital book reader for a course's study pages.
class BookReaderScreen extends StatefulWidget {
  final AppState appState;
  final Course course;

  const BookReaderScreen({
    super.key,
    required this.appState,
    required this.course,
  });

  @override
  State<BookReaderScreen> createState() => _BookReaderScreenState();
}

class _BookReaderScreenState extends State<BookReaderScreen> {
  final PageController _pageController = PageController(viewportFraction: 0.92);
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _changePage(int step) {
    final next = _currentPage + step;
    if (next < 0 || next >= widget.course.pages.length) return;
    _pageController.animateToPage(
      next,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
  }

  Widget _buildBookPage(BookPageContent page, int index, int total) {
    final course = widget.course;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final paperColor = isDark ? AppColors.darkCard : AppColors.parchment;
    final arabicSize = widget.appState.arabicFontSize;

    return Container(
      margin: const EdgeInsets.fromLTRB(6, 16, 6, 12),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: paperColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(35),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(width: 12, color: course.color1),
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
                          page.heading,
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                            color: isDark ? AppColors.gold : course.color1,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Divider(color: AppColors.gold, thickness: 1.5, height: 26),
                  if (page.arabicText.isNotEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        vertical: 22,
                        horizontal: 12,
                      ),
                      margin: const EdgeInsets.only(bottom: 18),
                      decoration: BoxDecoration(
                        color: course.color1.withAlpha(22),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        page.arabicText,
                        textDirection: TextDirection.rtl,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: arabicSize,
                          height: 1.85,
                          color: isDark ? Colors.white : course.color1,
                        ),
                      ),
                    ),
                  Text(
                    page.explanation,
                    style: const TextStyle(fontSize: 16, height: 1.6),
                  ),
                  const SizedBox(height: 20),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      'Page ${index + 1} / $total',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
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
    final pages = course.pages;

    return Scaffold(
      appBar: buildAppBar(context, course.title, color: course.color1),
      body: pages.isEmpty
          ? EmptyStateView(
              icon: Icons.menu_book_outlined,
              title: 'No Study Pages Yet',
              subtitle: 'Open the lectures list to view or manage lessons.',
              actionLabel: 'View Lectures',
              onAction: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CourseDetailScreen(
                    appState: widget.appState,
                    course: course,
                  ),
                ),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 1.2, end: 0),
                    duration: const Duration(milliseconds: 700),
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
                      controller: _pageController,
                      itemCount: pages.length,
                      onPageChanged: (v) => setState(() => _currentPage = v),
                      itemBuilder: (_, index) =>
                          _buildBookPage(pages[index], index, pages.length),
                    ),
                  ),
                ),
                DotsIndicator(
                  count: pages.length,
                  current: _currentPage,
                  active: course.color1,
                  inactive: Colors.grey.shade400,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: AnimatedButton(
                          'Previous',
                          _currentPage > 0 ? () => _changePage(-1) : null,
                          icon: Icons.arrow_back,
                          height: 46,
                          color: course.color1,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AnimatedButton(
                          'Next',
                          _currentPage < pages.length - 1
                              ? () => _changePage(1)
                              : null,
                          icon: Icons.arrow_forward,
                          height: 46,
                          color: AppColors.infoBlue,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: AnimatedButton(
                    'View Lectures (${course.lessons.length})',
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CourseDetailScreen(
                          appState: widget.appState,
                          course: course,
                        ),
                      ),
                    ),
                    icon: Icons.menu_book,
                  ),
                ),
              ],
            ),
    );
  }
}
