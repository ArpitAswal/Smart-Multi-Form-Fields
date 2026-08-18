// lib/src/config/smart_password_config.dart
//
// SmartPasswordConfig — sealed config for password field (Phase 2).
//
// PATTERN: Value Object (immutable, copyWith for functional updates).
// SEALED: final class — cannot be subclassed externally.
//
// Contains ONLY properties relevant to password input.
// No text-field properties like maxLines, autoCapitalizeWords, etc.
//
// Key design decisions:
//   1. showStrengthMeter is optional (default true) — developer may want minimal UI.
//   2. showToggleIcon is optional (default true) — some apps prefer always-hidden.
//   3. toggleIconBuilder is optional — allows custom eye icons matching app design.
//   4. confirmPasswordController is optional — enables match validation without
//      creating a separate confirm field widget.
//   5. minPasswordLength drives both the built-in validator AND the strength meter
//      threshold — single source of truth.
//   6. requireUppercase/requireDigit/requireSpecialChar are granular — lets the
//      developer enforce only the complexity rules relevant to their product.

part of 'smart_field_config.dart';

/// Configuration for [SmartFormField] when rendering a password input field.
///
/// SmartPasswordConfig provides all password-specific properties:
/// - Visibility toggle (show/hide password)
/// - Animated strength meter with 4 levels
/// - Granular complexity requirements
/// - Optional confirm-password matching
///
/// Use this when you need a password entry field for:
/// - User registration
/// - Login
/// - Password change screens
///
/// Example — minimal:
/// ```dart
/// SmartFormField(
///   config: SmartPasswordConfig(
///     label: 'Password',
///     isRequired: true,
///   ),
/// )
/// ```
///
/// Example — with strength meter and complexity rules:
/// ```dart
/// SmartFormField(
///   config: SmartPasswordConfig(
///     label: 'New Password',
///     hint: 'Min 8 characters',
///     isRequired: true,
///     minPasswordLength: 8,
///     showStrengthMeter: true,
///     requireUppercase: true,
///     requireDigit: true,
///     requireSpecialChar: true,
///   ),
/// )
/// ```
///
/// Example — with confirm match:
/// ```dart
/// final passwordController = TextEditingController();
///
/// SmartFormField(
///   config: SmartPasswordConfig(
///     label: 'Password',
///     isRequired: true,
///   ),
/// )
///
/// SmartFormField(
///   config: SmartPasswordConfig(
///     label: 'Confirm Password',
///     isRequired: true,
///     showStrengthMeter: false,
///     confirmPasswordController: passwordController,
///   ),
/// )
/// ```
final class SmartPasswordConfig extends SmartFieldConfig {
  // ── Constructor ──────────────────────────────────────────────────────────

  /// Creates a password field configuration.
  SmartPasswordConfig({
    // ── Shared base properties ─────────────────────────────────────────────
    super.validateMode = AutovalidateMode.disabled,
    super.label,
    super.hint,
    super.helperText,
    super.isRequired = false,
    super.validators = const [],
    super.enabled = true,
    super.autoTrim = false, // Passwords must NOT be trimmed by default
    super.labelStyle,
    super.inputStyle,
    super.focusNode,
    super.controller,
    super.nextFocusNode,
    super.textInputAction,
    super.onChanged,
    super.onSubmitted,
    super.hintStyle,
    super.helperStyle,
    super.errorStyle,

    // ── Password-specific properties ──────────────────────────────────────
    this.obscuringCharacter = '•',
    this.showToggleIcon = true,
    this.toggleIconBuilder,
    this.showStrengthMeter = true,
    this.customStrengthScorer,
    this.strengthMeterBuilder,
    this.minPasswordLength = 8,
    this.requireUppercase = false,
    this.requireLowercase = false,
    this.requireDigit = false,
    this.requireSpecialChar = false,
    this.confirmPasswordController,
    this.confirmMismatchMessage,
    this.border,
    this.enabledBorder,
    this.focusedBorder,
    this.errorBorder,
    this.focusedErrorBorder,
  });

  @override
  SmartFieldType get type => SmartFieldType.password;

  // ── Character Obscuring ──────────────────────────────────────────────────

  /// Character used to mask/obscure the password text when hidden.
  ///
  /// Must be a single character string.
  /// Defaults to `'•'`. Can be overridden with `'*'` or any custom symbol.
  final String obscuringCharacter;

  // ── Strength & visibility ────────────────────────────────────────────────

  /// Whether to render the show/hide visibility toggle icon.
  ///
  /// When true, a trailing eye icon lets the user reveal their password.
  /// When false, the field is permanently obscured (no toggle shown).
  ///
  /// Defaults to true. Set to false for strict security contexts
  /// where no reveal is permitted.
  final bool showToggleIcon;

  /// Optional builder to replace the default eye icon with a custom widget.
  ///
  /// Receives [isObscured] (true = password hidden, false = password visible).
  /// Return any widget (Icon, SVG, Image, etc.).
  ///
  /// When null, the default [Icons.visibility_outlined] / [Icons.visibility_off_outlined] is used.
  ///
  /// Example:
  /// ```dart
  /// toggleIconBuilder: (isObscured) => Icon(
  ///   isObscured ? Icons.lock : Icons.lock_open,
  ///   color: Colors.teal,
  /// ),
  /// ```
  final Widget Function(bool isObscured)? toggleIconBuilder;

  /// Whether to show the animated password strength meter below the field.
  ///
  /// The meter shows 4 levels: Weak / Fair / Strong / Very Strong.
  /// It animates as the user types — color and fill change smoothly.
  ///
  /// Defaults to true. Set to false for confirm-password fields
  /// or login screens where strength feedback is irrelevant.
  final bool showStrengthMeter;

  /// Optional custom scoring algorithm callback to compute password strength.
  ///
  /// Allows developers to replace the default scoring algorithm with custom rules
  /// (e.g. zxcvbn library, custom regex patterns, or company policy).
  ///
  /// Receives [password] (current text) and [minLength].
  /// Return a [PasswordStrength] enum value.
  ///
  /// When null, [PasswordStrengthScorer.score] is used by default.
  ///
  /// Example:
  /// ```dart
  /// customStrengthScorer: (password, minLength) {
  ///   if (password.length < minLength) return PasswordStrength.weak;
  ///   if (password.contains('Admin')) return PasswordStrength.weak;
  ///   return PasswordStrength.veryStrong;
  /// },
  /// ```
  final PasswordStrength Function(String password, int minLength)?
  customStrengthScorer;

  /// Optional builder to completely replace the strength meter UI widget.
  ///
  /// Allows developers to render a custom strength indicator (e.g. text label only,
  /// percentage bar, gauge, or custom themed widget).
  ///
  /// Receives [context] and current [strength] (evaluated by default or [customStrengthScorer]).
  /// Return any widget to render below the field.
  ///
  /// When null, the built-in animated [SmartStrengthMeter] is rendered.
  ///
  /// Example:
  /// ```dart
  /// strengthMeterBuilder: (context, strength) => Text(
  ///   'Strength: ${strength.label}',
  ///   style: TextStyle(color: strength.color),
  /// ),
  /// ```
  final Widget Function(BuildContext context, PasswordStrength strength)?
  strengthMeterBuilder;

  // ── Length & complexity requirements ────────────────────────────────────

  /// Minimum number of characters required for the password.
  ///
  /// Built-in validation fails with:
  /// "Password must be at least N characters"
  ///
  /// Also drives the strength meter threshold:
  /// passwords shorter than this are always "Weak".
  ///
  /// Defaults to [kDefaultMinPasswordLength] (8).
  final int minPasswordLength;

  /// Whether to require at least one uppercase letter (A–Z).
  ///
  /// When true, validation fails if no uppercase letter is present.
  /// Defaults to false — opt-in, not enforced by default.
  final bool requireUppercase;

  /// Whether to require at least one lowercase letter (a–z).
  ///
  /// When true, validation fails if no lowercase letter is present.
  /// Defaults to false — opt-in.
  final bool requireLowercase;

  /// Whether to require at least one numeric digit (0–9).
  ///
  /// When true, validation fails if no digit is present.
  /// Defaults to false — opt-in.
  final bool requireDigit;

  /// Whether to require at least one special character.
  ///
  /// Special characters: ! @ # $ % ^ & * ( ) , . ? " : { } | < >
  /// When true, validation fails if none are present.
  /// Defaults to false — opt-in.
  final bool requireSpecialChar;

  /// Reference to the [TextEditingController] of the ORIGINAL password field.
  ///
  /// **When to use:**
  /// Use this property exclusively on **Confirm Password** or **Re-enter Password**
  /// fields (e.g. registration, password reset, or change-password screens).
  /// Do NOT set this property on the original password field itself.
  ///
  /// **How it works:**
  /// When `validate()` is called on the Confirm Password field, it retrieves its current
  /// text and compares it against `confirmPasswordController.text`. If the strings do
  /// not match exactly, validation fails with [confirmMismatchMessage]
  /// (default: `"Passwords do not match"`).
  ///
  /// **Best practices:**
  /// 1. Set `showStrengthMeter: false` on the confirm field since strength feedback
  ///    was already shown on the original field.
  /// 2. Provide a custom error message using [confirmMismatchMessage] if needed.
  /// 3. Pass the same controller instance to `controller:` on the original field,
  ///    or mirror text into it inside the original field's `onChanged` callback.
  ///
  /// **Example:**
  /// ```dart
  /// final originalPasswordController = TextEditingController();
  ///
  /// // 1. Original Password Field
  /// SmartFormField(
  ///   config: SmartPasswordConfig(
  ///     label: 'Password',
  ///     controller: originalPasswordController,
  ///     isRequired: true,
  ///   ),
  /// )
  ///
  /// // 2. Confirm Password Field
  /// SmartFormField(
  ///   config: SmartPasswordConfig(
  ///     label: 'Confirm Password',
  ///     confirmPasswordController: originalPasswordController,
  ///     confirmMismatchMessage: 'Passwords do not match',
  ///     showStrengthMeter: false,
  ///     isRequired: true,
  ///   ),
  /// )
  /// ```
  final TextEditingController? confirmPasswordController;

  /// Custom error message shown when confirm password does not match.
  ///
  /// Defaults to "Passwords do not match".
  final String? confirmMismatchMessage;

  /// Border shown in the default (non-focused, non-error) resting state,
  /// AND the border Flutter falls back to for any state not otherwise set.
  ///
  /// Resolution order when null:
  /// 1. `Theme.of(context).inputDecorationTheme.border` (your app's theme)
  /// 2. Package default: rounded [OutlineInputBorder] using theme colors
  final InputBorder? border;

  /// Border shown when the field is enabled and NOT focused.
  ///
  /// Resolution order when null:
  /// 1. `Theme.of(context).inputDecorationTheme.enabledBorder`
  /// 2. Package default: outline-colored border
  final InputBorder? enabledBorder;

  /// Border shown when the field has keyboard focus.
  ///
  /// Resolution order when null:
  /// 1. `Theme.of(context).inputDecorationTheme.focusedBorder`
  /// 2. Package default: primary-colored, thicker border
  final InputBorder? focusedBorder;

  /// Border shown when validation has failed (error present).
  ///
  /// Resolution order when null:
  /// 1. `Theme.of(context).inputDecorationTheme.errorBorder`
  /// 2. Package default: error-colored border
  final InputBorder? errorBorder;

  /// Border shown when the field is BOTH focused AND has a validation error.
  ///
  /// Resolution order when null:
  /// 1. `Theme.of(context).inputDecorationTheme.focusedErrorBorder`
  /// 2. Package default: error-colored, thicker border
  final InputBorder? focusedErrorBorder;

  // ── copyWith ─────────────────────────────────────────────────────────────

  /// Returns a copy of this config with specified fields replaced.
  SmartPasswordConfig copyWith({
    AutovalidateMode? validateMode,
    String? label,
    String? hint,
    String? helperText,
    bool? isRequired,
    List<String? Function(String?)>? validators,
    bool? enabled,
    bool? autoTrim,
    TextStyle? labelStyle,
    TextStyle? inputStyle,
    FocusNode? focusNode,
    FocusNode? nextFocusNode,
    TextInputAction? textInputAction,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onSubmitted,
    String? obscuringCharacter,
    bool? showToggleIcon,
    Widget Function(bool)? toggleIconBuilder,
    bool? showStrengthMeter,
    PasswordStrength Function(String, int)? customStrengthScorer,
    Widget Function(BuildContext, PasswordStrength)? strengthMeterBuilder,
    int? minPasswordLength,
    bool? requireUppercase,
    bool? requireLowercase,
    bool? requireDigit,
    bool? requireSpecialChar,
    TextEditingController? confirmPasswordController,
    String? confirmMismatchMessage,
  }) => SmartPasswordConfig(
    validateMode: validateMode ?? this.validateMode,
    label: label ?? this.label,
    hint: hint ?? this.hint,
    helperText: helperText ?? this.helperText,
    isRequired: isRequired ?? this.isRequired,
    validators: validators ?? this.validators,
    enabled: enabled ?? this.enabled,
    autoTrim: autoTrim ?? this.autoTrim,
    labelStyle: labelStyle ?? this.labelStyle,
    inputStyle: inputStyle ?? this.inputStyle,
    focusNode: focusNode ?? this.focusNode,
    nextFocusNode: nextFocusNode ?? this.nextFocusNode,
    textInputAction: textInputAction ?? this.textInputAction,
    onChanged: onChanged ?? this.onChanged,
    onSubmitted: onSubmitted ?? this.onSubmitted,
    obscuringCharacter: obscuringCharacter ?? this.obscuringCharacter,
    showToggleIcon: showToggleIcon ?? this.showToggleIcon,
    toggleIconBuilder: toggleIconBuilder ?? this.toggleIconBuilder,
    showStrengthMeter: showStrengthMeter ?? this.showStrengthMeter,
    customStrengthScorer: customStrengthScorer ?? this.customStrengthScorer,
    strengthMeterBuilder: strengthMeterBuilder ?? this.strengthMeterBuilder,
    minPasswordLength: minPasswordLength ?? this.minPasswordLength,
    requireUppercase: requireUppercase ?? this.requireUppercase,
    requireLowercase: requireLowercase ?? this.requireLowercase,
    requireDigit: requireDigit ?? this.requireDigit,
    requireSpecialChar: requireSpecialChar ?? this.requireSpecialChar,
    confirmPasswordController:
        confirmPasswordController ?? this.confirmPasswordController,
    confirmMismatchMessage:
        confirmMismatchMessage ?? this.confirmMismatchMessage,
  );
}
