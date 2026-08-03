// lib/src/core/utils/validators.dart
//
// Shared validation functions used by multiple field types.
//
// All validators follow the pattern: String? Function(String?)
// This means they receive a nullable string and return null (valid) or error message (invalid).
//
// IMPORTANT: These are helper validators. Field implementations may have additional
// built-in validation logic specific to their type.

import '../constants/smart_constants.dart';
import '../extensions/string_extensions.dart';

/// A validator function type used throughout smart_form_field.
///
/// Returns null if the value is valid, or an error message if invalid.
typedef SmartValidator = String? Function(String?);

/// Provides built-in validators for common validation scenarios.
///
/// Example usage:
/// ```dart
/// SmartTextConfig(
///   label: 'Email',
///   validators: [
///     SmartValidators.required,
///     SmartValidators.email,
///   ],
/// )
/// ```
class SmartValidators {
  // Private constructor to prevent instantiation
  SmartValidators._();

  /// Validator that requires the field to be non-empty.
  ///
  /// Returns an error if the value is null or blank (only whitespace).
  /// This is typically used as the first validator in a chain.
  ///
  /// Example:
  /// ```dart
  /// SmartValidators.required('');          // → "This field is required"
  /// SmartValidators.required('hello');     // → null (valid)
  /// ```
  static String? required(String? value) {
    if (value.isNullOrBlank) {
      return kRequiredFieldMessage;
    }
    return null;
  }

  /// Validator for email address format.
  ///
  /// Allows the field to be empty (use [required] first if field is mandatory).
  /// Returns an error if the value doesn't match email pattern.
  ///
  /// Uses the [isValidEmail] extension method internally.
  /// Does NOT verify that the email actually exists.
  ///
  /// Example:
  /// ```dart
  /// SmartValidators.email('');                    // → null (allows empty)
  /// SmartValidators.email('jane@example.com');    // → null (valid)
  /// SmartValidators.email('invalid.email');       // → error message
  /// ```
  static String? email(String? value) {
    if (value.isNullOrBlank) {
      return null; // Allow empty (pair with 'required' if mandatory)
    }
    if (!value!.isValidEmail) {
      return kInvalidEmailMessage;
    }
    return null;
  }

  /// Validator for minimum string length.
  ///
  /// Allows the field to be empty (use [required] first if field is mandatory).
  /// Returns an error if the trimmed value is shorter than [minLength].
  ///
  /// Example:
  /// ```dart
  /// SmartValidators.minLength(5)('');        // → null (allows empty)
  /// SmartValidators.minLength(5)('hello');   // → null (exactly 5)
  /// SmartValidators.minLength(5)('hi');      // → error message
  /// ```
  static SmartValidator minLength(int minLength) {
    return (String? value) {
      if (value.isNullOrBlank) {
        return null; // Allow empty
      }
      if (value!.length < minLength) {
        return 'Must be at least $minLength characters';
      }
      return null;
    };
  }

  /// Validator for maximum string length.
  ///
  /// Allows the field to be empty.
  /// Returns an error if the trimmed value exceeds [maxLength].
  ///
  /// Example:
  /// ```dart
  /// SmartValidators.maxLength(10)('');         // → null (allows empty)
  /// SmartValidators.maxLength(10)('hello');    // → null (under limit)
  /// SmartValidators.maxLength(10)('this is too long');  // → error
  /// ```
  static SmartValidator maxLength(int maxLength) {
    return (String? value) {
      if (value.isNullOrBlank) {
        return null; // Allow empty
      }
      if (value!.length > maxLength) {
        return 'Must be at most $maxLength characters';
      }
      return null;
    };
  }

  /// Validator that the value matches a regex pattern.
  ///
  /// Allows the field to be empty (use [required] first if mandatory).
  /// Returns an error if the value doesn't match the pattern.
  ///
  /// Example:
  /// ```dart
  /// final phoneRegex = RegExp(r'^\d{10}$');
  /// SmartValidators.pattern(phoneRegex, 'Must be 10 digits')('1234567890');
  /// ```
  static SmartValidator pattern(RegExp regex, [String? errorMessage]) {
    return (String? value) {
      if (value.isNullOrBlank) {
        return null; // Allow empty
      }
      if (!regex.hasMatch(value!)) {
        return errorMessage ?? 'Invalid format';
      }
      return null;
    };
  }

  /// Validator for strong password.
  ///
  /// Requires:
  /// - At least 8 characters
  /// - Uppercase, lowercase, digit, and special character
  ///
  /// Uses [isStrongPassword] extension internally.
  ///
  /// Example:
  /// ```dart
  /// SmartValidators.strongPassword('');           // → null (allows empty)
  /// SmartValidators.strongPassword('Weak');       // → error (too short)
  /// SmartValidators.strongPassword('Pass123!');   // → null (valid)
  /// ```
  static String? strongPassword(String? value) {
    if (value.isNullOrBlank) {
      return null; // Allow empty (pair with 'required' if mandatory)
    }
    if (!value!.isStrongPassword) {
      return kPasswordComplexityMessage;
    }
    return null;
  }

  /// Validator for numeric values.
  ///
  /// Allows the field to be empty.
  /// Returns an error if the value cannot be parsed as a number.
  ///
  /// Example:
  /// ```dart
  /// SmartValidators.numeric('')('');       // → null (allows empty)
  /// SmartValidators.numeric()('123');      // → null (valid)
  /// SmartValidators.numeric()('-3.14');    // → null (valid)
  /// SmartValidators.numeric()('abc');      // → error
  /// ```
  static String? numeric(String? value) {
    if (value.isNullOrBlank) {
      return null; // Allow empty
    }
    if (!value!.isNumeric) {
      return 'Must be a valid number';
    }
    return null;
  }

  /// Validator for URL format.
  ///
  /// Allows the field to be empty.
  /// Accepts http and https schemes only.
  /// Does NOT verify that the URL is reachable.
  ///
  /// Example:
  /// ```dart
  /// SmartValidators.url('')('');                          // → null
  /// SmartValidators.url()('https://example.com');         // → null
  /// SmartValidators.url()('example.com');                 // → error (no scheme)
  /// ```
  static String? url(String? value) {
    if (value.isNullOrBlank) {
      return null; // Allow empty
    }
    if (!value!.isValidUrl) {
      return 'Enter a valid URL (http or https)';
    }
    return null;
  }

  /// Validator that the field matches another field's value.
  ///
  /// Useful for password confirmation fields.
  /// Allows both fields to be empty (use [required] if mandatory).
  ///
  /// Example:
  /// ```dart
  /// final passwordController = TextEditingController();
  /// SmartTextConfig(
  ///   label: 'Confirm Password',
  ///   validators: [
  ///     SmartValidators.match(passwordController.text, 'Passwords must match'),
  ///   ],
  /// )
  /// ```
  static SmartValidator match(String? otherValue, [String? errorMessage]) {
    return (String? value) {
      if (value.isNullOrBlank && otherValue.isNullOrBlank) {
        return null; // Both empty is valid
      }
      if (value != otherValue) {
        return errorMessage ?? 'Fields do not match';
      }
      return null;
    };
  }

  /// Validator that accepts custom validation logic.
  ///
  /// Use when built-in validators don't cover your use case.
  ///
  /// Example:
  /// ```dart
  /// SmartTextConfig(
  ///   label: 'Username',
  ///   validators: [
  ///     SmartValidators.custom(
  ///       (value) => value == 'admin' ? null : 'Username unavailable',
  ///     ),
  ///   ],
  /// )
  /// ```
  static SmartValidator custom(SmartValidator validator) {
    return validator;
  }
}
