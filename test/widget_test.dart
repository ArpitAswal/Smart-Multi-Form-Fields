import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_multi_form_fields/smart_multi_form_fields.dart';

void main() {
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
}
