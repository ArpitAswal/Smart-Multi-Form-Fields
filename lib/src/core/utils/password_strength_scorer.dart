// lib/src/core/utils/password_strength_scorer.dart
//
// PasswordStrengthScorer — pure function utility that scores a password
// and returns its [PasswordStrength] level.
//
// The minimum length is a prerequisite. Above it, each represented
// character category contributes to the displayed level.

import '../enums/password_strength.dart';

/// Scores a password string and returns its [PasswordStrength] level.
///
/// Used internally by [SmartPasswordFieldImpl] to drive the strength meter.
/// Can also be used independently for custom UIs.
///
/// Example:
/// ```dart
/// final strength = PasswordStrengthScorer.score('Hello123!');
/// print(strength.label);      // "Very Strong"
/// print(strength.filledSegments); // 4
/// ```
class PasswordStrengthScorer {
  // Private constructor — static use only.
  PasswordStrengthScorer._();

  /// Compiled RegExp for matching uppercase letters (A–Z).
  static final RegExp uppercaseRegExp = RegExp(r'[A-Z]');

  /// Compiled RegExp for matching lowercase letters (a–z).
  static final RegExp lowercaseRegExp = RegExp(r'[a-z]');

  /// Compiled RegExp for matching numeric digits (0–9).
  static final RegExp digitRegExp = RegExp(r'[0-9]');

  /// Compiled RegExp for matching special characters.
  static final RegExp specialCharRegExp = RegExp(r'[!@#$%^&*(),.?":{}|<>]');

  /// Scores [password] and returns the corresponding [PasswordStrength].
  ///
  /// Parameters:
  /// - [password]: the current password string (may be empty).
  /// - [minLength]: minimum length required before complexity is scored (default 8).
  ///
  /// Returns [PasswordStrength.weak] for empty or null passwords.
  static PasswordStrength score(String? password, {int minLength = 8}) {
    // Null, empty, or shorter than minLength → always weak
    if (password == null || password.isEmpty || password.length < minLength) {
      return PasswordStrength.weak;
    }

    // Count character categories only after the length requirement is met.
    // The minimum itself is not a complexity category.
    final categories = [
      uppercaseRegExp,
      lowercaseRegExp,
      digitRegExp,
      specialCharRegExp,
    ].where(password.contains).length;

    return switch (categories) {
      0 || 1 => PasswordStrength.weak,
      2 => PasswordStrength.fair,
      3 => PasswordStrength.strong,
      _ => PasswordStrength.veryStrong,
    };
  }
}
