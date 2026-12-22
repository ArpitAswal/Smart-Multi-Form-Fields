import 'package:flutter/material.dart';
import '../../config/smart_field_config.dart';
import '../base/smart_base_shell.dart';

/// Search results include status rows so the popup can show empty/error states.
enum _OptionKind { item, empty, error }

class _SelectOption<T extends Object> {
  const _SelectOption(this.kind, [this.item]);
  final _OptionKind kind;
  final T? item;
}

/// The shared field shell supplies labels, helper text, errors and form control.
class SmartSelectFieldImpl<T extends Object> extends SmartBaseShell {
  /// Creates the internal select field renderer.
  const SmartSelectFieldImpl({required SmartSelectConfig<T> config, super.key})
    : super(config: config);
  @override
  SmartSelectConfig<T> get config => super.config as SmartSelectConfig<T>;

  @override
  SmartBaseShellState<SmartSelectFieldImpl<T>> createState() =>
      _SmartSelectFieldState<T>();
}

class _SmartSelectFieldState<T extends Object>
    extends SmartBaseShellState<SmartSelectFieldImpl<T>> {
  SmartSelectConfig<T> get _cfg => widget.config;
  T? _selected;
  bool _loading = false;
  int _requestId = 0;
  List<T> _remoteItems = <T>[];
  String? _remoteError;
  List<_SelectOption<T>> _visibleOptions = [];
  bool _showOptions = false;
  bool _interacted = false;
  bool _writingController = false;

  bool get _autoValidate =>
      _cfg.validateMode == AutovalidateMode.always ||
      (_cfg.validateMode == AutovalidateMode.onUserInteraction && _interacted);

  void _toggleOptions() {
    if (!_cfg.enabled) return;
    if (_showOptions) {
      ++_requestId;
      setState(() {
        _showOptions = false;
        _loading = false;
      });
      return;
    }
    fieldFocusNode.requestFocus();
    setState(() => _showOptions = true);
    _refreshOptions();
  }

  @override
  void initState() {
    super.initState();
    _selected = _cfg.selectionController?.value ?? _cfg.initialSelection;
    if (_selected != null) {
      fieldController.text = _cfg.itemLabel(_selected as T);
    }
    _cfg.selectionController?.addListener(_onExternalSelection);
    fieldFocusNode.addListener(_onFocusChanged);
    if (_cfg.validateMode == AutovalidateMode.always) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _cfg.validateMode == AutovalidateMode.always) validate();
      });
    }
  }

  @override
  void didUpdateWidget(covariant SmartSelectFieldImpl<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.config.selectionController != _cfg.selectionController) {
      oldWidget.config.selectionController?.removeListener(
        _onExternalSelection,
      );
      _cfg.selectionController?.addListener(_onExternalSelection);
      _onExternalSelection();
    }
    if (oldWidget.config.items != _cfg.items ||
        oldWidget.config.recentItems != _cfg.recentItems) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (_showOptions) _refreshOptions();
        if (errorText != null || _autoValidate) validate();
      });
    }
  }

  void _onFocusChanged() {
    if (!mounted) return;
    if (fieldFocusNode.hasFocus && _cfg.enabled) {
      setState(() => _showOptions = true);
      _refreshOptions();
    } else {
      // Results requested for a closed editor must never replace its state.
      ++_requestId;
      setState(() {
        _showOptions = false;
        _loading = false;
      });
      _resolveTypedSelection();
      if (errorText != null || _autoValidate) {
        validate();
      }
    }
  }

  Future<void> _refreshOptions() async {
    final request = _requestId + 1;
    final options = await _options(fieldController.value);
    if (!mounted || !_showOptions || request != _requestId) return;
    setState(() => _visibleOptions = options.toList());
  }

  void _onExternalSelection() {
    if (_writingController) return;
    final item = _cfg.selectionController?.value;
    if (item == null) {
      if (_selected == null) return;
      _clear();
    } else {
      if (identical(_selected, item)) {
        return;
      }
      _choose(item, writeController: false);
    }
  }

  void _choose(T item, {bool writeController = true}) {
    // A pending search belongs to the previous query, not this selection.
    ++_requestId;
    if (writeController && _cfg.selectionController?.value != item) {
      _writingController = true;
      _cfg.selectionController?.value = item;
      _writingController = false;
    }
    final changed =
        _selected == null || _cfg.itemId(_selected as T) != _cfg.itemId(item);
    setState(() {
      _selected = item;
      fieldController.text = _cfg.itemLabel(item);
      _remoteError = null;
      _loading = false;
      _showOptions = false;
    });
    fieldFocusNode.unfocus();
    if (changed) _cfg.onSelected?.call(item);
    if (errorText != null || _autoValidate) {
      validate();
    }
  }

  void _clear({bool userAction = false}) {
    if (userAction) _interacted = true;
    final hadSelection = _selected != null;
    ++_requestId;
    setState(() {
      _selected = null;
      _loading = false;
      _remoteError = null;
      _remoteItems = <T>[];
      _visibleOptions = [];
      fieldController.clear();
    });
    if (_cfg.selectionController?.value != null) {
      _writingController = true;
      _cfg.selectionController?.value = null;
      _writingController = false;
    }
    if (hadSelection) _cfg.onSelected?.call(null);
    if (userAction && _autoValidate) {
      validate();
    } else {
      clearError();
    }
    // Clear keeps the editor open, so repopulate its empty-query options.
    if (userAction && _showOptions && fieldFocusNode.hasFocus) {
      _refreshOptions();
    }
  }

  bool _enabled(T item) => _cfg.isItemEnabled?.call(item) ?? true;

  bool _sameText(String a, String b) =>
      _cfg.isCaseSensitive ? a == b : a.toLowerCase() == b.toLowerCase();

  /// A typed label is accepted only if it identifies one enabled item.
  /// This runs on blur or explicit validation, so typing a complete label
  /// does not interrupt someone who is still entering a longer query.
  void _resolveTypedSelection() {
    if (_selected != null || fieldController.text.isEmpty) return;
    final candidates =
        _unique(<T>[..._cfg.items, ..._cfg.recentItems, ..._remoteItems]).where(
          (item) =>
              _enabled(item) &&
              _sameText(_cfg.itemLabel(item), fieldController.text),
        );
    if (candidates.length == 1) _choose(candidates.single);
  }

  List<T> _unique(Iterable<T> items) {
    final ids = <String>{};
    return [
      for (final item in items)
        if (ids.add(_cfg.itemId(item))) item,
    ];
  }

  Future<Iterable<_SelectOption<T>>> _options(TextEditingValue value) async {
    final query = value.text.trim();
    final request = ++_requestId;
    // Once selected, the visible label is a presentation value, not a query.
    if (_selected != null && value.text == _cfg.itemLabel(_selected as T)) {
      if (_loading) setState(() => _loading = false);
      return _unique(<T>[
        ..._cfg.recentItems,
        ..._cfg.items,
        ..._remoteItems,
      ]).map((item) => _SelectOption<T>(_OptionKind.item, item));
    }
    if (query.isEmpty) {
      if (_loading) setState(() => _loading = false);
      return _unique(<T>[
        ..._cfg.recentItems,
        ..._cfg.items,
      ]).map((item) => _SelectOption<T>(_OptionKind.item, item));
    }
    if (!_cfg.searchable) {
      if (_loading) setState(() => _loading = false);
      return _cfg.items.map((item) => _SelectOption<T>(_OptionKind.item, item));
    }
    final local = _cfg.items.where(
      (item) => _cfg.isCaseSensitive
          ? _cfg.itemLabel(item).contains(query)
          : _cfg.itemLabel(item).toLowerCase().contains(query.toLowerCase()),
    );
    if (_cfg.search == null || query.length < _cfg.minQueryLength) {
      if (_loading) setState(() => _loading = false);
      final result = _unique(
        local,
      ).map((item) => _SelectOption<T>(_OptionKind.item, item)).toList();
      return result.isEmpty ? [const _SelectOption(_OptionKind.empty)] : result;
    }
    setState(() {
      _loading = true;
      _remoteError = null;
      // Keep matching local options usable while the remote request is pending.
      _visibleOptions = _unique(
        local,
      ).map((item) => _SelectOption<T>(_OptionKind.item, item)).toList();
    });
    await Future<void>.delayed(_cfg.debounce);
    if (!mounted || request != _requestId) return [];
    try {
      final results = await _cfg.search!(query);
      if (!mounted || request != _requestId) return [];
      setState(() {
        _loading = false;
        _remoteItems = results;
      });
      final merged = _unique(<T>[...local, ..._remoteItems]);
      return merged.isEmpty
          ? [const _SelectOption(_OptionKind.empty)]
          : merged.map((item) => _SelectOption<T>(_OptionKind.item, item));
    } catch (_) {
      if (!mounted || request != _requestId) return [];
      setState(() {
        _loading = false;
        _remoteError = 'Could not load suggestions';
      });
      return [const _SelectOption(_OptionKind.error)];
    }
  }

  @override
  String get value => _selected == null ? '' : _cfg.itemId(_selected as T);

  @override
  String? validate() {
    _resolveTypedSelection();
    return validateValue(
      _selected == null && fieldController.text.isNotEmpty
          ? fieldController.text
          : value,
    );
  }

  @override
  String? validateFieldValue(String? value) {
    // Optional fields may be empty, but arbitrary text is never a selection.
    if (_selected == null && fieldController.text.isNotEmpty) {
      return 'Select an option from the list';
    }
    if (_selected != null) {
      final selected = _selected as T;
      final id = _cfg.itemId(selected);
      // Validate against the available object, so a stale caller object cannot
      // bypass a newly disabled option with the same ID.
      final available = _unique(<T>[
        ..._cfg.items,
        ..._cfg.recentItems,
        ..._remoteItems,
      ]).where((item) => _cfg.itemId(item) == id);
      if (available.isEmpty ||
          !_enabled(available.first) ||
          !_enabled(selected)) {
        return 'Select an available option from the list';
      }
    }
    return _cfg.selectionValidator?.call(_selected);
  }

  @override
  void reset() {
    _interacted = false;
    _clear();
  }

  @override
  Widget buildFieldWidget(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: fieldController,
          focusNode: fieldFocusNode,
          enabled: _cfg.enabled,
          readOnly: !_cfg.searchable,
          style: _cfg.inputStyle,
          // The options are in the same scrollable form, directly below this
          // editor. Flutter can scroll both above the keyboard together.
          scrollPadding: const EdgeInsets.only(bottom: 320),
          onTap: () {
            setState(() => _showOptions = true);
            _refreshOptions();
          },
          onChanged: (text) {
            _interacted = true;
            if (_selected != null && text != _cfg.itemLabel(_selected as T)) {
              setState(() => _selected = null);
              if (_cfg.selectionController?.value != null) {
                _cfg.selectionController?.value = null;
              }
              _cfg.onSelected?.call(null);
            }
            // Keep the keyboard open while typing a possible longer label.
            // Exact matching is committed on blur or form validation.
            if (_autoValidate) {
              validateValue(
                _selected == null && text.isNotEmpty ? text : value,
              );
            }
            _refreshOptions();
          },
          decoration: InputDecoration(
            hintText: _cfg.hint,
            hintStyle: _cfg.hintStyle,
            border:
                theme.inputDecorationTheme.border ?? const OutlineInputBorder(),
            // Keep the toggle available even when a value can be cleared.
            suffixIcon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_loading)
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                if (_cfg.showClearButton &&
                    (_selected != null || fieldController.text.isNotEmpty))
                  IconButton(
                    icon: const Icon(Icons.clear),
                    tooltip: 'Clear selection',
                    onPressed: _cfg.enabled
                        ? () => _clear(userAction: true)
                        : null,
                  ),
                IconButton(
                  tooltip: _showOptions ? 'Close options' : 'Open options',
                  icon: Icon(
                    _showOptions ? Icons.arrow_drop_up : Icons.arrow_drop_down,
                  ),
                  onPressed: _cfg.enabled ? _toggleOptions : null,
                ),
              ],
            ),
          ),
        ),
        if (_showOptions && _visibleOptions.isNotEmpty) ...[
          SizedBox(height: _cfg.menuSpacing),
          Material(
            elevation: 4,
            color: theme.colorScheme.surface,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 320),
              child: ListView.builder(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                itemCount: _visibleOptions.length,
                itemBuilder: (context, index) {
                  final option = _visibleOptions[index];
                  if (option.kind != _OptionKind.item) {
                    return ListTile(
                      title: Text(
                        option.kind == _OptionKind.error
                            ? (_remoteError ?? 'Could not load suggestions')
                            : 'No suggestions',
                      ),
                      trailing: option.kind == _OptionKind.error
                          ? const Icon(Icons.refresh)
                          : null,
                      onTap: option.kind == _OptionKind.error
                          ? _refreshOptions
                          : null,
                    );
                  }
                  final item = option.item as T;
                  return ListTile(
                    enabled: _enabled(item),
                    title:
                        _cfg.itemBuilder?.call(context, item) ??
                        Text(_cfg.itemLabel(item)),
                    onTap: _enabled(item)
                        ? () {
                            _interacted = true;
                            _choose(item);
                          }
                        : null,
                  );
                },
              ),
            ),
          ),
        ],
      ],
    );
  }

  @override
  void dispose() {
    ++_requestId;
    _cfg.selectionController?.removeListener(_onExternalSelection);
    fieldFocusNode.removeListener(_onFocusChanged);
    super.dispose();
  }
}
