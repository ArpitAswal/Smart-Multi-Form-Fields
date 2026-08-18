// lib/src/config/smart_field_config.dart
//
// SmartFieldConfig is the SEALED BASE CLASS for all field configurations.
//
// SEALED CLASS PATTERN:
// - Cannot be extended by external code (only subclasses in this package)
// - Guarantees compiler knows all subtypes
// - Enables exhaustive pattern matching in SmartFormField dispatcher
//
// DESIGN:
// Each field type (text, password, phone, etc.) has its own config subclass
// containing ONLY properties relevant to that type. This eliminates:
// - Unused properties cluttering memory
// - Confusion (no OTP-specific options in a text field config)
// - Type mismatches (IDE autocomplete guides correct usage)

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/enums/password_strength.dart';
import '../core/enums/smart_field_type.dart';

part 'smart_text_config.dart';
part 'smart_password_config.dart';
part 'smart_phone_config.dart';
part 'smart_otp_config.dart';
part 'smart_date_config.dart';
part 'smart_dropdown_config.dart';
part 'smart_file_config.dart';

/// Base sealed configuration class for all SmartFormField types.
///
/// This class is sealed, meaning only subclasses defined within this package
/// can extend it. This enables:
///
/// 1. **Type Safety**: SmartFormField dispatcher can use exhaustive pattern matching
/// 2. **Guidance**: IDE shows only relevant config subclass
/// 3. **No Dead Properties**: Text fields don't carry OTP-specific settings
/// 4. **Extensibility**: New field types add new subclasses without changing base
///
/// The configuration hierarchy is:
/// ```
/// SmartFieldConfig (sealed)
/// ├── SmartTextConfig       (text input)
/// ├── SmartPasswordConfig   (password with visibility toggle)
/// ├── SmartPhoneConfig      (phone with country picker)
/// ├── SmartOtpConfig        (OTP with segmented boxes)
/// ├── SmartDateConfig       (date/time picker)
/// ├── SmartDropdownConfig   (searchable dropdown)
/// └── SmartFileConfig       (file/image picker)
/// ```
///
/// Each subclass contains:
/// - Shared properties (label, hint, validators, etc.)
/// - Type-specific properties (only relevant to that field type)
///
/// Example:
/// ```dart
/// // Correct: SmartTextConfig for text field
/// SmartFormField(
///   config: SmartTextConfig(
///     label: 'Name',
///     maxLength: 100,
///   ),
/// )
///
/// // Correct: SmartPasswordConfig for password field
/// SmartFormField(
///   config: SmartPasswordConfig(
///     label: 'Password',
///     minPasswordLength: 8,
///   ),
/// )
///
/// // Compiler error: cannot pass password config to text field
/// // (prevents mixing configs and implementations)
/// ```
sealed class SmartFieldConfig {
  /// Protected constructor (can only be called by subclasses).
  ///
  /// The protected access level ensures only sealed subclasses
  /// in this package can instantiate the base class.

  const SmartFieldConfig({
    required this.label,
    required this.hint,
    required this.helperText,
    required this.isRequired,
    required this.validators,
    required this.enabled,
    required this.autoTrim,
    required this.labelStyle,
    required this.inputStyle,
    required this.hintStyle,
    required this.helperStyle,
    required this.errorStyle,
    required this.focusNode,
    required this.controller,
    required this.nextFocusNode,
    required this.textInputAction,
    required this.onChanged,
    required this.onSubmitted,
    this.validateMode = AutovalidateMode.disabled,
  });

  /// The enum representation of this field's type.
  SmartFieldType get type;

  /// Displayed above the input field for accessibility and user guidance.
  ///
  /// Required for all fields (best practice for accessibility).
  /// Shown with a red asterisk (*) when [isRequired] is true.
  ///
  /// Example: "Email Address", "Password", "Phone Number"
  /// How this field should automatically validate itself.
  ///
  /// Defaults to [AutovalidateMode.disabled].
  final AutovalidateMode validateMode;

  /// Displayed above the input field for accessibility and user guidance.
  ///
  /// Required for all fields (best practice for accessibility).
  /// Shown with a red asterisk (*) when [isRequired] is true.
  ///
  /// Example: "Email Address", "Password", "Phone Number"
  final String? label;

  /// Placeholder text shown inside the field when it's empty.
  ///
  /// Should describe the expected format.
  /// Example: "jane@example.com", "john.doe", "+1 (555) 000-0000"
  final String? hint;

  /// Helper text displayed below the field at all times.
  ///
  /// Used for format hints, instructions, or examples.
  /// Replaced by error text when validation fails.
  ///
  /// Example: "Must be 8-60 characters", "We'll text you a code"
  final String? helperText;

  /// Whether this field is required (must be non-empty).
  ///
  /// When true:
  /// - Red asterisk (*) appears next to label
  /// - Empty validation error shown on blur
  /// - Often used in form submission validation
  ///
  /// Defaults to false (fields are optional by default).
  final bool isRequired;

  /// List of validator functions applied in sequence.
  ///
  /// Each validator receives the field value and returns:
  /// - null: validation passed
  /// - String: validation failed with this error message
  ///
  /// Validators run in order; the FIRST error is shown to the user.
  /// After that, subsequent validators don't run (short-circuit).
  ///
  /// Example:
  /// ```dart
  /// validators: [
  ///   (value) => value?.isEmpty ?? true ? 'Required' : null,
  ///   (value) => value!.length < 5 ? 'Too short' : null,
  ///   (value) => value!.contains('@') ? null : 'Need @',
  /// ]
  /// ```
  ///
  /// See [SmartValidators] for built-in validators.
  final List<String? Function(String?)> validators;

  /// Whether this field is enabled and accepts user input.
  ///
  /// When false:
  /// - Field appears grayed out
  /// - User cannot type or interact
  /// - Existing value is readable
  /// - Validation is skipped on blur
  ///
  /// Defaults to true (enabled by default).
  /// Use to disable fields conditionally (e.g., waiting for API response).
  final bool enabled;

  /// Whether to automatically strip leading/trailing whitespace.
  ///
  /// Applied before validation and when accessing field value.
  ///
  /// Example:
  /// - User types: "  hello world  "
  /// - After autoTrim: "hello world"
  /// - Validators receive: "hello world"
  ///
  /// Defaults to true (almost always desirable).
  final bool autoTrim;

  /// Custom text style for the field label.
  ///
  /// If null, inherits from theme's labelMedium style.
  /// Use when you need a distinct label appearance.
  final TextStyle? labelStyle;

  /// Custom text style for user-typed text inside the field.
  ///
  /// If null, inherits from theme's bodyMedium style.
  /// Use for special fonts (e.g., monospace for OTP).
  final TextStyle? inputStyle;

  /// Custom text style for the hint text inside the field.
  ///
  /// If null, inherits from theme's bodySmall style.
  /// Use when you need a distinct hint appearance.
  final TextStyle? hintStyle;

  /// Custom text style for the helper text below the field.
  ///
  /// If null, inherits from theme's bodySmall style.
  /// Use when you need a distinct helper appearance.
  final TextStyle? helperStyle;

  /// Custom text style for the error text when validation fails.
  ///
  /// If null, inherits from theme's bodySmall style.
  /// Use when you need a distinct error appearance.
  final TextStyle? errorStyle;

  /// The FocusNode for this field.
  ///
  /// Provide one if you need:
  /// - Programmatic focus control
  /// - To listen to focus changes
  /// - To manage focus across multiple fields
  ///
  /// If null, a node is created internally and disposed with the field.
  final FocusNode? focusNode;

  /// The TextEditingController for this field.
  ///
  /// Provide your own controller when you need to:
  /// - Read or set the field's text from outside the widget
  /// - Listen to every keystroke via `controller.addListener(...)`
  /// - Pre-fill a value before the widget builds
  /// - Share the value with another widget on screen
  ///
  /// This mirrors [focusNode]: if you provide one, YOU own it and YOU must
  /// call `controller.dispose()` yourself. If null (the default), the field
  /// creates and disposes its own internal controller automatically.
  ///
  /// IMPORTANT: each field should get its OWN controller. Do not share one
  /// controller across multiple unrelated fields.
  final TextEditingController? controller;

  /// The FocusNode of the NEXT field in the form.
  ///
  /// When provided, pressing the keyboard's "Next" button
  /// automatically focuses the next field.
  /// Part of the smart focus traversal system.
  ///
  /// Example:
  /// ```dart
  /// final passwordFocusNode = FocusNode();
  /// SmartFormField(
  ///   config: SmartTextConfig(
  ///     label: 'Email',
  ///     nextFocusNode: passwordFocusNode,
  ///   ),
  /// )
  /// ```
  final FocusNode? nextFocusNode;

  /// The action shown on the keyboard's submit/return button.
  ///
  /// Defaults to:
  /// - TextInputAction.next (if [nextFocusNode] is set)
  /// - TextInputAction.done (if this is the last field)
  ///
  /// Override for specific behavior (e.g., send, search).
  final TextInputAction? textInputAction;

  /// Callback fired every time the field value changes.
  ///
  /// Receives the current value as it's being typed.
  /// Useful for:
  /// - Real-time validation
  /// - Updating dependent fields
  /// - Live character count display
  ///
  /// Called frequently; avoid expensive operations.
  ///
  /// Example:
  /// ```dart
  /// onChanged: (value) {
  ///   print('User typed: $value');
  ///   setState(() => characterCount = value.length);
  /// }
  /// ```
  final ValueChanged<String>? onChanged;

  /// Callback fired when the user submits the field.
  ///
  /// Triggered by:
  /// - Tapping the keyboard's return/send button
  /// - Programmatically calling the submit action
  ///
  /// Useful for:
  /// - Submitting forms
  /// - Moving to the next screen
  /// - Triggering searches
  ///
  /// Example:
  /// ```dart
  /// onSubmitted: (value) {
  ///   print('User submitted: $value');
  ///   _submitForm();
  /// }
  /// ```
  final ValueChanged<String>? onSubmitted;
}
