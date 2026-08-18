// lib/src/config/smart_phone_config.dart
//
// SmartPhoneConfig — sealed config for phone number field (Phase 3).
//
// Wraps intl_phone_field_v2 internally for the country-picker UI, and
// phone_numbers_parser for real per-country format validation (both are
// package-internal dependencies — SmartPhoneFieldImpl imports them directly;
// this config file does NOT expose their types publicly, so a consumer of
// smart_multi_form_fields never needs to import either package themselves).
//
// VALUE SEMANTICS (important):
// - Custom validators in `validators` receive the RAW NATIONAL NUMBER only
//   (no dial code) — e.g. "9876543210", not "+919876543210". This lets you
//   write country-agnostic length/pattern checks without worrying about the
//   dial code prefix.
// - The field's final `.value` (via GlobalKey<SmartBaseShellState>.value)
//   returns the FULL E.164 number — e.g. "+919876543210" — ready to send to
//   your backend.

part of 'smart_field_config.dart';

/// Configuration for [SmartFormField] when rendering a phone number input.
///
/// Renders a country-code picker (with flags) next to a national-number text
/// field. The selected country is auto-detected from the device's locale
/// unless [defaultCountryCode] is explicitly set.
///
/// `defaultCountryCode` is REQUIRED — pick whatever country your app
/// primarily targets. Users can still switch countries via the flag picker.
///
/// Example:
/// ```dart
/// SmartFormField(
///   config: SmartPhoneConfig(
///     label: 'Phone Number',
///     defaultCountryCode: 'IN', // ISO 3166-1 alpha-2
///     isRequired: true,
///   ),
/// )
/// ```
final class SmartPhoneConfig extends SmartFieldConfig {
  /// ISO 3166-1 alpha-2 country code (e.g. `'IN'`, `'US'`, `'GB'`) the field
  /// starts on when first built.
  ///
  /// REQUIRED — deliberately not optional. Auto-detecting a "default"
  /// country from device locale/language settings is unreliable (a device
  /// set to "English (United States)" reports US even when physically
  /// elsewhere), so this package does not attempt it. Instead, you — the
  /// developer — set this to whichever country your app primarily targets
  /// (e.g. the country your client operates in). Users outside that country
  /// can still change it via the flag/country picker at any time; this only
  /// controls what the field shows before the user touches it.
  ///
  /// Example:
  /// ```dart
  /// SmartPhoneConfig(
  ///   label: 'Phone Number',
  ///   defaultCountryCode: 'IN', // this app's primary market
  /// )
  /// ```
  final String defaultCountryCode;

  /// Fires whenever the user changes the selected country via the picker.
  ///
  /// Receives the new ISO alpha-2 code and dial code separately
  /// (e.g. `('IN', '+91')`) — plain strings, no dependency on any
  /// third-party package's types leaking into your code.
  final void Function(String isoCode, String dialCode)? onCountryChanged;

  /// Custom error message shown when the number fails format validation.
  ///
  /// Defaults to "Enter a valid phone number".
  final String? invalidNumberMessage;

  /// Whether to show the small dropdown chevron next to the flag.
  ///
  /// Defaults to true.
  final bool showDropdownIcon;

  /// Whether this field autofocuses when first built.
  ///
  /// Defaults to false.
  final bool autofocus;

  /// Optional padding around the flags button inside the input field.
  final EdgeInsetsGeometry? flagsButtonPadding;

  /// Optional margin around the flags button inside the input field.
  final EdgeInsets? flagsButtonMargin;

  /// Creates a phone field configuration.
  SmartPhoneConfig({
    // ── Shared base properties ─────────────────────────────────────────────
    AutovalidateMode validateMode = AutovalidateMode.disabled,
    String? label,
    String? hint,
    String? helperText,
    bool isRequired = false,
    List<String? Function(String?)> validators = const [],
    bool enabled = true,
    TextStyle? labelStyle,
    TextStyle? inputStyle,
    TextStyle? hintStyle,
    TextStyle? helperStyle,
    TextStyle? errorStyle,
    FocusNode? focusNode,
    TextEditingController? controller,
    FocusNode? nextFocusNode,
    TextInputAction? textInputAction,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onSubmitted,

    // ── Phone-specific parameters ───────────────────────────────────────────
    required this.defaultCountryCode,
    this.onCountryChanged,
    this.invalidNumberMessage,
    this.showDropdownIcon = true,
    this.autofocus = false,
    this.flagsButtonPadding,
    this.flagsButtonMargin,
  }) : super(
         label: label,
         hint: hint,
         helperText: helperText,
         isRequired: isRequired,
         validators: validators,
         enabled: enabled,
         // Phone numbers should never be auto-trimmed the same way names
         // are — leading/trailing whitespace in a phone field is usually a
         // paste artifact, so trimming is safe. Kept true (default) here.
         autoTrim: true,
         labelStyle: labelStyle,
         inputStyle: inputStyle,
         hintStyle: hintStyle,
         helperStyle: helperStyle,
         errorStyle: errorStyle,
         focusNode: focusNode,
         controller: controller,
         nextFocusNode: nextFocusNode,
         textInputAction: textInputAction,
         onChanged: onChanged,
         onSubmitted: onSubmitted,
       );

  @override
  SmartFieldType get type => SmartFieldType.phone;

  /// Returns a copy of this config with specified fields replaced.
  SmartPhoneConfig copyWith({
    AutovalidateMode? validateMode,
    String? label,
    String? hint,
    String? helperText,
    bool? isRequired,
    List<String? Function(String?)>? validators,
    bool? enabled,
    TextStyle? labelStyle,
    TextStyle? inputStyle,
    TextStyle? hintStyle,
    TextStyle? helperStyle,
    TextStyle? errorStyle,
    FocusNode? focusNode,
    TextEditingController? controller,
    FocusNode? nextFocusNode,
    TextInputAction? textInputAction,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onSubmitted,
    String? defaultCountryCode,
    void Function(String isoCode, String dialCode)? onCountryChanged,
    String? invalidNumberMessage,
    bool? showDropdownIcon,
    bool? autofocus,
    EdgeInsetsGeometry? flagsButtonPadding,
    EdgeInsets? flagsButtonMargin,
  }) => SmartPhoneConfig(
    validateMode: validateMode ?? this.validateMode,
    label: label ?? this.label,
    hint: hint ?? this.hint,
    helperText: helperText ?? this.helperText,
    isRequired: isRequired ?? this.isRequired,
    validators: validators ?? this.validators,
    enabled: enabled ?? this.enabled,
    labelStyle: labelStyle ?? this.labelStyle,
    inputStyle: inputStyle ?? this.inputStyle,
    hintStyle: hintStyle ?? this.hintStyle,
    helperStyle: helperStyle ?? this.helperStyle,
    errorStyle: errorStyle ?? this.errorStyle,
    focusNode: focusNode ?? this.focusNode,
    controller: controller ?? this.controller,
    nextFocusNode: nextFocusNode ?? this.nextFocusNode,
    textInputAction: textInputAction ?? this.textInputAction,
    onChanged: onChanged ?? this.onChanged,
    onSubmitted: onSubmitted ?? this.onSubmitted,
    defaultCountryCode: defaultCountryCode ?? this.defaultCountryCode,
    onCountryChanged: onCountryChanged ?? this.onCountryChanged,
    invalidNumberMessage: invalidNumberMessage ?? this.invalidNumberMessage,
    showDropdownIcon: showDropdownIcon ?? this.showDropdownIcon,
    autofocus: autofocus ?? this.autofocus,
    flagsButtonPadding: flagsButtonPadding ?? this.flagsButtonPadding,
    flagsButtonMargin: flagsButtonMargin ?? this.flagsButtonMargin,
  );
}
