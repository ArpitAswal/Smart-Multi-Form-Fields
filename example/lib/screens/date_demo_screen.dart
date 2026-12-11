import 'package:flutter/material.dart';
import 'package:smart_multi_form_fields/smart_multi_form_fields.dart';

/// Examples of choosing calendar dates and booking ranges.
class DateDemoScreen extends StatefulWidget {
  /// Creates the date field demo.
  const DateDemoScreen({super.key});

  @override
  State<DateDemoScreen> createState() => _DateDemoScreenState();
}

class _DateDemoScreenState extends State<DateDemoScreen> {
  final _birthdayKey = GlobalKey<SmartBaseShellState>();
  final _visitKey = GlobalKey<SmartBaseShellState>();
  final _stayKey = GlobalKey<SmartBaseShellState>();

  void _reviewDates() {
    final birthday = _birthdayKey.currentState!;
    final visit = _visitKey.currentState!;
    final stay = _stayKey.currentState!;
    final errors = [birthday.validate(), visit.validate(), stay.validate()];
    if (errors.any((error) => error != null)) return;
    final booking = stay.value;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          booking.isEmpty
              ? 'Dates are valid'
              : 'Dates are valid. Stay: $booking',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final today = DateUtils.dateOnly(DateTime.now());
    final lastBookingDay = DateTime(today.year, today.month + 3, today.day);
    final closureDate = DateTime(today.year, today.month, today.day + 7);
    final localizations = MaterialLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Date Field Demo')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SmartFormField(
              key: _birthdayKey,
              config: SmartDateConfig(
                label: 'Date of birth',
                hint: 'Choose a date',
                isRequired: true,
                firstDate: DateTime(1900),
                lastDate: today,
                initialEntryMode: DatePickerEntryMode.input,
                autoFormatDateInput: true,
                showClearButton: true,
                dateFormatter: (context, date) =>
                    MaterialLocalizations.of(context).formatShortDate(date),
              ),
            ),
            const SizedBox(height: 24),
            SmartFormField(
              key: _visitKey,
              config: SmartDateConfig(
                label: 'Office visit',
                hint: 'Choose a weekday',
                helperText:
                    'Office visits are available Monday through Friday.',
                firstDate: today,
                lastDate: lastBookingDay,
                showClearButton: true,
                selectableDayPredicate: (date) =>
                    date.weekday <= DateTime.friday,
                dateFormatter: (context, date) =>
                    MaterialLocalizations.of(context).formatMediumDate(date),
              ),
            ),
            const SizedBox(height: 24),
            SmartFormField(
              key: _stayKey,
              config: SmartDateConfig.range(
                label: 'Stay dates',
                hint: 'Choose check-in and check-out dates',
                helperText:
                    'The property is closed on ${localizations.formatShortDate(closureDate)}. '
                    'Choose a stay that avoids that date.',
                firstDate: today,
                lastDate: lastBookingDay,
                showClearButton: true,
                selectableDayPredicate: (date) =>
                    !DateUtils.isSameDay(date, closureDate),
                rangeValidator: (range) =>
                    range != null && DateUtils.isSameDay(range.start, range.end)
                    ? 'Choose a stay of at least one night'
                    : null,
                validateMode: AutovalidateMode.onUserInteraction,
              ),
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton(
                  onPressed: _reviewDates,
                  child: const Text('Review dates'),
                ),
                TextButton(
                  onPressed: () {
                    _birthdayKey.currentState?.reset();
                    _visitKey.currentState?.reset();
                    _stayKey.currentState?.reset();
                  },
                  child: Text(localizations.clearButtonTooltip),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
