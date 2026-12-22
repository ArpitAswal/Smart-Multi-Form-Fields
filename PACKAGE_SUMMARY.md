# PACKAGE_SUMMARY.md — Smart Form Field Package

## What Is This?

`smart_multi_form_fields` provides a Material form widget for text, password,
international phone numbers, OTP and PIN codes, dates, and typed selection. Developers pass a
concrete `SmartFieldConfig` to `SmartFormField`. The sealed configuration
hierarchy lets Dart check dispatcher coverage at compile time. A shared
field shell coordinates labels, focus, validation, error presentation, and
programmatic access.

---

## The Problem It Solves

Flutter applications often need consistent input behavior across forms. Teams may:

1. **Copy-paste `TextFormField` logic** across every screen — leading to inconsistent
   validation, different error styles, and duplicated keyboard/focus handling.

2. **Create separate custom widgets** per type (`PhoneField`, `OtpField`, etc.) — which
   drift apart in style, carry different APIs, and multiply maintenance burden.

3. **Mix third-party packages** per input type — causing dependency conflicts,
   inconsistent UX, and large `pubspec.yaml` bloat.

`smart_multi_form_fields` provides a shared API for these field types.

---

## Core Technical Decisions

### Sealed Configuration Hierarchy
Each field type has its own config class (`SmartTextConfig`, `SmartPasswordConfig`,
etc.) that contains **only** the properties relevant to that type.
The sealed base class guarantees exhaustive compile-time routing — the compiler
will error if a new field type is added without a corresponding dispatcher arm.

This eliminates the "one flat config with 50 optional fields" anti-pattern that
makes IDEs unusable and allows silent misconfiguration.

### Template Method Base Shell
`SmartBaseShell` renders label + error/helper text for every field type exactly once.
Subclasses provide the input with `buildFieldWidget` and may override state or
validation hooks. The shell provides a shared frame for labels and errors.

### Single Public Widget
Applications import the package entry point for `SmartFormField` and its
configs. The widget dispatches to a renderer based on the config's type.

---

## Key Features (Text, Password, Phone, OTP, Date, and Select)

### Text Field (`SmartTextConfig`)

| Feature | Details |
|---|---|
| Label | With optional red `*` for required fields |
| Hint text | Placeholder inside the field |
| Helper text | Instruction below the field (replaced by error when invalid) |
| Error text | Shown on blur or programmatic `validate()` call |
| Required validation | Built-in; no validator function needed |
| Custom validators | Chain of `String? Function(String?)` — first error wins |
| Min length | Validation constraint with automatic error message |
| Max length | Hard cap + live character counter (`45 / 100`) |
| Multiline mode | `maxLines > 1`; `minLines` reserves initial height |
| Auto-trim | Leading/trailing whitespace stripped before validation |
| Auto-capitalize words | `CapitalizeFormatter` applied — "john doe" → "John Doe" |
| Input formatters | Composable `TextInputFormatter` list |
| Keyboard type | `TextInputType.text / emailAddress / number / url / …` |
| Text input action | Smart default: `next` when `nextFocusNode` is set |
| Focus traversal | `nextFocusNode` moves focus on submit |
| Prefix icon | Left-side icon with consistent padding |
| Suffix icon | Right-side icon with optional tap callback |
| Read-only mode | Visible, focusable, but not editable |
| Disabled state | Dimmed, not focusable, not editable |
| Autofocus | Keyboard opens immediately on first build |
| Autofill hints | Password-manager / browser autofill integration |
| Custom label style | Override typography for this field's label |
| Custom input style | Override typography for typed text |
| `onChanged` callback | Fires on every keystroke |
| `onSubmitted` callback | Fires on keyboard submit action |
| Programmatic validate | `key.currentState?.validate()` → `String?` |
| Programmatic value | `key.currentState?.value` → trimmed `String` |
| Programmatic reset | `key.currentState?.reset()` → clears + removes error |
| External error | `key.currentState?.setError('Server error')` |
| Dark/light mode | All colours from `Theme.of(context).colorScheme` |
| External controller | `controller` property, optional, same pattern as `focusNode` — dev owns it if provided |
| App-wide theming | Automatically matches your app's existing theme (light/dark); respects any styling you've already set up; override any individual field when needed |
| Search preset | `SmartTextConfig.search()` — debounce, async race-safety, auto-clear, loading spinner |

### Password Field (`SmartPasswordConfig`)

| Feature | Details |
|---|---|
| Visibility toggle | Built-in eye icon (`showToggleIcon: true`) with accessibility tooltips |
| Custom toggle icon | Developer-supplied widget builder (`toggleIconBuilder`) |
| Obscuring character | Select custom mask symbol (`obscuringCharacter: '*'`) |
| Strength meter | Animated 4-segment color-coded strength bar (`SmartStrengthMeter`) |
| Default scoring | After the minimum length, one through four character categories map to Weak, Fair, Strong, and Very Strong. Common passwords are not detected. |
| Min length baseline | Passwords shorter than `minPasswordLength` remain `Weak` until threshold met |
| Complexity rules | Opt-in boolean flags (`requireUppercase`, `requireLowercase`, `requireDigit`, `requireSpecialChar`) |
| Confirm password match | Real-time exact string match validation via `confirmPasswordController` |
| Custom strength scorer | Developer-supplied algorithm callback (`customStrengthScorer`) |
| Custom strength UI | Developer-supplied strength bar widget builder (`strengthMeterBuilder`) |
| Performance compiled regex | Compiled `static final` RegExp patterns preventing keystroke garbage collection allocations |

### Phone Field (`SmartPhoneConfig`)

| Feature | Details |
|---|---|
| Country picker | Flag + dial code, tap to open searchable country list (powered internally by `intl_phone_field_v2` — never imported by consumers) |
| Required starting country | `defaultCountryCode` — deliberately required, not auto-detected (device locale is not a reliable proxy for actual location) |
| Real validation | Per-country format checking via `phone_numbers_parser` (libphonenumber-derived), not just digit counts |
| E.164 output | `.value` always returns the full international format, e.g. `+919876543210` |
| Country-agnostic custom validators | `validators` receive the raw national number only, no dial code to strip yourself |
| Country-change callback | `onCountryChanged(isoCode, dialCode)` — plain strings, no third-party types leaked |
| Custom error message | `invalidNumberMessage` override |
| Dropdown icon toggle | `showDropdownIcon` — flag remains tappable either way |
| Spacing control | `flagsButtonPadding` / `flagsButtonMargin` |
| Live re-validation | `validateMode` (`AutovalidateMode`) |
| Unified error UI | Same single-source-of-truth error rendering as Text/Password — the underlying picker's own error text is fully suppressed |

### OTP / PIN Field (`SmartOtpConfig`)

| Feature | Details |
|---|---|
| Adaptive editor | Six boxes by default, with a regular text input when cells would be too small |
| Platform autofill | `AutofillHints.oneTimeCode` requests suggestions from the platform |
| Paste and controller input | Numeric strings preserve leading zeroes. Invalid or overlong paste is rejected in full. Apps can assign a code to their own controller. |
| PIN preset | `SmartOtpConfig.pin()` defaults to four masked digits with SMS autofill off |
| Validated submission | Keyboard and optional automatic submission share required, numeric, length, and custom checks |
| Completion callback | `onCompleted` reports a new complete code, including a replacement of a previous full code |
| App verification | The app decides whether a submitted code is valid and may show a rejection with `setError()` |
| Box color overrides | `enabledBorderColor`, `focusedBorderColor`, `errorBorderColor` — same field → app theme → package default resolution as the rest of the package |
| Custom active-box cursor | Native OS cursor suppressed; a custom animated cursor renders inside the currently focused box instead |

---

### Date Field (`SmartDateConfig`)

Use a single date for birthdays, appointments, or deadlines. Use a range for
bookings, absences, or reports that use an inclusive start and end date.

| Feature | Details |
|---|---|
| Single date | `SmartDateConfig(...)` selects one calendar day and reports it through `onDateChanged` as `DateTime?`. |
| Date range | `SmartDateConfig.range(...)` selects an inclusive interval and reports it through `onRangeChanged` as `DateTimeRange<DateTime>?`. |
| Date bounds | `firstDate` and `lastDate` define an inclusive selection window. |
| Availability | `selectableDayPredicate` can restrict selection to weekdays or omit specific dates. Every date in a range must pass the predicate. |
| Picker entry mode | `initialEntryMode` opens the Material picker in calendar or text entry mode. |
| Slash insertion | `autoFormatDateInput` inserts slashes during single-date entry for supported month-first and day-first locales. |
| Display formatting | `dateFormatter` formats each selected date for display. Input parsing still follows the app's Material locale. |
| Initial selection | `initialDate` or `initialDateRange` seeds the field. Cancel preserves the current selection. |
| Validation | `isRequired` and availability checks run before `dateValidator` or `rangeValidator`. Use `validateMode` to control when errors appear. |
| Clear or reset | `showClearButton` adds a clear action. Calling `reset()` also empties the field. The typed callback receives `null` when a selection is cleared. |
| Form value | `GlobalKey<SmartBaseShellState>.currentState?.value` returns `yyyy-MM-dd` for a single date, `yyyy-MM-dd/yyyy-MM-dd` for a range, or an empty string. |

For a birth date, the maximum allowed day is today. The input opens in text
entry and inserts slashes where the app locale supports it.

```dart
SmartFormField(
  config: SmartDateConfig(
    label: 'Date of birth',
    firstDate: DateTime(1900),
    lastDate: DateTime.now(),
    isRequired: true,
    initialEntryMode: DatePickerEntryMode.input,
    autoFormatDateInput: true,
    onDateChanged: (date) => selectedBirthday = date,
  ),
)
```

For a booking range, a closure blocks the entire selection if it falls
between check-in and check-out. A typed validator can apply additional rules
such as requiring an overnight stay.

```dart
final closedDay = DateTime(2027, 1, 15);

SmartFormField(
  config: SmartDateConfig.range(
    label: 'Stay dates',
    firstDate: DateTime(2027, 1, 1),
    lastDate: DateTime(2027, 12, 31),
    selectableDayPredicate: (day) => !DateUtils.isSameDay(day, closedDay),
    rangeValidator: (range) =>
        range != null && DateUtils.isSameDay(range.start, range.end)
            ? 'Choose a stay of at least one night'
            : null,
    showClearButton: true,
    onRangeChanged: (range) => selectedStay = range,
  ),
)
```

Values represent calendar days. The application handles time-of-day and
time-zone requirements.

---

### Select Field (`SmartSelectConfig<T>`)

`SmartSelectConfig<T>` provides typed single selection from local items, remote
search results, and app-supplied recent items in version 1.5.0.

| Feature | Details |
|---|---|
| Typed selection | `itemLabel` displays an item and `itemId` supplies the stable form value. `onSelected` and `SmartSelectController<T>` expose the typed object. |
| Local search | `items` are filtered by label. `isCaseSensitive` controls local filtering and exact typed matching. |
| Remote search | `search`, `debounce`, and `minQueryLength` manage app-provided asynchronous results. Stale responses are ignored. |
| Combined results | Matching local items and remote results merge by ID. Local items take precedence when IDs repeat. |
| Recent items | `recentItems` are supplied and persisted by the app. They appear first when the menu opens with an empty query. |
| Selection validation | A unique, enabled exact typed label can resolve to an option. Unknown text fails validation. Initial and controlled values must match an available enabled item by ID. |
| Custom rules and rows | `isItemEnabled`, `selectionValidator`, and `itemBuilder` control availability, business validation, and suggestion appearance. |
| Controlled choice | `searchable: false` prevents typing. `initialSelection` or a caller-owned `selectionController` supplies a value. |
| Presentation | The arrow toggles the options; `showClearButton` controls clearing. `menuSpacing` sets the panel gap and defaults to 4 logical pixels. |
| Search states | The field displays loading, empty, and retryable error states. The host owns network requests and history. |

A local country selection returns a stable code while displaying the country
name. Validation and value access use the common field state.

```dart
final countryKey = GlobalKey<SmartBaseShellState>();

SmartFormField(
  key: countryKey,
  config: SmartSelectConfig<String>(
    label: 'Country',
    isRequired: true,
    items: const ['India', 'Japan'],
    itemId: (country) => country == 'India' ? 'IN' : 'JP',
    itemLabel: (country) => country,
  ),
)
```

For remote-only search, pass an empty `items` list and provide `search`. For a
known remote initial value, supply its item in `items` or `recentItems` so it
can be validated. The [Select demo](example/lib/screens/select_demo_screen.dart)
shows local, remote, and combined search, focus and styles, and controlled
selection. Detailed properties and limitations are in [README.md](README.md).

---

## Architecture at a glance

The public widget dispatches sealed configurations to field renderers that
share a common shell. See [ARCHITECTURE.md](ARCHITECTURE.md) for the source
structure, dependencies, and design decisions.

---

## Release history

| Config | Introduced |
| --- | --- |
| `SmartTextConfig` | 1.0.0 |
| `SmartPasswordConfig` | 1.1.0 |
| `SmartPhoneConfig` | 1.2.0 |
| `SmartOtpConfig` | 1.3.0 |
| `SmartDateConfig` | 1.4.0 |
| `SmartSelectConfig<T>` | 1.5.0 |

The phone field uses `intl_phone_field_v2` for country selection and
`phone_numbers_parser` for validation. The Date field uses Flutter Material
localization. The example app and tests use Flutter's localization SDK package.

---

## How to Use

```dart
import 'package:smart_multi_form_fields/smart_multi_form_fields.dart';

// 1. Text Field Example
final _nameKey = GlobalKey<SmartBaseShellState>();

SmartFormField(
  key: _nameKey,
  config: SmartTextConfig(
    label: 'Full Name',
    hint: 'Enter your name',
    isRequired: true,
    autoCapitalizeWords: true,
    validators: [
      (v) => v != null && v.length < 3 ? 'Name must be at least 3 characters' : null,
    ],
  ),
);

// 2. Password Field Example with Strength Meter
final _passwordKey = GlobalKey<SmartBaseShellState>();

SmartFormField(
  key: _passwordKey,
  config: SmartPasswordConfig(
    label: 'Password',
    hint: 'Enter your password',
    isRequired: true,
    minPasswordLength: 8,
    showStrengthMeter: true,
  ),
);

// 3. Phone Field Example
final _phoneKey = GlobalKey<SmartBaseShellState>();

SmartFormField(
key: _phoneKey,
config: SmartPhoneConfig(
label: 'Phone Number',
defaultCountryCode: 'IN', // required — your app's primary market
isRequired: true,
helperText: 'Enter a valid mobile number',
),
);

// Value is always full E.164 format:
final phone = _phoneKey.currentState?.value; // "+919876543210"

// 4. OTP Field Example
final _otpKey = GlobalKey<SmartBaseShellState>();

SmartFormField(
key: _otpKey,
config: SmartOtpConfig(
label: 'Verification Code',
isRequired: true,
autoSubmit: true,
onSubmitted: (code) => verifyOtp(code),
),
);

// If your app intercepts the SMS itself (e.g. via SMS Retriever API),
// just feed it into a controller you provided — the boxes update
// automatically and autoSubmit (if enabled) fires:
final _otpController = TextEditingController();
// ... elsewhere, once your app reads the SMS:
_otpController.text = '012345';

// 5. Date Field Example
final _dateKey = GlobalKey<SmartBaseShellState>();

SmartFormField(
  key: _dateKey,
  config: SmartDateConfig(
    label: 'Date of birth',
    firstDate: DateTime(1900),
    lastDate: DateTime.now(),
    isRequired: true,
    initialEntryMode: DatePickerEntryMode.input,
    autoFormatDateInput: true,
    onDateChanged: (date) => selectedBirthday = date,
  ),
);

// For a date range, use SmartDateConfig.range(...):
SmartFormField(
  config: SmartDateConfig.range(
    label: 'Stay dates',
    firstDate: DateTime(2027, 1, 1),
    lastDate: DateTime(2027, 12, 31),
    showClearButton: true,
    onRangeChanged: (range) => selectedStay = range,
  ),
);

// Value is yyyy-MM-dd for single dates, or yyyy-MM-dd/yyyy-MM-dd for ranges:
final birthDate = _dateKey.currentState?.value; // e.g. "2000-05-14"

// 6. Select Field Example
final _countryKey = GlobalKey<SmartBaseShellState>();

SmartFormField(
  key: _countryKey,
  config: SmartSelectConfig<String>(
    label: 'Country',
    hint: 'Choose a country',
    isRequired: true,
    items: const ['India', 'Japan'],
    itemId: (country) => country == 'India' ? 'IN' : 'JP',
    itemLabel: (country) => country,
    onSelected: (country) {
      // Update application state with the selected country.
    },
  ),
);

// Validate before reading the selected ID.
final countryState = _countryKey.currentState;
if (countryState != null && countryState.validate() == null) {
  final countryId = countryState.value; // e.g. "IN"
}

// 7. Programmatic Validation on Submit
void _onSubmit() {
  final nameError = _nameKey.currentState?.validate();
  final passwordError = _passwordKey.currentState?.validate();
  if (nameError == null && passwordError == null) {
    final name = _nameKey.currentState?.value;
    final password = _passwordKey.currentState?.value;
    // proceed
  }
}
```

---

## Testing the Example App

```bash
flutter pub get
flutter run -t example/lib/main.dart
```

Open **All Demos** from the home screen. The OTP Field demo covers typing,
paste, manual verification, controller-driven auto-submit, retry, PIN masking,
focus traversal, and the narrow layout. The Date demo covers localized typing,
weekday appointments, and a booking range with a closure date.
