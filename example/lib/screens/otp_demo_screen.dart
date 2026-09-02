// example/lib/screens/otp_demo_screen.dart
//
// Comprehensive showcase for SmartOtpConfig / SmartOtpFieldImpl.
//
// Sections:
//   A. Live controls  — toggle enabled
//   B. Basic 6-digit  — standard OTP, required
//   C. 4-digit PIN    — obscured, masked like a password
//   D. Auto-submit    — onCompleted + autoSubmit demo
//   E. No SMS autofill
//   F. Actions        — validate all, get values, reset
//   G. Values panel

import 'package:flutter/material.dart';
import 'package:smart_multi_form_fields/smart_multi_form_fields.dart';

/// Demonstrates every SmartOtpConfig feature interactively.
class OtpDemoScreen extends StatefulWidget {
  const OtpDemoScreen({super.key});

  @override
  State<OtpDemoScreen> createState() => _OtpDemoScreenState();
}

class _OtpDemoScreenState extends State<OtpDemoScreen> {
  final _basicKey = GlobalKey<SmartBaseShellState>();
  final _pinKey = GlobalKey<SmartBaseShellState>();
  final _autoSubmitKey = GlobalKey<SmartBaseShellState>();
  final _noAutofillKey = GlobalKey<SmartBaseShellState>();
  final _customKey = GlobalKey<SmartBaseShellState>();

  final _autoSubmitController = TextEditingController();

  final _obscuredFocus = FocusNode();

  bool _enableFields = true;

  String _basicValue = '';
  String _pinValue = '';
  String _autoSubmitValue = '';
  String _noAutofillValue = '';
  String _customValue = '';

  String _lastCompleted = '(none yet)';
  String _lastAutoSubmitted = '(none yet)';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('OTP Field Demo'),
        centerTitle: true,
        elevation: 0,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          children: [
            _sectionHeader('A. Live Controls'),
            const SizedBox(height: 8),
            _controlCard(),

            const SizedBox(height: 28),

            _sectionHeader('B. Basic — 6 digits, required, SMS autofill on'),
            const SizedBox(height: 8),
            _note(
              'On a real device, receiving an SMS with a 6-digit code should '
              'trigger the platform autofill suggestion above the keyboard.',
            ),
            const SizedBox(height: 8),
            SmartFormField(
              key: _basicKey,
              config: SmartOtpConfig(
                label: 'Verification Code',
                helperText: 'Sent to your phone via SMS',
                isRequired: true,
                enabled: _enableFields,
                nextFocusNode: _obscuredFocus,
                onChanged: (v) => setState(() => _basicValue = v),
                onCompleted: (v) => setState(() => _lastCompleted = v),
                autoSubmit: true,
              ),
            ),

            const SizedBox(height: 28),

            _sectionHeader('C. 4-digit PIN — obscured with \'*\''),
            const SizedBox(height: 8),
            SmartFormField(
              key: _pinKey,
              config: SmartOtpConfig(
                label: 'Enter PIN',
                length: 4,
                obscureText: true,
                obscuringCharacter: '*',
                isRequired: true,
                enabled: _enableFields,
                focusNode: _obscuredFocus,
                enableSmsAutofill: false, // PINs aren't SMS codes
                onChanged: (v) => setState(() => _pinValue = v),
              ),
            ),

            const SizedBox(height: 28),

            _sectionHeader('D. Auto-submit on completion'),
            const SizedBox(height: 8),
            _note(
              'Fill all 6 boxes — this should automatically dismiss the '
              'keyboard and fire onSubmitted, no separate button needed.',
            ),
            const SizedBox(height: 8),
            SmartFormField(
              key: _autoSubmitKey,
              config: SmartOtpConfig(
                controller: _autoSubmitController,
                label: 'Verification Code',
                autoSubmit: true,
                enabled: _enableFields,
                onChanged: (v) => setState(() => _autoSubmitValue = v),
                onSubmitted: (v) => setState(() => _lastAutoSubmitted = v),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Last auto-submitted: $_lastAutoSubmitted',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 28),

            _sectionHeader('E. SMS autofill disabled'),
            const SizedBox(height: 8),
            SmartFormField(
              key: _noAutofillKey,
              config: SmartOtpConfig(
                label: 'Manual Entry Only',
                enableSmsAutofill: false,
                enabled: _enableFields,
                onChanged: (v) => setState(() => _noAutofillValue = v),
              ),
            ),

            const SizedBox(height: 28),

            _sectionHeader('F. Custom Colors & Validation'),
            const SizedBox(height: 8),
            SmartFormField(
              key: _customKey,
              config: SmartOtpConfig(
                label: 'Themed Entry',
                helperText: 'Custom purple borders and orange error',
                enabledBorderColor: Colors.deepPurple,
                focusedBorderColor: Colors.deepPurpleAccent,
                isRequired: true,
                errorBorderColor: Colors.orange,
                enabled: _enableFields,
                validators: [
                  (val) => val == null || val.isEmpty
                      ? 'Themed Entry is required'
                      : null,
                  // (val) => val!.length != 6 ? 'Oops! Fill all 6 custom boxes.' : null,
                ],
                onChanged: (v) => setState(() => _customValue = v),
              ),
            ),

            const SizedBox(height: 28),

            _sectionHeader('G. Actions'),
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
                FilledButton.tonalIcon(
                  onPressed: () {
                    // Simulating an app-level background SMS interceptor (e.g., sms_autofill package)
                    _autoSubmitController.text = '789123';
                  },
                  icon: const Icon(Icons.sms_rounded, size: 18),
                  label: const Text('Simulate SMS'),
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

            _sectionHeader('G. Live Values'),
            const SizedBox(height: 8),
            _valuesPanel(context),
            const SizedBox(height: 8),
            Text(
              'Last onCompleted fired with: $_lastCompleted',
              style: Theme.of(context).textTheme.labelSmall,
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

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
      child: SwitchListTile(
        dense: true,
        title: const Text('Enable all fields'),
        value: _enableFields,
        onChanged: (v) => setState(() => _enableFields = v),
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
          _valueRow('PIN (C)', _pinValue),
          const SizedBox(height: 10),
          _valueRow('Auto-submit (D)', _autoSubmitValue),
          const SizedBox(height: 10),
          _valueRow('No Autofill (E)', _noAutofillValue),
        ],
      ),
    );
  }

  Widget _valueRow(String label, String value) {
    final theme = Theme.of(context);
    return Row(
      children: [
        SizedBox(
          width: 130,
          child: Text('$label:', style: theme.textTheme.labelSmall),
        ),
        Expanded(
          child: SelectableText(
            value.isEmpty ? '—' : value,
            style: theme.textTheme.bodySmall,
          ),
        ),
      ],
    );
  }

  void _validateAll() {
    final errors = [
      _basicKey.currentState?.validate(),
      _pinKey.currentState?.validate(),
      _autoSubmitKey.currentState?.validate(),
      _noAutofillKey.currentState?.validate(),
      _customKey.currentState?.validate(),
    ];
    final allValid = errors.every((e) => e == null);
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(allValid ? '✅ All valid!' : '❌ Fix errors'),
          backgroundColor: allValid
              ? Colors.green.shade700
              : Colors.red.shade700,
        ),
      );
  }

  void _getValues() {
    debugPrint('Basic: ${_basicKey.currentState?.value}');
    debugPrint('PIN: ${_pinKey.currentState?.value}');
    debugPrint('Auto-submit: ${_autoSubmitKey.currentState?.value}');
    debugPrint('No Autofill: ${_noAutofillKey.currentState?.value}');
    debugPrint('Custom: ${_customKey.currentState?.value}');
  }

  void _resetAll() {
    _basicKey.currentState?.reset();
    _pinKey.currentState?.reset();
    _autoSubmitKey.currentState?.reset();
    _noAutofillKey.currentState?.reset();
    _customKey.currentState?.reset();
    setState(() {
      _basicValue = '';
      _pinValue = '';
      _autoSubmitValue = '';
      _noAutofillValue = '';
      _customValue = '';
      _lastCompleted = '(none yet)';
      _lastAutoSubmitted = '(none yet)';
    });
  }
}
