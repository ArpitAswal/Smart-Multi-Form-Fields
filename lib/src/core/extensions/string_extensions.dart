// lib/src/core/extensions/string_extensions.dart
//
// Extension methods on Dart's native String type.
//
// PATTERN: Extensions instead of static utility classes.
// This keeps call-sites readable: "email".isValidEmail instead of StringUtils.isValidEmail("email")
// All methods are pure (no side effects) and null-safe.

/// Provides utility methods for string validation and transformation.
///
/// Used extensively throughout the smart_form_field package for validation,
/// sanitization, and formatting.
///
/// Example:
/// ```dart
/// "hello world".capitalizeWords()    // → "Hello World"
/// "jane@example.com".isValidEmail    // → true
/// "  trim me  ".smartTrim()           // → "trim me"
/// ```
extension SmartStringExtension on String {
  /// Trims leading and trailing whitespace AND collapses internal
  /// consecutive whitespace into a single space.
  ///
  /// Useful for normalizing user input before validation.
  ///
  /// Example:
  /// ```dart
  /// "  hello   world  ".smartTrim() // → "hello world"
  /// ```
  String smartTrim() => trim().replaceAll(RegExp(r'\s+'), ' ');

  /// Capitalizes the first character and lowercases the rest.
  ///
  /// Example:
  /// ```dart
  /// "hELLO".capitalizeFirst() // → "Hello"
  /// ```
  String capitalizeFirst() {
    if (isEmpty) return this;
    return this[0].toUpperCase() + substring(1).toLowerCase();
  }

  /// Capitalizes the first character of every word.
  ///
  /// Used by text field when [SmartTextConfig.autoCapitalizeWords] is enabled.
  ///
  /// Example:
  /// ```dart
  /// "hello world".capitalizeWords() // → "Hello World"
  /// ```
  String capitalizeWords() {
    if (isEmpty) return this;
    return split(' ').map((word) => word.capitalizeFirst()).join(' ');
  }

  /// Returns true if the string is a structurally valid email address.
  ///
  /// Follows RFC 5322 simplified pattern. Does NOT verify that the email
  /// actually exists — use an async validator for that.
  ///
  /// Pattern allows: local@domain.tld, with dots and hyphens.
  ///
  /// Example:
  /// ```dart
  /// "jane@example.com".isValidEmail   // → true
  /// "invalid.email".isValidEmail      // → false
  /// ```
  bool get isValidEmail {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9.a-zA-Z0-9.!#$%&*+/=?^_`{|}~-]+'
      r'@[a-zA-Z0-9]+\.[a-zA-Z]{2,}$',
    );
    return emailRegex.hasMatch(this);
  }

  /// Returns true if the string contains only numeric digits (0–9).
  ///
  /// Does NOT allow decimals, negative signs, or spaces.
  /// For more flexible numeric validation, use [isNumeric].
  ///
  /// Example:
  /// ```dart
  /// "12345".isDigitsOnly     // → true
  /// "123-45".isDigitsOnly    // → false
  /// ```
  bool get isDigitsOnly => RegExp(r'^\d+$').hasMatch(this);

  /// Returns true if the string is a parseable number (int or double).
  ///
  /// Allows negative signs and decimal points.
  /// Used for numeric field validation.
  ///
  /// Example:
  /// ```dart
  /// "123".isNumeric         // → true
  /// "-3.14".isNumeric       // → true
  /// "abc".isNumeric         // → false
  /// ```
  bool get isNumeric => double.tryParse(this) != null;

  /// Returns true if the string is a structurally valid URL.
  ///
  /// Accepts http and https schemes only.
  /// Does NOT make a network request or verify URL reachability.
  ///
  /// Example:
  /// ```dart
  /// "https://example.com".isValidUrl      // → true
  /// "http://example.com/path".isValidUrl  // → true
  /// "example.com".isValidUrl              // → false
  /// ```
  bool get isValidUrl {
    final urlRegex = RegExp(
      r'^(https?:\/\/)'
      r"(([a-zA-Z0-9$\-_.+!*'(),;:@&=]|%[0-9a-fA-F]{2})+"
      r"(\/(([a-zA-Z0-9$\-_.+!*'(),;:@&=]|%[0-9a-fA-F]{2})*))*)?"
      r"(\?([a-zA-Z0-9$\-_.+!*'(),;:@&=\/?]|%[0-9a-fA-F]{2})*)?$",
    );
    return urlRegex.hasMatch(this);
  }

  /// Returns true if the string meets minimum password complexity.
  ///
  /// Requirements:
  /// - At least 8 characters
  /// - Contains uppercase letter (A-Z)
  /// - Contains lowercase letter (a-z)
  /// - Contains digit (0-9)
  /// - Contains special character (!@#$%^&*(),.?":{}|<>)
  ///
  /// For more nuanced strength scoring, implement custom validation.
  ///
  /// Example:
  /// ```dart
  /// "Password123!".isStrongPassword   // → true
  /// "Password123".isStrongPassword    // → false (no special char)
  /// ```
  bool get isStrongPassword {
    if (length < 8) return false;
    final hasUpper = contains(RegExp(r'[A-Z]'));
    final hasLower = contains(RegExp(r'[a-z]'));
    final hasDigit = contains(RegExp(r'[0-9]'));
    final hasSpecial = contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));
    return hasUpper && hasLower && hasDigit && hasSpecial;
  }

  /// Returns true if the string is not empty after trimming.
  ///
  /// Useful for required field validation.
  ///
  /// Example:
  /// ```dart
  /// "hello".isNotBlank      // → true
  /// "   ".isNotBlank        // → false
  /// ```
  bool get isNotBlank => trim().isNotEmpty;

  /// Returns true if the string is empty or contains only whitespace.
  ///
  /// Example:
  /// ```dart
  /// "".isBlank          // → true
  /// "   ".isBlank       // → true
  /// "hello".isBlank     // → false
  /// ```
  bool get isBlank => trim().isEmpty;

  /// Returns the string with all whitespace removed.
  ///
  /// Example:
  /// ```dart
  /// "hello world".removeAllWhitespace()  // → "helloworld"
  /// ```
  String removeAllWhitespace() => replaceAll(RegExp(r'\s'), '');
}

/// Extension methods on nullable strings.
///
/// Allows safe operations without null checks at call-sites.
extension SmartNullableStringExtension on String? {
  /// Returns the string trimmed if non-null, or an empty string if null.
  ///
  /// Safe to use in validators without null-safety checks.
  ///
  /// Example:
  /// ```dart
  /// String? value = null;
  /// print(value.orEmpty);  // → ""
  /// ```
  String get orEmpty => this?.trim() ?? '';

  /// Returns true if the nullable string is null, empty, or whitespace-only.
  bool get isNullOrBlank => this == null || this!.isBlank;

  /// Returns true if the nullable string is non-null and not blank.
  bool get isNotNullOrBlank => !isNullOrBlank;
}
