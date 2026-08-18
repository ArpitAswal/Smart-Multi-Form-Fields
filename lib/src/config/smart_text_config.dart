// lib/src/config/smart_text_config.dart
//
// SmartTextConfig is the CONCRETE IMPLEMENTATION for text field configuration.
//
// Contains ONLY properties relevant to text input.
// A password field uses SmartPasswordConfig instead.
// A phone field uses SmartPhoneConfig instead.
//
// This is the "Sealed Class" pattern in action: type-safe, IDE-guided, no dead properties.

part of 'smart_field_config.dart';

/// Configuration for SmartFormField when rendering a text input field.
///
/// SmartTextConfig contains ONLY properties relevant to text input behavior.
/// Properties like [maxLength], [minLength], [maxLines], and [capitalization]
/// are specific to text fields and don't appear in other field types' configs.
///
/// Use this when you want a general-purpose text input for:
/// - Names
/// - Usernames
/// - Addresses
/// - Search queries
/// - Notes / descriptions
/// - Any single or multi-line text
///
/// If you need a password field, use [SmartPasswordConfig] instead (Phase 2).
/// If you need a phone field, use [SmartPhoneConfig] instead (Phase 3).
///
/// Example:
/// ```dart
/// // Simple text field
/// SmartFormField(
///   config: SmartTextConfig(
///     label: 'Full Name',
///     hint: 'Enter your name',
///     isRequired: true,
///   ),
/// )
///
/// // Multiline text field
/// SmartFormField(
///   config: SmartTextConfig(
///     label: 'Bio',
///     hint: 'Tell us about yourself',
///     maxLines: 4,
///     maxLength: 500,
///   ),
/// )
///
/// // Text field with custom validators
/// SmartFormField(
///   config: SmartTextConfig(
///     label: 'Username',
///     isRequired: true,
///     validators: [
///       (value) => value!.length < 3 ? 'Minimum 3 characters' : null,
///       (value) => value!.length > 20 ? 'Maximum 20 characters' : null,
///     ],
///   ),
/// )
/// ```
final class SmartTextConfig extends SmartFieldConfig {
  /// Creates a search-field-preset configuration.
  ///
  /// Sets sensible defaults for the search pattern: a search icon, an
  /// auto-clear button, `TextInputAction.search`, and a 400ms debounce —
  /// you only pass what differs.
  ///
  /// Example — local filtering:
  /// ```dart
  /// SmartTextConfig.search(
  ///   hint: 'Filter products…',
  ///   onDebouncedChanged: (query) => setState(() => _filtered =
  ///       _all.where((p) => p.name.contains(query)).toList()),
  /// )
  /// ```
  ///
  /// Example — async API search:
  /// ```dart
  /// SmartTextConfig.search(
  ///   hint: 'Search products…',
  ///   onSearchAsync: (query) async {
  ///     final results = await api.search(query);
  ///     setState(() => _results = results);
  ///   },
  /// )
  /// ```
  factory SmartTextConfig.search({
    String? label,
    String hint = 'Search…',
    String? helperText,
    bool enabled = true,
    FocusNode? focusNode,
    TextEditingController? controller,
    Duration debounce = const Duration(milliseconds: 500),
    ValueChanged<String>? onDebouncedChanged,
    Future<void> Function(String query, bool Function() isCurrent)?
    onSearchAsync,
    bool showSearchLoadingIndicator = true,
    ValueChanged<String>? onSubmitted,
  }) {
    return SmartTextConfig(
      label: label,
      hint: hint,
      helperText: helperText,
      enabled: enabled,
      focusNode: focusNode,
      controller: controller,
      prefixIcon: const Icon(Icons.search),
      showClearButton: true,
      textInputAction: TextInputAction.search,
      debounce: debounce,
      onDebouncedChanged: onDebouncedChanged,
      onSearchAsync: onSearchAsync,
      showSearchLoadingIndicator: showSearchLoadingIndicator,
      onSubmitted: onSubmitted,
      autoTrim: true,
    );
  }

  /// Creates a text field configuration.
  ///
  /// All parameters are optional except those inherited from [SmartFieldConfig].
  ///
  /// Example:
  /// ```dart
  /// SmartTextConfig(
  ///   label: 'Email',
  ///   hint: 'your@email.com',
  ///   isRequired: true,
  ///   keyboardType: TextInputType.emailAddress,
  ///   validators: [SmartValidators.email],
  /// )
  /// ```

  SmartTextConfig({
    // Shared config parameters
    super.validateMode = AutovalidateMode.disabled,
    super.label,
    super.hint,
    super.helperText,
    super.isRequired = false,
    super.validators = const [],
    super.enabled = true,
    super.autoTrim = true,
    super.labelStyle,
    super.inputStyle,
    super.hintStyle,
    super.helperStyle,
    super.errorStyle,
    super.focusNode,
    super.controller,
    super.nextFocusNode,
    super.textInputAction,
    super.onChanged,
    super.onSubmitted,

    // Text-specific parameters
    this.maxLength,
    this.minLength,
    this.maxLines,
    this.minLines,
    this.keyboardType = TextInputType.text,
    this.textCapitalization = TextCapitalization.none,
    this.autoCapitalizeWords = false,
    this.inputFormatters = const [],
    this.prefixIcon,
    this.suffixIcon,
    this.onSuffixIconTap,
    this.readOnly = false,
    this.autofocus = false,
    this.autofillHints,
    this.filled = false,
    this.fillColor,
    this.debounce,
    this.onDebouncedChanged,
    this.onSearchAsync,
    this.showSearchLoadingIndicator = true,
    this.showClearButton = false,
    this.border,
    this.enabledBorder,
    this.focusedBorder,
    this.errorBorder,
    this.focusedErrorBorder,
  });

  @override
  SmartFieldType get type => SmartFieldType.text;

  /// Maximum number of characters allowed in the field.
  ///
  /// When set, a character counter appears below the field.
  /// User cannot type beyond this limit.
  ///
  /// If null, no limit (defaults to [kDefaultMaxLength] in implementation).
  /// Typical values: 100 for short fields, 500 for notes, 5000 for longer text.
  ///
  /// Example:
  /// ```dart
  /// maxLength: 100  // "User typed 45/100 characters"
  /// ```
  final int? maxLength;

  /// Minimum number of characters required for validation.
  ///
  /// When set, validation fails if the trimmed value is shorter.
  /// The error message is: "Must be at least {minLength} characters"
  ///
  /// **Important:** This is a SOFT limit (validation-based).
  /// - Validation only runs on blur or when calling validate()
  /// - While typing, user can enter fewer characters
  /// - A minimum length hint is shown below the field until met,
  ///   then the character counter (maxLength) is shown instead
  ///
  /// Example:
  /// ```dart
  /// minLength: 5  // "Must be at least 5 characters"
  /// ```
  final int? minLength;

  /// Maximum number of visible text lines.
  ///
  /// - 1 (default): Single-line text field (scrolls horizontally if too long)
  /// - > 1: Multiline/paragraph mode (wraps text, shows multiple lines)
  ///
  /// Example:
  /// ```dart
  /// maxLines: 1   // Single-line (like a search box)
  /// maxLines: 4   // Paragraph (like a bio or comment)
  /// maxLines: 10  // Large textarea
  /// ```
  final int? maxLines;

  /// Minimum number of visible text lines.
  ///
  /// When set, the field reserves vertical space for at least this many lines
  /// even when empty. Prevents layout jumps when user starts typing.
  ///
  /// Example:
  /// ```dart
  /// minLines: 3  // Always show 3 lines of space (empty or not)
  /// ```
  final int? minLines;

  /// The keyboard type shown when the field is focused.
  ///
  /// Defaults to [TextInputType.text].
  /// Options:
  /// - TextInputType.text: General text (letters, numbers, symbols)
  /// - TextInputType.emailAddress: Email-optimized keyboard
  /// - TextInputType.number: Numbers only
  /// - TextInputType.phone: Phone number keyboard
  /// - TextInputType.url: URL-optimized keyboard
  /// - TextInputType.multiline: Multiline-optimized
  ///
  /// Example:
  /// ```dart
  /// keyboardType: TextInputType.emailAddress  // Shows @ and . buttons
  /// keyboardType: TextInputType.number        // Shows only 0-9
  /// ```
  final TextInputType keyboardType;

  /// Platform keyboard capitalization hint.
  ///
  /// Defaults to [TextCapitalization.none].
  /// Does NOT transform the actual text—only hints to the keyboard.
  /// For actual text transformation, use [autoCapitalizeWords].
  ///
  /// Options:
  /// - TextCapitalization.none: No automatic capitalization
  /// - TextCapitalization.sentences: Capitalize first letter of sentences
  /// - TextCapitalization.words: Capitalize first letter of each word
  /// - TextCapitalization.characters: Capitalize all letters
  ///
  /// Note: This is different from [autoCapitalizeWords].
  /// Use this for keyboard hints, use [autoCapitalizeWords] for actual transformation.
  final TextCapitalization textCapitalization;

  /// Whether to automatically capitalize the first letter of each typed word.
  ///
  /// When true, "hello world" becomes "Hello World" as the user types.
  /// This actually transforms the text, unlike [textCapitalization].
  ///
  /// Useful for:
  /// - Names (first name, last name)
  /// - Cities, countries
  /// - Book titles, movie titles
  ///
  /// Defaults to false (opt-in for case transformation).
  ///
  /// Example:
  /// ```dart
  /// autoCapitalizeWords: true  // "john doe" → "John Doe"
  /// ```
  final bool autoCapitalizeWords;

  /// Additional input formatters for custom masking or restrictions.
  ///
  /// Formatters run in order. They can:
  /// - Restrict input (e.g., digits only)
  /// - Mask input (e.g., phone number formatting)
  /// - Transform input (e.g., uppercase)
  ///
  /// SmartTextConfig automatically applies:
  /// - AutoTrimFormatter (via config's autoTrim property)
  /// - CapitalizeFormatter (if autoCapitalizeWords is true)
  ///
  /// Use this for additional formatting needs.
  ///
  /// Example:
  /// ```dart
  /// import 'package:flutter/services.dart';
  ///
  /// inputFormatters: [
  ///   FilteringTextInputFormatter.digitsOnly,  // Only 0-9
  /// ]
  /// ```
  final List<TextInputFormatter> inputFormatters;

  /// Optional icon displayed at the start of the input field.
  ///
  /// Placed inside the field's left padding.
  /// Useful for visual hints (e.g., @ for email, 🔍 for search).
  ///
  /// Example:
  /// ```dart
  /// prefixIcon: Icon(Icons.email),
  /// prefixIcon: Icon(Icons.search),
  /// ```
  final Widget? prefixIcon;

  /// Optional icon displayed at the end of the input field.
  ///
  /// Placed inside the field's right padding.
  /// Password fields override this with a visibility toggle.
  ///
  /// Example:
  /// ```dart
  /// suffixIcon: Icon(Icons.clear),
  /// suffixIcon: Text('Clear'),
  /// ```
  final Widget? suffixIcon;

  /// Callback when the suffix icon is tapped.
  ///
  /// Only used if [suffixIcon] is provided.
  /// In password fields, this is overridden with show/hide logic.
  ///
  /// Example:
  /// ```dart
  /// onSuffixIconTap: () {
  ///   controller.clear();
  /// }
  /// ```
  final VoidCallback? onSuffixIconTap;

  /// Whether the field is visible but ignores all user input.
  ///
  /// When true:
  /// - The field displays its current value
  /// - The user cannot type, delete, or modify the value
  /// - The cursor is shown but the keyboard does NOT open
  /// - The field still participates in focus traversal (unlike [enabled: false])
  ///
  /// Useful for displaying computed or server-filled values the user shouldn't edit.
  /// Different from [enabled: false]:
  /// - [readOnly: true] → visible and focusable, but not editable
  /// - [enabled: false] → visible but dimmed, not focusable, not editable
  ///
  /// Defaults to false.
  final bool readOnly;

  /// Whether this field autofocuses when the widget is first built.
  ///
  /// Useful for:
  /// - Search screens (autofocus search box)
  /// - First field in a form
  /// - Modal dialogs with a text input
  ///
  /// Defaults to false.
  ///
  /// Example:
  /// ```dart
  /// autofocus: true  // Keyboard appears immediately
  /// ```
  final bool autofocus;

  /// Autofill hints for password managers and browsers.
  ///
  /// Provides semantic hints to the platform for autofill functionality.
  /// Examples: username, password, email, name, etc.
  ///
  /// Import from [AutofillHints]:
  /// ```dart
  /// import 'package:flutter/services.dart';
  /// autofillHints: [AutofillHints.username],
  /// ```
  final Iterable<String>? autofillHints;

  /// The background color when [filled] is true.
  ///
  /// If null and filled is true, defaults to the theme's surface color.
  /// Set this to a custom color to highlight the field (e.g., disabled state).
  ///
  /// Example:
  /// ```dart
  /// filled: true,
  /// fillColor: Colors.grey[100],  // Light gray background
  /// ```
  final Color? fillColor;

  /// Whether the field has a background fill color.
  ///
  /// When true, [fillColor] is used as the background.
  /// When false, the field is transparent with only a border.
  ///
  /// Defaults to false.
  final bool? filled;

  // ── Debounced / async change handling (search, live-filter, availability checks) ──
  //
  // These properties support the real-world "search field" pattern: wait for
  // the user to stop typing, THEN either filter locally or call an async API.
  // They live on SmartTextConfig directly (not a separate SmartSearchConfig)
  // because search doesn't need a different widget — it's a TextField with
  // specific wiring. Use the `SmartTextConfig.search(...)` factory below for
  // the common case, or set these directly for custom behavior (e.g. a
  // "check username availability" field uses this exact same pattern).

  /// How long to wait after the user stops typing before firing
  /// [onDebouncedChanged] / [onSearchAsync]. Defaults to 300ms when null
  /// and either callback is set. Ignored if neither callback is set.
  final Duration? debounce;

  /// Fires once, [debounce] ms after the user stops typing.
  ///
  /// Use for SYNCHRONOUS/fire-and-forget work (e.g. filtering an in-memory
  /// list). For anything awaiting a Future, use [onSearchAsync] instead —
  /// it adds a loading indicator and race-condition safety.
  ///
  /// Unlike [onChanged] (fires on EVERY keystroke), this fires only once
  /// the user pauses.
  final ValueChanged<String>? onDebouncedChanged;

  /// Fires [debounce] ms after the user stops typing, for async work
  /// (API calls, database queries).
  ///
  /// **Race-condition safety**: if the user types fast enough that a second
  /// call starts before the first resolves, the field ignores the FIRST
  /// call's completion for its own loading-indicator state — only the most
  /// recent call affects it. You are still responsible for your own result
  /// state (discard stale results yourself if you don't key them by request).
  ///
  /// Do your own error handling INSIDE this callback (try/catch) — a failed
  /// search is not the same as invalid input, so it does not become a field
  /// validation error.
  ///
  /// Example:
  /// ```dart
  /// onSearchAsync: (query, isCurrent) async {
  ///   final results = await api.search(query);
  ///   if (isCurrent()) {                    // ← REQUIRED check
  ///     setState(() => _results = results);
  ///   }
  ///   // else: a newer search has already started — discard this result
  /// },
  /// ```
  ///
  /// Skipping the `isCurrent()` check means a slow, older request that
  /// resolves AFTER a faster, newer one can overwrite your UI with stale
  /// results
  final Future<void> Function(String query, bool Function() isCurrent)?
  onSearchAsync;

  /// Whether to auto-show a small spinner in the suffix position while
  /// [onSearchAsync] is in flight. Defaults to true. Only relevant when
  /// [onSearchAsync] is set.
  final bool showSearchLoadingIndicator;

  /// When true, auto-shows a clear (×) icon in the suffix position whenever
  /// the field is non-empty — no manual [onSuffixIconTap]/GlobalKey needed.
  /// Tapping it clears the field AND re-fires [onDebouncedChanged] /
  /// [onSearchAsync] with an empty string.
  ///
  /// Suffix-area priority: (1) loading spinner if searching, (2) this clear
  /// button if enabled and non-empty, (3) your own [suffixIcon].
  ///
  /// Defaults to false. Automatically true via [SmartTextConfig.search].
  final bool showClearButton;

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

  /// Creates a copy of this config with specified fields replaced.
  ///
  /// Useful for updating a config conditionally without recreating the whole object.
  ///
  /// Example:
  /// ```dart
  /// final baseConfig = SmartTextConfig(label: 'Name');
  /// final requiredConfig = baseConfig.copyWith(isRequired: true);
  /// ```
  SmartTextConfig copyWith({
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
    TextStyle? hintStyle,
    TextStyle? helperStyle,
    TextStyle? errorStyle,
    FocusNode? focusNode,
    TextEditingController? controller,
    FocusNode? nextFocusNode,
    TextInputAction? textInputAction,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onSubmitted,
    int? maxLength,
    int? minLength,
    int? maxLines,
    int? minLines,
    TextInputType? keyboardType,
    TextCapitalization? textCapitalization,
    bool? autoCapitalizeWords,
    List<TextInputFormatter>? inputFormatters,
    Widget? prefixIcon,
    Widget? suffixIcon,
    VoidCallback? onSuffixIconTap,
    bool? readOnly,
    bool? autofocus,
    Iterable<String>? autofillHints,
    bool? filled,
    Color? fillColor,
    InputBorder? focusedErrorBorder,
    Duration? debounce,
    ValueChanged<String>? onDebouncedChanged,
    Future<void> Function(String query, bool Function() isCurrent)?
    onSearchAsync,
    bool? showSearchLoadingIndicator,
    bool? showClearButton,
  }) => SmartTextConfig(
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
    hintStyle: hintStyle ?? this.hintStyle,
    helperStyle: helperStyle ?? this.helperStyle,
    errorStyle: errorStyle ?? this.errorStyle,
    focusNode: focusNode ?? this.focusNode,
    controller: controller ?? this.controller,
    nextFocusNode: nextFocusNode ?? this.nextFocusNode,
    textInputAction: textInputAction ?? this.textInputAction,
    onChanged: onChanged ?? this.onChanged,
    onSubmitted: onSubmitted ?? this.onSubmitted,
    maxLength: maxLength ?? this.maxLength,
    minLength: minLength ?? this.minLength,
    maxLines: maxLines ?? this.maxLines,
    minLines: minLines ?? this.minLines,
    keyboardType: keyboardType ?? this.keyboardType,
    textCapitalization: textCapitalization ?? this.textCapitalization,
    autoCapitalizeWords: autoCapitalizeWords ?? this.autoCapitalizeWords,
    inputFormatters: inputFormatters ?? this.inputFormatters,
    prefixIcon: prefixIcon ?? this.prefixIcon,
    suffixIcon: suffixIcon ?? this.suffixIcon,
    onSuffixIconTap: onSuffixIconTap ?? this.onSuffixIconTap,
    readOnly: readOnly ?? this.readOnly,
    autofocus: autofocus ?? this.autofocus,
    autofillHints: autofillHints ?? this.autofillHints,
    fillColor: fillColor ?? this.fillColor,
    filled: filled ?? this.filled,
    debounce: debounce ?? this.debounce,
    onDebouncedChanged: onDebouncedChanged ?? this.onDebouncedChanged,
    onSearchAsync: onSearchAsync ?? this.onSearchAsync,
    showSearchLoadingIndicator:
        showSearchLoadingIndicator ?? this.showSearchLoadingIndicator,
    showClearButton: showClearButton ?? this.showClearButton,
  );
}
