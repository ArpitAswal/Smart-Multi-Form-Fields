import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../config/smart_field_config.dart';

/// Opens a single-date dialog with masked input where the locale supports it.
Future<DateTime?> showFormattedDatePicker({
  required BuildContext context,
  required SmartDateConfig config,
  required DateTime? initialDate,
}) {
  // Distinct month and day values reveal the active locale's compact order.
  final sample = MaterialLocalizations.of(
    context,
  ).formatCompactDate(DateTime(2048, 11, 23));
  final hint = switch (sample) {
    '11/23/2048' => 'MM/DD/YYYY',
    '23/11/2048' => 'DD/MM/YYYY',
    _ => null,
  };

  if (hint == null ||
      config.initialEntryMode == DatePickerEntryMode.calendarOnly) {
    return showDatePicker(
      context: context,
      firstDate: config.firstDate,
      lastDate: config.lastDate,
      initialDate: initialDate,
      initialEntryMode: config.initialEntryMode,
      selectableDayPredicate: config.selectableDayPredicate,
    );
  }

  return showDialog<DateTime>(
    context: context,
    builder: (_) => Localizations.override(
      context: context,
      child: _FormattedDateDialog(
        config: config,
        initialDate: initialDate,
        inputHint: hint,
      ),
    ),
  );
}

class _FormattedDateDialog extends StatefulWidget {
  const _FormattedDateDialog({
    required this.config,
    required this.initialDate,
    required this.inputHint,
  });

  final SmartDateConfig config;
  final DateTime? initialDate;
  final String inputHint;

  @override
  State<_FormattedDateDialog> createState() => _FormattedDateDialogState();
}

class _FormattedDateDialogState extends State<_FormattedDateDialog> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();

  late DateTime? _calendarDate = widget.initialDate;
  late bool _showInput =
      widget.config.initialEntryMode == DatePickerEntryMode.input ||
      widget.config.initialEntryMode == DatePickerEntryMode.inputOnly;

  @override
  void initState() {
    super.initState();
    _writeDate(widget.initialDate);
  }

  void _writeDate(DateTime? date) {
    if (date == null) return;
    final monthFirst = widget.inputHint.startsWith('MM');
    final first = monthFirst ? date.month : date.day;
    final second = monthFirst ? date.day : date.month;
    _controller.text =
        '${first.toString().padLeft(2, '0')}/'
        '${second.toString().padLeft(2, '0')}/'
        '${date.year.toString().padLeft(4, '0')}';
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  DateTime? _parseDate(String? text) => text?.length == 10
      ? MaterialLocalizations.of(context).parseCompactDate(text)
      : null;

  String? _validateDate(String? text) {
    final localizations = MaterialLocalizations.of(context);
    final date = _parseDate(text);
    if (date == null) return localizations.invalidDateFormatLabel;

    final config = widget.config;
    if (date.isBefore(config.firstDate) ||
        date.isAfter(config.lastDate) ||
        config.selectableDayPredicate?.call(date) == false) {
      return localizations.dateOutOfRangeLabel;
    }
    return null;
  }

  void _switchMode() {
    setState(() {
      if (_showInput && _validateDate(_controller.text) == null) {
        _calendarDate = _parseDate(_controller.text);
      }
      _showInput = !_showInput;
    });
  }

  void _confirm() {
    if (_showInput && !_formKey.currentState!.validate()) return;
    final date = _showInput ? _parseDate(_controller.text) : _calendarDate;
    if (date != null) Navigator.of(context).pop(date);
  }

  @override
  Widget build(BuildContext context) {
    final config = widget.config;
    final localizations = MaterialLocalizations.of(context);

    return AlertDialog(
      scrollable: true,
      title: Row(
        children: [
          Expanded(child: Text(localizations.datePickerHelpText)),
          if (config.initialEntryMode != DatePickerEntryMode.inputOnly)
            IconButton(
              onPressed: _switchMode,
              tooltip: _showInput
                  ? localizations.calendarModeButtonLabel
                  : localizations.inputDateModeButtonLabel,
              icon: Icon(
                _showInput ? Icons.calendar_today : Icons.edit_outlined,
              ),
            ),
        ],
      ),
      content: SizedBox(
        width: 320,
        child: _showInput
            ? Form(
                key: _formKey,
                child: TextFormField(
                  controller: _controller,
                  autofocus: true,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  inputFormatters: [_DateSlashFormatter()],
                  decoration: InputDecoration(
                    labelText: localizations.dateInputLabel,
                    hintText: widget.inputHint,
                  ),
                  validator: _validateDate,
                  onFieldSubmitted: (_) => _confirm(),
                ),
              )
            : SizedBox(
                height: 320,
                child: CalendarDatePicker(
                  initialDate: _calendarDate,
                  firstDate: config.firstDate,
                  lastDate: config.lastDate,
                  selectableDayPredicate: config.selectableDayPredicate,
                  onDateChanged: (date) => setState(() {
                    _calendarDate = date;
                    _writeDate(date);
                  }),
                ),
              ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(localizations.cancelButtonLabel),
        ),
        TextButton(
          onPressed: _showInput || _calendarDate != null ? _confirm : null,
          child: Text(localizations.okButtonLabel),
        ),
      ],
    );
  }
}

class _DateSlashFormatter extends TextInputFormatter {
  static final _nonDigits = RegExp(r'[^0-9]');
  static final _invalidCharacters = RegExp(r'[^0-9/]');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (!newValue.composing.isCollapsed) return newValue;
    if (_invalidCharacters.hasMatch(newValue.text)) return oldValue;

    final parts = newValue.text.split('/');
    if (parts.length == 3) {
      if (parts[0].length > 2 || parts[1].length > 2 || parts[2].length > 4) {
        return oldValue;
      }
      final replacingWholeDate =
          oldValue.text.isEmpty ||
          (oldValue.selection.start == 0 &&
              oldValue.selection.end == oldValue.text.length);
      // Pad a pasted whole date. In-place edits keep partial segments and
      // their caret position, including when a segment is cleared entirely.
      if (replacingWholeDate &&
          parts[0].isNotEmpty &&
          parts[1].isNotEmpty &&
          parts[2].length == 4 &&
          newValue.text.length < 10) {
        final formatted =
            '${parts[0].padLeft(2, '0')}/${parts[1].padLeft(2, '0')}/${parts[2]}';
        return TextEditingValue(
          text: formatted,
          selection: TextSelection.collapsed(offset: formatted.length),
        );
      }
      return newValue;
    }

    var digits = newValue.text.replaceAll(_nonDigits, '');
    if (digits.length > 8) return oldValue;

    final selection = newValue.selection;
    if (!selection.isValid) return TextEditingValue(text: _withSlashes(digits));

    int digitsBefore(int offset) =>
        newValue.text.substring(0, offset).replaceAll(_nonDigits, '').length;
    var base = digitsBefore(selection.baseOffset);
    var extent = digitsBefore(selection.extentOffset);

    // Backspacing over a generated slash deletes the preceding digit so the
    // caret can move back through a segment boundary.
    final caret = selection.baseOffset;
    if (base > 0 &&
        selection.isCollapsed &&
        oldValue.selection.isCollapsed &&
        oldValue.selection.baseOffset == caret + 1 &&
        oldValue.text.length == newValue.text.length + 1 &&
        oldValue.text[caret] == '/' &&
        oldValue.text.replaceRange(caret, caret + 1, '') == newValue.text) {
      if (caret < newValue.text.length &&
          caret > 0 &&
          oldValue.text[caret - 1] != '/') {
        return TextEditingValue(
          text: oldValue.text.replaceRange(caret - 1, caret, ''),
          selection: TextSelection.collapsed(offset: caret - 1),
        );
      }
      digits = digits.replaceRange(base - 1, base, '');
      base--;
      extent--;
    }

    final formatted = _withSlashes(digits);
    int offsetFor(int count) =>
        count + (count >= 2 ? 1 : 0) + (count >= 4 ? 1 : 0);
    return TextEditingValue(
      text: formatted,
      selection: selection.copyWith(
        baseOffset: offsetFor(base),
        extentOffset: offsetFor(extent),
      ),
    );
  }

  String _withSlashes(String digits) {
    final result = StringBuffer();
    for (var index = 0; index < digits.length; index++) {
      result.write(digits[index]);
      if (index == 1 || index == 3) result.write('/');
    }
    return result.toString();
  }
}
