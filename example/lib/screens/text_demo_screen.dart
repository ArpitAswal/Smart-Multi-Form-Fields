// example/lib/screens/text_demo_screen.dart
//
// Comprehensive showcase for SmartTextConfig / SmartTextFieldImpl.
//
// Tests every configurable property in SmartTextConfig.
//
// Sections:
//   A. Live controls  — toggle enabled / readOnly / custom validators
//   B. Basic field    — label, hint, helperText, required validation
//   C. Email field    — email keyboard, built-in validator, max length
//   D. Multiline      — maxLines + minLines, character counter
//   E. Icons field    — prefix icon, suffix clear button
//   F. Word-cap field — autoCapitalizeWords, shows CapitalizeFormatter
//   G. Read-only      — readOnly mode; value pre-filled via controller
//   H. Actions        — validate all, get values, reset
//   I. Values panel   — live display of all field values

import 'package:flutter/material.dart';
import 'package:smart_multi_form_fields/smart_multi_form_fields.dart';
import 'package:smart_multi_form_fields/src/config/smart_field_config.dart';

/// Demonstrates every SmartTextConfig feature interactively.
class TextDemoScreen extends StatefulWidget {
  const TextDemoScreen({super.key});

  @override
  State<TextDemoScreen> createState() => _TextDemoScreenState();
}

class _TextDemoScreenState extends State<TextDemoScreen> {
  // ── GlobalKeys — allow programmatic validate/value/reset ─────────────────
  final _nameKey = GlobalKey<SmartBaseShellState>();
  final _emailKey = GlobalKey<SmartBaseShellState>();
  final _bioKey = GlobalKey<SmartBaseShellState>();
  final _searchKey = GlobalKey<SmartBaseShellState>();
  final _capsKey = GlobalKey<SmartBaseShellState>();
  final _readOnlyKey = GlobalKey<SmartBaseShellState>();
  final _lineKey = GlobalKey<SmartBaseShellState>();

  // ── FocusNodes — keyboard "Next" traversal ───────────────────────────────
  final _emailFocus = FocusNode();
  final _bioFocus = FocusNode();
  final _iconsFocus = FocusNode();
  final _capsFocus = FocusNode();
  final _lineFocus = FocusNode();

  // ── Read-only field pre-fill ─────────────────────────────────────────────
  // The read-only field shows a server-prefilled value.
  // We use an external controller so the parent can supply the text.
  final _readOnlyController = TextEditingController(
    text: 'server.prefilled@example.com',
  );

  // ── Live control state ───────────────────────────────────────────────────
  bool _enableFields = true;
  bool _useCustomValidator = false;

  // ── Tracked values (updated via onChanged) ───────────────────────────────
  String _nameValue = '';
  String _emailValue = '';
  String _bioValue = '';
  List<String> _searchValue = [];
  String _capsValue = '';
  String _lineValue = '';

  // ── Search demo state ─────────────────────────────────────────────────
  // A fake "database" to search against, simulating a real API.
  static const _fakeFruitDatabase = [
    'Apple',
    'Apricot',
    'Avocado',
    'Banana',
    'Blackberry',
    'Blueberry',
    'Cherry',
    'Coconut',
    'Cranberry',
    'Date',
    'Dragonfruit',
    'Fig',
    'Grape',
    'Grapefruit',
    'Guava',
    'Kiwi',
    'Lemon',
    'Lime',
    'Lychee',
    'Mango',
    'Melon',
    'Nectarine',
    'Orange',
    'Papaya',
    'Peach',
    'Pear',
    'Pineapple',
    'Plum',
    'Pomegranate',
    'Raspberry',
    'Strawberry',
    'Tangerine',
    'Watermelon',
  ];

  List<String> _searchResults = [];
  int _searchCallCount =
      0; // increments on every actual API call — proves debounce is working

  @override
  void dispose() {
    _emailFocus.dispose();
    _bioFocus.dispose();
    _iconsFocus.dispose();
    _capsFocus.dispose();
    _lineFocus.dispose();
    _readOnlyController.dispose();
    super.dispose();
  }

  // ── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Text Field Demo'),
        centerTitle: true,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── A. Live controls ─────────────────────────────────────────
              _sectionHeader('A. Live Controls'),
              const SizedBox(height: 8),
              _controlCard(),

              const SizedBox(height: 28),

              // ── B. Basic field ───────────────────────────────────────────
              _sectionHeader('B. Full Name — required, auto-capitalize'),
              const SizedBox(height: 8),
              SmartFormField(
                key: _nameKey,
                config: SmartTextConfig(
                  label: 'Full Name',
                  hint: 'Enter your full name',
                  helperText: 'write your professional name',
                  isRequired: true,
                  enabled: _enableFields,
                  autoCapitalizeWords: false,
                  textCapitalization: TextCapitalization.sentences,
                  keyboardType: TextInputType.text,
                  nextFocusNode: _emailFocus,
                  validators: _useCustomValidator
                      ? [
                          (v) =>
                              (v ?? '').length < 3 ? 'Min 3 characters' : null,
                        ]
                      : [],
                  onChanged: (v) => setState(() => _nameValue = v),
                  autofillHints: [AutofillHints.email],
                ),
              ),

              const SizedBox(height: 28),

              // ── C. Email field ───────────────────────────────────────────
              _sectionHeader('C. Email — email keyboard, validator, max 60'),
              const SizedBox(height: 8),
              SmartFormField(
                key: _emailKey,
                config: SmartTextConfig(
                  label: 'Email Address',
                  hint: 'your@email.com',
                  helperText: 'Never shared with third parties',
                  isRequired: true,
                  enabled: _enableFields,
                  focusNode: _emailFocus,
                  nextFocusNode: _bioFocus,
                  keyboardType: TextInputType.emailAddress,
                  maxLength: 60,
                  validators: [
                    (v) {
                      if (v == null || v.isEmpty) return null;
                      return v.isValidEmail
                          ? null
                          : 'Enter a valid email address';
                    },
                  ],
                  onChanged: (v) => setState(() => _emailValue = v),
                ),
              ),

              const SizedBox(height: 28),

              // ── D. Multiline bio ─────────────────────────────────────────
              _sectionHeader('D. Bio — multiline, minLines 3, maxLength 500'),
              const SizedBox(height: 8),
              SmartFormField(
                key: _bioKey,
                config: SmartTextConfig(
                  label: 'Bio',
                  hint: 'Tell us about yourself…',
                  helperText: 'Maximum 500 characters',
                  enabled: _enableFields,
                  focusNode: _bioFocus,
                  minLines: 3, // ← Show at least 3 lines of space
                  maxLines: 6, // ← Allow up to 6 lines before scrolling
                  maxLength: 500,
                  textInputAction:
                      TextInputAction.newline, // ← Test newline button
                  onChanged: (v) => setState(() => _bioValue = v),
                ),
              ),

              const SizedBox(height: 28),

              // ── E. Search field — debounce, async race-safety, auto-clear ──
              _sectionHeader('E. Search — SmartTextConfig.search() preset'),
              const SizedBox(height: 8),
              _searchTestNote(context),
              const SizedBox(height: 8),
              SmartFormField(
                key: _searchKey,
                config: SmartTextConfig.search(
                  label: 'Search Fruits',
                  hint: 'Type a fruit name…',
                  // debounce: const Duration(milliseconds: 600),
                  onSearchAsync: (query, isCurrent) async {
                    setState(
                      () => _searchCallCount++,
                    ); // one increment per ACTUAL call fired

                    // Simulate varying network latency on purpose — this is
                    // what makes an older, slower call able to resolve AFTER
                    // a newer, faster one. Remove the random delay and you'd
                    // never actually see the race condition in a local demo.
                    final latencyMs = 400 + (query.length * 150) % 900;
                    await Future<dynamic>.delayed(
                      Duration(milliseconds: latencyMs),
                    );

                    final results = query.isEmpty
                        ? <String>[]
                        : _fakeFruitDatabase
                              .where(
                                (f) => f.toLowerCase().contains(
                                  query.toLowerCase(),
                                ),
                              )
                              .toList();

                    // REQUIRED check — without this, a slow "ap" response
                    // arriving after a fast "pl" response would overwrite
                    // the correct "pl" results with stale "ap" results.
                    if (isCurrent() && mounted) {
                      _searchValue = _searchResults.toList();
                      setState(() => _searchResults = results);
                    } else {
                      debugPrint('Discarded stale result for "$query"');
                    }
                  },
                ),
              ),
              const SizedBox(height: 10),
              _searchResultsList(context),
              const SizedBox(height: 6),
              Text(
                'API calls made: $_searchCallCount',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.5),
                ),
              ),

              const SizedBox(height: 28),

              // ── F. Word-capitalize field ─────────────────────────────────
              _sectionHeader('F. City — autoCapitalizeWords, no length limit'),
              const SizedBox(height: 8),
              SmartFormField(
                key: _capsKey,
                config: SmartTextConfig(
                  label: 'City',
                  hint: 'e.g. new york',
                  helperText: 'Each word is auto-capitalized as you type',
                  enabled: _enableFields,
                  focusNode: _capsFocus,
                  nextFocusNode: _lineFocus,
                  autoCapitalizeWords: true,
                  textInputAction: TextInputAction.done,
                  onChanged: (v) => setState(() => _capsValue = v),
                ),
              ),

              const SizedBox(height: 28),

              // ── G. Read-only field ───────────────────────────────────────
              _sectionHeader(
                'G. Read-only — pre-filled, cursor visible, no edit',
              ),
              const SizedBox(height: 8),
              _readOnlyNote(context),
              const SizedBox(height: 8),
              SmartFormField(
                key: _readOnlyKey,
                config: SmartTextConfig(
                  label: 'Verified Email (read-only)',
                  hint: '',
                  helperText: 'Confirmed by email verification',
                  readOnly: true,
                  enabled: _enableFields,
                  // Pre-filled value via external controller
                  // Note: when readOnly is true we pass the value via the
                  // config's onChanged initial sync OR set it after build.
                  // For pre-fill, see the initState block below.
                ),
              ),

              const SizedBox(height: 28),

              // ── New Section ──────────────────────────────────────────────
              _sectionHeader('H. Newline Action — TextInputAction.newline'),
              const SizedBox(height: 8),
              SmartFormField(
                key: _lineKey,
                config: SmartTextConfig(
                  label: 'Message (Newline)',
                  hint: 'Type and press Enter key…',
                  helperText: 'The keyboard shows Enter button instead of Done',
                  textInputAction: TextInputAction.newline,
                  filled: true,
                  enabled: _enableFields,
                  maxLength: null,
                  fillColor: Colors.grey[100],
                  // Don't set maxLines — let system default to unlimited
                  onChanged: (v) => setState(() => _lineValue = v),
                ),
              ),

              const SizedBox(height: 28),

              // ── H. Action buttons ────────────────────────────────────────
              _sectionHeader('I. Actions'),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  FilledButton.icon(
                    onPressed: _validateAll,
                    icon: const Icon(Icons.check_circle_outline, size: 18),
                    label: const Text('Validate All'),
                  ),
                  FilledButton.tonal(
                    onPressed: _getValues,
                    child: const Text('Get Values'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _resetAll,
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const Text('Reset All'),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // ── I. Values panel ──────────────────────────────────────────
              _sectionHeader('J. Live Values'),
              const SizedBox(height: 8),
              _valuesPanel(context),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    // Pre-fill the read-only field after first frame so the GlobalKey is mounted.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _readOnlyKey.currentState?.fieldController.text =
          'server.prefilled@example.com';
    });
  }

  // ── Widget builders ──────────────────────────────────────────────────────

  /// Bold section title.
  Widget _sectionHeader(String text) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.bold,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }

  /// Toggle controls card (A section).
  Widget _controlCard() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          SwitchListTile(
            dense: true,
            title: const Text('Enable all fields'),
            subtitle: const Text('Toggle enabled / disabled state'),
            value: _enableFields,
            onChanged: (v) => setState(() => _enableFields = v),
          ),
          const Divider(height: 1),
          SwitchListTile(
            dense: true,
            title: const Text('Custom validator on Name'),
            subtitle: const Text('Requires at least 3 characters'),
            value: _useCustomValidator,
            onChanged: (v) => setState(() => _useCustomValidator = v),
          ),
        ],
      ),
    );
  }

  /// Informational note for the read-only section.
  Widget _readOnlyNote(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(
          context,
        ).colorScheme.secondaryContainer.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline,
            size: 16,
            color: Theme.of(context).colorScheme.secondary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'readOnly: true — cursor is shown but keyboard never opens.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSecondaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Live values display panel (I section).
  Widget _valuesPanel(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _valueRow('Full Name', _nameValue),
          const SizedBox(height: 10),
          _valueRow('Email', _emailValue),
          const SizedBox(height: 10),
          _valueRow('Bio', _bioValue),
          const SizedBox(height: 10),
          _valueRow('Search', _searchValue.join(', ').toString()),
          const SizedBox(height: 10),
          _valueRow('City', _capsValue),
          const SizedBox(height: 10),
          _valueRow('New Line', _lineValue),
        ],
      ),
    );
  }

  /// Single label + value row inside the values panel.
  Widget _valueRow(String label, String value) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 80,
          child: Text(
            '$label:',
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
            ),
          ),
        ),
        Expanded(
          child: SelectableText(
            (value.isEmpty) ? '—' : value,
            style: theme.textTheme.bodySmall?.copyWith(
              color: value.isEmpty
                  ? theme.colorScheme.onSurface.withValues(alpha: 0.35)
                  : theme.colorScheme.onSurface,
              fontStyle: value.isEmpty ? FontStyle.italic : FontStyle.normal,
            ),
          ),
        ),
      ],
    );
  }

  /// Informational note explaining what to test in the search section.
  Widget _searchTestNote(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(
          context,
        ).colorScheme.secondaryContainer.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline,
            size: 16,
            color: Theme.of(context).colorScheme.secondary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Type "ap" fast — spinner shows once, results appear ~1.3s later. '
              'Try typing then pressing Enter — it searches immediately, no wait.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSecondaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Displays the current fake search results as simple chips.
  Widget _searchResultsList(BuildContext context) {
    if (_searchResults.isEmpty) {
      return Text(
        'No results yet — type something above.',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          fontStyle: FontStyle.italic,
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
        ),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _searchResults
          .map((fruit) => Chip(label: Text(fruit)))
          .toList(),
    );
  }

  // ── Action handlers ──────────────────────────────────────────────────────

  void _validateAll() {
    final errors = [
      _nameKey.currentState?.validate(),
      _emailKey.currentState?.validate(),
      _bioKey.currentState?.validate(),
      _searchKey.currentState?.validate(),
      _capsKey.currentState?.validate(),
      _lineKey.currentState?.validate(),
    ];

    final allValid = errors.every((e) => e == null);

    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            allValid ? '✅ All fields valid!' : '❌ Fix errors and try again',
          ),
          backgroundColor: allValid
              ? Colors.green.shade700
              : Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _getValues() {
    final name = _nameKey.currentState?.value ?? '';
    final email = _emailKey.currentState?.value ?? '';
    final bio = _bioKey.currentState?.value ?? '';
    final icons = _searchKey.currentState?.value ?? '';
    final caps = _capsKey.currentState?.value ?? '';
    final ro = _readOnlyKey.currentState?.value ?? '';
    final line = _lineKey.currentState?.value ?? '';

    debugPrint('══════════════════════════════════════════════');
    debugPrint('  FIELD VALUES');
    debugPrint('  Full Name : "$name"');
    debugPrint('  Email     : "$email"');
    debugPrint('  Bio       : "$bio"');
    debugPrint('  Search    : "$icons"');
    debugPrint('  City      : "$caps"');
    debugPrint('  ReadOnly  : "$ro"');
    debugPrint('  Message (Newline)  : "$line"');
    debugPrint('══════════════════════════════════════════════');

    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        const SnackBar(
          content: Text('Values printed to debug console'),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
  }

  void _resetAll() {
    _nameKey.currentState?.reset();
    _emailKey.currentState?.reset();
    _bioKey.currentState?.reset();
    _searchKey.currentState?.reset();
    _capsKey.currentState?.reset();
    _lineKey.currentState?.reset();

    setState(() {
      _nameValue = '';
      _emailValue = '';
      _bioValue = '';
      _searchValue = [];
      _capsValue = '';
      _lineValue = '';
    });

    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        const SnackBar(
          content: Text('All fields reset'),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 1),
        ),
      );
  }
}
