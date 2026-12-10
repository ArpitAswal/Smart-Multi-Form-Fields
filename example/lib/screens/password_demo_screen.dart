// example/lib/screens/password_demo_screen.dart
//
// PasswordDemoScreen — comprehensive showcase for SmartPasswordConfig.
//
// Sections:
//   A. Basic password             — required, default strength meter
//   B. Strict password            — all complexity rules enabled
//   C. Confirm password           — match validation against original
//   D. Custom UI, logic & icons   — customStrengthScorer, strengthMeterBuilder, toggleIconBuilder, obscuringCharacter
//   E. Custom validators          — developer-supplied custom validator list
//   F. No strength meter          — login-style minimal field
//   G. Actions                    — validate all, get values, reset all
//   H. Retrieved Values           — display card with Mask/Unmask toggle switch

import 'package:flutter/material.dart';
import 'package:smart_multi_form_fields/smart_multi_form_fields.dart';

/// Demonstrates every SmartPasswordConfig feature interactively.
class PasswordDemoScreen extends StatefulWidget {
  const PasswordDemoScreen({super.key});

  @override
  State<PasswordDemoScreen> createState() => _PasswordDemoScreenState();
}

class _PasswordDemoScreenState extends State<PasswordDemoScreen> {
  // ── GlobalKeys ────────────────────────────────────────────────────────────
  final _basicKey = GlobalKey<SmartBaseShellState>();
  final _strictKey = GlobalKey<SmartBaseShellState>();
  final _confirmKey = GlobalKey<SmartBaseShellState>();
  final _customKey = GlobalKey<SmartBaseShellState>();
  final _customValKey = GlobalKey<SmartBaseShellState>();
  final _loginKey = GlobalKey<SmartBaseShellState>();

  // ── Focus nodes ───────────────────────────────────────────────────────────
  final _strictFocus = FocusNode();
  final _confirmFocus = FocusNode();
  final _customFocus = FocusNode();
  final _customValFocus = FocusNode();
  final _loginFocus = FocusNode();

  // ── The confirm field needs access to the strict field's controller ───────
  final _strictController = TextEditingController();

  // ── Value retrieval state ────────────────────────────────────────────────
  Map<String, String>? _retrievedValues;
  bool _maskValues = true;

  @override
  void dispose() {
    _strictFocus.dispose();
    _confirmFocus.dispose();
    _customFocus.dispose();
    _customValFocus.dispose();
    _loginFocus.dispose();
    _strictController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Password Field Demo'),
        centerTitle: true,
        elevation: 0,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          children: [
            // ── A. Basic password ───────────────────────────────────────────
            _sectionHeader('A. Basic — required, default strength meter'),
            const SizedBox(height: 8),
            const Text(
              'Try abcdefgh, abcdefgh1, Abcdefgh1, then Abcdefgh1! '
              'to see all four levels.',
            ),
            const SizedBox(height: 8),
            SmartFormField(
              key: _basicKey,
              config: SmartPasswordConfig(
                label: 'Password',
                hint: 'Enter a strong password',
                helperText: 'Minimum 8 characters',
                isRequired: true,
                showStrengthMeter: true,
                showToggleIcon: true,
                textInputAction: TextInputAction.next,
                nextFocusNode: _strictFocus,
              ),
            ),

            const SizedBox(height: 28),

            // ── B. Strict password ──────────────────────────────────────────
            _sectionHeader(
              'B. Strict — uppercase + lowercase + digit + special char',
            ),
            const SizedBox(height: 8),
            SmartFormField(
              key: _strictKey,
              config: SmartPasswordConfig(
                label: 'Strong Password',
                hint: 'e.g. Hello\$123',
                isRequired: true,
                minPasswordLength: 8,
                showStrengthMeter: true,
                requireUppercase: true,
                requireLowercase: true,
                requireDigit: true,
                requireSpecialChar: true,
                focusNode: _strictFocus,
                nextFocusNode: _confirmFocus,
                onChanged: (v) => _strictController.text = v,
              ),
            ),

            const SizedBox(height: 28),

            // ── C. Confirm password ─────────────────────────────────────────
            _sectionHeader('C. Confirm — match validation against B'),
            const SizedBox(height: 8),
            _confirmNote(context),
            const SizedBox(height: 8),
            SmartFormField(
              key: _confirmKey,
              config: SmartPasswordConfig(
                label: 'Confirm Password',
                hint: 'Re-enter the password above',
                isRequired: true,
                showStrengthMeter: false,
                confirmPasswordController: _strictController,
                confirmMismatchMessage: 'Passwords do not match',
                focusNode: _confirmFocus,
                nextFocusNode: _customFocus,
              ),
            ),

            const SizedBox(height: 28),

            // ── D. Custom UI, logic, icons & obscuring character ────────────
            _sectionHeader(
              'D. Custom toggle icon, strength UI, custom logic & obscuringCharacter',
            ),
            const SizedBox(height: 8),
            SmartFormField(
              key: _customKey,
              config: SmartPasswordConfig(
                label: 'Custom Security Policy',
                hint: 'e.g. Secret123! (strong) or 123456 (weak)',
                obscuringCharacter: '*', // Custom asterisk mask symbol
                minPasswordLength: 6,
                focusNode: _customFocus,
                nextFocusNode: _customValFocus,
                // Custom toggle icon
                toggleIconBuilder: (isObscured) => Icon(
                  isObscured ? Icons.lock_outline : Icons.lock_open_outlined,
                  color: Theme.of(context).colorScheme.primary,
                  size: 20,
                ),
                // Custom scoring algorithm (overrides default scorer)
                customStrengthScorer: (password, minLength) {
                  if (password.length < minLength) return PasswordStrength.weak;
                  if (password.contains('123456') ||
                      password.contains('qwerty')) {
                    return PasswordStrength
                        .weak; // Penalty for common easy patterns
                  }
                  if (password.length >= 8 &&
                      password.contains(RegExp(r'[A-Z]')) &&
                      password.contains(RegExp(r'[!@#$%^&*()]'))) {
                    return PasswordStrength.veryStrong;
                  }
                  return PasswordStrengthScorer.score(
                    password,
                    minLength: minLength,
                  );
                },
                // Custom UI builder replacing default 4-segment meter
                strengthMeterBuilder: (context, strength) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: strength.color.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: strength.color),
                          ),
                          child: Text(
                            'POLICY: ${strength.label.toUpperCase()}',
                            style: TextStyle(
                              color: strength.color,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: strength.filledSegments / 4,
                              color: strength.color,
                              backgroundColor: Theme.of(context)
                                  .colorScheme
                                  .surfaceContainerHighest
                                  .withValues(alpha: 0.5),
                              minHeight: 6,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 28),

            // ── E. Custom Validators ────────────────────────────────────────
            _sectionHeader(
              'E. Custom Validators — developer-supplied validator list',
            ),
            const SizedBox(height: 8),
            SmartFormField(
              key: _customValKey,
              config: SmartPasswordConfig(
                label: 'Custom Restricted Password',
                hint: 'Must not contain "admin" or "123456"',
                helperText:
                    'Enforces custom business rules via validators list',
                isRequired: true,
                focusNode: _customValFocus,
                nextFocusNode: _loginFocus,
                validators: [
                  (val) {
                    if (val == null || val.isEmpty) return null;
                    if (val.toLowerCase().contains('admin')) {
                      return 'Password cannot contain the word "admin"';
                    }
                    if (val.contains('123456')) {
                      return 'Password is too weak ("123456" forbidden)';
                    }
                    return null;
                  },
                ],
              ),
            ),

            const SizedBox(height: 28),

            // ── F. Login-style ──────────────────────────────────────────────
            _sectionHeader('F. Login-style — no strength meter, toggle hidden'),
            const SizedBox(height: 8),
            SmartFormField(
              key: _loginKey,
              config: SmartPasswordConfig(
                label: 'Current Password',
                hint: 'Enter your password',
                isRequired: true,
                showStrengthMeter: false,
                showToggleIcon: false,
                focusNode: _loginFocus,
                textInputAction: TextInputAction.done,
              ),
            ),

            const SizedBox(height: 28),

            // ── G. Actions ──────────────────────────────────────────────────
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

            // ── H. Retrieved Values Display Card ────────────────────────────
            if (_retrievedValues != null) ...[
              const SizedBox(height: 28),
              _sectionHeader('H. Retrieved Field Values'),
              const SizedBox(height: 8),
              Card(
                elevation: 0,
                color: Theme.of(
                  context,
                ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: Theme.of(context).colorScheme.outlineVariant,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Field State Values',
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          Row(
                            children: [
                              Text(
                                _maskValues ? 'Masked' : 'Unmasked',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurfaceVariant,
                                    ),
                              ),
                              const SizedBox(width: 4),
                              Switch(
                                value: _maskValues,
                                onChanged: (val) {
                                  setState(() {
                                    _maskValues = val;
                                  });
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                      const Divider(),
                      const SizedBox(height: 4),
                      ..._retrievedValues!.entries.map((entry) {
                        final rawVal = entry.value;
                        final displayVal = rawVal.isEmpty
                            ? '(empty)'
                            : (_maskValues ? '*' * rawVal.length : rawVal);

                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: 100,
                                child: Text(
                                  '${entry.key}:',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  displayVal,
                                  style: TextStyle(
                                    fontFamily: 'monospace',
                                    color: rawVal.isEmpty
                                        ? Theme.of(context)
                                              .colorScheme
                                              .onSurface
                                              .withValues(alpha: 0.4)
                                        : Theme.of(context).colorScheme.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // ── Widget builders ───────────────────────────────────────────────────────

  Widget _sectionHeader(String text) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.bold,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }

  Widget _confirmNote(BuildContext context) {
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
              'Type in field B first, then type here to test match validation.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSecondaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Action handlers ───────────────────────────────────────────────────────

  void _validateAll() {
    final errors = [
      _basicKey.currentState?.validate(),
      _strictKey.currentState?.validate(),
      _confirmKey.currentState?.validate(),
      _customKey.currentState?.validate(),
      _customValKey.currentState?.validate(),
      _loginKey.currentState?.validate(),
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
    setState(() {
      _retrievedValues = {
        'Basic': _basicKey.currentState?.value ?? '',
        'Strict': _strictKey.currentState?.value ?? '',
        'Confirm': _confirmKey.currentState?.value ?? '',
        'Custom': _customKey.currentState?.value ?? '',
        'Validators': _customValKey.currentState?.value ?? '',
        'Login': _loginKey.currentState?.value ?? '',
      };
    });

    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        const SnackBar(
          content: Text('Retrieved values displayed in section H below'),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
  }

  void _resetAll() {
    _basicKey.currentState?.reset();
    _strictKey.currentState?.reset();
    _confirmKey.currentState?.reset();
    _customKey.currentState?.reset();
    _customValKey.currentState?.reset();
    _loginKey.currentState?.reset();
    _strictController.clear();

    setState(() {
      _retrievedValues = null;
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
