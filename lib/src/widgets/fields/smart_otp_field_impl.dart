// lib/src/widgets/fields/smart_otp_field_impl.dart
//
// SmartOtpFieldImpl — concrete OTP/PIN field implementation (Phase 4).
//
// ARCHITECTURE: a single, visually-hidden TextField sits behind a Row of
// decorated boxes (Stack). The hidden field owns ALL real text-editing state
// (cursor, selection, autofill) — the boxes are pure display, re-rendered on
// every keystroke via a controller listener. Tapping anywhere on the boxes
// row requests focus on the hidden field via IgnorePointer + GestureDetector.
//
// This avoids every bug class Phone hit: no third-party FormField to fight,
// no InputDecoration overwrite battles, no need for a shadow validator —
// we own the entire error/border rendering ourselves, directly.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../config/smart_field_config.dart';
import '../../core/constants/smart_constants.dart';
import '../base/smart_base_shell.dart';

/// Concrete implementation of [SmartBaseShell] for OTP / PIN code input.
class SmartOtpFieldImpl extends SmartBaseShell {
  const SmartOtpFieldImpl({required SmartOtpConfig config, super.key})
    : super(config: config);

  @override
  State<SmartOtpFieldImpl> createState() => _SmartOtpFieldImplState();
}

class _SmartOtpFieldImplState extends SmartBaseShellState<SmartOtpFieldImpl> {
  SmartOtpConfig get _cfg => widget.config as SmartOtpConfig;

  /// Tracks whether onCompleted has already fired for the CURRENT complete
  /// code, so it fires exactly once per completion (not once per rebuild)
  /// and correctly fires again if the user clears and re-completes.
  bool _completedFired = false;

  @override
  bool get shouldRenderSupportingText => false;

  @override
  void initState() {
    super.initState();
    fieldController.addListener(_onControllerChanged);
  }

  @override
  void dispose() {
    fieldController.removeListener(_onControllerChanged);
    super.dispose();
  }

  void _onControllerChanged() {
    final text = fieldController.text;

    // Force selection to end to prevent arbitrary cursor movement inside the
    // hidden text field (which ruins the sequential box-filling UX).
    if (fieldController.selection.baseOffset != text.length) {
      fieldController.value = fieldController.value.copyWith(
        selection: TextSelection.collapsed(offset: text.length),
      );
    }

    // Fire onCompleted exactly once per completion.
    if (text.length == _cfg.length && !_completedFired) {
      _completedFired = true;
      _cfg.onCompleted?.call(text);

      if (_cfg.autoSubmit) {
        fieldFocusNode.unfocus();
        _cfg.onSubmitted?.call(text);
      }
    } else if (text.length < _cfg.length) {
      _completedFired = false; // reset so re-completion fires again
    }

    _cfg.onChanged?.call(text);
    setState(() {}); // re-render boxes to reflect new text
  }

  // ─────────────────────────────────────────────────────────────────────────

  @override
  Widget buildFieldWidget(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          // Tapping anywhere on the boxes row focuses the hidden field.
          onTap: _cfg.enabled ? () => fieldFocusNode.requestFocus() : null,
          child: Stack(
            alignment: Alignment.center,
            children: [_buildBoxesRow(theme), _buildHiddenTextField()],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: kHelperTopGap),
          child: buildSupportingText(context),
        ),
      ],
    );
  }

  /// The real TextField — visually invisible (transparent text/cursor, no
  /// decoration) but fully functional: receives focus, keyboard input, and
  /// SMS/platform autofill. Sized to exactly cover the boxes row so taps
  /// and the system autofill UI anchor to the right place on screen.
  Widget _buildHiddenTextField() {
    final totalWidth =
        (_cfg.length * kOtpBoxSize) + ((_cfg.length - 1) * kOtpBoxGap);

    return SizedBox(
      width: totalWidth,
      height: kOtpBoxSize,
      child: TextField(
        controller: fieldController,
        focusNode: fieldFocusNode,
        enabled: _cfg.enabled,
        autofocus: _cfg.autofocus,
        maxLength: _cfg.length,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(_cfg.length),
        ],
        // Confirmed-real Flutter API: maps to AUTOFILL_HINT_SMS_OTP on
        // Android and oneTimeCode on iOS.
        autofillHints: _cfg.enableSmsAutofill
            ? const [AutofillHints.oneTimeCode]
            : null,
        textInputAction:
            _cfg.textInputAction ??
            (_cfg.nextFocusNode != null
                ? TextInputAction.next
                : TextInputAction.done),
        // Fully transparent — this field is never meant to be seen; the
        // boxes underneath (visually, via Stack ordering — see z-order note
        // below) are what the user actually looks at.
        style: const TextStyle(color: Colors.transparent),
        cursorColor: Colors.transparent,
        showCursor: false,
        decoration: const InputDecoration(
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          errorBorder: InputBorder.none,
          focusedErrorBorder: InputBorder.none,
          disabledBorder: InputBorder.none,
          filled: false,
          counterText: '', // hide the built-in "3/6" counter
          contentPadding: EdgeInsets.zero,
        ),
        onSubmitted: (value) {
          if (_cfg.nextFocusNode != null) {
            _cfg.nextFocusNode!.requestFocus();
          }
        },
      ),
    );
  }

  /// The visual row of boxes. Each box reads its character directly from
  /// fieldController.text — no separate per-box state, so there is exactly
  /// one source of truth (the hidden field's controller) at all times.
  Widget _buildBoxesRow(ThemeData theme) {
    final text = fieldController.text;
    final hasFocus = fieldFocusNode.hasFocus;

    return IgnorePointer(
      // Let taps pass through to the GestureDetector/hidden field beneath —
      // the boxes are purely visual.
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(_cfg.length, (index) {
          final isLast = index == _cfg.length - 1;
          final hasChar = index < text.length;

          // Active box is where the next char goes.
          // If field is completely full, highlight the very last box.
          bool isActiveBox = hasFocus && index == text.length;
          if (hasFocus &&
              text.length == _cfg.length &&
              index == _cfg.length - 1) {
            isActiveBox = true;
          }

          return Padding(
            padding: EdgeInsets.only(right: isLast ? 0 : kOtpBoxGap),
            child: _buildBox(
              theme: theme,
              character: hasChar ? text[index] : '',
              isActive: isActiveBox,
              hasChar: hasChar,
            ),
          );
        }),
      ),
    );
  }

  /// A single OTP box.
  Widget _buildBox({
    required ThemeData theme,
    required String character,
    required bool isActive,
    required bool hasChar,
  }) {
    final borderColor = _resolveBoxBorderColor(theme, isActive: isActive);
    final borderWidth = isActive
        ? kOtpBoxFocusedBorderWidth
        : kOtpBoxBorderWidth;

    final displayChar = _cfg.obscureText && hasChar
        ? _cfg.obscuringCharacter
        : character;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: kOtpBoxSize,
      height: kOtpBoxSize,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(kOtpBoxBorderRadius),
        border: Border.all(color: borderColor, width: borderWidth),
        color: _cfg.enabled
            ? null
            : theme.colorScheme.onSurface.withValues(alpha: 0.04),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (hasChar)
            Text(
              displayChar,
              style:
                  _cfg.inputStyle ??
                  theme.textTheme.headlineSmall?.copyWith(
                    color: _cfg.enabled
                        ? theme.colorScheme.onSurface
                        : theme.colorScheme.onSurface.withValues(alpha: 0.38),
                    fontWeight: FontWeight.w600,
                  ),
            ),
          if (isActive && !hasChar)
            _BlinkingCursor(color: theme.colorScheme.primary),
        ],
      ),
    );
  }

  /// Resolves a box's border color following the same tiered philosophy
  /// used elsewhere in the package (field state → app theme → package
  /// default), adapted for a manually-drawn box rather than a real
  /// InputDecoration (which doesn't apply to a plain Container).
  Color _resolveBoxBorderColor(ThemeData theme, {required bool isActive}) {
    final idt = theme.inputDecorationTheme;

    if (errorText != null) {
      return _cfg.errorBorderColor ??
          idt.errorBorder?.borderSide.color ??
          theme.colorScheme.error;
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

  // ─────────────────────────────────────────────────────────────────────────
  // Value & validation
  // ─────────────────────────────────────────────────────────────────────────

  @override
  String get value => fieldController.text.trim();

  /// Extends base validation (required check + custom validators, both
  /// receiving the full code string) with a built-in "must be exactly
  /// [length] characters" check when the field is non-empty.
  @override
  String? validate() {
    final baseError = super.validate();
    if (baseError != null) return baseError;

    final code = fieldController.text.trim();
    if (code.isNotEmpty && code.length != _cfg.length) {
      final msg = 'Enter all ${_cfg.length} digits';
      setError(msg);
      return msg;
    }
    return null;
  }

  @override
  void reset() {
    super.reset();
    setState(() => _completedFired = false);
  }
}

class _BlinkingCursor extends StatefulWidget {
  final Color color;
  const _BlinkingCursor({required this.color});

  @override
  State<_BlinkingCursor> createState() => _BlinkingCursorState();
}

class _BlinkingCursorState extends State<_BlinkingCursor>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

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
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _controller,
      child: Container(
        width: 2,
        height: 24,
        decoration: BoxDecoration(
          color: widget.color,
          borderRadius: BorderRadius.circular(1),
        ),
      ),
    );
  }
}
