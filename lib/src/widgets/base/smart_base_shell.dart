// lib/src/widgets/base/smart_base_shell.dart
//
// SmartBaseShell is the ABSTRACT BASE CLASS for all field implementations.
//
// PATTERN: Template Method (GoF Behavioral Pattern)
// The base class defines the STRUCTURE: label → input → error/helper text
// Concrete subclasses override buildFieldWidget() to provide the actual input.
//
// SOLID PRINCIPLES:
// S — Responsible only for shell layout (label, error, helper)
// O — Extended via subclassing and overriding buildFieldWidget()
// L — Any field implementation can be used wherever SmartBaseShell is expected
// I — Does not force subclasses to implement unrelated methods
// D — Depends on SmartFieldConfig abstraction, not concrete implementations

import 'package:flutter/material.dart';
import '../../config/smart_field_config.dart';
import '../../core/constants/smart_constants.dart';

/// Abstract base class for all field widget implementations.
///
/// SmartBaseShell provides the shared chrome (label, error, helper text)
/// that every field needs. Subclasses only implement [buildFieldWidget()]
/// to provide their specific input widget.
///
/// This is the Template Method pattern: base class defines structure,
/// subclasses fill in the details.
///
/// Example architecture:
/// ```
/// SmartBaseShell (abstract)
/// ├── SmartTextFieldImpl
/// ├── SmartPasswordFieldImpl
/// ├── SmartPhoneFieldImpl
/// └── SmartOtpFieldImpl
/// ```
///
/// DO NOT instantiate SmartBaseShell directly.
/// Instantiate SmartFormField, which delegates to correct implementation.
abstract class SmartBaseShell extends StatefulWidget {
  /// Protected constructor (accessible only by subclasses).
  const SmartBaseShell({required this.config, super.key});

  /// The field configuration (text, password, phone, etc).
  /// Contains label, hint, validators, and type-specific properties.
  final SmartFieldConfig config;
}

/// State class for SmartBaseShell.
///
/// Manages:
/// - Focus node lifecycle
/// - Text editing controller (for text-based fields)
/// - Validation and error display
/// - Public API for external callers
///
/// Subclasses extend this to add field-specific state
/// (e.g., _obscurePassword in password field).
abstract class SmartBaseShellState<T extends SmartBaseShell> extends State<T>
    with AutomaticKeepAliveClientMixin<T> {
  @override
  bool get wantKeepAlive => true;

  /// The current validation error message, or null if valid.
  /// Updated by [validateValue] and consumed by [buildSupportingText].
  /// Can be set externally via [setError].
  String? _errorText;

  /// Text controller for text-based fields.
  /// Initialized in [initState].
  late TextEditingController _controller;

  /// Focus node for this field.
  /// Either provided via config or created internally.
  late FocusNode _focusNode;

  /// Tracks whether this state owns the focus node.
  /// Only nodes we create get disposed; external nodes are caller's responsibility.
  late bool _ownsFocusNode;

  /// Tracks whether this state owns the controller.
  /// Only controllers we create get disposed; external controllers are the
  /// caller's responsibility (same pattern as [_ownsFocusNode]).
  late bool _ownsController;

  /// Determines whether to render the supporting text below the field.
  bool get shouldRenderSupportingText => true;

  /// Initialize the field's state and listeners.
  ///
  /// Subclasses should call super.initState() and then add field-specific init.
  @override
  void initState() {
    super.initState();

    _focusNode = widget.config.focusNode ?? FocusNode();
    _ownsFocusNode = widget.config.focusNode == null;
    _controller = widget.config.controller ?? TextEditingController();
    _ownsController = widget.config.controller == null;
  }

  /// Lets fields that rebind their listeners accept updated config bindings.
  @protected
  bool get updatesFieldBindings => false;

  @override
  void didUpdateWidget(covariant T oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!updatesFieldBindings) return;

    if (oldWidget.config.controller != widget.config.controller) {
      if (_ownsController) _controller.dispose();
      _controller = widget.config.controller ?? TextEditingController();
      _ownsController = widget.config.controller == null;
      _errorText = null;
    }
    if (oldWidget.config.focusNode != widget.config.focusNode) {
      if (_ownsFocusNode) _focusNode.dispose();
      _focusNode = widget.config.focusNode ?? FocusNode();
      _ownsFocusNode = widget.config.focusNode == null;
    }
  }

  /// Runs all validators in sequence.
  ///
  /// - Applies auto-trim first (if configured)
  /// - Runs built-in required and field-specific checks
  /// - Runs each custom validator in order
  /// - Stops at first error (short-circuit)
  /// - Updates [_errorText] via setState
  ///
  /// Returns null if all validators pass, or first error message.
  @protected
  String? validateValue(String? value) {
    // Auto-trim if configured
    final valueToValidate = widget.config.autoTrim ? value?.trim() : value;

    // Check minLength (SmartTextConfig only)
    if (widget.config is SmartTextConfig) {
      final textConfig = widget.config as SmartTextConfig;
      if (textConfig.minLength != null &&
          valueToValidate != null &&
          valueToValidate.length < textConfig.minLength!) {
        final error = 'Must be at least ${textConfig.minLength} characters';
        setState(() => _errorText = error);
        return error;
      }
    }

    // Built-in required check (runs before custom validators)
    if (widget.config.isRequired &&
        (valueToValidate == null || valueToValidate.isEmpty)) {
      final error = '${widget.config.label ?? 'This field'} is required';
      setState(() => _errorText = error);
      return error;
    }

    final fieldError = validateFieldValue(valueToValidate);
    if (fieldError != null) {
      setState(() => _errorText = fieldError);
      return fieldError;
    }

    // Run custom validators in sequence; stop at first error
    for (final validator in widget.config.validators) {
      final error = validator(valueToValidate);
      if (error != null) {
        setState(() => _errorText = error);
        return error;
      }
    }

    // All validators passed; clear error
    setState(() => _errorText = null);
    return null;
  }

  /// Checks field-specific constraints after required and before custom rules.
  @protected
  String? validateFieldValue(String? value) => null;

  /// Public method to programmatically validate the field.
  ///
  /// Called by form submit handlers or external callers.
  /// Returns null if valid, or error message if invalid.
  ///
  /// Example:
  /// ```dart
  /// final error = _fieldKey.currentState?.validate();
  /// if (error == null) {
  ///   // Field is valid, proceed with submission
  /// }
  /// ```
  String? validate() => validateValue(_controller.text);

  /// Resets the field to empty, valid state.
  ///
  /// Called when form is reset or user clicks "Clear".
  /// Clears text, removes errors, resets focus.
  void reset() {
    _controller.clear();
    setState(() => _errorText = null);
  }

  /// Gets the current field value with auto-trim applied if configured.
  ///
  /// Use this to get the final value for submission.
  /// Respects the [autoTrim] configuration.
  String get value =>
      widget.config.autoTrim ? _controller.text.trim() : _controller.text;

  /// Cleanup: dispose controllers and focus nodes.
  ///
  /// Only disposes nodes we created; external nodes are caller's responsibility.
  @override
  void dispose() {
    if (_ownsController) _controller.dispose();
    if (_ownsFocusNode) _focusNode.dispose();
    super.dispose();
  }

  // ──────────────────────────────────────────────────────────────────────────
  // TEMPLATE METHOD - Subclasses implement this
  // ──────────────────────────────────────────────────────────────────────────

  /// Subclasses implement this to return their specific input widget.
  ///
  /// This is the only method subclasses MUST override.
  /// Return only the input widget (TextField, OTP boxes, date picker, etc).
  /// Do NOT include label or error text—those are handled by the base class.
  ///
  /// Example:
  /// ```dart
  /// @override
  /// Widget buildFieldWidget(BuildContext context) {
  ///   return TextField(
  ///     controller: _controller,
  ///     focusNode: _focusNode,
  ///     // ... field-specific configuration
  ///   );
  /// }
  /// ```
  Widget buildFieldWidget(BuildContext context);

  // ──────────────────────────────────────────────────────────────────────────
  // BUILD METHOD - Template structure (don't override this)
  // ──────────────────────────────────────────────────────────────────────────

  /// Builds the complete field with shell (label, input, error/helper).
  ///
  /// DO NOT override this method in subclasses.
  /// This defines the shared field structure that all fields follow.
  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Column(
      // Align to left edge (start of cross axis)
      crossAxisAlignment: CrossAxisAlignment.start,
      // Shrink to content; don't expand to fill parent
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── Label with optional required asterisk ──
        if (widget.config.label != null) ...[
          _buildLabel(context),
          const SizedBox(height: kLabelBottomGap),
        ],

        // ── Input area (provided by subclass) ──
        buildFieldWidget(context),

        // ── Error or helper text ──
        // Only render supporting text if impl hasn't handled it
        if (shouldRenderSupportingText) ...[
          const SizedBox(height: kHelperTopGap),
          buildSupportingText(context),
        ],
      ],
    );
  }

  // ──────────────────────────────────────────────────────────────────────────
  // PRIVATE BUILDERS - Shared shell rendering
  // ──────────────────────────────────────────────────────────────────────────

  /// Builds the field label with optional required asterisk.
  ///
  /// Shows label with required (*) when [isRequired] is true.
  /// Disables label color when field is disabled.
  Widget _buildLabel(BuildContext context) {
    final theme = Theme.of(context);

    return RichText(
      text: TextSpan(
        style:
            widget.config.labelStyle ??
            theme.textTheme.labelMedium?.copyWith(
              color: widget.config.enabled
                  ? theme.colorScheme.onSurface
                  // Dimmed color when disabled
                  : theme.colorScheme.onSurface.withValues(alpha: 0.38),
              fontWeight: FontWeight.w600,
            ),
        children: [
          TextSpan(text: widget.config.label ?? ''),
          // Required asterisk - red to signal mandatory field
          if (widget.config.isRequired)
            TextSpan(
              text: ' *',
              style: TextStyle(color: theme.colorScheme.error),
            ),
        ],
      ),
    );
  }

  /// Builds the supporting text below the field.
  ///
  /// Shows:
  /// - Error text in red when validation fails
  /// - Helper text in subdued color when field is valid
  /// - Invisible placeholder to maintain spacing
  ///
  /// Subclasses may call this directly to render error/helper in custom layouts.
  /// See [shouldRenderSupportingText] to control automatic rendering.
  /// The invisible placeholder prevents layout shifts when errors appear.
  @protected
  Widget buildSupportingText(BuildContext context) {
    final theme = Theme.of(context);

    // Show error if present
    if (_errorText != null) {
      return Text(
        _errorText!,
        style:
            widget.config.errorStyle ??
            theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
      );
    }

    // Show helper text if provided
    if (widget.config.helperText != null) {
      return Text(
        widget.config.helperText!,
        style:
            widget.config.helperStyle ??
            theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
      );
    }

    // No error and no helper - render invisible placeholder
    // This maintains consistent vertical spacing
    return const SizedBox.shrink();
  }

  // ──────────────────────────────────────────────────────────────────────────
  // PUBLIC API - Exposed for external callers
  // ──────────────────────────────────────────────────────────────────────────

  /// The focus node for this field.
  ///
  /// Use in subclasses to attach to the underlying input widget.
  FocusNode get fieldFocusNode => _focusNode;

  /// The text controller for this field.
  ///
  /// Use in subclasses to attach to TextField or similar.
  TextEditingController get fieldController => _controller;

  /// The current error text, or null if field is valid.
  ///
  /// Use in subclasses for custom error UI.
  String? get errorText => _errorText;

  /// Sets an external error (e.g., from server) and triggers rebuild.
  ///
  /// Use when backend validation returns an error.
  /// Example:
  /// ```dart
  /// _fieldKey.currentState?.setError('Email already registered');
  /// ```
  void setError(String? error) => setState(() => _errorText = error);

  /// Clears any error message.
  void clearError() => setError(null);
}
