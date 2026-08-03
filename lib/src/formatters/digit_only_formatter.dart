// lib/src/formatters/digit_only_formatter.dart
//
// DigitOnlyFormatter restricts input to digits only (0-9).
// Used by phone and OTP fields to prevent non-numeric input.

import 'package:flutter/services.dart';

/// Text input formatter that restricts input to digits only (0-9).
///
/// Useful for fields where only numbers are expected:
/// - Phone numbers (before country-specific formatting)
/// - OTP / verification codes
/// - Numeric IDs
/// - Quantity fields
///
/// Automatically applied by phone and OTP fields.
/// Can also be added manually to inputFormatters.
///
/// Example:
/// ```dart
/// SmartFormField(
///   config: SmartTextConfig(
///     label: 'PIN Code',
///     inputFormatters: [DigitOnlyFormatter()],
///   ),
/// )
/// ```
///
/// Behavior:
/// - User types "abc123" → Only "123" is kept
/// - User types "12#34" → Only "1234" is kept
/// - User pastes "phone123" → Only "123" is kept
class DigitOnlyFormatter extends TextInputFormatter {
  /// Filters the input to contain only digits.
  ///
  /// Receives the old value and new value from TextField.
  /// Returns a new value containing only digits (0-9).
  ///
  /// Non-digit characters are silently removed.
  /// The cursor position is adjusted to reflect removed characters.
  ///
  /// Examples:
  /// - "123abc456" → "123456"
  /// - "12-34-56" → "123456"
  /// - "abc" → ""
  /// - "123" → "123"
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Get the new text
    final newText = newValue.text;

    // Keep only digits (0-9)
    final digitsOnly = newText.replaceAll(RegExp(r'[^\d]'), '');

    // Preserve selection position (or place at end if out of bounds)
    var selectionIndex = newValue.selection.end;
    selectionIndex = min(selectionIndex, digitsOnly.length);

    // Return formatted value
    return newValue.copyWith(
      text: digitsOnly,
      selection: TextSelection.collapsed(offset: selectionIndex),
    );
  }

  /// Helper function: returns the minimum of two values.
  /// Used to adjust cursor position after filtering.
  static int min(int a, int b) => a < b ? a : b;
}
