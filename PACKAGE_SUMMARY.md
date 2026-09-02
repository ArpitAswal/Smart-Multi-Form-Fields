# PACKAGE_SUMMARY.md — Smart Form Field Package

## What Is This?

`smart_multi_form_fields` is a production-grade Flutter package that provides a **single,
reusable form field widget** capable of rendering any common input type — text,
password, phone, OTP, date, dropdown, or file — through a clean, type-safe API.

Developers use **one widget** (`SmartFormField`) and supply a **typed configuration
object** to specify the desired behaviour. The package routes internally to the
correct renderer. The developer never needs to know or import anything else.

---

## The Problem It Solves

Most Flutter apps contain 10–20 forms. Without a package like this, teams typically:

1. **Copy-paste `TextFormField` logic** across every screen — leading to inconsistent
   validation, different error styles, and duplicated keyboard/focus handling.

2. **Create separate custom widgets** per type (`PhoneField`, `OtpField`, etc.) — which
   drift apart in style, carry different APIs, and multiply maintenance burden.

3. **Mix third-party packages** per input type — causing dependency conflicts,
   inconsistent UX, and large `pubspec.yaml` bloat.

`smart_multi_form_fields` replaces all of that with a single, consistent API.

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
Subclasses override a single method (`buildFieldWidget`) to provide their specific
input widget. This guarantees visual consistency with zero duplication.

### Single Public Widget
`SmartFormField` is the only widget a developer imports.
It is a thin dispatcher — it accepts a sealed config and delegates to the correct
implementation. All implementation detail is package-internal.

---

## Key Features (Phases 1–4 — Text, Password, Phone & OTP Fields)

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
| Segmented boxes | Default 6, configurable via `length` — built entirely on Flutter's own `TextField`, no third-party dependency |
| SMS/platform autofill | `AutofillHints.oneTimeCode` (`enableSmsAutofill`) — native iOS support, standard Android autofill hint |
| Zero-touch interception ready | Since the field still accepts an external `controller`, an app doing its own SMS reading can assign `controller.text = code` and the boxes update automatically |
| PIN-style masking | `obscureText` + `obscuringCharacter` |
| Auto-submit | `autoSubmit` — treats code completion as submission, auto-dismisses keyboard |
| Completion callback | `onCompleted` — fires once per completion |
| Consistent validation | Custom messages via the same `validators: [...]` list used by every other field — no OTP-specific message property |
| Box color overrides | `enabledBorderColor`, `focusedBorderColor`, `errorBorderColor` — same field → app theme → package default resolution as the rest of the package |
| Custom active-box cursor | Native OS cursor suppressed; a custom animated cursor renders inside the currently focused box instead |

---

## Architecture at a Glance

```
smart_multi_form_fields/
│
├── lib/
│   ├── smart_multi_form_fields.dart        ← BARREL EXPORT (only public surface)
│   │
│   └── src/ (package-internal, not exported)
│       │
│       ├── core/
│       │   ├── enums/
│       │   │   └── smart_field_type.dart
│       │   ├── constants/
│       │   │   └── smart_constants.dart       (k-prefixed constants only)
│       │   ├── extensions/
│       │   │   └── string_extensions.dart     (.isValidEmail, .isNumeric, etc)
│       │   └── utils/
│       │       └── validators.dart            (SmartValidators utility)
│       │
│       ├── config/                            (SEALED HIERARCHY)
│       │   ├── smart_field_config.dart        (sealed base)
│       │   ├── smart_text_config.dart
│       │   ├── smart_password_config.dart
│       │   ├── smart_phone_config.dart
│       │   ├── smart_otp_config.dart
│       │   ├── smart_date_config.dart
│       │   ├── smart_dropdown_config.dart
│       │   └── smart_file_config.dart
│       │
│       ├── widgets/
│       │   ├── smart_form_field.dart          (the dispatcher)
│       │   ├── base/
│       │   │   ├── smart_base_shell.dart      (template method base)
│       │   │   └── smart_strength_meter.dart  (animated strength bar)
│       │   └── fields/                        (implementations)
│       │       ├── smart_text_field_impl.dart
│       │       ├── smart_password_field_impl.dart
│       │       ├── smart_phone_field_impl.dart
│       │       ├── smart_otp_field_impl.dart
│       │       ├── smart_date_field_impl.dart
│       │       ├── smart_dropdown_field_impl.dart
│       │       └── smart_file_field_impl.dart
│       │
│       └── formatters/                        (TextInputFormatters)
│           ├── capitalize_formatter.dart
│           └── digit_only_formatter.dart
│
├── example/
│   └── lib/
│       ├── main.dart
│       └── screens/
│           ├── home_screen.dart
│           ├── text_demo_screen.dart
│           ├── password_demo_screen.dart
│           ├── phone_demo_screen.dart
│           ├── otp_demo_screen.dart
│           ├── date_demo_screen.dart
│           ├── dropdown_demo_screen.dart
│           └── file_demo_screen.dart
│
├── PROGRESS.md                      (tracking document)
├── ARCHITECTURE.md                  (design principles & rules)
├── AGENTS.md                        (AI working rules)
├── PACKAGE_SUMMARY.md               (overview)
├── pubspec.yaml
└── README.md
```

---

## Roadmap

| Phase | Milestone | Status                                                 |
|---|---|--------------------------------------------------------|
| 1 | Architecture + Text Field | ✅ Complete                                             |
| 2 | Password Field | ✅ Complete                                             |
| 3 | Phone Field | ✅ Complete                                             |
| 4 | OTP Field | ✅ Complete                                              |
| 5 | Date / Time Picker | ⏳ Next — not started                                              |
| 6 | Searchable Dropdown | ⏳ Planned                                              |
| 7 | File / Image Picker | ⏳ Planned                                              |
| 8 | Theme polish | 🔲 Core already done in Phase 1                        |
| 9 | Localization | 🔲 Not started — package strings still hardcoded English |
| 10 | Form-level controller | 🔲 Not started                                         |

---

## Dependencies

Phases 1–2 require **no external dependencies** — Flutter built-ins only.

Phase 3 (Phone) adds two dependencies, both MIT-licensed, package-internal only (never exposed to consumers):
- `intl_phone_field_v2` — country picker UI (maintained fork; the original `intl_phone_field` was showing signs of going unmaintained)
- `phone_numbers_parser` — real per-country phone number validation

Future phases will add:
- `intl` (Phase 5 — date formatting)
- `image_picker` + `file_picker` (Phase 7 — file attachments)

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
onCompleted: (code) => print('User finished typing: $code'),
onSubmitted: (code) => verifyOtp(code),
),
);

// If your app intercepts the SMS itself (e.g. via SMS Retriever API),
// just feed it into a controller you provided — the boxes update
// automatically and autoSubmit (if enabled) fires:
final _otpController = TextEditingController();
// ... elsewhere, once your app reads the SMS:
_otpController.text = '482913';

// 5. Programmatic Validation on Submit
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
cd example
flutter pub get
flutter run
```

Navigate to **Text Field Demo** or **Password Field Demo** from the home screen to test all Phase 1 & 2 features interactively.
