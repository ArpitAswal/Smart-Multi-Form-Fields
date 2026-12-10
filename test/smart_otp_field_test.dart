import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_multi_form_fields/smart_multi_form_fields.dart';

// The example is a root app entry point, outside the package's lib directory.
// ignore: avoid_relative_lib_imports
import '../example/lib/screens/otp_demo_screen.dart';

Widget _host(
  SmartOtpConfig config, {
  Key? fieldKey,
  double width = 360,
  TextScaler scaler = TextScaler.noScaling,
  Widget? nextField,
}) => MaterialApp(
  home: Scaffold(
    body: MediaQuery(
      data: MediaQueryData(textScaler: scaler, disableAnimations: true),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: width,
            child: SmartFormField(key: fieldKey, config: config),
          ),
          ?nextField,
        ],
      ),
    ),
  ),
);

void main() {
  final editor = find.byType(EditableText);

  test('PIN preset defaults to four masked digits and no SMS hint', () {
    final pin = SmartOtpConfig.pin();
    expect(pin.type, SmartFieldType.otp);
    expect(pin.length, 4);
    expect(pin.obscureText, isTrue);
    expect(pin.enableSmsAutofill, isFalse);
    expect(SmartOtpConfig.pin(length: 8).length, 8);
    expect(() => SmartOtpConfig(length: 0), throwsRangeError);
    expect(
      () => SmartOtpConfig.pin(obscuringCharacter: ''),
      throwsArgumentError,
    );
  });

  testWidgets('keyboard submit validates before moving focus', (tester) async {
    final nextFocus = FocusNode();
    addTearDown(nextFocus.dispose);
    final field = GlobalKey<SmartBaseShellState>();
    final events = <String>[];
    await tester.pumpWidget(
      _host(
        SmartOtpConfig(
          isRequired: true,
          nextFocusNode: nextFocus,
          onChanged: (code) => events.add('changed:$code'),
          onCompleted: (code) => events.add('completed:$code'),
          onSubmitted: (code) => events.add('submitted:$code'),
        ),
        fieldKey: field,
        nextField: TextField(focusNode: nextFocus),
      ),
    );
    final otp = editor.first;
    await tester.enterText(otp, '012');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();
    expect(find.text('Enter exactly 6 digits'), findsOneWidget);
    expect(tester.widget<EditableText>(otp).focusNode.hasFocus, isTrue);
    expect(nextFocus.hasFocus, isFalse);

    await tester.enterText(otp, '012345');
    await tester.pump();
    expect(find.text('Enter exactly 6 digits'), findsNothing);
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();
    expect(events, [
      'changed:012',
      'changed:012345',
      'completed:012345',
      'submitted:012345',
    ]);
    expect(field.currentState!.value, '012345');
    expect(nextFocus.hasFocus, isTrue);
  });

  testWidgets('auto-submit validates, deduplicates, and supports replacement', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    final field = GlobalKey<SmartBaseShellState>();
    final changes = <String>[];
    final complete = <String>[];
    final submitted = <String>[];
    final validated = <String?>[];
    await tester.pumpWidget(
      _host(
        SmartOtpConfig(
          controller: controller,
          autoSubmit: true,
          isRequired: true,
          onChanged: changes.add,
          onCompleted: complete.add,
          onSubmitted: submitted.add,
          validators: [
            (code) {
              validated.add(code);
              return code == '000000' ? 'Code blocked' : null;
            },
          ],
        ),
        fieldKey: field,
      ),
    );
    expect(tester.widget<EditableText>(editor).autofillHints, [
      AutofillHints.oneTimeCode,
    ]);

    controller.text = '123abc';
    expect(field.currentState!.validate(), 'Use digits 0–9');
    await tester.pump();
    expect(find.text('Use digits 0–9'), findsOneWidget);
    expect(complete, isEmpty);
    expect(validated, isEmpty);

    controller.text = '000000';
    await tester.pump();
    expect(find.text('Code blocked'), findsOneWidget);
    expect(submitted, isEmpty);

    controller.text = '012345';
    await tester.pump();
    expect(find.text('Code blocked'), findsNothing);
    controller.selection = const TextSelection.collapsed(offset: 2);
    await tester.tap(editor);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(submitted, ['012345']);

    controller.text = '543210';
    await tester.pump();
    field.currentState!.setError('Code rejected');
    field.currentState!.reset();
    await tester.pump();
    expect(find.text('Code rejected'), findsNothing);

    controller.text = '543210';
    await tester.pump();
    expect(changes, ['123abc', '000000', '012345', '543210', '', '543210']);
    expect(complete, ['000000', '012345', '543210', '543210']);
    expect(submitted, ['012345', '543210', '543210']);
  });

  testWidgets('whole-code paste, deletion, and platform autofill share input', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    final submitted = <String>[];
    String clipboard = '0123456';
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.getData') return {'text': clipboard};
      if (call.method == 'Clipboard.hasStrings') return {'value': true};
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );

    await tester.pumpWidget(
      _host(
        SmartOtpConfig(
          controller: controller,
          autoSubmit: true,
          onSubmitted: submitted.add,
        ),
      ),
    );
    await tester.tap(editor);
    final editable = tester.state<EditableTextState>(editor);
    await editable.pasteText(SelectionChangedCause.toolbar);
    await tester.pump();
    expect(controller.text, isEmpty);
    expect(submitted, isEmpty);

    clipboard = '01A345';
    await editable.pasteText(SelectionChangedCause.toolbar);
    await tester.pump();
    expect(controller.text, isEmpty);

    clipboard = '012345';
    await editable.pasteText(SelectionChangedCause.toolbar);
    await tester.pump();
    expect(submitted, ['012345']);

    await tester.enterText(editor, '01234');
    await tester.pump();
    expect(controller.text, '01234');
    editable.autofill(const TextEditingValue(text: '001234'));
    await tester.pump();
    expect(submitted, ['012345', '001234']);
  });

  testWidgets('invalid controller values stay in editable boxes', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    final key = GlobalKey<SmartBaseShellState>();
    final submitted = <String>[];
    await tester.pumpWidget(
      _host(
        SmartOtpConfig(
          controller: controller,
          autoSubmit: true,
          onSubmitted: submitted.add,
        ),
        fieldKey: key,
      ),
    );
    controller.text = '1234567';
    expect(key.currentState!.validate(), 'Enter exactly 6 digits');
    await tester.pump();
    expect(find.text('7'), findsOneWidget);
    expect(tester.widget<EditableText>(editor).style.color, Colors.transparent);
    expect(submitted, isEmpty);
    await tester.enterText(editor, '123456');
    await tester.pump();
    expect(submitted, ['123456']);

    controller.text = '12a456';
    expect(key.currentState!.validate(), 'Use digits 0–9');
    await tester.pump();
    expect(find.text('a'), findsOneWidget);
    expect(submitted, ['123456']);
  });

  testWidgets('masked editor and visible fallback retain value and focus', (
    tester,
  ) async {
    final controller = TextEditingController(text: '0123');
    final focus = FocusNode();
    addTearDown(controller.dispose);
    addTearDown(focus.dispose);
    final config = SmartOtpConfig.pin(
      controller: controller,
      focusNode: focus,
      obscuringCharacter: '*',
    );
    await tester.pumpWidget(_host(config));
    expect(find.text('*'), findsNWidgets(4));
    await tester.tap(editor);
    await tester.pump();

    await tester.pumpWidget(
      _host(config, width: 150, scaler: const TextScaler.linear(2)),
    );
    expect(tester.takeException(), isNull);
    final fallback = tester.widget<EditableText>(editor);
    expect(fallback.obscureText, isTrue);
    expect(fallback.autofillHints, isNull);
    expect(fallback.focusNode.hasFocus, isTrue);
    expect(fallback.controller.text, '0123');
    expect(find.text('*'), findsNothing);
  });

  testWidgets('rebuilds and disabled edits never submit a prefilled code', (
    tester,
  ) async {
    final first = TextEditingController(text: '012345');
    final second = TextEditingController(text: '654321');
    addTearDown(first.dispose);
    addTearDown(second.dispose);
    final submitted = <String>[];
    final config = SmartOtpConfig(
      controller: first,
      autoSubmit: true,
      onSubmitted: submitted.add,
    );
    await tester.pumpWidget(_host(config));
    expect(submitted, isEmpty);
    await tester.pumpWidget(
      _host(config.copyWith(controller: second, enabled: false)),
    );
    first.text = '123456';
    second.text = '234567';
    await tester.pump();
    expect(submitted, isEmpty);

    await tester.pumpWidget(_host(config.copyWith(controller: second)));
    expect(submitted, isEmpty);
    second.text = '345678';
    await tester.pump();
    expect(submitted, ['345678']);
  });

  testWidgets('demo shows rejection, retry, and controller auto-submit', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: OtpDemoScreen()));

    await tester.enterText(editor.first, '654321');
    await tester.tap(find.text('Verify'));
    await tester.pump();
    expect(find.text('Code rejected. Try 012345.'), findsOneWidget);

    await tester.tap(find.text('Reset for retry'));
    await tester.pump();
    expect(find.text('Code rejected. Try 012345.'), findsNothing);
    await tester.enterText(editor.first, '012345');
    await tester.tap(find.text('Verify'));
    await tester.pump();
    expect(find.text('Code verified'), findsOneWidget);

    final fillSample = find.text('Simulate SMS autofill');
    await tester.scrollUntilVisible(
      fillSample,
      150,
      scrollable: find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.ensureVisible(fillSample);
    await tester.pumpAndSettle();
    await tester.tap(fillSample);
    await tester.pump();
    await tester.pump();
    expect(find.text('Code verified'), findsWidgets);
  });
}
