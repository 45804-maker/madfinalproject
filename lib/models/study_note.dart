/// A personal Quran study note or ayah bookmark created by a user.
class StudyNote {
  final String id;
  final String userEmail;
  String title;
  String reference;
  String content;
  bool isPinned;
  final DateTime createdAt;
  DateTime updatedAt;

  StudyNote({
    required this.id,
    required this.userEmail,
    required this.title,
    required this.reference,
    required this.content,
    this.isPinned = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'userEmail': userEmail,
        'title': title,
        'reference': reference,
        'content': content,
        'isPinned': isPinned,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory StudyNote.fromJson(Map<String, dynamic> json) {
    return StudyNote(
      id: json['id'] as String? ?? 'note_${DateTime.now().microsecondsSinceEpoch}',
      userEmail: json['userEmail'] as String? ?? '',
      title: json['title'] as String? ?? '',
      reference: json['reference'] as String? ?? '',
      content: json['content'] as String? ?? '',
      isPinned: json['isPinned'] as bool? ?? false,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
