import 'package:flutter/material.dart';

/// Content format of a lesson inside a course.
enum LessonType {
  lecture('lecture', 'Lecture', Icons.play_lesson),
  pdf('pdf', 'PDF Notes', Icons.picture_as_pdf),
  reading('reading', 'Reading', Icons.menu_book);

  final String key;
  final String label;
  final IconData icon;
  const LessonType(this.key, this.label, this.icon);

  static LessonType fromKey(String key) {
    return LessonType.values.firstWhere(
      (t) => t.key == key,
      orElse: () => LessonType.reading,
    );
  }
}

/// A single lesson item belonging to a [Course].
class Lesson {
  final String id;
  String title;
  LessonType type;
  String notes;
  int durationMinutes;
  bool done;

  Lesson({
    required this.id,
    required this.title,
    required this.type,
    this.notes = 'Lesson notes will appear here.',
    this.durationMinutes = 15,
    this.done = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'type': type.key,
        'notes': notes,
        'durationMinutes': durationMinutes,
        'done': done,
      };

  factory Lesson.fromJson(Map<String, dynamic> json) {
    return Lesson(
      id: json['id'] as String? ?? 'les_${DateTime.now().microsecondsSinceEpoch}',
      title: json['title'] as String? ?? '',
      type: LessonType.fromKey(json['type'] as String? ?? 'lecture'),
      notes: json['notes'] as String? ?? 'Lesson notes will appear here.',
      durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 15,
      done: json['done'] as bool? ?? false,
    );
  }
}

/// Interactive book page inside a course reader.
class BookPageContent {
  final String heading;
  final String arabicText;
  final String explanation;

  const BookPageContent({
    required this.heading,
    required this.arabicText,
    required this.explanation,
  });

  Map<String, dynamic> toJson() => {
        'heading': heading,
        'arabicText': arabicText,
        'explanation': explanation,
      };

  factory BookPageContent.fromJson(Map<String, dynamic> json) {
    return BookPageContent(
      heading: json['heading'] as String? ?? '',
      arabicText: json['arabicText'] as String? ?? '',
      explanation: json['explanation'] as String? ?? '',
    );
  }
}

/// Represents a Quranic learning course with interactive pages and lessons.
class Course {
  final String id;
  String title;
  String teacher;
  String category;
  int students;
  final List<Lesson> lessons;
  final int color1Value;
  final int color2Value;
  final int iconCodePoint;
  final List<BookPageContent> pages;

  Course({
    required this.id,
    required this.title,
    required this.teacher,
    this.category = 'Tajweed',
    required this.students,
    required this.lessons,
    required this.color1Value,
    required this.color2Value,
    required this.iconCodePoint,
    required this.pages,
  });

  Color get color1 => Color(color1Value);
  Color get color2 => Color(color2Value);

  /// Maps stored codePoint safely to standard Material Icons so tree-shaking works.
  IconData get icon {
    if (iconCodePoint == Icons.record_voice_over.codePoint) {
      return Icons.record_voice_over;
    }
    if (iconCodePoint == Icons.bookmark.codePoint) {
      return Icons.bookmark;
    }
    if (iconCodePoint == Icons.mosque.codePoint) {
      return Icons.mosque;
    }
    return Icons.auto_stories;
  }

  double get progress {
    if (lessons.isEmpty) return 0;
    final doneCount = lessons.where((l) => l.done).length;
    return doneCount / lessons.length;
  }

  int get completedLessonsCount => lessons.where((l) => l.done).length;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'teacher': teacher,
        'category': category,
        'students': students,
        'lessons': lessons.map((l) => l.toJson()).toList(),
        'color1Value': color1Value,
        'color2Value': color2Value,
        'iconCodePoint': iconCodePoint,
        'pages': pages.map((p) => p.toJson()).toList(),
      };

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      id: json['id'] as String? ?? 'crs_${DateTime.now().microsecondsSinceEpoch}',
      title: json['title'] as String? ?? '',
      teacher: json['teacher'] as String? ?? '',
      category: json['category'] as String? ?? 'Tajweed',
      students: (json['students'] as num?)?.toInt() ?? 0,
      lessons: (json['lessons'] as List<dynamic>? ?? [])
          .map((e) => Lesson.fromJson(e as Map<String, dynamic>))
          .toList(),
      color1Value: (json['color1Value'] as num?)?.toInt() ?? 0xFF0F5C3F,
      color2Value: (json['color2Value'] as num?)?.toInt() ?? 0xFF1B8A5E,
      iconCodePoint:
          (json['iconCodePoint'] as num?)?.toInt() ?? Icons.auto_stories.codePoint,
      pages: (json['pages'] as List<dynamic>? ?? [])
          .map((e) => BookPageContent.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
