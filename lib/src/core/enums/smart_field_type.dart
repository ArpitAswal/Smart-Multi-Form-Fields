// lib/src/core/enums/smart_field_type.dart
//
// SmartFieldType enum defines all field types supported by SmartFormField.
//
// Each value corresponds to a sealed config class and a field implementation:
// - text        → SmartTextConfig         → SmartTextFieldImpl
// - password    → SmartPasswordConfig     → SmartPasswordFieldImpl
// - phone       → SmartPhoneConfig        → SmartPhoneFieldImpl
// - otp         → SmartOtpConfig          → SmartOtpFieldImpl
// - date        → SmartDateConfig         → SmartDateFieldImpl
// - dropdown    → SmartDropdownConfig     → SmartDropdownFieldImpl
// - file        → SmartFileConfig         → SmartFileFieldImpl
//
// This enum is the public interface for field type selection.
// Internally, SmartFormField uses pattern matching on config types.

/// Enumerates all field types supported by SmartFormField.
///
/// Each field type is paired with a specific [SmartFieldConfig] subclass.
/// Use [SmartFieldType] only for documentation; in actual usage,
/// the config type (SmartTextConfig, SmartPasswordConfig, etc.) determines
/// the field behavior.
///
/// Example:
/// ```dart
/// // Text field
/// SmartFormField(
///   config: SmartTextConfig(
///     label: 'Name',
///     hint: 'Enter your name',
///   ),
/// )
///
/// // Password field (in Phase 2)
/// SmartFormField(
///   config: SmartPasswordConfig(
///     label: 'Password',
///   ),
/// )
/// ```
enum SmartFieldType {
  /// General text input with max/min length, capitalization, and multiline support.
  ///
  /// Paired with [SmartTextConfig].
  /// Use for: names, emails (without validation), addresses, notes, descriptions.
  text,

  /// Password input with visibility toggle and strength meter (Phase 2).
  ///
  /// Paired with [SmartPasswordConfig].
  /// Use for: password entry, confirmation fields.
  password,

  /// Phone number input with country code picker (Phase 3).
  ///
  /// Paired with [SmartPhoneConfig].
  /// Use for: phone number entry with international support.
  phone,

  /// One-time password input with segmented boxes (Phase 4).
  ///
  /// Paired with [SmartOtpConfig].
  /// Use for: SMS OTP, app-generated codes.
  otp,

  /// Date/time picker with multiple modes (Phase 5).
  ///
  /// Paired with [SmartDateConfig].
  /// Use for: birthdate, appointment date, date ranges, time selection.
  date,

  /// Searchable dropdown with options (Phase 6).
  ///
  /// Paired with [SmartDropdownConfig].
  /// Use for: country selection, category selection, state/province, etc.
  dropdown,

  /// File/image picker with validation (Phase 7).
  ///
  /// Paired with [SmartFileConfig].
  /// Use for: image uploads, document uploads, profile pictures.
  file,
}
