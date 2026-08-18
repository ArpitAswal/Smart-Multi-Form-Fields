// lib/src/widgets/fields/smart_text_field_impl.dart
//
// SmartTextFieldImpl is the concrete text input implementation.
//
// Responsibilities (this file only):
//   - Render a TextField with all text-specific features
//   - Handle character counter display
//   - Apply CapitalizeFormatter when autoCapitalizeWords is true
//   - Thread all config properties through to Flutter's TextField
//
// NOT responsible for:
//   - Label rendering           → SmartBaseShell.build()
//   - Error / helper text       → SmartBaseShell._buildSupportingText()
//   - Required validation logic → SmartBaseShell._runValidation()
//   - Focus node lifecycle      → SmartBaseShell.initState() / dispose()
//
// Bug-fix notes (for future maintainers):
//   1. autofocus and autofillHints are declared in SmartTextConfig but were
//      previously missing from the TextField call — fixed here.
//   2. textInputAction must default to TextInputAction.next when nextFocusNode
//      is provided; otherwise the keyboard "Next" button is never shown.
//   3. minLines requires maxLines > 1 (Flutter constraint). When minLines is set
//      and maxLines is 1 (the default), we must promote maxLines to null so Flutter
//      allows the field to grow, then minLines reserves the initial height.
//   4. readOnly is a distinct field state from enabled. readOnly fields show a
//      cursor but ignore keyboard input; enabled:false dims the field entirely.

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../config/smart_field_config.dart';
import '../../core/constants/smart_constants.dart';
import '../../formatters/capitalize_formatter.dart';
import '../base/smart_base_shell.dart';

/// Concrete implementation of [SmartBaseShell] that renders a text input.
///
/// Handles all text-specific behaviour:
/// - Single-line and multiline modes
/// - Auto-capitalization of words (via [CapitalizeFormatter])
/// - Custom [TextInputFormatter]s from config
/// - Prefix and suffix icon widgets
/// - Character counter (shown below field when [SmartTextConfig.maxLength] is set)
/// - readOnly mode (visible but non-editable)
/// - autofocus (keyboard opens immediately on build)
/// - autofillHints (enables password-manager autofill)
/// - Smart textInputAction (defaults to next/done based on nextFocusNode)
///
/// Usage — always via [SmartFormField], never directly:
/// ```dart
/// SmartFormField(
///   config: SmartTextConfig(
///     label: 'Full Name',
///     maxLength: 100,
///     autoCapitalizeWords: true,
///     isRequired: true,
///   ),
/// )
/// ```
class SmartTextFieldImpl extends SmartBaseShell {
  /// Creates a SmartTextFieldImpl.
  const SmartTextFieldImpl({required SmartTextConfig config, super.key})
    : super(config: config);

  @override
  State<SmartTextFieldImpl> createState() => _SmartTextFieldImplState();
}

class _SmartTextFieldImplState extends SmartBaseShellState<SmartTextFieldImpl> {
  /// Live character count — drives the "45 / 100" counter below the field.
  int _currentLength = 0;
  bool minCharComplete = false;

  /// Typed accessor so we don't cast repeatedly throughout the build method.
  SmartTextConfig get _cfg => widget.config as SmartTextConfig;

  @override
  bool get shouldRenderSupportingText => false; // we handle it in buildFieldWidget

  /// Pending debounce timer for [SmartTextConfig.onDebouncedChanged] /
  /// [SmartTextConfig.onSearchAsync]. Cancelled and restarted on every
  /// keystroke; cancelled immediately (and fired right away) on submit.
  Timer? _debounceTimer;

  /// Incremented every time an async search starts. Used to detect and
  /// ignore stale completions — if a NEWER search has started by the time
  /// an OLDER one resolves, the older one's result must not flip the
  /// loading indicator back off (it's not the most recent state anymore).
  int _searchGeneration = 0;

  /// Whether [SmartTextConfig.onSearchAsync] is currently in flight.
  /// Drives the auto-swap to a spinner in the suffix icon position.
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    // Sync counter with any pre-filled initial value.
    _currentLength = fieldController.text.length;
  }

  /// Cancels any pending debounce timer before the base class disposes the
  /// controller/focus node. Without this, a Timer could fire after the
  /// widget is gone and try to call setState on an unmounted State.
  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Template-method override — renders the input + counter column
  // ─────────────────────────────────────────────────────────────────────────

  @override
  Widget buildFieldWidget(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── TextField ────────────────────────────────────────────────────────
        TextField(
          // ── Controller & focus ───────────────────────────────────────────
          controller: fieldController,
          focusNode: fieldFocusNode,

          // ── State flags ──────────────────────────────────────────────────
          enabled: _cfg.enabled,

          // readOnly lets the user see a cursor but blocks all keyboard input.
          // Different from enabled:false which dims the field entirely.
          readOnly: _cfg.readOnly,

          // Opens the keyboard automatically when the field first appears.
          // Use only on the first field in a form (never on multiple fields).
          autofocus: _cfg.autofocus,

          // ── Keyboard configuration ───────────────────────────────────────
          keyboardType:
              (_cfg.textInputAction != null &&
                  _cfg.textInputAction == TextInputAction.newline)
              ? TextInputType.multiline
              : _cfg.keyboardType,

          // When autoCapitalizeWords is true we use TextCapitalization.words
          // as a keyboard hint AND apply CapitalizeFormatter for actual
          // transformation. The hint alone is unreliable across keyboards/platforms.
          textCapitalization: _cfg.autoCapitalizeWords
              ? TextCapitalization.words
              : _cfg.textCapitalization,

          // Smart default: use TextInputAction.next when nextFocusNode is
          // provided so the keyboard's bottom-right button says "Next" and
          // moves focus automatically. Fall back to done on the last field.
          textInputAction:
              _cfg.textInputAction ??
              (_cfg.nextFocusNode != null
                  ? TextInputAction.next
                  : TextInputAction.done),

          // ── Text styling ─────────────────────────────────────────────────
          style: _cfg.inputStyle,

          // ── Length constraints ───────────────────────────────────────────
          // Pass maxLength to the TextField so Flutter enforces the hard cap.
          // We hide the built-in counter (counterText: '') and draw our own.
          maxLength: _cfg.maxLength,

          // Flutter constraint: minLines only works when maxLines != 1.
          // When minLines is provided and maxLines is the default (null → 1),
          // we promote maxLines to null so the field can actually grow,
          // then minLines reserves initial vertical space.
          maxLines: _resolvedMaxLines,
          minLines: _cfg.minLines,

          // ── Input formatters ─────────────────────────────────────────────
          // Order: capitalize first (so the user always sees correct casing),
          // then apply any developer-supplied formatters.
          inputFormatters: _buildFormatters(),

          // ── Autofill ─────────────────────────────────────────────────────
          // Sends semantic hints to the platform autofill service
          // (password managers, browser autofill, iOS Keychain, etc.).
          autofillHints: _cfg.autofillHints,

          // ── Decoration ───────────────────────────────────────────────────
          decoration: _buildDecoration(theme),

          // ── Callbacks ────────────────────────────────────────────────────
          onChanged: _onChanged,
          onSubmitted: _onSubmitted,

          cursorColor:
              theme.colorScheme.primary, // ← explicitly set cursor color
          cursorWidth: 2.0, // ← ensure it's visible
          showCursor: true,
        ),

        if (_cfg.maxLength != null ||
            _cfg.helperText != null ||
            _cfg.minLength != null ||
            errorText != null) ...[
          Padding(
            padding: const EdgeInsets.all(kHelperTopGap),
            child: Row(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.end, // Align to right
              crossAxisAlignment:
                  CrossAxisAlignment.start, // Align text baselines to top
              children: [
                // ── Error or helper text ───────────────────────────────────────────
                Expanded(child: buildSupportingText(context)),

                const SizedBox(width: kHelperTopGap),
                // ── Character counter ─────────────────────────────────────────────
                // Shown only when maxLength is configured. Uses our own style so we
                // can match the app theme; that's why we pass counterText: '' above.
                if (_cfg.minLength != null && !minCharComplete)
                  Text(
                    'Minimum: ${_cfg.minLength} characters',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: _currentLength < _cfg.minLength!
                          ? theme.colorScheme.error
                          : theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                if (_cfg.maxLength != null && minCharComplete)
                  _buildCounter(theme),
              ],
            ),
          ),
        ],
      ],
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Private helpers — keep buildFieldWidget() readable
  // ─────────────────────────────────────────────────────────────────────────

  /// Resolves the effective maxLines value for the TextField.
  ///
  /// Flutter requires maxLines > 1 (or null) when minLines is set.
  /// If the developer set minLines but left maxLines at the default (null → 1),
  /// we return null so Flutter treats the field as unlimited-lines, and
  /// minLines still reserves the minimum height.
  int? get _resolvedMaxLines {
    // If user explicitly requested newline action, FORCE multiline capability
    if (_cfg.textInputAction == TextInputAction.newline) {
      // If maxLines is not set or is 1, override to null (unlimited)
      // Otherwise, use the developer's explicit maxLines setting
      if (_cfg.maxLines == null || _cfg.maxLines == 1) {
        return null; // ← Allow unlimited lines for newline button to work
      }
      return _cfg.maxLines;
    }

    // Explicit multiline from config
    if (_cfg.maxLines != null && _cfg.maxLines! > 1) return _cfg.maxLines;

    // minLines requires a growable field — override single-line default
    if (_cfg.minLines != null && _cfg.minLines! > 1) return null;

    // Normal single-line default
    return _cfg.maxLines ?? kDefaultMaxLines;
  }

  /// Assembles the list of [TextInputFormatter]s in the correct order.
  List<TextInputFormatter> _buildFormatters() {
    return [
      // 1. Capitalize words (if enabled) — must run before other formatters
      //    so downstream formatters receive correctly-cased text.
      if (_cfg.autoCapitalizeWords) CapitalizeFormatter(),

      // 2. Developer-supplied formatters (masking, digit-only, etc.)
      ..._cfg.inputFormatters,
    ];
  }

  /// Builds the InputDecoration using a 3-tier resolution for every visual
  /// property:
  ///   1. This field's explicit override (e.g. config.fillColor)
  ///   2. Theme.of(context).inputDecorationTheme (your app's theme)
  ///   3. This package's own built-in default (theme-color-aware)
  ///
  /// This means: configure NOTHING and you still get a polished,
  /// light/dark-adaptive look. Configure an app-wide InputDecorationTheme
  /// and every field respects it. Override ONE field and only that field
  /// changes.
  InputDecoration _buildDecoration(ThemeData theme) {
    final idt = theme.inputDecorationTheme;
    return InputDecoration(
      hintText: _cfg.hint,

      hintStyle:
          _cfg.hintStyle ??
          idt.hintStyle ??
          theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
          ),

      labelStyle: _cfg.labelStyle ?? idt.labelStyle,
      helperStyle:
          _cfg.helperStyle ??
          idt.helperStyle ??
          theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
          ),

      // Hide the built-in counter widget — we render our own below the field
      // so we can control its style precisely.
      counterText: '',

      // ── Icons ───────────────────────────────────────────────────────────
      // Wrap both icons in fixed-size containers for consistent tap targets.
      prefixIcon: _cfg.prefixIcon != null
          ? _iconPadding(_cfg.prefixIcon!)
          : null,
      suffixIcon: _resolveSuffixIcon(),

      // ── Padding ──────────────────────────────────────────────────────────
      contentPadding: const EdgeInsets.symmetric(
        horizontal: kFieldHorizontalPadding,
        vertical: kFieldVerticalPadding,
      ),

      filled: _cfg.filled ?? idt.filled,
      fillColor: _cfg.fillColor ?? idt.fillColor,

      // ── Borders ──────────────────────────────────────────────────────────
      // Four states: normal, focused, error, focused-error.
      border:
          _cfg.border ??
          idt.border ??
          OutlineInputBorder(
            borderRadius: BorderRadius.circular(kDefaultBorderRadius),
          ),
      enabledBorder:
          _cfg.enabledBorder ??
          idt.enabledBorder ??
          OutlineInputBorder(
            borderRadius: BorderRadius.circular(kDefaultBorderRadius),
            borderSide: BorderSide(
              color: theme.colorScheme.outline,
              width: kDefaultBorderWidth,
            ),
          ),
      focusedBorder:
          _cfg.focusedBorder ??
          idt.focusedBorder ??
          OutlineInputBorder(
            borderRadius: BorderRadius.circular(kDefaultBorderRadius),
            borderSide: BorderSide(
              color: theme.colorScheme.primary,
              width: kFocusedBorderWidth,
            ),
          ),
      errorBorder:
          _cfg.errorBorder ??
          idt.errorBorder ??
          OutlineInputBorder(
            borderRadius: BorderRadius.circular(kDefaultBorderRadius),
            borderSide: BorderSide(
              color: theme.colorScheme.error,
              width: kDefaultBorderWidth,
            ),
          ),
      focusedErrorBorder:
          _cfg.focusedErrorBorder ??
          idt.focusedErrorBorder ??
          OutlineInputBorder(
            borderRadius: BorderRadius.circular(kDefaultBorderRadius),
            borderSide: BorderSide(
              color: theme.colorScheme.error,
              width: kFocusedBorderWidth,
            ),
          ),

      // ── CRITICAL: Use zero-width space to trigger error border without allocating space ──
      // '\u200B' is an invisible character that tells Flutter "there's an error"
      // so it applies errorBorder and focusedErrorBorder styling.
      // But it takes ZERO visible space (unlike ' ' which takes a space).
      // When there's no error, set to null so the border goes back to normal.
      errorText: errorText != null ? '\u200B' : null,
      errorStyle:
          _cfg.errorStyle ??
          idt.errorStyle ??
          theme.textTheme.bodySmall?.copyWith(
            // height: 0,  // ← Ensure any text has zero height
            fontSize: 0, // ← Ensure any text is invisible (belt and suspenders)
            color: theme.colorScheme.error,
          ),
    );
  }

  /// Wraps an icon in consistent padding for uniform tap-target size.
  Widget _iconPadding(Widget icon) {
    return Padding(padding: const EdgeInsets.all(12), child: icon);
  }

  /// Clears the field via the auto clear-button (showClearButton: true).
  /// Also cancels any pending debounce and immediately re-fires the
  /// debounced callbacks with an empty string, so a dependent results list
  /// resets right away instead of waiting for the debounce delay.
  void _clearField() {
    fieldController.clear();
    setState(() {
      _currentLength = 0;
      // _minLength = 0 >= (_cfg.minLength ?? 0);
    });
    _cfg.onChanged?.call('');

    _debounceTimer?.cancel();
    if (_cfg.onDebouncedChanged != null || _cfg.onSearchAsync != null) {
      _fireDebouncedCallbacks('');
    }
  }

  /// Resolves what to show in the suffix icon position, in priority order:
  /// 1. Loading spinner — while onSearchAsync is in flight
  /// 2. Clear (×) button — if showClearButton is true and field is non-empty
  /// 3. The developer's own suffixIcon, if provided
  /// 4. Nothing
  Widget? _resolveSuffixIcon() {
    if (_isSearching && _cfg.showSearchLoadingIndicator) {
      return _iconPadding(
        const SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }

    if (_cfg.showClearButton && fieldController.text.isNotEmpty) {
      return GestureDetector(
        onTap: _clearField,
        child: _iconPadding(const Icon(Icons.clear, size: 20)),
      );
    }

    if (_cfg.suffixIcon != null) {
      return GestureDetector(
        onTap: _cfg.onSuffixIconTap,
        child: _iconPadding(_cfg.suffixIcon!),
      );
    }

    return null;
  }

  /// Builds the "45 / 100" character counter widget.
  Widget _buildCounter(ThemeData theme) {
    // Warn the user when approaching the limit (last 10% of characters).
    final isNearLimit =
        _cfg.maxLength != null &&
        _currentLength >= (_cfg.maxLength! * 0.9).ceil();

    return Text(
      '$_currentLength / ${_cfg.maxLength}',
      style: theme.textTheme.bodySmall?.copyWith(
        color: isNearLimit
            ? theme.colorScheme.error
            : theme.colorScheme.onSurface.withValues(alpha: 0.6),
      ),
    );
  }

  /// Handles every keystroke: updates counter/minLength state, fires the
  /// per-keystroke onChanged callback, and (re)starts the debounce timer
  /// for onDebouncedChanged / onSearchAsync if either is configured.
  void _onChanged(String value) {
    setState(() {
      _currentLength = value.length;
      minCharComplete = value.length >= (_cfg.minLength ?? 0);
    });
    if (_cfg.validateMode == AutovalidateMode.always ||
        (_cfg.validateMode == AutovalidateMode.onUserInteraction &&
            errorText != null)) {
      validate();
    }
    _cfg.onChanged?.call(value);

    if (_cfg.onDebouncedChanged != null || _cfg.onSearchAsync != null) {
      _debounceTimer?.cancel();
      final delay = _cfg.debounce ?? const Duration(milliseconds: 300);
      _debounceTimer = Timer(delay, () => _fireDebouncedCallbacks(value));
    }
  }

  /// Fires the debounced callbacks (called after the debounce delay elapses,
  /// or immediately on submit — see [_onSubmitted]).
  void _fireDebouncedCallbacks(String value) {
    _cfg.onDebouncedChanged?.call(value);
    if (_cfg.onSearchAsync != null) {
      _runSearchAsync(value);
    }
  }

  /// Runs the async search callback, passing an `isCurrent` checker so the
  /// developer can protect their OWN result state from race conditions —
  /// the package's [_searchGeneration] counter alone only protects the
  /// loading spinner; it cannot stop the developer's callback from
  /// completing and calling their own setState with stale data. `isCurrent`
  /// closes over this specific call's generation number, so it correctly
  /// reports false even after this method has moved on to a newer call.
  Future<void> _runSearchAsync(String value) async {
    final generation = ++_searchGeneration;
    bool isCurrent() => generation == _searchGeneration;

    if (_cfg.showSearchLoadingIndicator && mounted) {
      setState(() => _isSearching = true);
    }

    try {
      await _cfg.onSearchAsync!(value, isCurrent);
    } catch (e) {
      debugPrint('SmartTextField search error: $e');
    } finally {
      if (isCurrent() && mounted) {
        setState(() => _isSearching = false);
      }
    }
  }

  /// Handles
  @override
  void reset() {
    super.reset();
    // Clear the controller — this AUTOMATICALLY triggers TextField's onChanged callback
    fieldController.clear();

    // Clear error via parent
    clearError();

    // CRITICAL: Manually fire the onChanged callback to notify parent
    // This is required because fieldController.clear() doesn't always trigger onChanged
    _cfg.onChanged?.call('');

    // Update impl-specific state
    setState(() {
      _currentLength = 0;
      minCharComplete = false; // Add this
    });
  }

  /// Handles keyboard submit action (e.g. tapping the search key):
  /// cancels any pending debounce timer and fires the debounced callbacks
  /// IMMEDIATELY with the current value — this is the "search now" behavior,
  /// bypassing the wait even mid-debounce. Then moves focus if configured
  /// and fires the developer's onSubmitted callback.
  void _onSubmitted(String value) {
    _debounceTimer?.cancel();
    if (_cfg.onDebouncedChanged != null || _cfg.onSearchAsync != null) {
      _fireDebouncedCallbacks(value);
    }

    if (_cfg.nextFocusNode != null) {
      _cfg.nextFocusNode!.requestFocus();
    }
    _cfg.onSubmitted?.call(value);
  }
}
