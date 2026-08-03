// lib/src/formatters/capitalize_formatter.dart
//
// CapitalizeFormatter capitalizes the first letter of each word as the user types.
//
// PATTERN: TextInputFormatter (Flutter standard for input transformation).
//
// DESIGN DECISION — only the FIRST letter of each word is uppercased.
// Other letters are left in whatever case the user typed them.
// This is intentional: names like "McDonald" or "iPhone" must be preserved.
// If you need ALL-CAPS or all-lower, use a separate formatter.
//
// BUG-FIX NOTE (important for future maintainers):
// The naive implementation calls selection: TextSelection.collapsed(offset: text.length)
// which collapses the cursor to the END of the field on every keystroke.
// This breaks editing in the middle of text (cursor jumps to end).
// The correct fix: copy the selection from newValue and clamp it to the new text length.

import 'package:flutter/services.dart';

/// Text input formatter that capitalizes the first letter of each word.
///
/// Applies automatic capitalization as the user types — character by character.
/// Only the first letter AFTER a space (or at position 0) is uppercased.
/// All other characters are left exactly as the user typed them.
///
/// This is applied automatically when [SmartTextConfig.autoCapitalizeWords] is true.
/// It can also be added manually to [SmartTextConfig.inputFormatters].
///
/// Examples:
/// - "hello world" → "Hello World"
/// - "john doe"    → "John Doe"
/// - "mcdonald"   → "Mcdonald"  (preserves user intent for mid-word casing)
/// - "iPhone"      → "IPhone"    (capitalizes first letter; user can correct rest)
///
/// Editing in the middle of text works correctly — the cursor does NOT jump to the end.
class CapitalizeFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Nothing to format
    if (newValue.text.isEmpty) return newValue;

    // Walk through every character and capitalize the first letter
    // of each word (defined as: position 0 OR the char after a space).
    final text = newValue.text;
    final buffer = StringBuffer();

    for (int i = 0; i < text.length; i++) {
      final char = text[i];
      // Capitalize when: first character OR immediately after a space
      final shouldCapitalize = i == 0 || text[i - 1] == ' ';
      buffer.write(shouldCapitalize ? char.toUpperCase() : char);
    }

    final formatted = buffer.toString();

    // If nothing changed (text was already capitalized), return newValue as-is
    // to avoid unnecessary rebuild and selection reset.
    if (formatted == newValue.text) return newValue;

    // CRITICAL: preserve the user's selection position.
    // Collapsing to `offset: formatted.length` would jump the cursor to the end
    // on every keystroke, making mid-text editing impossible.
    // Instead, clamp the original selection to the new text bounds.
    final clampedBase = newValue.selection.baseOffset.clamp(
      0,
      formatted.length,
    );
    final clampedExtent = newValue.selection.extentOffset.clamp(
      0,
      formatted.length,
    );

    return TextEditingValue(
      text: formatted,
      selection: TextSelection(
        baseOffset: clampedBase,
        extentOffset: clampedExtent,
        affinity: newValue.selection.affinity,
        isDirectional: newValue.selection.isDirectional,
      ),
    );
  }
}
