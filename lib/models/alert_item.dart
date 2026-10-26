/// Notification or announcement item displayed in the Alerts feed.
class AlertItem {
  final String id;
  final String title;
  final String message;
  final String category; // announcement | assignment | grade | lecture
  final DateTime createdAt;
  bool isRead;

  AlertItem({
    required this.id,
    required this.title,
    required this.message,
    required this.category,
    DateTime? createdAt,
    this.isRead = false,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'message': message,
        'category': category,
        'createdAt': createdAt.toIso8601String(),
        'isRead': isRead,
      };

  factory AlertItem.fromJson(Map<String, dynamic> json) {
    return AlertItem(
      id: json['id'] as String? ?? 'al_${DateTime.now().microsecondsSinceEpoch}',
      title: json['title'] as String? ?? '',
      message: json['message'] as String? ?? '',
      category: json['category'] as String? ?? 'announcement',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      isRead: json['isRead'] as bool? ?? false,
    );
  }
}
