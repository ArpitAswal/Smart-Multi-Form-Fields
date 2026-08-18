// example/lib/screens/phone_demo_screen.dart
//
// Comprehensive showcase for SmartPhoneConfig / SmartPhoneFieldImpl.
//
// Sections:
//   A. Live controls   — toggle enabled / custom validator
//   B. Basic field     — auto-detected country, required validation
//   C. Forced country  — defaultCountryCode explicitly set
//   D. Custom message  — invalidNumberMessage override
//   E. No dropdown     — showDropdownIcon: false
//   F. Country change  — onCountryChanged callback demo
//   G. Custom Spacing  — flagsButtonPadding, flagsButtonMargin, hint
//   H. Actions         — validate all, get values, reset
//   I. Values panel    — live E.164 values + last country changed

import 'package:flutter/material.dart';
import 'package:smart_multi_form_fields/smart_multi_form_fields.dart';

/// Demonstrates every SmartPhoneConfig feature interactively.
class PhoneDemoScreen extends StatefulWidget {
  const PhoneDemoScreen({super.key});

  @override
  State<PhoneDemoScreen> createState() => _PhoneDemoScreenState();
}

class _PhoneDemoScreenState extends State<PhoneDemoScreen> {
  // ── GlobalKeys — programmatic validate/value/reset ────────────────────────
  final _basicKey = GlobalKey<SmartBaseShellState>();
  final _forcedKey = GlobalKey<SmartBaseShellState>();
  final _customMsgKey = GlobalKey<SmartBaseShellState>();
  final _noDropdownKey = GlobalKey<SmartBaseShellState>();
  final _countryChangeKey = GlobalKey<SmartBaseShellState>();
  final _customSpacingKey = GlobalKey<SmartBaseShellState>();

  // ── FocusNodes — keyboard "Next" traversal ─────────────────────────────────
  final _forcedFocus = FocusNode();
  final _customMsgFocus = FocusNode();
  final _noDropdownFocus = FocusNode();
  final _countryChangeFocus = FocusNode();
  final _customSpacingFocus = FocusNode();

  // ── Live control state ──────────────────────────────────────────────────
  bool _enableFields = true;
  bool _useCustomValidator = false;

  // ── Tracked values (updated via onChanged) ────────────────────────────────
  String _basicValue = '';
  String _forcedValue = '';
  String _customMsgValue = '';
  String _noDropdownValue = '';
  String _countryChangeValue = '';
  String _customSpacingValue = '';

  // ── Tracks the last country the user picked in Section F ──────────────────
  String _currentIsoCode = '(none yet)';
  String _currentDialCode = '(none yet)';

  @override
  void dispose() {
    _forcedFocus.dispose();
    _customMsgFocus.dispose();
    _noDropdownFocus.dispose();
    _countryChangeFocus.dispose();
    _customSpacingFocus.dispose();
    super.dispose();
  }

  // ── Build ──────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Phone Field Demo'),
        centerTitle: true,
        elevation: 0,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          children: [
            // ── A. Live controls ─────────────────────────────────────────
            _sectionHeader('A. Live Controls'),
            const SizedBox(height: 8),
            _controlCard(),

            const SizedBox(height: 28),

            // ── B. Basic field — defaultCountryCode: 'US' ──────────────────
            _sectionHeader('B. Basic — defaultCountryCode: \'US\', required'),
            const SizedBox(height: 8),
            _note(
              'defaultCountryCode is REQUIRED — every SmartPhoneConfig must '
              'declare its starting country code. This field starts on the US '
              '(+1) by default; users can tap the flag to change it.',
            ),
            const SizedBox(height: 8),
            SmartFormField(
              key: _basicKey,
              config: SmartPhoneConfig(
                label: 'Phone Number',
                helperText: 'We\'ll text you a verification code',
                isRequired: true,
                defaultCountryCode: 'US',
                enabled: _enableFields,
                validateMode: AutovalidateMode.onUserInteraction,
                validators: _useCustomValidator
                    ? [
                        (v) => (v ?? '').startsWith('0')
                            ? 'Cannot start with 0'
                            : null,
                      ]
                    : [],
                onChanged: (v) => setState(() => _basicValue = v),
              ),
            ),

            const SizedBox(height: 28),

            // ── C. Forced country ────────────────────────────────────────
            _sectionHeader('C.DefaultCountryCode: \'IN\' without required'),
            const SizedBox(height: 8),
            SmartFormField(
              key: _forcedKey,
              config: SmartPhoneConfig(
                label: 'Indian Phone Number',
                defaultCountryCode: 'IN',
                isRequired: false,
                enabled: _enableFields,
                focusNode: _forcedFocus,
                nextFocusNode: _customMsgFocus,
                onChanged: (v) => setState(() => _forcedValue = v),
              ),
            ),

            const SizedBox(height: 28),

            // ── D. Custom invalid message ────────────────────────────────
            _sectionHeader('D. Custom Error Message'),
            const SizedBox(height: 8),
            SmartFormField(
              key: _customMsgKey,
              config: SmartPhoneConfig(
                label: 'Phone Number',
                defaultCountryCode: 'GB',
                isRequired: true,
                enabled: _enableFields,
                focusNode: _customMsgFocus,
                nextFocusNode: _noDropdownFocus,
                invalidNumberMessage:
                    'Hmm, that doesn\'t look right — check the digit count',
                onChanged: (v) => setState(() => _customMsgValue = v),
              ),
            ),

            const SizedBox(height: 28),

            // ── E. No dropdown icon ──────────────────────────────────────
            _sectionHeader('E. showDropdownIcon:onUserInteraction false'),
            const SizedBox(height: 8),
            _note(
              'The flag is still tappable to open the country picker — only '
              'the little chevron arrow next to it is hidden. A default '
              'left margin (8.0) is automatically applied for clean spacing.',
            ),
            const SizedBox(height: 8),
            SmartFormField(
              key: _noDropdownKey,
              config: SmartPhoneConfig(
                label: 'Phone Number',
                defaultCountryCode: 'AU',
                showDropdownIcon: false,
                enabled: _enableFields,
                focusNode: _noDropdownFocus,
                nextFocusNode: _countryChangeFocus,
                onChanged: (v) => setState(() => _noDropdownValue = v),
              ),
            ),

            const SizedBox(height: 28),

            // ── F. onCountryChanged callback ─────────────────────────────
            _sectionHeader(
              'F. onCountryChanged — tap the flag to change country',
            ),
            const SizedBox(height: 8),
            SmartFormField(
              key: _countryChangeKey,
              config: SmartPhoneConfig(
                label: 'Phone Number',
                defaultCountryCode: 'US',
                enabled: _enableFields,
                focusNode: _countryChangeFocus,
                nextFocusNode: _customSpacingFocus,
                onCountryChanged: (isoCode, dialCode) {
                  setState(() {
                    _currentIsoCode = isoCode;
                    _currentDialCode = dialCode;
                  });
                },
                onChanged: (v) => setState(() => _countryChangeValue = v),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Current picked: $_currentIsoCode ($_currentDialCode)',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 28),

            // ── G. Custom Flag Spacing & Hint ─────────────────────────────
            _sectionHeader('G. Custom Flag Spacing & Hint'),
            const SizedBox(height: 8),
            _note(
              'Demonstrates flagsButtonPadding, flagsButtonMargin, and hint text.',
            ),
            const SizedBox(height: 8),
            SmartFormField(
              key: _customSpacingKey,
              config: SmartPhoneConfig(
                label: 'Phone Number',
                hint: 'e.g. 98765 43210',
                defaultCountryCode: 'IN',
                flagsButtonMargin: const EdgeInsets.only(left: 16, right: 8),
                flagsButtonPadding: const EdgeInsets.all(4),
                enabled: _enableFields,
                focusNode: _customSpacingFocus,
                textInputAction: TextInputAction.done,
                onChanged: (v) => setState(() => _customSpacingValue = v),
              ),
            ),

            const SizedBox(height: 28),

            // ── H. Action buttons ────────────────────────────────────────
            _sectionHeader('H. Actions'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                FilledButton.icon(
                  onPressed: _validateAll,
                  icon: const Icon(Icons.check_circle_outline, size: 18),
                  label: const Text('Validate All'),
                ),
                FilledButton.tonal(
                  onPressed: _getValues,
                  child: const Text('Get Values'),
                ),
                OutlinedButton.icon(
                  onPressed: _resetAll,
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('Reset All'),
                ),
              ],
            ),

            const SizedBox(height: 28),

            // ── I. Values panel ───────────────────────────────────────────
            _sectionHeader('I. Live Values (E.164 format)'),
            const SizedBox(height: 8),
            _valuesPanel(context),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // ── Widget builders ────────────────────────────────────────────────────

  Widget _sectionHeader(String text) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.bold,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }

  Widget _controlCard() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          SwitchListTile(
            dense: true,
            title: const Text('Enable all fields'),
            subtitle: const Text('Toggle enabled / disabled state'),
            value: _enableFields,
            onChanged: (v) => setState(() => _enableFields = v),
          ),
          const Divider(height: 1),
          SwitchListTile(
            dense: true,
            title: const Text('Custom validator on Basic field'),
            subtitle: const Text('Rejects numbers starting with 0'),
            value: _useCustomValidator,
            onChanged: (v) => setState(() => _useCustomValidator = v),
          ),
        ],
      ),
    );
  }

  Widget _note(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(
          context,
        ).colorScheme.secondaryContainer.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline,
            size: 16,
            color: Theme.of(context).colorScheme.secondary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSecondaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _valuesPanel(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _valueRow('Basic (B)', _basicValue),
          const SizedBox(height: 10),
          _valueRow('Forced IN (C)', _forcedValue),
          const SizedBox(height: 10),
          _valueRow('Custom Msg (D)', _customMsgValue),
          const SizedBox(height: 10),
          _valueRow('No Dropdown (E)', _noDropdownValue),
          const SizedBox(height: 10),
          _valueRow('Country Change (F)', _countryChangeValue),
          const SizedBox(height: 10),
          _valueRow('Custom Spacing (G)', _customSpacingValue),
        ],
      ),
    );
  }

  Widget _valueRow(String label, String value) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 130,
          child: Text(
            '$label:',
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
            ),
          ),
        ),
        Expanded(
          child: SelectableText(
            value.isEmpty ? '—' : value,
            style: theme.textTheme.bodySmall?.copyWith(
              color: value.isEmpty
                  ? theme.colorScheme.onSurface.withValues(alpha: 0.35)
                  : theme.colorScheme.onSurface,
              fontStyle: value.isEmpty ? FontStyle.italic : FontStyle.normal,
            ),
          ),
        ),
      ],
    );
  }

  // ── Action handlers ────────────────────────────────────────────────────

  void _validateAll() {
    final errors = [
      _basicKey.currentState?.validate(),
      _forcedKey.currentState?.validate(),
      _customMsgKey.currentState?.validate(),
      _noDropdownKey.currentState?.validate(),
      _countryChangeKey.currentState?.validate(),
      _customSpacingKey.currentState?.validate(),
    ];

    final allValid = errors.every((e) => e == null);

    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            allValid ? '✅ All fields valid!' : '❌ Fix errors and try again',
          ),
          backgroundColor: allValid
              ? Colors.green.shade700
              : Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _getValues() {
    final basic = _basicKey.currentState?.value ?? '';
    final forced = _forcedKey.currentState?.value ?? '';
    final customMsg = _customMsgKey.currentState?.value ?? '';
    final noDropdown = _noDropdownKey.currentState?.value ?? '';
    final countryChange = _countryChangeKey.currentState?.value ?? '';
    final customSpacing = _customSpacingKey.currentState?.value ?? '';

    debugPrint('══════════════════════════════════════════════');
    debugPrint('  PHONE FIELD VALUES (E.164)');
    debugPrint('  Basic         : "$basic"');
    debugPrint('  Forced IN     : "$forced"');
    debugPrint('  Custom Msg    : "$customMsg"');
    debugPrint('  No Dropdown   : "$noDropdown"');
    debugPrint('  Country Change: "$countryChange"');
    debugPrint('  Custom Spacing: "$customSpacing"');
    debugPrint('══════════════════════════════════════════════');

    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        const SnackBar(
          content: Text('Values printed to debug console'),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
  }

  void _resetAll() {
    _basicKey.currentState?.reset();
    _forcedKey.currentState?.reset();
    _customMsgKey.currentState?.reset();
    _noDropdownKey.currentState?.reset();
    _countryChangeKey.currentState?.reset();
    _customSpacingKey.currentState?.reset();

    setState(() {
      _basicValue = '';
      _forcedValue = '';
      _customMsgValue = '';
      _noDropdownValue = '';
      _countryChangeValue = '';
      _customSpacingValue = '';
      _currentIsoCode = '(none yet)';
      _currentDialCode = '(none yet)';
    });

    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        const SnackBar(
          content: Text('All fields reset'),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 1),
        ),
      );
  }
}
