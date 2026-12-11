import 'package:flutter/material.dart';

import '../../config/smart_field_config.dart';
import '../../core/constants/smart_constants.dart';
import '../base/smart_base_shell.dart';
import 'formatted_date_picker.dart';

/// Renders a configured date or date range field.
class SmartDateFieldImpl extends SmartBaseShell {
  /// Creates the internal date field renderer.
  const SmartDateFieldImpl({required SmartDateConfig super.config, super.key});

  @override
  State<SmartDateFieldImpl> createState() => _SmartDateFieldImplState();
}

class _SmartDateFieldImplState extends SmartBaseShellState<SmartDateFieldImpl> {
  SmartDateConfig get _cfg => widget.config as SmartDateConfig;

  DateTime? _date;
  DateTimeRange<DateTime>? _range;
  bool _pickerOpen = false;
  int _selectionRevision = 0;

  @override
  bool get updatesFieldBindings => true;

  @override
  void initState() {
    super.initState();
    _useInitialSelection();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_cfg.enabled && _cfg.validateMode == AutovalidateMode.always) {
      validate();
    }
  }

  @override
  void didUpdateWidget(covariant SmartDateFieldImpl oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldConfig = oldWidget.config as SmartDateConfig;
    if (_cfg.isRange != oldConfig.isRange) {
      _useInitialSelection();
      clearError();
      _selectionRevision++;
    } else if (_cfg.enabled != oldConfig.enabled) {
      _selectionRevision++;
    }
    if (_cfg.enabled && _cfg.validateMode == AutovalidateMode.always) {
      validate();
    }
  }

  void _useInitialSelection() {
    _date = _cfg.initialDate;
    _range = _cfg.initialDateRange;
  }

  @override
  String get value {
    final range = _range;
    if (range != null) {
      return '${_isoDate(range.start)}/${_isoDate(range.end)}';
    }
    final date = _date;
    return date == null ? '' : _isoDate(date);
  }

  String _isoDate(DateTime date) {
    final iso = date.toIso8601String();
    return iso.substring(0, iso.indexOf('T'));
  }

  @override
  String? validate() => validateValue(value);

  @override
  String? validateFieldValue(String? value) {
    final range = _range;
    if (range != null && !_isRangeSelectable(_cfg, range.start, range.end)) {
      return 'Choose a range with no unavailable dates';
    }
    final date = _date;
    if (date != null && !_isDaySelectable(_cfg, date)) {
      return 'Choose an available date';
    }
    return _cfg.isRange
        ? _cfg.rangeValidator?.call(range)
        : _cfg.dateValidator?.call(date);
  }

  bool _isDaySelectable(SmartDateConfig config, DateTime day) =>
      !day.isBefore(config.firstDate) &&
      !day.isAfter(config.lastDate) &&
      (config.selectableDayPredicate?.call(day) ?? true);

  bool _isRangeSelectable(
    SmartDateConfig config,
    DateTime start,
    DateTime end,
  ) {
    if (end.isBefore(start) ||
        start.isBefore(config.firstDate) ||
        end.isAfter(config.lastDate)) {
      return false;
    }

    final predicate = config.selectableDayPredicate;
    if (predicate == null) return true;

    // Advance by calendar day. Adding 24 hours can miss a day or land at a
    // different wall-clock time when daylight saving changes.
    for (var day = start; ; day = DateTime(day.year, day.month, day.day + 1)) {
      if (!predicate(day)) return false;
      if (DateUtils.isSameDay(day, end)) return true;
    }
  }

  bool _isRangePickerDaySelectable(
    SmartDateConfig config,
    DateTime day,
    DateTime? start,
    DateTime? end,
  ) {
    if (!_isDaySelectable(config, day)) return false;
    if (start == null) return true;
    if (end == null) {
      // Tapping an earlier date starts a new range. A later date can be
      // selected as the end only when all days since the start are available.
      return !day.isAfter(start) || _isRangeSelectable(config, start, day);
    }
    // Flutter uses this callback for typed endpoints as well as calendar cells.
    // With both endpoints set, keep other valid days available for a new range.
    if (DateUtils.isSameDay(day, start) || DateUtils.isSameDay(day, end)) {
      return _isRangeSelectable(config, start, end);
    }
    return true;
  }

  Future<void> _openPicker() async {
    if (!_cfg.enabled || _pickerOpen) return;
    _pickerOpen = true;
    final revision = _selectionRevision;
    // Keep an open dialog consistent with the configuration it started with.
    // Check current constraints once more before applying the result.
    final config = _cfg;

    try {
      if (config.isRange) {
        final range = _range;
        final picked = await showDateRangePicker(
          context: context,
          firstDate: config.firstDate,
          lastDate: config.lastDate,
          initialDateRange:
              range != null &&
                  _isRangeSelectable(config, range.start, range.end)
              ? range
              : null,
          initialEntryMode: config.initialEntryMode,
          selectableDayPredicate: config.selectableDayPredicate == null
              ? null
              : (day, start, end) =>
                    _isRangePickerDaySelectable(config, day, start, end),
        );
        if (!_canApplyPickerResult(revision) || picked == null) return;
        if (!_isRangeSelectable(_cfg, picked.start, picked.end)) {
          setError('Choose a range with no unavailable dates');
          return;
        }
        _updateSelection(range: picked);
      } else {
        final date = _date;
        final initialDate = date != null && _isDaySelectable(config, date)
            ? date
            : null;
        final picked = await (config.autoFormatDateInput
            ? showFormattedDatePicker(
                context: context,
                config: config,
                initialDate: initialDate,
              )
            : showDatePicker(
                context: context,
                firstDate: config.firstDate,
                lastDate: config.lastDate,
                initialDate: initialDate,
                initialEntryMode: config.initialEntryMode,
                selectableDayPredicate: config.selectableDayPredicate,
              ));
        if (!_canApplyPickerResult(revision) || picked == null) return;
        if (!_isDaySelectable(_cfg, picked)) {
          setError('Choose an available date');
          return;
        }
        _updateSelection(date: picked);
      }
    } finally {
      _pickerOpen = false;
    }
  }

  bool _canApplyPickerResult(int revision) =>
      mounted && _cfg.enabled && revision == _selectionRevision;

  void _updateSelection({DateTime? date, DateTimeRange<DateTime>? range}) {
    if (_date == date && _range == range) return;
    setState(() {
      _date = date;
      _range = range;
      _selectionRevision++;
    });

    final shouldValidate = switch (_cfg.validateMode) {
      AutovalidateMode.always || AutovalidateMode.onUserInteraction => true,
      AutovalidateMode.onUnfocus => !fieldFocusNode.hasFocus,
      AutovalidateMode.disabled => false,
      _ => errorText != null,
    };
    if (shouldValidate) {
      validate();
    } else if (errorText != null) {
      clearError();
    }
    _notifyChange();
  }

  void _notifyChange() {
    if (_cfg.isRange) {
      _cfg.onRangeChanged?.call(_range);
    } else {
      _cfg.onDateChanged?.call(_date);
    }
  }

  @override
  void reset() {
    final hadSelection = value.isNotEmpty;
    _date = null;
    _range = null;
    _selectionRevision++;
    super.reset();
    if (hadSelection) _notifyChange();
  }

  String _displayValue(BuildContext context) {
    String format(DateTime day) =>
        _cfg.dateFormatter?.call(context, day) ??
        MaterialLocalizations.of(context).formatCompactDate(day);
    final range = _range;
    if (range != null) return '${format(range.start)} – ${format(range.end)}';
    final date = _date;
    return date == null ? '' : format(date);
  }

  @override
  Widget buildFieldWidget(BuildContext context) {
    final theme = Theme.of(context);
    final inputTheme = theme.inputDecorationTheme;
    final isEmpty = value.isEmpty;
    final localizations = MaterialLocalizations.of(context);
    final hint =
        _cfg.hint ??
        (_cfg.isRange
            ? localizations.dateRangePickerHelpText
            : localizations.datePickerHelpText);
    final enabled = _cfg.enabled;

    return Focus(
      canRequestFocus: false,
      onFocusChange: (focused) {
        if (!focused &&
            enabled &&
            !_pickerOpen &&
            _cfg.validateMode == AutovalidateMode.onUnfocus) {
          validate();
        }
      },
      child: Semantics(
        button: true,
        enabled: enabled,
        label: _cfg.label,
        child: InkWell(
          focusNode: fieldFocusNode,
          onTap: enabled ? _openPicker : null,
          child: ListenableBuilder(
            listenable: fieldFocusNode,
            builder: (context, child) => InputDecorator(
              isEmpty: isEmpty,
              isFocused: fieldFocusNode.hasFocus && enabled,
              decoration: InputDecoration(
                enabled: enabled,
                border:
                    inputTheme.border ??
                    OutlineInputBorder(
                      borderRadius: BorderRadius.circular(kDefaultBorderRadius),
                    ),
                contentPadding: EdgeInsets.zero,
                // Signal the border's error state. The shell renders the message.
                error: errorText == null ? null : const SizedBox.shrink(),
                prefixIcon: const Icon(Icons.calendar_today_outlined),
                suffixIcon: !isEmpty && _cfg.showClearButton
                    ? IconButton(
                        onPressed: enabled ? _updateSelection : null,
                        tooltip: localizations.clearButtonTooltip,
                        icon: const Icon(Icons.clear),
                      )
                    : null,
              ),
              child: child,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: kMinInteractiveDimension,
              ),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                heightFactor: 1,
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(0, 10, 8, 10),
                  child: Text(
                    isEmpty ? hint : _displayValue(context),
                    style: isEmpty
                        ? _cfg.hintStyle ??
                              inputTheme.hintStyle ??
                              theme.textTheme.bodyLarge?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              )
                        : _cfg.inputStyle ?? theme.textTheme.bodyLarge,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
