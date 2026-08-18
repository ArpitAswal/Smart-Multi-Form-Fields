// lib/src/widgets/fields/smart_phone_field_impl.dart
//
// SmartPhoneFieldImpl — concrete phone field implementation (Phase 3).
//
// BUG FIXES IN THIS VERSION (see conversation history for full diagnosis):
//   1. buildSupportingText() was never called — shouldRenderSupportingText
//      was set to false (to control layout ourselves) but we never actually
//      rendered it. Fixed: now called explicitly below the field.
//   2. TextFormField (which IntlPhoneField wraps) OVERWRITES any errorText
//      you pass via InputDecoration with its own internal FormFieldState's
//      errorText — our zero-width-space trick never took effect because we
//      never drove that internal state. Fixed: we now hold a
//      GlobalKey<FormFieldState> and pass a "shadow validator" that mirrors
//      OUR OWN error state; calling that key's .validate() after our real
//      validate() logic runs forces the internal border to sync correctly.
//   3. IntlPhoneField's internal State could lose typed text across ancestor
//      rebuilds without an explicit Key. Fixed: added a stable Key.

import 'package:flutter/material.dart';
import 'package:intl_phone_field_v2/intl_phone_field.dart';
import 'package:intl_phone_field_v2/countries.dart' show Country;
import 'package:intl_phone_field_v2/phone_number.dart' as ipf show PhoneNumber;
import 'package:phone_numbers_parser/phone_numbers_parser.dart' as pnp;
import '../../config/smart_field_config.dart';
import '../../core/constants/smart_constants.dart';
import '../base/smart_base_shell.dart';

/// Concrete implementation of [SmartBaseShell] for phone number input.
class SmartPhoneFieldImpl extends SmartBaseShell {
  const SmartPhoneFieldImpl({required SmartPhoneConfig config, super.key})
    : super(config: config);

  @override
  State<SmartPhoneFieldImpl> createState() => _SmartPhoneFieldImplState();
}

class _SmartPhoneFieldImplState
    extends SmartBaseShellState<SmartPhoneFieldImpl> {
  late String _isoCode;
  String _completeNumber = '';

  /// BUG FIX 3: explicit stable key so IntlPhoneField's internal State
  /// (typed text, selected country) survives ancestor rebuilds triggered by
  /// our own setState calls (e.g. from setError()).
  final _fieldWidgetKey = const ValueKey('smart_phone_field_inner');

  /// BUG FIX 2: holds a reference to the underlying widget's own
  /// FormFieldState so we can force it to re-run its validator (our
  /// "shadow validator" below) whenever OUR error state changes — this is
  /// the only way to make the built-in red error border actually activate,
  /// since TextFormField silently discards any errorText passed via
  /// InputDecoration in favor of its own internal validation state.
  final _phoneFormFieldKey = GlobalKey<FormFieldState>();

  SmartPhoneConfig get _cfg => widget.config as SmartPhoneConfig;

  @override
  bool get shouldRenderSupportingText => false;

  @override
  void initState() {
    super.initState();
    _isoCode = _resolveInitialIsoCode();
  }

  /// The developer-provided starting country — required on SmartPhoneConfig,
  /// so there's no fallback chain needed anymore (see the field's own doc
  /// comment for why locale-based auto-detection was intentionally removed).
  String _resolveInitialIsoCode() => _cfg.defaultCountryCode.toUpperCase();

  // ─────────────────────────────────────────────────────────────────────────

  @override
  Widget buildFieldWidget(BuildContext context) {
    final theme = Theme.of(context);
    final idt = theme.inputDecorationTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        IntlPhoneField(
          // BUG FIX 3
          key: _fieldWidgetKey,
          // BUG FIX 2 — required so our shadow validator below can be
          // triggered on demand from our own validate() method.
          formFieldKey: _phoneFormFieldKey,

          controller: fieldController,
          focusNode: fieldFocusNode,
          enabled: _cfg.enabled,
          autofocus: _cfg.autofocus,
          initialCountryCode: _isoCode,
          showDropdownIcon: _cfg.showDropdownIcon,
          dropdownIconPosition: IconPosition.leading,
          disableLengthCheck: true,
          invalidNumberMessage: null,
          autovalidateMode: AutovalidateMode.disabled,
          flagsButtonPadding: _cfg.flagsButtonPadding ?? EdgeInsets.zero,
          flagsButtonMargin:
              _cfg.flagsButtonMargin ??
              (!_cfg.showDropdownIcon
                  ? const EdgeInsets.only(left: 8)
                  : EdgeInsets.zero),
          validator: (_) => errorText != null ? '\u200B' : null,

          textInputAction:
              _cfg.textInputAction ??
              (_cfg.nextFocusNode != null
                  ? TextInputAction.next
                  : TextInputAction.done),

          style: _cfg.inputStyle,

          decoration: InputDecoration(
            hintText: _cfg.hint,
            hintStyle:
                _cfg.hintStyle ??
                idt.hintStyle ??
                theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
            labelStyle: _cfg.labelStyle ?? idt.labelStyle,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: kFieldHorizontalPadding,
              vertical: kFieldVerticalPadding,
            ),
            border:
                idt.border ??
                OutlineInputBorder(
                  borderRadius: BorderRadius.circular(kDefaultBorderRadius),
                ),
            enabledBorder:
                idt.enabledBorder ??
                OutlineInputBorder(
                  borderRadius: BorderRadius.circular(kDefaultBorderRadius),
                  borderSide: BorderSide(
                    color: theme.colorScheme.outline,
                    width: kDefaultBorderWidth,
                  ),
                ),
            focusedBorder:
                idt.focusedBorder ??
                OutlineInputBorder(
                  borderRadius: BorderRadius.circular(kDefaultBorderRadius),
                  borderSide: BorderSide(
                    color: theme.colorScheme.primary,
                    width: kFocusedBorderWidth,
                  ),
                ),
            errorBorder:
                idt.errorBorder ??
                OutlineInputBorder(
                  borderRadius: BorderRadius.circular(kDefaultBorderRadius),
                  borderSide: BorderSide(
                    color: theme.colorScheme.error,
                    width: kDefaultBorderWidth,
                  ),
                ),
            focusedErrorBorder:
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
          ),

          onChanged: _onChanged,
          onCountryChanged: _onCountryChanged,
          onSubmitted: _onSubmitted,
        ),

        Padding(
          padding: const EdgeInsets.only(top: kHelperTopGap),
          child: buildSupportingText(context),
        ),
      ],
    );
  }

  void _onChanged(ipf.PhoneNumber phone) {
    setState(() {
      _completeNumber = phone.completeNumber;
      _isoCode = phone.countryISOCode;
    });
    if (_cfg.validateMode == AutovalidateMode.always ||
        (_cfg.validateMode == AutovalidateMode.onUserInteraction &&
            errorText != null)) {
      validate();
    }
    _cfg.onChanged?.call(phone.number);
  }

  void _onCountryChanged(Country country) {
    setState(() => _isoCode = country.code);
    _cfg.onCountryChanged?.call(country.code, '+${country.dialCode}');
  }

  void _onSubmitted(String value) {
    if (_cfg.nextFocusNode != null) {
      _cfg.nextFocusNode!.requestFocus();
    }
    _cfg.onSubmitted?.call(value);
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Value & validation
  // ─────────────────────────────────────────────────────────────────────────

  @override
  String get value => _completeNumber;

  @override
  String? validate() {
    final baseError = super.validate(); // required check + custom validators
    if (baseError != null) {
      setError(baseError);
      _phoneFormFieldKey.currentState?.validate();
      return baseError;
    }

    final raw = fieldController.text.trim();
    if (raw.isNotEmpty && !_isValidForCountry(raw, _isoCode)) {
      final msg = _cfg.invalidNumberMessage ?? 'Enter a valid phone number';
      setError(msg);
      _phoneFormFieldKey.currentState?.validate();
      return msg;
    }

    setError(null);
    _phoneFormFieldKey.currentState?.validate();
    return null;
  }

  bool _isValidForCountry(String raw, String isoCode) {
    try {
      final iso = pnp.IsoCode.values.byName(isoCode);
      final phoneNumber = pnp.PhoneNumber.parse(raw, callerCountry: iso);
      return phoneNumber.isValid();
    } catch (_) {
      return false;
    }
  }

  @override
  void reset() {
    super.reset(); // clears fieldController text + our own errorText
    setState(() {
      _isoCode = _resolveInitialIsoCode();
      _completeNumber = '';
    });
    _phoneFormFieldKey.currentState?.reset();
  }
}
