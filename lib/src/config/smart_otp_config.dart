// lib/src/config/smart_otp_config.dart
//
// SmartOtpConfig — sealed config for OTP / PIN code field (Phase 4).
//
part of 'smart_field_config.dart';

/// Configuration for SmartFormField when rendering an OTP or PIN input.
///
/// The value is a string of ASCII digits, so a leading zero is preserved.
/// Use [SmartOtpConfig.pin] for a masked PIN with SMS suggestions disabled.
///
/// Example — minimal:
/// ```dart
/// SmartFormField(
///   config: SmartOtpConfig(
///     label: 'Verification Code',
///     isRequired: true,
///   ),
/// )
/// ```
///
/// Example — auto-submit on completion, masked like a PIN:
/// ```dart
/// SmartFormField(
///   config: SmartOtpConfig(
///     label: 'Enter PIN',
///     length: 4,
///     obscureText: true,
///     autoSubmit: true,
///     onSubmitted: (code) => verifyOtp(code),
///   ),
/// )
/// ```
final class SmartOtpConfig extends SmartFieldConfig {
  /// Creates an OTP field configuration.
  SmartOtpConfig({
    // ── Shared base properties ─────────────────────────────────────────────
    super.label,
    super.helperText,
    super.isRequired = false,
    super.validators = const [],
    super.enabled = true,
    super.labelStyle,
    super.inputStyle,
    super.helperStyle,
    super.errorStyle,
    super.focusNode,
    super.controller,
    super.nextFocusNode,
    super.textInputAction,
    super.onChanged,
    super.onSubmitted,

    // ── OTP-specific parameters ─────────────────────────────────────────────
    this.length = 6,
    this.obscureText = false,
    this.obscuringCharacter = '●',
    this.enableSmsAutofill = true,
    this.onCompleted,
    this.autoSubmit = false,
    this.autofocus = false,
    this.enabledBorderColor,
    this.focusedBorderColor,
    this.errorBorderColor,
  }) : super(hint: null, hintStyle: null, autoTrim: false) {
    if (length < 1) {
      throw RangeError.range(length, 1, null, 'length');
    }
    if (obscuringCharacter.length != 1) {
      throw ArgumentError.value(
        obscuringCharacter,
        'obscuringCharacter',
        'Must be one UTF-16 code unit',
      );
    }
  }

  /// Creates a masked numeric PIN, with four digits and SMS autofill off.
  SmartOtpConfig.pin({
    String? label,
    String? helperText,
    bool isRequired = false,
    List<String? Function(String?)> validators = const [],
    bool enabled = true,
    TextStyle? labelStyle,
    TextStyle? inputStyle,
    TextStyle? helperStyle,
    TextStyle? errorStyle,
    FocusNode? focusNode,
    TextEditingController? controller,
    FocusNode? nextFocusNode,
    TextInputAction? textInputAction,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onSubmitted,
    int length = 4,
    String obscuringCharacter = '●',
    ValueChanged<String>? onCompleted,
    bool autoSubmit = false,
    bool autofocus = false,
    Color? enabledBorderColor,
    Color? focusedBorderColor,
    Color? errorBorderColor,
  }) : this(
         label: label,
         helperText: helperText,
         isRequired: isRequired,
         validators: validators,
         enabled: enabled,
         labelStyle: labelStyle,
         inputStyle: inputStyle,
         helperStyle: helperStyle,
         errorStyle: errorStyle,
         focusNode: focusNode,
         controller: controller,
         nextFocusNode: nextFocusNode,
         textInputAction: textInputAction,
         onChanged: onChanged,
         onSubmitted: onSubmitted,
         length: length,
         obscureText: true,
         obscuringCharacter: obscuringCharacter,
         enableSmsAutofill: false,
         onCompleted: onCompleted,
         autoSubmit: autoSubmit,
         autofocus: autofocus,
         enabledBorderColor: enabledBorderColor,
         focusedBorderColor: focusedBorderColor,
         errorBorderColor: errorBorderColor,
       );

  /// Number of OTP boxes (and therefore the required code length).
  ///
  /// Defaults to 6 and must be positive.
  final int length;

  /// Whether entered digits are masked (shown as a dot) instead of the
  /// actual digit — same concept as [SmartPasswordConfig.obscuringCharacter],
  /// useful when the OTP field is being reused as a PIN entry.
  ///
  /// Defaults to false (digits visible — the normal OTP case).
  final bool obscureText;

  /// The character shown in place of a digit when [obscureText] is true.
  ///
  /// Defaults to '●'. Must be one UTF-16 code unit for Flutter's text editor.
  final String obscuringCharacter;

  /// Requests one-time code suggestions from the platform, enabled by default.
  ///
  /// The OS autofill service decides when to offer a suggestion. The field
  /// does not read SMS or request SMS permissions. Apps that already obtain
  /// a code can assign it to their supplied [controller].
  final bool enableSmsAutofill;

  /// Reports a changed value containing exactly [length] digits.
  ///
  /// Fires again for a different full code or after clearing and re-entry.
  /// It reports completion before custom validation or app verification.
  final ValueChanged<String>? onCompleted;

  /// Validates each newly completed code and calls [onSubmitted] on success.
  ///
  /// Defaults to false. The keyboard action can submit in either mode. After
  /// successful submission, focus moves to [nextFocusNode] if provided and
  /// otherwise the keyboard is dismissed. The app verifies the actual code.
  final bool autoSubmit;

  /// Border color for the OTP boxes in their resting (enabled) state.
  /// Falls back to `InputDecorationTheme.enabledBorder.borderSide.color` or `colorScheme.outline`.
  final Color? enabledBorderColor;

  /// Border color for the actively focused OTP box.
  /// Falls back to `InputDecorationTheme.focusedBorder.borderSide.color` or `colorScheme.primary`.
  final Color? focusedBorderColor;

  /// Border color for all OTP boxes when a validation error is present.
  /// Falls back to `InputDecorationTheme.errorBorder.borderSide.color` or `colorScheme.error`.
  final Color? errorBorderColor;

  /// Whether this field autofocuses when first built.
  ///
  /// Defaults to false.
  final bool autofocus;

  @override
  SmartFieldType get type => SmartFieldType.otp;

  /// Returns a copy of this config with specified fields replaced.
  SmartOtpConfig copyWith({
    String? label,
    String? helperText,
    bool? isRequired,
    List<String? Function(String?)>? validators,
    bool? enabled,
    TextStyle? labelStyle,
    TextStyle? inputStyle,
    TextStyle? helperStyle,
    TextStyle? errorStyle,
    FocusNode? focusNode,
    TextEditingController? controller,
    FocusNode? nextFocusNode,
    TextInputAction? textInputAction,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onSubmitted,
    int? length,
    bool? obscureText,
    String? obscuringCharacter,
    bool? enableSmsAutofill,
    ValueChanged<String>? onCompleted,
    bool? autoSubmit,
    bool? autofocus,
    Color? enabledBorderColor,
    Color? focusedBorderColor,
    Color? errorBorderColor,
  }) => SmartOtpConfig(
    label: label ?? this.label,
    helperText: helperText ?? this.helperText,
    isRequired: isRequired ?? this.isRequired,
    validators: validators ?? this.validators,
    enabled: enabled ?? this.enabled,
    labelStyle: labelStyle ?? this.labelStyle,
    inputStyle: inputStyle ?? this.inputStyle,
    helperStyle: helperStyle ?? this.helperStyle,
    errorStyle: errorStyle ?? this.errorStyle,
    focusNode: focusNode ?? this.focusNode,
    controller: controller ?? this.controller,
    nextFocusNode: nextFocusNode ?? this.nextFocusNode,
    textInputAction: textInputAction ?? this.textInputAction,
    onChanged: onChanged ?? this.onChanged,
    onSubmitted: onSubmitted ?? this.onSubmitted,
    length: length ?? this.length,
    obscureText: obscureText ?? this.obscureText,
    obscuringCharacter: obscuringCharacter ?? this.obscuringCharacter,
    enableSmsAutofill: enableSmsAutofill ?? this.enableSmsAutofill,
    onCompleted: onCompleted ?? this.onCompleted,
    autoSubmit: autoSubmit ?? this.autoSubmit,
    autofocus: autofocus ?? this.autofocus,
    enabledBorderColor: enabledBorderColor ?? this.enabledBorderColor,
    focusedBorderColor: focusedBorderColor ?? this.focusedBorderColor,
    errorBorderColor: errorBorderColor ?? this.errorBorderColor,
  );
}
