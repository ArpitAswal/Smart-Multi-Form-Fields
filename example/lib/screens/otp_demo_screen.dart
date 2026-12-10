import 'package:flutter/material.dart';
import 'package:smart_multi_form_fields/smart_multi_form_fields.dart';

/// Examples of numeric OTP and PIN entry through the public package API.
class OtpDemoScreen extends StatefulWidget {
  const OtpDemoScreen({super.key});

  @override
  State<OtpDemoScreen> createState() => _OtpDemoScreenState();
}

class _OtpDemoScreenState extends State<OtpDemoScreen> {
  static const _acceptedCode = '012345';

  final _manualKey = GlobalKey<SmartBaseShellState>();
  final _autoKey = GlobalKey<SmartBaseShellState>();
  final _autoController = TextEditingController();
  final _pinFocus = FocusNode();

  String _manualStatus = 'Waiting for a code';
  String _autoStatus = 'Waiting for a code';
  bool _enableCustomField = true;
  String _pinStatus = 'Waiting for a PIN';

  @override
  void dispose() {
    _autoController.dispose();
    _pinFocus.dispose();
    super.dispose();
  }

  void _verify(String code) {
    // Represent the app's verifier. Report a rejection through the shared
    // shell so the field shows it alongside its own validation errors.
    if (code != _acceptedCode) {
      _manualKey.currentState?.setError('Code rejected. Try 012345.');
      setState(() => _manualStatus = 'Code rejected');
      return;
    }
    setState(() => _manualStatus = 'Code verified');
  }

  void _verifyFromButton() {
    final field = _manualKey.currentState;
    if (field == null || field.validate() != null) return;
    _verify(field.value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('OTP Field Demo')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _sectionTitle('Verify a code manually'),
            SmartFormField(
              key: _manualKey,
              config: SmartOtpConfig(
                label: 'Verification code',
                helperText: 'Type or paste 012345, then press Done or Verify.',
                isRequired: true,
                onChanged: (code) => setState(() {
                  _manualStatus = '${code.length} of 6 digits entered';
                }),
                onCompleted: (_) => setState(() {
                  _manualStatus = 'Entry complete. Ready to verify.';
                }),
                onSubmitted: _verify,
              ),
            ),
            const SizedBox(height: 8),
            Text(_manualStatus, key: const Key('manualOtpStatus')),
            Wrap(
              spacing: 8,
              children: [
                FilledButton(
                  onPressed: _verifyFromButton,
                  child: const Text('Verify'),
                ),
                TextButton(
                  onPressed: () => _manualKey.currentState?.reset(),
                  child: const Text('Reset for retry'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Try another six-digit code to see a rejection. Long-press to '
              'paste. On a device, the system may also suggest an SMS code.',
            ),
            const Divider(height: 36),
            // Keep the controller and its controls mounted as one list item.
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionTitle('Verify with SMS autofill'),
                SmartFormField(
                  key: _autoKey,
                  config: SmartOtpConfig(
                    label: 'Auto-submit code',
                    isRequired: true,
                    controller: _autoController,
                    autoSubmit: true,
                    onChanged: (_) => setState(() {
                      _autoStatus = 'Waiting for a code';
                    }),
                    onSubmitted: (code) {
                      // A real app sends this code to its verification API.
                      if (code != _acceptedCode) {
                        _autoKey.currentState?.setError(
                          'Code rejected. Try again.',
                        );
                        setState(() => _autoStatus = 'Verification failed');
                        return;
                      }
                      setState(() => _autoStatus = 'Code verified');
                    },
                  ),
                ),
                const SizedBox(height: 8),
                Text(_autoStatus, key: const Key('autoOtpStatus')),
                const SizedBox(height: 8),
                const Text(
                  'The system may suggest a code from an SMS. Use this button '
                  'to simulate an app receiving the sample code 012345.',
                ),
                OutlinedButton(
                  // An app-owned SMS listener can assign a received code here.
                  onPressed: () => _autoController.text = _acceptedCode,
                  child: const Text('Simulate SMS autofill'),
                ),
              ],
            ),
            const Divider(height: 36),
            _sectionTitle('Custom colors, validation, and focus'),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Enable custom field'),
              value: _enableCustomField,
              onChanged: (value) => setState(() => _enableCustomField = value),
            ),
            SmartFormField(
              config: SmartOtpConfig(
                label: 'Custom entry',
                helperText: '000000 fails validation. Next opens the PIN.',
                isRequired: true,
                enabled: _enableCustomField,
                enabledBorderColor: Colors.deepPurple,
                focusedBorderColor: Colors.teal,
                errorBorderColor: Colors.deepOrange,
                enableSmsAutofill: false,
                nextFocusNode: _pinFocus,
                validators: [
                  (code) => code == '000000' ? 'Choose a different code' : null,
                ],
              ),
            ),
            const SizedBox(height: 20),
            _sectionTitle('Masked PIN preset'),
            SmartFormField(
              config: SmartOtpConfig.pin(
                label: 'PIN',
                helperText: 'Enter four digits, then press Done.',
                isRequired: true,
                obscuringCharacter: '*',
                focusNode: _pinFocus,
                onChanged: (code) => setState(() {
                  _pinStatus = '${code.length} of 4 digits entered';
                }),
                onSubmitted: (_) => setState(() => _pinStatus = 'PIN received'),
              ),
            ),
            const SizedBox(height: 8),
            Text(_pinStatus),
            const Divider(height: 36),
            _sectionTitle('Long code in a narrow space'),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 240),
                child: SmartFormField(
                  config: SmartOtpConfig(
                    label: 'Eight-digit code',
                    helperText:
                        'Uses a single editor when the boxes cannot fit.',
                    length: 8,
                    enableSmsAutofill: false,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(title, style: Theme.of(context).textTheme.titleMedium),
  );
}
