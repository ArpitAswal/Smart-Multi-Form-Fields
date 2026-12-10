// lib/src/widgets/fields/smart_password_field_impl.dart
//
// SmartPasswordFieldImpl — concrete password field implementation (Phase 2).
//
// Responsibilities (this file only):
//   - Render an obscured TextField with toggle visibility icon
//   - Show/update animated strength meter as user types
//   - Run built-in password validators (min length, complexity, confirm match)
//   - Thread all SmartPasswordConfig properties through to Flutter's TextField
//
// NOT responsible for:
//   - Label rendering           → SmartBaseShell.build()
//   - Error / helper text       → SmartBaseShell._buildSupportingText()
//   - Required validation       → SmartBaseShell._runValidation()
//   - Focus node lifecycle      → SmartBaseShell.initState() / dispose()
//
// STATE:
//   - _isObscured: bool — drives the visibility toggle; true = hidden (default).
//   - _strength: PasswordStrength — updated on every keystroke via
//     PasswordStrengthScorer.score(); drives SmartStrengthMeter.
//
// VALIDATION FLOW (override of SmartBaseShellState.validate):
//   1. Super.validate() runs required check + custom validators.
//   2. If super passes, built-in password validators run in order:
//      a. minLength check
//      b. complexity checks (uppercase / lowercase / digit / specialChar)
//      c. confirm match check
//   Returns the first error found, or null if all pass.

import 'package:flutter/material.dart';
import '../../config/smart_field_config.dart';
import '../../core/constants/smart_constants.dart';
import '../../core/enums/password_strength.dart';
import '../../core/utils/password_strength_scorer.dart';
import '../base/smart_base_shell.dart';
import '../base/smart_strength_meter.dart';

/// Concrete implementation of [SmartBaseShell] for password input.
///
/// Features:
/// - Password text always obscured by default
/// - Visibility toggle icon (eye open/closed) in the trailing position
/// - Custom toggle icon supported via [SmartPasswordConfig.toggleIconBuilder]
/// - Animated 4-segment strength meter beneath the field
/// - Built-in min-length, complexity, and confirm-match validation
///
/// Usage — always via [SmartFormField]:
/// ```dart
/// SmartFormField(
///   config: SmartPasswordConfig(
///     label: 'Password',
///     isRequired: true,
///     showStrengthMeter: true,
///     requireDigit: true,
///     requireSpecialChar: true,
///   ),
/// )
/// ```
class SmartPasswordFieldImpl extends SmartBaseShell {
  /// Creates a password field implementation.
  const SmartPasswordFieldImpl({required SmartPasswordConfig config, super.key})
    : super(config: config);

  @override
  State<SmartPasswordFieldImpl> createState() => _SmartPasswordFieldImplState();
}

class _SmartPasswordFieldImplState
    extends SmartBaseShellState<SmartPasswordFieldImpl> {
  /// Whether the password text is currently hidden.
  ///
  /// Starts as true (obscured). Toggled by the visibility icon.
  bool _isObscured = true;

  /// Current strength level — updated on every keystroke.
  ///
  /// Starts as [PasswordStrength.weak] (empty field).
  PasswordStrength _strength = PasswordStrength.weak;
  bool _isEmpty = true;

  /// Typed accessor — avoids repetitive casting throughout the build method.
  SmartPasswordConfig get _cfg => widget.config as SmartPasswordConfig;

  // ── Lifecycle ─────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    // Score any pre-filled value (edge case: controller given with initial text).
    _strength = _calculateStrength(fieldController.text);
    _isEmpty = fieldController.text.isEmpty;
  }

  /// Calculates password strength using customStrengthScorer if provided,
  /// otherwise falling back to default PasswordStrengthScorer.
  PasswordStrength _calculateStrength(String value) {
    if (_cfg.customStrengthScorer != null) {
      return _cfg.customStrengthScorer!(value, _cfg.minPasswordLength);
    }
    return PasswordStrengthScorer.score(
      value,
      minLength: _cfg.minPasswordLength,
    );
  }

  // ── Template-method override ──────────────────────────────────────────────

  @override
  Widget buildFieldWidget(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── Password TextField ──────────────────────────────────────────────
        TextField(
          controller: fieldController,
          focusNode: fieldFocusNode,
          enabled: _cfg.enabled,

          // Always obscured by default; toggled by _isObscured flag.
          obscureText: _isObscured,
          obscuringCharacter: _cfg.obscuringCharacter,

          // Passwords use a fixed single-line layout.
          maxLines: 1,
          minLines: 1,

          // Password keyboard on mobile — avoids emoji/suggestions bar.
          keyboardType: TextInputType.visiblePassword,

          // No capitalization for passwords.
          textCapitalization: TextCapitalization.none,

          // Smart default: next when nextFocusNode provided, else done.
          textInputAction:
              _cfg.textInputAction ??
              (_cfg.nextFocusNode != null
                  ? TextInputAction.next
                  : TextInputAction.done),

          style: _cfg.inputStyle,

          // Autofill hint so password managers can fill the field.
          autofillHints: const [AutofillHints.password],

          decoration: _buildDecoration(theme),

          onChanged: _onChanged,
          onSubmitted: _onSubmitted,
        ),

        // ── Strength meter ──────────────────────────────────────────────────
        // Only rendered when showStrengthMeter is true (default).
        // Uses strengthMeterBuilder if provided, else default SmartStrengthMeter.
        if (_cfg.showStrengthMeter) ...[
          const SizedBox(height: 8),
          if (_cfg.strengthMeterBuilder != null)
            _cfg.strengthMeterBuilder!(context, _strength)
          else
            SmartStrengthMeter(strength: _strength, isEmpty: _isEmpty),
        ],
      ],
    );
  }

  // ── Private helpers ───────────────────────────────────────────────────────

  /// Builds the [InputDecoration] with the visibility toggle suffix.
  InputDecoration _buildDecoration(ThemeData theme) {
    final idt = theme.inputDecorationTheme;

    return InputDecoration(
      hintText: _cfg.hint,

      // Visibility toggle icon — only shown when showToggleIcon is true.
      suffixIcon: _cfg.showToggleIcon ? _buildToggleIcon(theme) : null,

      contentPadding: const EdgeInsets.symmetric(
        horizontal: kFieldHorizontalPadding,
        vertical: kFieldVerticalPadding,
      ),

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

  /// Builds the visibility toggle icon button.
  ///
  /// Uses [SmartPasswordConfig.toggleIconBuilder] when provided,
  /// otherwise falls back to the default eye icons.
  Widget _buildToggleIcon(ThemeData theme) {
    return IconButton(
      // Semantic label for screen readers — switches based on current state.
      tooltip: _isObscured ? kPasswordShowLabel : kPasswordHideLabel,
      onPressed: _cfg.enabled ? _toggleVisibility : null,

      // Custom icon or default eye icon.
      icon: _cfg.toggleIconBuilder != null
          ? _cfg.toggleIconBuilder!(_isObscured)
          : Icon(
              _isObscured
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              color: _cfg.enabled
                  ? theme.colorScheme.onSurface.withValues(alpha: 0.6)
                  : theme.colorScheme.onSurface.withValues(alpha: 0.38),
              size: 22,
            ),
    );
  }

  /// Toggles password visibility and triggers a rebuild.
  void _toggleVisibility() {
    setState(() => _isObscured = !_isObscured);
  }

  /// Called on every keystroke.
  ///
  /// Updates the strength meter score and fires the config callback.
  void _onChanged(String value) {
    final newStrength = _calculateStrength(value);
    if (newStrength != _strength || value.isEmpty != _isEmpty) {
      setState(() {
        _strength = newStrength;
        _isEmpty = value.isEmpty;
      });
    }
    if (_cfg.validateMode == AutovalidateMode.always ||
        (_cfg.validateMode == AutovalidateMode.onUserInteraction &&
            errorText != null)) {
      validate();
    }
    _cfg.onChanged?.call(value);
  }

  /// Called when user submits via keyboard action.
  void _onSubmitted(String value) {
    if (_cfg.nextFocusNode != null) {
      _cfg.nextFocusNode!.requestFocus();
    }
    _cfg.onSubmitted?.call(value);
  }

  // ── Validation override ───────────────────────────────────────────────────

  /// Extends base validation with password-specific built-in checks.
  ///
  /// Order:
  /// 1. Super.validate() → required check + custom validators
  /// 2. Min length check (if super passed)
  /// 3. Uppercase check (if requireUppercase = true)
  /// 4. Lowercase check (if requireLowercase = true)
  /// 5. Digit check (if requireDigit = true)
  /// 6. Special char check (if requireSpecialChar = true)
  /// 7. Confirm match check (if confirmPasswordController provided)
  @override
  String? validate() {
    // Step 1: run base required check + developer validators
    final baseError = super.validate();
    if (baseError != null) return baseError;

    final password = fieldController.text;

    // Nothing to check on empty optional field
    if (password.isEmpty) return null;

    // Step 2: minimum length
    if (password.length < _cfg.minPasswordLength) {
      final msg =
          'Password must be at least ${_cfg.minPasswordLength} characters';
      setError(msg);
      return msg;
    }

    // Step 3: uppercase requirement
    if (_cfg.requireUppercase &&
        !password.contains(PasswordStrengthScorer.uppercaseRegExp)) {
      const msg = 'Must include at least one uppercase letter';
      setError(msg);
      return msg;
    }

    // Step 4: lowercase requirement
    if (_cfg.requireLowercase &&
        !password.contains(PasswordStrengthScorer.lowercaseRegExp)) {
      const msg = 'Must include at least one lowercase letter';
      setError(msg);
      return msg;
    }

    // Step 5: digit requirement
    if (_cfg.requireDigit &&
        !password.contains(PasswordStrengthScorer.digitRegExp)) {
      const msg = 'Must include at least one number';
      setError(msg);
      return msg;
    }

    // Step 6: special character requirement
    if (_cfg.requireSpecialChar &&
        !password.contains(PasswordStrengthScorer.specialCharRegExp)) {
      const msg = 'Must include at least one special character';
      setError(msg);
      return msg;
    }

    // Step 7: confirm password match
    if (_cfg.confirmPasswordController != null) {
      final original = _cfg.confirmPasswordController!.text;
      if (password != original) {
        final msg = _cfg.confirmMismatchMessage ?? 'Passwords do not match';
        setError(msg);
        return msg;
      }
    }

    return null; // All checks passed
  }

  /// Resets the field and also resets the strength meter to weak.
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

    setState(() {
      _isObscured = true;
      _strength = PasswordStrength.weak;
      _isEmpty = true;
    });
  }
}
