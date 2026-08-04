import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_multi_form_fields/smart_multi_form_fields.dart';

void main() {
  group('SmartTextConfig & SmartFormField', () {
    testWidgets('SmartFormField renders text field with label', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SmartFormField(
              config: SmartTextConfig(label: 'Test Label', hint: 'Test Hint'),
            ),
          ),
        ),
      );

      expect(
        find.byWidgetPredicate(
          (w) => w is RichText && w.text.toPlainText().contains('Test Label'),
        ),
        findsOneWidget,
      );
      expect(find.text('Test Hint'), findsOneWidget);
    });

    test('SmartTextConfig returns correct SmartFieldType', () {
      final config = SmartTextConfig(label: 'Name');
      expect(config.type, SmartFieldType.text);
    });
  });

  group('SmartPasswordConfig & PasswordStrengthScorer', () {
    test('PasswordStrengthScorer stays weak when length is below minLength', () {
      // 3 characters with varied types (digit, special, letter) but length < minLength (4)
      final strength = PasswordStrengthScorer.score('a1!', minLength: 4);
      expect(strength, PasswordStrength.weak);

      // Reaching minLength (4) allows higher strength calculation
      final strengthValid = PasswordStrengthScorer.score('a1!A', minLength: 4);
      expect(strengthValid, isNot(PasswordStrength.weak));
    });

    testWidgets('renders custom strength meter UI and custom scorer logic', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SmartFormField(
              config: SmartPasswordConfig(
                label: 'Password',
                customStrengthScorer: (pw, minLen) => PasswordStrength.veryStrong,
                strengthMeterBuilder: (context, strength) => Text(
                  'Custom Strength: ${strength.label}',
                  key: const Key('custom_strength_widget'),
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.byKey(const Key('custom_strength_widget')), findsOneWidget);
      expect(find.text('Custom Strength: Very Strong'), findsOneWidget);
    });
  });
}
