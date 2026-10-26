/// A student's submission for an [Assignment].
class Submission {
  final String id;
  final String student;
  final String email;
  String note;
  String attachmentName;
  final DateTime submittedAt;
  int? marks;
  String? feedback;
  DateTime? gradedAt;

  Submission({
    required this.id,
    required this.student,
    required this.email,
    required this.note,
    this.attachmentName = '',
    DateTime? submittedAt,
    this.marks,
    this.feedback,
    this.gradedAt,
  }) : submittedAt = submittedAt ?? DateTime.now();

  bool get isGraded => marks != null;

  Map<String, dynamic> toJson() => {
        'id': id,
        'student': student,
        'email': email,
        'note': note,
        'attachmentName': attachmentName,
        'submittedAt': submittedAt.toIso8601String(),
        'marks': marks,
        'feedback': feedback,
        'gradedAt': gradedAt?.toIso8601String(),
      };

  factory Submission.fromJson(Map<String, dynamic> json) {
    return Submission(
      id: json['id'] as String? ?? 'sub_${DateTime.now().microsecondsSinceEpoch}',
      student: json['student'] as String? ?? '',
      email: json['email'] as String? ?? '',
      note: json['note'] as String? ?? '',
      attachmentName: json['attachmentName'] as String? ?? '',
      submittedAt: DateTime.tryParse(json['submittedAt'] as String? ?? '') ??
          DateTime.now(),
      marks: (json['marks'] as num?)?.toInt(),
      feedback: json['feedback'] as String?,
      gradedAt: DateTime.tryParse(json['gradedAt'] as String? ?? ''),
    );
  }
}

/// A course assignment created by a teacher and completed by students.
class Assignment {
  final String id;
  String title;
  String course;
  String description;
  String dueDate;
  int maxMarks;
  final List<Submission> submissions;

  Assignment({
    required this.id,
    required this.title,
    required this.course,
    this.description = '',
    required this.dueDate,
    this.maxMarks = 100,
    required this.submissions,
  });

  int get pendingGradingCount =>
      submissions.where((s) => s.marks == null).length;

  int get gradedCount => submissions.where((s) => s.marks != null).length;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'course': course,
        'description': description,
        'dueDate': dueDate,
        'maxMarks': maxMarks,
        'submissions': submissions.map((s) => s.toJson()).toList(),
      };

  factory Assignment.fromJson(Map<String, dynamic> json) {
    return Assignment(
      id: json['id'] as String? ?? 'asg_${DateTime.now().microsecondsSinceEpoch}',
      title: json['title'] as String? ?? '',
      course: json['course'] as String? ?? '',
      description: json['description'] as String? ?? '',
      dueDate: json['dueDate'] as String? ?? '',
      maxMarks: (json['maxMarks'] as num?)?.toInt() ?? 100,
      submissions: (json['submissions'] as List<dynamic>? ?? [])
          .map((e) => Submission.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
