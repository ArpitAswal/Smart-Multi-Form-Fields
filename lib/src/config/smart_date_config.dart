part of 'smart_field_config.dart';

/// Configuration for a single date or inclusive date range in SmartFormField.
///
/// Dates use their calendar year, month, and day. The field's string value is
/// `yyyy-MM-dd` for a date or `yyyy-MM-dd/yyyy-MM-dd` for a range.
final class SmartDateConfig extends SmartFieldConfig {
  /// Creates a field that selects one calendar date.
  SmartDateConfig({
    required DateTime firstDate,
    required DateTime lastDate,
    DateTime? initialDate,
    this.onDateChanged,
    this.dateValidator,
    this.selectableDayPredicate,
    this.dateFormatter,
    this.initialEntryMode = DatePickerEntryMode.calendar,
    this.autoFormatDateInput = false,
    this.showClearButton = false,
    super.label,
    super.hint,
    super.helperText,
    super.isRequired = false,
    super.enabled = true,
    super.labelStyle,
    super.inputStyle,
    super.hintStyle,
    super.helperStyle,
    super.errorStyle,
    super.focusNode,
    super.validateMode,
  }) : firstDate = DateUtils.dateOnly(firstDate),
       lastDate = DateUtils.dateOnly(lastDate),
       initialDate = initialDate == null
           ? null
           : DateUtils.dateOnly(initialDate),
       initialDateRange = null,
       onRangeChanged = null,
       rangeValidator = null,
       isRange = false,
       super(
         validators: const [],
         autoTrim: false,
         controller: null,
         nextFocusNode: null,
         textInputAction: null,
         onChanged: null,
         onSubmitted: null,
       ) {
    _checkBounds();
  }

  /// Creates a field that selects a start and end date, both inclusive.
  SmartDateConfig.range({
    required DateTime firstDate,
    required DateTime lastDate,
    DateTimeRange<DateTime>? initialDateRange,
    this.onRangeChanged,
    this.rangeValidator,
    this.selectableDayPredicate,
    this.dateFormatter,
    this.initialEntryMode = DatePickerEntryMode.calendar,
    this.showClearButton = false,
    super.label,
    super.hint,
    super.helperText,
    super.isRequired = false,
    super.enabled = true,
    super.labelStyle,
    super.inputStyle,
    super.hintStyle,
    super.helperStyle,
    super.errorStyle,
    super.focusNode,
    super.validateMode,
  }) : firstDate = DateUtils.dateOnly(firstDate),
       lastDate = DateUtils.dateOnly(lastDate),
       initialDateRange = initialDateRange == null
           ? null
           : DateTimeRange<DateTime>(
               start: DateUtils.dateOnly(initialDateRange.start),
               end: DateUtils.dateOnly(initialDateRange.end),
             ),
       initialDate = null,
       onDateChanged = null,
       dateValidator = null,
       isRange = true,
       autoFormatDateInput = false,
       super(
         validators: const [],
         autoTrim: false,
         controller: null,
         nextFocusNode: null,
         textInputAction: null,
         onChanged: null,
         onSubmitted: null,
       ) {
    _checkBounds();
  }

  /// Earliest selectable calendar day, inclusive.
  final DateTime firstDate;

  /// Latest selectable calendar day, inclusive.
  final DateTime lastDate;

  /// Initial single date. An invalid initial value can be corrected or cleared.
  final DateTime? initialDate;

  /// Initial range. An invalid initial value can be corrected or cleared.
  final DateTimeRange<DateTime>? initialDateRange;

  /// Whether this configuration selects a range.
  final bool isRange;

  /// Reports a new single date, or null after clearing or resetting.
  final ValueChanged<DateTime?>? onDateChanged;

  /// Reports a new range, or null after clearing or resetting.
  final ValueChanged<DateTimeRange<DateTime>?>? onRangeChanged;

  /// Validates a single date after built-in required and availability checks.
  final FormFieldValidator<DateTime>? dateValidator;

  /// Validates a range after built-in required and availability checks.
  final FormFieldValidator<DateTimeRange<DateTime>>? rangeValidator;

  /// Restricts selectable days. Every day of a range must satisfy this rule.
  ///
  /// The picker calls this frequently. Keep it fast and free of side effects.
  final SelectableDayPredicate? selectableDayPredicate;

  /// Formats each selected date for display in the field.
  ///
  /// Defaults to the app's compact Material date format. This does not change
  /// the picker input format or the serialized form value.
  final String Function(BuildContext context, DateTime date)? dateFormatter;

  /// Controls whether the dialog opens in calendar or text entry mode.
  final DatePickerEntryMode initialEntryMode;

  /// Inserts slashes as the user types a single date in slash-based
  /// month-first or day-first locales. Other locales use the Material picker.
  final bool autoFormatDateInput;

  /// Displays a clear action when the field contains a selection.
  final bool showClearButton;

  @override
  SmartFieldType get type => SmartFieldType.date;

  void _checkBounds() {
    if (lastDate.isBefore(firstDate)) {
      throw ArgumentError.value(
        lastDate,
        'lastDate',
        'Must be on or after firstDate',
      );
    }
  }
}
