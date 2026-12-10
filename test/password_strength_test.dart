import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_multi_form_fields/smart_multi_form_fields.dart';

void main() {
  test('scores each category after the minimum length', () {
    expect(PasswordStrengthScorer.score(''), PasswordStrength.weak);
    expect(PasswordStrengthScorer.score('Ab1!'), PasswordStrength.weak);
    expect(PasswordStrengthScorer.score('abcdefgh'), PasswordStrength.weak);
    expect(PasswordStrengthScorer.score('abcdefgh1'), PasswordStrength.fair);
    expect(PasswordStrengthScorer.score('Abcdefgh1'), PasswordStrength.strong);
    expect(
      PasswordStrengthScorer.score('Abcdefgh1!'),
      PasswordStrength.veryStrong,
    );
    expect(
      PasswordStrengthScorer.score('Ab1!', minLength: 4),
      PasswordStrength.veryStrong,
    );
    expect(PasswordStrength.values.map((level) => level.filledSegments), [
      1,
      2,
      3,
      4,
    ]);
  });

  testWidgets('meter displays all levels as the password changes', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SmartFormField(config: SmartPasswordConfig(label: 'Password')),
        ),
      ),
    );
    final field = find.byType(TextField);
    for (final example in {
      'abcdefgh': 'Weak',
      'abcdefgh1': 'Fair',
      'Abcdefgh1': 'Strong',
      'Abcdefgh1!': 'Very Strong',
    }.entries) {
      await tester.enterText(field, example.key);
      await tester.pumpAndSettle();
      expect(find.text(example.value), findsOneWidget);
    }
  });
}
