/// Represents a student tracked in the teacher's roster.
class Pupil {
  final String id;
  String name;
  String email;
  int presentSessions;
  int totalSessions;
  double progress;
  String remarks;

  Pupil({
    required this.id,
    required this.name,
    this.email = '',
    required this.presentSessions,
    required this.totalSessions,
    required this.progress,
    this.remarks = 'Consistent participation',
  });

  int get attendancePercent {
    if (totalSessions <= 0) return 0;
    return ((presentSessions / totalSessions) * 100).round().clamp(0, 100);
  }

  bool get needsSupport => progress < 0.6 || attendancePercent < 75;

  void recordSession({required bool present}) {
    totalSessions += 1;
    if (present) {
      presentSessions += 1;
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'presentSessions': presentSessions,
        'totalSessions': totalSessions,
        'progress': progress,
        'remarks': remarks,
      };

  factory Pupil.fromJson(Map<String, dynamic> json) {
    return Pupil(
      id: json['id'] as String? ?? 'pup_${DateTime.now().microsecondsSinceEpoch}',
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      presentSessions: (json['presentSessions'] as num?)?.toInt() ?? 0,
      totalSessions: (json['totalSessions'] as num?)?.toInt() ?? 1,
      progress: (json['progress'] as num?)?.toDouble() ?? 0.0,
      remarks: json['remarks'] as String? ?? 'Consistent participation',
    );
  }
}
