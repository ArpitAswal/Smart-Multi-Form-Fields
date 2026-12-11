import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_multi_form_fields/smart_multi_form_fields.dart';

Widget _host(SmartDateConfig config, GlobalKey<SmartBaseShellState> key) =>
    MaterialApp(
      home: Scaffold(
        body: SmartFormField(key: key, config: config),
      ),
    );

MaterialLocalizations _localizations(WidgetTester tester, Finder dialog) =>
    MaterialLocalizations.of(tester.element(dialog));

void main() {
  for (final (locale, hint, expected) in [
    (const Locale('en', 'US'), 'MM/DD/YYYY', '2026-05-12'),
    (const Locale('en', 'GB'), 'DD/MM/YYYY', '2026-12-05'),
  ]) {
    testWidgets('formatted date input follows $locale', (tester) async {
      final key = GlobalKey<SmartBaseShellState>();
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          supportedLocales: [locale],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: Scaffold(
            body: SmartFormField(
              key: key,
              config: SmartDateConfig(
                firstDate: DateTime(2026),
                lastDate: DateTime(2026, 12, 31),
                initialEntryMode: DatePickerEntryMode.input,
                autoFormatDateInput: true,
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byIcon(Icons.calendar_today_outlined));
      await tester.pumpAndSettle();
      expect(find.text(hint), findsOneWidget);

      final input = find.byType(TextField);
      final controller = tester.widget<TextField>(input).controller!;
      await tester.enterText(input, '05');
      expect(controller.text, '05/');
      tester.testTextInput.updateEditingValue(
        const TextEditingValue(
          text: '05',
          selection: TextSelection.collapsed(offset: 2),
        ),
      );
      await tester.pump();
      expect(controller.text, '0');
      await tester.enterText(input, '05/12');
      expect(controller.text, '05/12/');
      await tester.enterText(input, '99/99/2026');
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(input, findsOneWidget);
      expect(key.currentState!.value, isEmpty);

      await tester.enterText(input, '05/12/2026');
      final edit = tester.testTextInput.updateEditingValue;
      controller.selection = const TextSelection.collapsed(offset: 2);
      await tester.pump();
      edit(
        const TextEditingValue(
          text: '0/12/2026',
          selection: TextSelection.collapsed(offset: 1),
        ),
      );
      await tester.pump();
      expect(controller.text, '0/12/2026');
      expect(controller.selection.baseOffset, 1);
      edit(
        const TextEditingValue(
          text: '/12/2026',
          selection: TextSelection.collapsed(offset: 0),
        ),
      );
      await tester.pump();
      expect(controller.text, '/12/2026');
      expect(controller.selection.baseOffset, 0);
      edit(
        const TextEditingValue(
          text: '05/12/2026',
          selection: TextSelection.collapsed(offset: 2),
        ),
      );
      await tester.pump();
      expect(controller.text, '05/12/2026');
      expect(controller.selection.baseOffset, 2);

      final localizations = MaterialLocalizations.of(tester.element(input));
      await tester.tap(find.byTooltip(localizations.calendarModeButtonLabel));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<CalendarDatePicker>(find.byType(CalendarDatePicker))
            .initialDate,
        DateTime.parse(expected),
      );
      await tester.tap(find.byTooltip(localizations.inputDateModeButtonLabel));
      await tester.pumpAndSettle();
      expect(controller.text, '05/12/2026');
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(key.currentState!.value, expected);
    });
  }

  test('date bounds are normalized and a reversed window is rejected', () {
    final config = SmartDateConfig(
      firstDate: DateTime.utc(2026, 12, 1, 23),
      lastDate: DateTime(2026, 12, 1),
    );
    expect(config.firstDate, DateTime(2026, 12, 1));
    expect(config.lastDate, config.firstDate);
    expect(config.type, SmartFieldType.date);
    expect(
      () =>
          SmartDateConfig(firstDate: DateTime(2027), lastDate: DateTime(2026)),
      throwsArgumentError,
    );
  });

  testWidgets('single date submits a typed day and keeps formatting separate', (
    tester,
  ) async {
    final key = GlobalKey<SmartBaseShellState>();
    final changes = <DateTime?>[];
    await tester.pumpWidget(
      _host(
        SmartDateConfig(
          label: 'Birthday',
          firstDate: DateTime(1900),
          lastDate: DateTime(2026, 12, 31),
          initialDate: DateTime.utc(2000, 12, 10, 21),
          initialEntryMode: DatePickerEntryMode.input,
          dateFormatter: (_, date) => 'Day ${date.day}',
          dateValidator: (date) => date?.day == 11 ? 'Try another day' : null,
          isRequired: true,
          showClearButton: true,
          onDateChanged: changes.add,
        ),
        key,
      ),
    );

    expect(find.text('Day 10'), findsOneWidget);
    expect(key.currentState!.value, '2000-12-10');
    expect(changes, isEmpty);

    await tester.tap(find.byIcon(Icons.calendar_today_outlined));
    await tester.pumpAndSettle();
    final dialog = find.byType(DatePickerDialog);
    final localizations = _localizations(tester, dialog);
    await tester.enterText(
      find.byType(TextField),
      localizations.formatCompactDate(DateTime(2000, 12, 11)),
    );
    await tester.tap(find.text(localizations.cancelButtonLabel));
    await tester.pumpAndSettle();
    expect(key.currentState!.value, '2000-12-10');
    expect(changes, isEmpty);

    await tester.tap(find.text('Day 10'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField),
      localizations.formatCompactDate(DateTime(2000, 12, 11)),
    );
    await tester.tap(find.text(localizations.okButtonLabel));
    await tester.pumpAndSettle();

    expect(changes, [DateTime(2000, 12, 11)]);
    expect(find.text('Day 11'), findsOneWidget);
    expect(key.currentState!.value, '2000-12-11');
    expect(key.currentState!.validate(), 'Try another day');
    await tester.pump();

    await tester.tap(find.byTooltip(localizations.clearButtonTooltip));
    await tester.pumpAndSettle();
    expect(changes, [DateTime(2000, 12, 11), null]);
    expect(key.currentState!.value, isEmpty);
    expect(find.text('Try another day'), findsNothing);
    expect(key.currentState!.validate(), 'Birthday is required');
  });

  testWidgets('typed ranges reject blocked interior days before confirmation', (
    tester,
  ) async {
    final key = GlobalKey<SmartBaseShellState>();
    final changes = <DateTimeRange<DateTime>?>[];
    final start = DateTime(2026, 12, 10);
    final blocked = DateTime(2026, 12, 11);
    final end = DateTime(2026, 12, 12);
    await tester.pumpWidget(
      _host(
        SmartDateConfig.range(
          firstDate: DateTime(2026, 12),
          lastDate: DateTime(2026, 12, 31),
          initialEntryMode: DatePickerEntryMode.input,
          selectableDayPredicate: (day) => day != blocked,
          onRangeChanged: changes.add,
        ),
        key,
      ),
    );

    await tester.tap(find.byIcon(Icons.calendar_today_outlined));
    await tester.pumpAndSettle();
    final dialog = find.byType(DateRangePickerDialog);
    final localizations = _localizations(tester, dialog);
    final inputs = find.byType(TextField);
    await tester.enterText(
      inputs.at(0),
      localizations.formatCompactDate(start),
    );
    await tester.enterText(inputs.at(1), localizations.formatCompactDate(end));
    await tester.tap(find.text(localizations.okButtonLabel));
    await tester.pumpAndSettle();

    expect(dialog, findsOneWidget);
    expect(changes, isEmpty);
    expect(key.currentState!.value, isEmpty);

    final next = DateTime(2026, 12, 13);
    await tester.enterText(inputs.at(0), localizations.formatCompactDate(end));
    await tester.enterText(inputs.at(1), localizations.formatCompactDate(next));
    await tester.tap(find.text(localizations.okButtonLabel));
    await tester.pumpAndSettle();

    expect(dialog, findsNothing);
    expect(changes, [DateTimeRange<DateTime>(start: end, end: next)]);
    expect(key.currentState!.value, '2026-12-12/2026-12-13');
    expect(key.currentState!.validate(), isNull);

    key.currentState!.reset();
    await tester.pumpAndSettle();
    expect(changes.last, isNull);
    expect(key.currentState!.value, isEmpty);
  });

  testWidgets('invalid initial range fails validation and can be replaced', (
    tester,
  ) async {
    final key = GlobalKey<SmartBaseShellState>();
    final start = DateTime(2026, 12, 10);
    final end = DateTime(2026, 12, 12);
    var customValidatorCalls = 0;
    await tester.pumpWidget(
      _host(
        SmartDateConfig.range(
          firstDate: DateTime(2026, 12),
          lastDate: DateTime(2026, 12, 31),
          initialDateRange: DateTimeRange<DateTime>(start: start, end: end),
          selectableDayPredicate: (day) => day.day != 11,
          rangeValidator: (_) {
            customValidatorCalls++;
            return null;
          },
        ),
        key,
      ),
    );

    expect(
      key.currentState!.validate(),
      'Choose a range with no unavailable dates',
    );
    expect(customValidatorCalls, 0);
    await tester.pump();
    await tester.tap(find.byIcon(Icons.calendar_today_outlined));
    await tester.pumpAndSettle();

    final dialog = tester.widget<DateRangePickerDialog>(
      find.byType(DateRangePickerDialog),
    );
    expect(dialog.initialDateRange, isNull);
    expect(dialog.selectableDayPredicate!(end, start, null), isFalse);
    expect(dialog.selectableDayPredicate!(start, null, null), isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('range calendar prevents choosing an end across a blocked day', (
    tester,
  ) async {
    final key = GlobalKey<SmartBaseShellState>();
    final today = DateTime.now();
    await tester.pumpWidget(
      _host(
        SmartDateConfig.range(
          firstDate: DateTime(today.year, today.month),
          lastDate: DateTime(today.year, today.month, 20),
          selectableDayPredicate: (day) => day.day != 11,
        ),
        key,
      ),
    );

    await tester.tap(find.byIcon(Icons.calendar_today_outlined));
    await tester.pumpAndSettle();
    final dialog = find.byType(DateRangePickerDialog);
    final save = find.widgetWithText(
      TextButton,
      _localizations(tester, dialog).saveButtonLabel,
    );
    final start = find.text('10').hitTestable().first;
    final blockedEnd = find.text('12').hitTestable().first;
    await tester.tap(start);
    await tester.pumpAndSettle();
    await tester.tap(blockedEnd);
    await tester.pumpAndSettle();
    expect(tester.widget<TextButton>(save).onPressed, isNull);

    await tester.tap(start);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();
    final day = DateTime(
      today.year,
      today.month,
      10,
    ).toIso8601String().split('T').first;
    expect(key.currentState!.value, '$day/$day');
  });

  testWidgets('disabled date field cannot open a picker or clear', (
    tester,
  ) async {
    final key = GlobalKey<SmartBaseShellState>();
    final initial = DateTime(2026, 12, 10);
    await tester.pumpWidget(
      _host(
        SmartDateConfig(
          firstDate: DateTime(2026),
          lastDate: DateTime(2027),
          initialDate: initial,
          showClearButton: true,
          enabled: false,
        ),
        key,
      ),
    );
    final clear = tester.widget<IconButton>(find.byType(IconButton));
    expect(clear.onPressed, isNull);
    await tester.tap(find.byIcon(Icons.calendar_today_outlined));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsNothing);
    expect(key.currentState!.value, '2026-12-10');
  });
}
