// lib/src/core/enums/password_strength.dart
//
// PasswordStrength enum — the four strength levels reported by the
// password strength scorer and displayed by the strength meter widget.
//
// Kept as a separate file (not inside the impl) so it can be referenced
// by both SmartPasswordFieldImpl and any future custom strength UIs
// the consumer may want to build.

import 'package:flutter/material.dart';
import '../constants/smart_constants.dart';

/// The four password strength levels, ordered weakest → strongest.
///
/// Used by [PasswordStrengthScorer] to score a password and by
/// [SmartStrengthMeter] to display the corresponding color and label.
enum PasswordStrength {
  /// Too short or one character category — one segment filled.
  weak,

  /// Meets the length minimum with two character categories — two segments filled.
  fair,

  /// Meets the length minimum with three character categories — three segments filled.
  strong,

  /// Meets the length minimum with all four character categories — four segments filled.
  veryStrong;

  /// Human-readable label shown beneath the strength meter.
  String get label {
    return switch (this) {
      PasswordStrength.weak => 'Weak',
      PasswordStrength.fair => 'Fair',
      PasswordStrength.strong => 'Strong',
      PasswordStrength.veryStrong => 'Very Strong',
    };
  }

  /// Number of filled segments in the 4-segment meter.
  int get filledSegments {
    return switch (this) {
      PasswordStrength.weak => 1,
      PasswordStrength.fair => 2,
      PasswordStrength.strong => 3,
      PasswordStrength.veryStrong => 4,
    };
  }

  /// The color used for filled segments at this strength level.
  ///
  /// Colors are defined in [smart_constants.dart] so they can be
  /// overridden package-wide if needed.
  Color get color {
    return switch (this) {
      PasswordStrength.weak => kStrengthWeak,
      PasswordStrength.fair => kStrengthFair,
      PasswordStrength.strong => kStrengthStrong,
      PasswordStrength.veryStrong => kStrengthVeryStrong,
    };
  }
}
