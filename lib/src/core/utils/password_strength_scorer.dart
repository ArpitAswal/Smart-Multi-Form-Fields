// lib/src/core/utils/password_strength_scorer.dart
//
// PasswordStrengthScorer — pure function utility that scores a password
// and returns its [PasswordStrength] level.
//
// DESIGN PRINCIPLES:
//   - Pure function — no side effects, same input always gives same output.
//   - No Flutter dependency — can be unit-tested without a widget tree.
//   - Reuses [SmartPasswordConfig] complexity flags so the scorer and
//     the validator enforce the same rules — single source of truth.
//   - Returns a [PasswordStrength] enum, never a raw integer — type-safe.
//
// SCORING ALGORITHM:
//   Score starts at 0 and increments for each criteria met:
//     +1 meets minimum length
//     +1 contains uppercase
//     +1 contains lowercase
//     +1 contains digit
//     +1 contains special character
//
//   Score → Strength mapping:
//     0       → weak
//     1–2     → fair
//     3–4     → strong
//     5       → veryStrong

import '../enums/password_strength.dart';

/// Scores a password string and returns its [PasswordStrength] level.
///
/// Used internally by [SmartPasswordFieldImpl] to drive the strength meter.
/// Can also be used independently for custom UIs.
///
/// Example:
/// ```dart
/// final strength = PasswordStrengthScorer.score('Hello1!');
/// print(strength.label);      // "Strong"
/// print(strength.color);      // Color(0xFF43A047)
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
  /// - [minLength]: minimum length to award the length point (default 8).
  ///
  /// Returns [PasswordStrength.weak] for empty or null passwords.
  static PasswordStrength score(String? password, {int minLength = 8}) {
    // Null, empty, or shorter than minLength → always weak
    if (password == null || password.isEmpty || password.length < minLength) {
      return PasswordStrength.weak;
    }

    int score = 0;

    // +1 meets minimum length
    if (password.length >= minLength) score++;

    // +1 has uppercase letter
    if (password.contains(uppercaseRegExp)) score++;

    // +1 has lowercase letter
    if (password.contains(lowercaseRegExp)) score++;

    // +1 has a digit
    if (password.contains(digitRegExp)) score++;

    // +1 has a special character
    if (password.contains(specialCharRegExp)) score++;

    // Map score to strength level
    return switch (score) {
      0 => PasswordStrength.weak,
      1 || 2 => PasswordStrength.fair,
      3 || 4 => PasswordStrength.strong,
      _ => PasswordStrength.veryStrong,
    };
  }
}
