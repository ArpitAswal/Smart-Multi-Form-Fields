// lib/src/config/smart_otp_config.dart
//
// SmartOtpConfig — sealed config for OTP / PIN code field (Phase 4).
//
// ARCHITECTURE NOTE:
// Unlike SmartPhoneConfig, this field wraps NO third-party package. A single
// underlying (visually hidden) TextField captures all real input — typed
// digits AND full SMS autofill in one shot via AutofillHints.oneTimeCode,
// which is a confirmed-real Flutter API (Android: AUTOFILL_HINT_SMS_OTP,
// iOS: oneTimeCode). A Row of decorated boxes on top simply DISPLAYS that
// field's current text, one character per box. This avoids the entire class
// of bugs Phone hit (double error rendering, FormFieldState fights) since
// we own 100% of the rendering — no opinionated third-party widget involved.
//
// VALUE SEMANTICS:
// - Custom validators in `validators` receive the full entered code as a
//   single string (e.g. "482913"), not per-box values.
// - `.value` (via GlobalKey<SmartBaseShellState>.value) returns that same
//   full code string.

part of 'smart_field_config.dart';

/// Configuration for [SmartFormField] when rendering an OTP / PIN code input.
///
/// Renders [length] individual boxes. Typing fills boxes left-to-right;
/// backspace on an empty box moves focus to the previous box and clears it.
/// SMS autofill (iOS out-of-the-box, Android via the platform's SMS
/// Retriever/User Consent autofill service) fills all boxes at once when
/// [enableSmsAutofill] is true (the default).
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
///     onCompleted: (code) => print('Code entered: $code'),
///     onSubmitted: (code) => verifyOtp(code),
///   ),
/// )
/// ```
final class SmartOtpConfig extends SmartFieldConfig {
  /// Number of OTP boxes (and therefore the required code length).
  ///
  /// Defaults to 6 — the most common OTP length. Set to 4 for PIN-style
  /// codes, or any other length your backend expects.
  final int length;

  /// Whether entered digits are masked (shown as a dot) instead of the
  /// actual digit — same concept as [SmartPasswordConfig.obscuringCharacter],
  /// useful when the OTP field is being reused as a PIN entry.
  ///
  /// Defaults to false (digits visible — the normal OTP case).
  final bool obscureText;

  /// The character shown in place of a digit when [obscureText] is true.
  ///
  /// Defaults to '●'.
  final String obscuringCharacter;

  /// Controls HOW the code is entered (Manual vs OS Autofill).
  ///
  /// When true (default): The operating system actively listens for incoming
  /// text messages containing OTP codes.
  /// - **iOS**: Works automatically. iOS parses incoming SMS and suggests the code
  ///   above the keyboard.
  /// - **Android**: Uses the SMS User Consent API. Android intercepts the SMS and
  ///   prompts the user to allow the app to read it.
  ///
  /// **Permissions**: This requires NO special permissions (like READ_SMS) on
  /// either platform. It uses secure, native OS APIs.
  ///
  /// **Usage**: Keep `true` for standard OTP verification screens. Set to `false`
  /// ONLY if you are reusing this field for "Create a PIN" where no SMS is expected.
  final bool enableSmsAutofill;

  /// Fires exactly once, the moment the [length]th character is entered
  /// (via typing OR autofill) — informational: "the user has finished
  /// entering a code of the right length." Does NOT imply the code is
  /// correct, only that it's complete.
  ///
  /// Fires again if the user clears and re-completes the code.
  final ValueChanged<String>? onCompleted;

  /// Controls WHAT HAPPENS after the code is fully entered.
  ///
  /// This is a powerful convenience wrapper that reduces boilerplate.
  /// Instead of manually checking length inside `onChanged` and managing
  /// `FocusNodes` to drop the keyboard, this handles it automatically.
  ///
  /// When true: The exact millisecond the last box is filled (via typing
  /// or autofill), the field instantly dismisses the keyboard natively and
  /// fires the [onSubmitted] callback. Best for modern, fast UX where no
  /// "Verify" button is needed.
  ///
  /// When false (default): Completing the code only fires [onCompleted].
  /// The keyboard remains open, and you decide separately when to actually
  /// submit (e.g. forcing the user to tap a dedicated "Confirm" button).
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

  /// Creates an OTP field configuration.
  SmartOtpConfig({
    // ── Shared base properties ─────────────────────────────────────────────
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
  }) : super(
         label: label,
         hint: null,
         helperText: helperText,
         isRequired: isRequired,
         validators: validators,
         enabled: enabled,
         autoTrim: true,
         labelStyle: labelStyle,
         inputStyle: inputStyle,
         hintStyle: null,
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
