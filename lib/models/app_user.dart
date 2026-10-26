import '../utils/validators.dart';

/// Supported user roles within the Quran Learning application.
enum UserRole {
  student('Student'),
  teacher('Teacher');

  final String label;
  const UserRole(this.label);

  static UserRole fromLabel(String value) {
    return UserRole.values.firstWhere(
      (r) => r.label.toLowerCase() == value.toLowerCase(),
      orElse: () => UserRole.student,
    );
  }
}

/// Authenticated user profile stored in local persistence.
class AppUser {
  final String id;
  final UserRole role;
  final String name;
  final String email;
  final String passwordHash;
  final DateTime createdAt;

  AppUser({
    required this.id,
    required this.role,
    required this.name,
    required this.email,
    required this.passwordHash,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Convenience factory that hashes a plain password before storing.
  factory AppUser.create({
    required UserRole role,
    required String name,
    required String email,
    required String rawPassword,
  }) {
    final normalizedEmail = email.trim().toLowerCase();
    return AppUser(
      id: 'usr_${DateTime.now().microsecondsSinceEpoch}',
      role: role,
      name: name.trim(),
      email: normalizedEmail,
      passwordHash: Validators.hashPassword(rawPassword),
    );
  }

  bool verifyPassword(String rawPassword) {
    return passwordHash == Validators.hashPassword(rawPassword);
  }

  AppUser copyWith({String? name, UserRole? role}) {
    return AppUser(
      id: id,
      role: role ?? this.role,
      name: name ?? this.name,
      email: email,
      passwordHash: passwordHash,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'role': role.label,
        'name': name,
        'email': email,
        'passwordHash': passwordHash,
        'createdAt': createdAt.toIso8601String(),
      };

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] as String? ?? 'usr_${DateTime.now().millisecondsSinceEpoch}',
      role: UserRole.fromLabel(json['role'] as String? ?? 'Student'),
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      passwordHash: json['passwordHash'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
