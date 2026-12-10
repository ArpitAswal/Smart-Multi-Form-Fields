// lib/src/core/constants/smart_constants.dart
//
// Centralized constants for the smart_form_field package.
//
// PRINCIPLE: No magic numbers or strings in implementation files.
// ALL hardcoded values live here.
//
// NAMING CONVENTION: k + PascalCase (Dart standard for compile-time constants)
// Example: kDefaultMaxLength, kLabelBottomGap, kPasswordTooShortMessage

import 'package:flutter/material.dart';

// ─────────────────────────────────────────────────────────────────────────────
// TEXT FIELD CONSTANTS
// ─────────────────────────────────────────────────────────────────────────────

/// Default maximum number of characters allowed in a text field.
/// Customizable per field via [SmartTextConfig.maxLength].
const int kDefaultMaxLength = 500;

/// Default number of visible lines in single-line mode.
const int kDefaultMaxLines = 1;

/// Default capitalization behavior (no automatic capitalization).
const TextCapitalization kDefaultTextCapitalization = TextCapitalization.none;

// ─────────────────────────────────────────────────────────────────────────────
// PASSWORD FIELD CONSTANTS (Phase 2)
// ─────────────────────────────────────────────────────────────────────────────

/// Minimum password length enforced by built-in password validator.
/// Override via [SmartPasswordConfig.minPasswordLength].
const int kDefaultMinPasswordLength = 8;

/// Duration for password strength bar animation (weak → strong).
const Duration kStrengthBarAnimationDuration = Duration(milliseconds: 300);

/// Color for "Weak" password strength level (red).
const Color kStrengthWeak = Color(0xFFE53935);

/// Color for "Fair" password strength level (orange).
const Color kStrengthFair = Color(0xFFFB8C00);

/// Color for "Strong" password strength level (green).
const Color kStrengthStrong = Color(0xFF43A047);

/// Color for "Very Strong" password strength level (dark green).
const Color kStrengthVeryStrong = Color(0xFF1B5E20);

// ─────────────────────────────────────────────────────────────────────────────
// OTP FIELD CONSTANTS (Phase 4)
// ─────────────────────────────────────────────────────────────────────────────

/// Default number of OTP boxes rendered (6 digits).

/// Gap between individual OTP boxes (in logical pixels).
const double kOtpBoxGap = 8.0;

/// Width and height of each OTP box (square).
const double kOtpBoxSize = 48.0;

/// Corner radius of each OTP box.
const double kOtpBoxBorderRadius = 10.0;

/// Border width for an OTP box in its normal (non-focused) state.
const double kOtpBoxBorderWidth = 1.5;

/// Border width for the currently-focused OTP box.
const double kOtpBoxFocusedBorderWidth = 2.0;

// ─────────────────────────────────────────────────────────────────────────────
// FIELD LAYOUT CONSTANTS (applies to all field types)
// ─────────────────────────────────────────────────────────────────────────────

/// Vertical padding inside each field's input area.
/// Increase for more touch-friendly spacing.
const double kFieldVerticalPadding = 14.0;

/// Horizontal padding inside each field's input area.
const double kFieldHorizontalPadding = 16.0;

/// Gap between field label and input container below it.
const double kLabelBottomGap = 6.0;

/// Gap between input container and error/helper text below it.
const double kHelperTopGap = 8.0;

/// Border radius applied to field containers (default).
const double kDefaultBorderRadius = 10.0;

/// Border width for normal state.
const double kDefaultBorderWidth = 1.5;

/// Border width for focused state (thicker to signal active).
const double kFocusedBorderWidth = 2.0;

// ─────────────────────────────────────────────────────────────────────────────
// VALIDATION CONSTANTS
// ─────────────────────────────────────────────────────────────────────────────

/// Debounce delay for real-time field validation.
/// 500ms balances responsiveness with avoiding excessive validation runs.
const Duration kValidationDebounce = Duration(milliseconds: 500);

// ─────────────────────────────────────────────────────────────────────────────
// ERROR MESSAGE DEFAULTS
// ─────────────────────────────────────────────────────────────────────────────

/// Default error message when a required field is empty.
const String kRequiredFieldMessage = 'This field is required';

/// Default error message for password too short.
const String kPasswordTooShortMessage =
    'Password must be at least 8 characters';

/// Default error message for insufficient password complexity.
const String kPasswordComplexityMessage =
    'Password must include uppercase, lowercase, number, and special character';

/// Default error message for invalid email format.
const String kInvalidEmailMessage = 'Enter a valid email address';

/// Default error message for invalid phone number.
const String kInvalidPhoneNumberMessage = 'Invalid phone number';

/// Default error message for phone number too short.
const String kPhoneNumberTooShortMessage = 'Phone number is too short';

/// Default error message for phone number too long.
const String kPhoneNumberTooLongMessage = 'Phone number is too long';

/// Default error message when OTP is incomplete.
/// Template: {length} is replaced with actual OTP length.
const String kOtpIncompleteMessage = 'OTP must be {length} digits';

// ─────────────────────────────────────────────────────────────────────────────
// HELPER TEXT & HINTS
// ─────────────────────────────────────────────────────────────────────────────

/// Semantic label for password visibility toggle.
const String kPasswordShowLabel = 'Show password';

/// Semantic label for password hide toggle.
const String kPasswordHideLabel = 'Hide password';

// ─────────────────────────────────────────────────────────────────────────────
// COUNTRY & PHONE CONSTANTS (Phase 3)
// ─────────────────────────────────────────────────────────────────────────────

/// Default country code for phone field when none is specified.
/// India is the default for this package. Override via [SmartPhoneConfig].
const String kDefaultPhoneCountryCode = 'IN';

/// Semantic label for country code picker.
const String kCountryPickerLabel = 'Select country code';

// ─────────────────────────────────────────────────────────────────────────────
// THEME CONSTANTS
// ─────────────────────────────────────────────────────────────────────────────

/// Lookup key for SmartFormTheme in Flutter's Theme system.
/// Never change this — it's used by `Theme.of(context).extension<SmartFormTheme>()`.
const String kSmartFormThemeKey = 'smart_form_theme';
