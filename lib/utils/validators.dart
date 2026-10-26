import 'dart:convert';

/// Input validation and lightweight password hashing utilities.
class Validators {
  Validators._();

  /// Validates a user's display name (at least 3 alphabetic characters/spaces).
  static String? validateName(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Please enter full name';
    if (text.length < 3) return 'Name must be at least 3 characters';
    if (!RegExp(r"^[A-Za-z .'-]+$").hasMatch(text)) {
      return 'Name can contain letters, spaces, dots, or hyphens only';
    }
    return null;
  }

  /// Validates a standard email address.
  static String? validateEmail(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Please enter your email';
    if (!RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$').hasMatch(text)) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  /// Validates password strength (8+ chars, upper, lower, digit).
  static String? validatePassword(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return 'Please enter a password';
    if (text.length < 8) return 'Password needs at least 8 characters';
    if (!RegExp(r'[A-Z]').hasMatch(text)) {
      return 'Add at least one uppercase letter';
    }
    if (!RegExp(r'[a-z]').hasMatch(text)) {
      return 'Add at least one lowercase letter';
    }
    if (!RegExp(r'[0-9]').hasMatch(text)) {
      return 'Add at least one number';
    }
    return null;
  }

  /// Validates that confirmation password matches the original password.
  static String? validateConfirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) return 'Please confirm your password';
    if (value != password) return 'Passwords do not match';
    return null;
  }

  /// Validates a required text input with optional minimum length.
  static String? validateRequired(
    String? value,
    String fieldName, {
    int minLength = 1,
  }) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return '$fieldName is required';
    if (text.length < minLength) {
      return '$fieldName must be at least $minLength characters';
    }
    return null;
  }

  /// Validates integer marks in the inclusive range 0..[maxMarks].
  static String? validateMarks(String? value, {int maxMarks = 100}) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Please enter marks';
    final parsed = int.tryParse(text);
    if (parsed == null) return 'Marks must be a whole number';
    if (parsed < 0 || parsed > maxMarks) {
      return 'Marks must be between 0 and $maxMarks';
    }
    return null;
  }

  /// Validates an integer within [min]..[max] (e.g. estimated student count or duration).
  static String? validatePositiveInt(
    String? value,
    String fieldName, {
    int min = 1,
    int max = 500,
  }) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return '$fieldName is required';
    final parsed = int.tryParse(text);
    if (parsed == null || parsed < min || parsed > max) {
      return '$fieldName must be between $min and $max';
    }
    return null;
  }

  /// Computes a deterministic non-reversible digest so raw passwords are not stored in JSON.
  static String hashPassword(String rawPassword) {
    final bytes = utf8.encode('quran_academy_v2::$rawPassword');
    var hash = 0x811c9dc5;
    for (final b in bytes) {
      hash ^= b;
      hash = (hash * 0x01000193) & 0xFFFFFFFF;
    }
    var hash2 = 5381;
    for (final b in bytes) {
      hash2 = ((hash2 << 5) + hash2 + b) & 0xFFFFFFFF;
    }
    return '${hash.toRadixString(16).padLeft(8, '0')}${hash2.toRadixString(16).padLeft(8, '0')}';
  }
}
