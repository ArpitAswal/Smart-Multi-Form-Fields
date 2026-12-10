// lib/src/widgets/fields/smart_otp_field_impl.dart

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../config/smart_field_config.dart';
import '../../core/constants/smart_constants.dart';
import '../base/smart_base_shell.dart';

/// Renders an OTP or PIN using one editor for typing, paste, and autofill.
class SmartOtpFieldImpl extends SmartBaseShell {
  /// Creates the internal renderer for an OTP configuration.
  const SmartOtpFieldImpl({required SmartOtpConfig super.config, super.key});

  @override
  State<SmartOtpFieldImpl> createState() => _SmartOtpFieldImplState();
}

class _SmartOtpFieldImplState extends SmartBaseShellState<SmartOtpFieldImpl> {
  static final _nonDigit = RegExp(r'[^0-9]');

  SmartOtpConfig get _cfg => widget.config as SmartOtpConfig;

  late String _lastText;
  int _edit = 0;
  int? _submittedEdit;
  int? _errorEdit;

  @override
  bool get updatesFieldBindings => true;

  @override
  void initState() {
    super.initState();
    _lastText = fieldController.text;
    fieldController.addListener(_onControllerChanged);
  }

  @override
  void didUpdateWidget(covariant SmartOtpFieldImpl oldWidget) {
    final previousController = fieldController;
    super.didUpdateWidget(oldWidget);
    if (previousController != fieldController) {
      previousController.removeListener(_onControllerChanged);
      // A newly supplied controller may already contain a code. Treat that
      // value as initial state, so rebuilding cannot trigger verification.
      _lastText = fieldController.text;
      _edit++;
      fieldController.addListener(_onControllerChanged);
    } else if ((oldWidget.config as SmartOtpConfig).length != _cfg.length) {
      _edit++;
    }
  }

  @override
  void dispose() {
    fieldController.removeListener(_onControllerChanged);
    super.dispose();
  }

  void _onControllerChanged() {
    final controller = fieldController;
    final code = controller.text;
    if (code == _lastText) return; // Selection and composition also notify.
    _lastText = code;
    final edit = ++_edit;
    if (!_cfg.enabled) return;

    // Controllers can be written by a parent or by an input method. Deliver
    // callbacks outside the controller notification so the app can update
    // its state, clear the code, or replace it before auto-submit runs.
    scheduleMicrotask(() {
      if (!mounted || !_cfg.enabled || fieldController != controller) return;

      // Clear feedback from the previous entry. Preserve an error the app
      // already set for this edit, including an immediate validate() call.
      if (edit == _edit && _errorEdit != edit && errorText != null) {
        clearError();
      }
      _cfg.onChanged?.call(code);
      if (code.length != _cfg.length || _nonDigit.hasMatch(code)) return;

      _cfg.onCompleted?.call(code);
      if (_cfg.autoSubmit && edit == _edit) _submit();
    });
  }

  void _submit() {
    if (!_cfg.enabled || (_cfg.autoSubmit && _submittedEdit == _edit)) return;
    final code = value;
    if (validate() != null || code.isEmpty) return;

    // The IME action can arrive just as completion triggers auto-submit.
    // Keep one submission per edit in auto mode. Reset or edit for a retry.
    _submittedEdit = _edit;
    final nextFocus = _cfg.nextFocusNode;
    if (nextFocus != null) {
      nextFocus.requestFocus();
    } else {
      fieldFocusNode.unfocus();
    }
    _cfg.onSubmitted?.call(code);
  }

  TextEditingValue _formatEdit(
    TextEditingValue previous,
    TextEditingValue incoming,
  ) {
    final text = incoming.text;
    if (text == previous.text ||
        (text.length <= _cfg.length && !_nonDigit.hasMatch(text))) {
      return incoming;
    }

    // Reject an invalid paste as a whole. Truncating it could auto-submit a
    // different code. Allow deletions so callers can repair a controller
    // value that bypassed Flutter's input formatters.
    if (text.length < previous.text.length &&
        (previous.text.length > _cfg.length ||
            _nonDigit.hasMatch(previous.text))) {
      return incoming;
    }
    return previous;
  }

  @override
  String? validate() {
    _errorEdit = _edit;
    return super.validate();
  }

  @override
  void setError(String? error) {
    _errorEdit = _edit;
    super.setError(error);
  }

  @override
  String? validateFieldValue(String? value) {
    final code = value ?? '';
    if (code.isEmpty) return null;
    if (_nonDigit.hasMatch(code)) return 'Use digits 0–9';
    if (code.length != _cfg.length) {
      return 'Enter exactly ${_cfg.length} digits';
    }
    return null;
  }

  @override
  Widget buildFieldWidget(BuildContext context) {
    final theme = Theme.of(context);
    final style = (theme.textTheme.headlineSmall ?? const TextStyle())
        .copyWith(
          color: _cfg.enabled
              ? theme.colorScheme.onSurface
              : theme.colorScheme.onSurface.withValues(alpha: 0.38),
          fontWeight: FontWeight.w600,
        )
        .merge(_cfg.inputStyle);
    final scaledFontSize = MediaQuery.textScalerOf(
      context,
    ).scale(style.fontSize ?? 24);
    final minBoxWidth = math.max(32.0, scaledFontSize + 8);

    return LayoutBuilder(
      builder: (context, constraints) {
        final gaps = (_cfg.length - 1) * kOtpBoxGap;
        final preferredWidth = (_cfg.length * kOtpBoxSize) + gaps;
        final width = math.min(preferredWidth, constraints.maxWidth);
        final boxWidth = (width - gaps) / _cfg.length;
        final boxHeight = math.max(kOtpBoxSize, scaledFontSize * 1.6);

        return ValueListenableBuilder<TextEditingValue>(
          valueListenable: fieldController,
          builder: (context, editingValue, _) {
            // Narrow layouts use a readable text editor. Invalid controller
            // values retain the boxes so errors don't change the field shape.
            final segmented = boxWidth >= minBoxWidth;
            return SizedBox(
              width: width,
              child: Stack(
                alignment: Alignment.centerLeft,
                children: [
                  // Overflow cells sit above the editor so they can scroll.
                  // Tapping them keeps the single underlying editor focused.
                  if (segmented && editingValue.text.length > _cfg.length)
                    _buildEditor(theme, style, segmented, boxHeight),
                  if (segmented)
                    GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onTap: _cfg.enabled
                          ? () => fieldFocusNode.requestFocus()
                          : null,
                      child: ListenableBuilder(
                        listenable: fieldFocusNode,
                        builder: (context, _) => _buildBoxes(
                          context,
                          editingValue,
                          style,
                          boxWidth,
                          boxHeight,
                        ),
                      ),
                    ),
                  // Keep the same editor and focus when the presentation
                  // changes after rotation or a text size change.
                  if (!segmented || editingValue.text.length <= _cfg.length)
                    _buildEditor(theme, style, segmented, boxHeight),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildEditor(
    ThemeData theme,
    TextStyle style,
    bool segmented,
    double boxHeight,
  ) {
    final action =
        _cfg.textInputAction ??
        (_cfg.nextFocusNode != null
            ? TextInputAction.next
            : TextInputAction.done);
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: boxHeight),
      child: Semantics(
        label: _cfg.label ?? (_cfg.obscureText ? 'PIN' : 'Verification code'),
        child: TextField(
          controller: fieldController,
          focusNode: fieldFocusNode,
          enabled: _cfg.enabled,
          autofocus: _cfg.autofocus,
          keyboardType: TextInputType.number,
          textDirection: TextDirection.ltr,
          textInputAction: action,
          obscureText: _cfg.obscureText,
          obscuringCharacter: _cfg.obscuringCharacter,
          autocorrect: false,
          enableSuggestions: false,
          enableIMEPersonalizedLearning: false,
          inputFormatters: [TextInputFormatter.withFunction(_formatEdit)],
          autofillHints: _cfg.enableSmsAutofill
              ? const [AutofillHints.oneTimeCode]
              : null,
          style: segmented
              ? TextStyle(fontSize: style.fontSize, color: Colors.transparent)
              : style,
          showCursor: segmented ? false : null,
          decoration: segmented
              ? const InputDecoration(
                  isCollapsed: true,
                  contentPadding: EdgeInsets.zero,
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                  focusedErrorBorder: InputBorder.none,
                )
              : _fallbackDecoration(theme),
          // The default IME handler moves focus before validation. Both
          // submission paths must validate while the user can still edit.
          onEditingComplete: () {},
          onSubmitted: (_) => _submit(),
        ),
      ),
    );
  }

  InputDecoration _fallbackDecoration(ThemeData theme) {
    OutlineInputBorder border({bool focused = false}) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(kOtpBoxBorderRadius),
      borderSide: BorderSide(
        color: _resolveBoxBorderColor(theme, isActive: focused),
        width: focused ? kOtpBoxFocusedBorderWidth : kOtpBoxBorderWidth,
      ),
    );

    return InputDecoration(
      border: border(),
      enabledBorder: border(),
      focusedBorder: border(focused: true),
      disabledBorder: border(),
      filled: false,
    );
  }

  Widget _buildBoxes(
    BuildContext context,
    TextEditingValue editingValue,
    TextStyle style,
    double width,
    double height,
  ) {
    final code = editingValue.text;
    final selection = editingValue.selection;
    final caret = selection.isValid ? selection.extentOffset : code.length;
    final characters = code.characters.toList();
    final boxCount = math.max(_cfg.length, characters.length);
    final activeIndex = caret.clamp(0, boxCount - 1);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final theme = Theme.of(context);

    // The editor alone exposes text and editing actions to assistive
    // technology. These cells are decorative, including for a masked PIN.
    return ExcludeSemantics(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          textDirection: TextDirection.ltr,
          spacing: kOtpBoxGap,
          children: List.generate(boxCount, (index) {
            final hasDigit = index < characters.length;
            final isActive = fieldFocusNode.hasFocus && index == activeIndex;
            final borderColor = _resolveBoxBorderColor(
              theme,
              isActive: isActive,
            );
            return AnimatedContainer(
              duration: reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 150),
              width: width,
              height: height,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(kOtpBoxBorderRadius),
                border: Border.all(
                  color: borderColor,
                  width: isActive
                      ? kOtpBoxFocusedBorderWidth
                      : kOtpBoxBorderWidth,
                ),
                color: _cfg.enabled
                    ? null
                    : theme.colorScheme.onSurface.withValues(alpha: 0.04),
              ),
              child: hasDigit
                  ? Text(
                      _cfg.obscureText
                          ? _cfg.obscuringCharacter
                          : characters[index],
                      style: style,
                    )
                  : isActive
                  ? _buildCursor(borderColor, reduceMotion)
                  : null,
            );
          }),
        ),
      ),
    );
  }

  Widget _buildCursor(Color color, bool reduceMotion) {
    final line = SizedBox(
      width: 2,
      height: 24,
      child: ColoredBox(color: color),
    );
    return reduceMotion ? line : _BlinkingCursor(child: line);
  }

  // OTP boxes follow the same field, app theme, package fallback order as
  // text inputs. The visible fallback editor uses the same colors.
  Color _resolveBoxBorderColor(ThemeData theme, {required bool isActive}) {
    final idt = theme.inputDecorationTheme;
    if (errorText != null) {
      return _cfg.errorBorderColor ??
          idt.errorBorder?.borderSide.color ??
          theme.colorScheme.error;
    }
    if (!_cfg.enabled) {
      return idt.disabledBorder?.borderSide.color ??
          theme.colorScheme.onSurface.withValues(alpha: 0.38);
    }
    if (isActive) {
      return _cfg.focusedBorderColor ??
          idt.focusedBorder?.borderSide.color ??
          theme.colorScheme.primary;
    }
    return _cfg.enabledBorderColor ??
        idt.enabledBorder?.borderSide.color ??
        theme.colorScheme.outline;
  }
}

class _BlinkingCursor extends StatefulWidget {
  const _BlinkingCursor({required this.child});

  final Widget child;

  @override
  State<_BlinkingCursor> createState() => _BlinkingCursorState();
}

class _BlinkingCursorState extends State<_BlinkingCursor>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      FadeTransition(opacity: _controller, child: widget.child);
}
