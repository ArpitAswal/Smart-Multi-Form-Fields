# Smart Form Field (`smart_multi_form_fields`)

`smart_multi_form_fields` is a Flutter library for composing Material forms
through a single widget, `SmartFormField`. Its sealed `SmartFieldConfig`
hierarchy gives each input a type-specific API. Dart checks that the
pattern-matching dispatcher handles every configuration at compile time.
A shared field shell handles labels, focus, validation, and error
presentation.

The package provides text input with debounced search, password strength and
confirmation, country-aware phone validation with E.164 output, segmented
OTP and PIN input, calendar date and range selection, and typed option selection. Fields integrate
with the app's Material theme and expose a common API for reading, validating,
and resetting values.

---

## Implementation Status

| Type | Config | Introduced | Status |
|---|---|---|---|
| Text | `SmartTextConfig` | 1.0.0 | Complete |
| Password | `SmartPasswordConfig` | 1.1.0 | Complete |
| Phone | `SmartPhoneConfig` | 1.2.0 | Complete |
| OTP / PIN | `SmartOtpConfig` | 1.3.0 | Improved in 1.4.0 |
| Date and date range | `SmartDateConfig` | 1.4.0 | Complete |
| Selection and suggestions | `SmartSelectConfig<T>` | 1.5.0 | Complete |

---

## Features

- 📱 **Supported Platforms**: **Android** and **iOS**.
- 🎯 **Single Public Widget**: `SmartFormField(config: ...)` for every input type.
- 🔒 **Type-Safe Sealed Configs**: `SmartFieldConfig` is sealed — compile-time safety, zero dead properties.
- 🛡️ **Built-in Validation**: Required check, `minLength`, `maxLength`, custom validator chain (`SmartValidators.email`).
- 🔑 **Password Strength & Custom Scoring**: Animated 4-segment strength meter, custom scoring algorithms, custom meter UI, obscuring character selection (`•`, `*`), custom eye icons.
- 🔄 **Confirm Password Matching**: Real-time exact string match validation via `confirmPasswordController`.
- ✍️ **Formatting & Capitalization**: `autoCapitalizeWords`, custom `inputFormatters`, auto-trimming.
- 🔌 **External Controller**: Text-based fields accept an optional controller and dispose of controllers they create.
- 🎨 **Automatic Theming**: Seamlessly inherits app `InputDecorationTheme` and light/dark `ColorScheme`.
- ☎️ **Phone Field with Real Validation**: Country-code picker with flags, `libphonenumber`-derived per-country format validation, and E.164-formatted output — no manual dial-code string manipulation needed.
- ⏱ **Debounced & Async Search**: `SmartTextConfig.search()` with race-condition-safe async execution.
- 🔑 **Programmatic Control**: Validate, reset, read values via `GlobalKey<SmartBaseShellState>`.
- 🔢 **OTP / PIN Field**: Numeric codes with paste, platform autofill suggestions, a masked PIN preset, adaptive layout, and validated auto-submit. The OTP field adds no dependencies.
- 📅 **Date Field**: Single dates and inclusive ranges with Material pickers, date bounds, and custom availability rules.
- 🔎 **Select Field**: Local and asynchronous single selection with typed values, validation, and app-supplied recent items.

---

## Installation

```yaml
dependencies:
  smart_multi_form_fields: ^1.5.0
```

---

## Usage Examples & Previews

```dart
import 'package:smart_multi_form_fields/smart_multi_form_fields.dart';
```

---

### Section 1: Text Input (`SmartTextConfig`)

#### SmartTextField Previews

| Basic Text & Email Validation | Bio Multiline & Character Counter |
|:---:|:---:|
| <img src="https://raw.githubusercontent.com/ArpitAswal/Smart-Multi-Form-Fields/main/assets/basic_text_email_validation.png" alt="Text Field Demo 1" width="300"> | <img src="https://raw.githubusercontent.com/ArpitAswal/Smart-Multi-Form-Fields/main/assets/text_multiline_character_counter.png" alt="Text Field Demo 2" width="300"> |

#### 1. Basic Text Input & Validation

```dart
SmartFormField(
  config: SmartTextConfig(
    label: 'Full Name',
    hint: 'John Doe',
    isRequired: true,
    autoCapitalizeWords: true,
    prefixIcon: const Icon(Icons.person),
    validators: [
      (value) => value!.length < 3 ? 'Name must be at least 3 characters' : null,
    ],
  ),
)
```

#### 2. Email Field with Built-in Validator

```dart
SmartFormField(
  config: SmartTextConfig(
    label: 'Email Address',
    hint: 'user@example.com',
    isRequired: true,
    validators: [SmartValidators.email],
    prefixIcon: const Icon(Icons.email),
  ),
)
```

#### 3. Multiline & Character Counter (Bio / Notes)

```dart
SmartFormField(
  config: SmartTextConfig(
    label: 'Bio',
    hint: 'Write a short bio...',
    minLength: 10,
    maxLength: 200,
    maxLines: 4,
    minLines: 2,
    prefixIcon: const Icon(Icons.info),
  ),
)
```

#### 4. Auto-Clear Button & Icons

```dart
SmartFormField(
  config: SmartTextConfig(
    label: 'Address',
    hint: 'Enter your address',
    showClearButton: true, // Auto-shows (×) clear icon when non-empty
    prefixIcon: const Icon(Icons.location_on),
  ),
)
```

#### 5. Async Search Field with Debounce

```dart
SmartFormField(
  config: SmartTextConfig.search(
    label: 'Search Products',
    hint: 'Type product name...',
    debounce: const Duration(milliseconds: 400),
    onSearchAsync: (query, isCurrent) async {
      final results = await myApi.searchProducts(query);
      if (isCurrent()) { // Ensures older, slower API responses don't overwrite newer results
        setState(() => _searchResults = results);
      }
    },
  ),
)
```

#### 6. External Controller & Focus Traversal

```dart
final _nameController = TextEditingController();
final _nextFocus = FocusNode();

SmartFormField(
  config: SmartTextConfig(
    label: 'First Name',
    controller: _nameController,
    nextFocusNode: _nextFocus,
    textInputAction: TextInputAction.next,
  ),
)

// Read or pre-fill value anytime:
_nameController.text = 'Pre-filled';
```

#### 7. Programmatic Validation via `GlobalKey`

```dart
final _formKey = GlobalKey<SmartBaseShellState>();

SmartFormField(
  key: _formKey,
  config: SmartTextConfig(label: 'Username', isRequired: true),
)

// On submit button click:
void onSubmit() {
  final error = _formKey.currentState?.validate();
  if (error == null) {
    final value = _formKey.currentState?.value;
    print('Valid value: $value');
  }
}
```

---

### Section 2: Password Input (`SmartPasswordConfig`)

#### SmartPasswordField Previews

| Strength Meter & Custom Policy | Custom Validators & Live Values Card |
|:---:|:---:|
| <img src="https://raw.githubusercontent.com/ArpitAswal/Smart-Multi-Form-Fields/main/assets/strength_meter.png" alt="Password Field Demo 1" width="300"> | <img src="https://raw.githubusercontent.com/ArpitAswal/Smart-Multi-Form-Fields/main/assets/custom_password_validators.png" alt="Password Field Demo 2" width="300"> |

#### 1. Password with Strength Meter

The default scorer requires `minPasswordLength` first, then counts lowercase,
uppercase, digits, and the recognized special characters
`!@#$%^&*(),.?":{}|<>`. It reports one category as Weak, two as Fair,
three as Strong, and four as Very Strong. The four levels fill one through
four segments respectively. An empty field shows no filled segments.

For example, `abcdefgh` is Weak, `abcdefgh1` is Fair, `Abcdefgh1`
is Strong, and `Abcdefgh1!` is Very Strong. This is a character-category
indicator and does not detect common or predictable passwords. Use
`customStrengthScorer` for a policy or a more detailed strength estimator.

```dart
SmartFormField(
  config: SmartPasswordConfig(
    label: 'Password',
    hint: 'Enter your password',
    isRequired: true,
    minPasswordLength: 8,
    showStrengthMeter: true, // Animated 4-segment strength bar
  ),
)
```

#### 2. Strict Password with Complexity Rules

```dart
SmartFormField(
  config: SmartPasswordConfig(
    label: 'Strong Password',
    isRequired: true,
    minPasswordLength: 8,
    requireUppercase: true,   // Must include A-Z
    requireLowercase: true,   // Must include a-z
    requireDigit: true,       // Must include 0-9
    requireSpecialChar: true, // Must include !@#$%^&*
  ),
)
```

#### 3. Confirm Password Match Validation

```dart
final _passwordController = TextEditingController();

// Original password field
SmartFormField(
  config: SmartPasswordConfig(
    label: 'Password',
    controller: _passwordController,
    isRequired: true,
  ),
)

// Confirm password field — compares value against original field
SmartFormField(
  config: SmartPasswordConfig(
    label: 'Confirm Password',
    confirmPasswordController: _passwordController,
    confirmMismatchMessage: 'Passwords do not match',
    showStrengthMeter: false,
    isRequired: true,
  ),
)
```

#### 4. Custom Obscuring Character & Custom Toggle Icon

```dart
SmartFormField(
  config: SmartPasswordConfig(
    label: 'Custom Password',
    obscuringCharacter: '*', // Mask symbol (* instead of default •)
    toggleIconBuilder: (isObscured) => Icon(
      isObscured ? Icons.lock_outline : Icons.lock_open_outlined,
      color: Colors.blue,
      size: 20,
    ),
  ),
)
```

#### 5. Custom Strength Scorer & Custom Strength UI Builder

```dart
SmartFormField(
  config: SmartPasswordConfig(
    label: 'Custom Policy Password',
    // Custom scoring algorithm
    customStrengthScorer: (password, minLength) {
      if (password.length < minLength) return PasswordStrength.weak;
      if (password.contains('123456')) return PasswordStrength.weak;
      return PasswordStrengthScorer.score(password, minLength: minLength);
    },
    // Custom strength meter UI replacement
    strengthMeterBuilder: (context, strength) {
      return Text('Strength: ${strength.label}', style: TextStyle(color: strength.color));
    },
  ),
)
```

### Section 3: Phone Input (`SmartPhoneConfig`)

#### SmartPhoneField Previews

| Phone Field Implementation | Validation & Selection |
|:---:|:---:|
| <img src="https://raw.githubusercontent.com/ArpitAswal/Smart-Multi-Form-Fields/main/assets/phone_field.png" alt="Phone Field Demo 1" width="300"> | <img src="https://raw.githubusercontent.com/ArpitAswal/Smart-Multi-Form-Fields/main/assets/custom_flag_phone.png" alt="Phone Field Demo 2" width="300"> |

#### 1. Basic Phone Field

```dart
SmartFormField(
  config: SmartPhoneConfig(
    label: 'Phone Number',
    defaultCountryCode: 'IN', // required — pick your app's primary market
    isRequired: true,
    helperText: 'We\'ll text you a verification code',
  ),
)
```

#### 2. Custom Error Message & Country Change Callback

```dart
SmartFormField(
  config: SmartPhoneConfig(
    label: 'Phone Number',
    defaultCountryCode: 'GB',
    invalidNumberMessage: 'That doesn\'t look like a valid number',
    onCountryChanged: (isoCode, dialCode) {
      print('User switched to $isoCode ($dialCode)');
    },
  ),
)
```

#### 3. Getting the Full E.164 Value

```dart
final _phoneKey = GlobalKey<SmartBaseShellState>();

SmartFormField(
  key: _phoneKey,
  config: SmartPhoneConfig(label: 'Phone', defaultCountryCode: 'US'),
)

// Always returns the full international format, e.g. "+14155551234":
final phone = _phoneKey.currentState?.value;
```

**Important:** `defaultCountryCode` is required by design — this package does not attempt to auto-detect a user's country from device locale, since a phone's display-language setting is not a reliable proxy for actual location. Set it to whichever country your app primarily targets; users elsewhere can switch via the flag picker at any time.

### Section 4: OTP / PIN Input (`SmartOtpConfig`)

| Manual OTP verification | Simulated autofill and auto-submit |
|:---:|:---:|
| <img src="https://raw.githubusercontent.com/ArpitAswal/Smart-Multi-Form-Fields/main/assets/basic_otp_code.png" alt="Manual OTP verification" width="300"> | <img src="https://raw.githubusercontent.com/ArpitAswal/Smart-Multi-Form-Fields/main/assets/autofill_code.png" alt="Simulated autofill and auto-submit" width="300"> |

Open **All Demos → OTP Field** in the [example app](example/lib/screens/otp_demo_screen.dart)
to try manual verification, a rejected code and retry, simulated autofill, a
masked PIN, custom validation and colors, and the narrow layout.

The field accepts digits `0–9` and keeps the code as a string, including any
leading zeroes. Paste accepts an exact or partial numeric value within the
configured length. A paste that would insert invalid characters or exceed the
length is rejected in full. The editor uses a single input area when there is
insufficient room for readable boxes.

#### 1. Basic 6-Digit OTP

```dart
SmartFormField(
  config: SmartOtpConfig(
    label: 'Verification Code',
    helperText: 'Sent to your phone via SMS',
    isRequired: true,
    onSubmitted: verifyOtp,
  ),
)
```

The keyboard action validates before it calls `onSubmitted`. For a separate
Verify button, use a `GlobalKey<SmartBaseShellState>` to call `validate()`
and read `value`. The app can show a rejected code with `setError()` and
prepare for a new attempt with `reset()`.

#### 2. Auto-Submit on Completion

```dart
SmartFormField(
  config: SmartOtpConfig(
    label: 'Verification Code',
    autoSubmit: true,
    onSubmitted: (code) => verifyOtp(code),
  ),
)
```

For a completed input, `onChanged` reports the edit and `onCompleted` reports
that the code has the expected shape. With `autoSubmit: true`, `onSubmitted`
then runs once per accepted edit after required, digit, length, and custom
validation. The app still verifies the code and decides when to resend it.

#### 3. 4-Digit PIN, Masked

```dart
SmartFormField(
  config: SmartOtpConfig.pin(
    label: 'Enter PIN',
    isRequired: true,
    obscuringCharacter: '*',
    onSubmitted: verifyPin,
  ),
)
```

#### 4. Native autofill and caller-supplied codes

The OTP field uses Flutter's `AutofillHints.oneTimeCode` by default. The
device's autofill service decides whether to suggest a code. If your app
receives a code from another source, assign it to a caller-owned controller:

```dart
final _otpController = TextEditingController();

SmartFormField(
  config: SmartOtpConfig(
    label: 'Verification Code',
    controller: _otpController,
    autoSubmit: true,
    onSubmitted: verifyOtp,
  ),
)

// Elsewhere, once your app's SMS listener receives the code:
_otpController.text = '012345';
```

Controller writes bypass Flutter's input formatters. The field checks digits
and exact length before completing or submitting, and `validate()` can report
invalid controller data. Invalid values remain visible in the boxes, and extra
characters can be inspected by scrolling horizontally. An initially populated controller displays its value
without submitting. Dispose of the controller when your screen is disposed.

#### 5. Custom Box Colors

```dart
SmartFormField(
  config: SmartOtpConfig(
    label: 'Verification Code',
    enabledBorderColor: Colors.grey,
    focusedBorderColor: Colors.deepPurple,
    errorBorderColor: Colors.redAccent,
  ),
)
```

---

### Section 5: Calendar dates and ranges (`SmartDateConfig`)

| Date field and selected range | Range picker |
|:---:|:---:|
| <img src="https://raw.githubusercontent.com/ArpitAswal/Smart-Multi-Form-Fields/main/assets/date_field_demo.png" alt="Date field and selected range" width="300"> | <img src="https://raw.githubusercontent.com/ArpitAswal/Smart-Multi-Form-Fields/main/assets/date_range_picker.png" alt="Range picker" width="300"> |

#### 1. Select a single date within bounds

Use `SmartDateConfig(...)` for a calendar date such as a birthday. Set
`firstDate` and `lastDate` to define the inclusive selection window.

```dart
SmartFormField(
  config: SmartDateConfig(
    label: 'Date of birth',
    isRequired: true,
    firstDate: DateTime(1900),
    lastDate: DateTime.now(),
    onDateChanged: (date) => selectedBirthday = date,
  ),
)
```

#### 2. Open with localized typed entry

Set `initialEntryMode` to open the text dialog. Enable `autoFormatDateInput`
to insert slashes as users type in supported `MM/DD/YYYY` and `DD/MM/YYYY`
locales. Users can switch back to the calendar. For other locale formats, the
field uses Flutter's standard localized input.

```dart
SmartFormField(
  config: SmartDateConfig(
    label: 'Date of birth',
    firstDate: DateTime(1900),
    lastDate: DateTime.now(),
    initialEntryMode: DatePickerEntryMode.input,
    autoFormatDateInput: true,
  ),
)
```

#### 3. Select an inclusive range with a closure date

Use `SmartDateConfig.range(...)` to collect a start and end date. Every
calendar day in the range must be available, including days between the
endpoints. This applies to both calendar selection and typed entry.

```dart
SmartFormField(
  key: bookingDatesKey, // GlobalKey<SmartBaseShellState>
  config: SmartDateConfig.range(
    label: 'Stay dates',
    firstDate: DateTime(2027, 1, 1),
    lastDate: DateTime(2027, 12, 31),
    selectableDayPredicate: (day) =>
        !DateUtils.isSameDay(day, DateTime(2027, 1, 15)),
    showClearButton: true,
    rangeValidator: (range) =>
        range != null && DateUtils.isSameDay(range.start, range.end)
            ? 'Choose a stay of at least one night'
            : null,
    onRangeChanged: (range) => selectedStay = range,
  ),
)
```

The example rejects stays that include January 15. The custom validator also
requires distinct check-in and check-out dates. Keep
`selectableDayPredicate` fast and synchronous because the picker may call it
repeatedly.

#### 4. Limit appointments to weekdays and customize display

```dart
final today = DateUtils.dateOnly(DateTime.now());

SmartFormField(
  config: SmartDateConfig(
    label: 'Office visit',
    firstDate: today,
    lastDate: DateTime(today.year, today.month + 1, today.day),
    selectableDayPredicate: (day) => day.weekday <= DateTime.friday,
    dateFormatter: (context, day) =>
        MaterialLocalizations.of(context).formatShortDate(day),
  ),
)
```

`dateFormatter` controls the selected value displayed in the field. The
picker uses the app's Material locale for parsing, and the serialized value
uses a stable date format.

#### 5. Prefill, clear, and reset

Use `initialDate` or `initialDateRange` to seed the field. Cancel keeps the
current selection. The clear button and `reset()` empty the field and report
`null` if the selection changed. Supply a new widget key when a different
record should start with a different initial selection.

```dart
SmartFormField(
  key: visitKey, // GlobalKey<SmartBaseShellState>
  config: SmartDateConfig(
    label: 'Appointment date',
    firstDate: DateTime(2027, 1, 1),
    lastDate: DateTime(2027, 12, 31),
    initialDate: DateTime(2027, 2, 5),
    showClearButton: true,
  ),
)

// In a reset handler:
visitKey.currentState?.reset();
```

#### 6. Validate and read a date on submit

Use `dateValidator` or `rangeValidator` for business rules beyond required
fields, bounds, and availability. Typed change callbacks deliver a
`DateTime?` or `DateTimeRange<DateTime>?`. Read the shared field state when a
string is easier to submit or store.

```dart
final state = bookingDatesKey.currentState;
if (state != null && state.validate() == null) {
  final bookingDates = state.value; // yyyy-MM-dd/yyyy-MM-dd
  // Submit bookingDates to your app.
}
```

A single date uses `yyyy-MM-dd`, and a cleared field returns an empty string.
The year, month, and day represent a calendar date without a time or time
zone. Open **All Demos → Date Field** to try a birthday, a weekday visit, and
a booking range.

---

### Section 6: Selection and suggestions (`SmartSelectConfig<T>`)

`SmartSelectConfig<T>` is included in version 1.5.0.

#### SmartSelectField Previews

| Local country options | Remote product suggestions |
|:---:|:---:|
| <img src="https://raw.githubusercontent.com/ArpitAswal/Smart-Multi-Form-Fields/main/assets/select_local_search.png" alt="Local country options in the Select demo" width="300"> | <img src="https://raw.githubusercontent.com/ArpitAswal/Smart-Multi-Form-Fields/main/assets/select_remote_search.png" alt="Remote product suggestions in the Select demo" width="300"> |

- Select one typed option from local items or asynchronous search results.
- Filter labels, control letter case, and accept an exact typed label on blur or validation.
- Show app-supplied recent items, disabled choices, and custom option rows.
- Validate the selected object and read its stable ID through the shared field state.
- Control the selection, clear action, and spacing above the options panel.
- Show loading, empty, and retryable error states for asynchronous search.

#### 1. Filter and select a local option

```dart
final countryKey = GlobalKey<SmartBaseShellState>();

SmartFormField(
  key: countryKey,
  config: SmartSelectConfig<String>(
    label: 'Country',
    isRequired: true,
    items: const ['India', 'Japan', 'Canada'],
    itemId: (country) => {'India': 'IN', 'Japan': 'JP', 'Canada': 'CA'}[country]!,
    itemLabel: (country) => country,
    isItemEnabled: (country) => country != 'Canada',
    validateMode: AutovalidateMode.onUserInteraction,
  ),
)
```

Typing `India` selects it on blur or validation. Partial or altered labels do
not select it. `isCaseSensitive` defaults to `false`. The field's `value` is
`IN` after India is selected. Canada appears disabled in this example.

#### 2. Search remote and local options

```dart
SmartFormField(
  config: SmartSelectConfig<Product>(
    label: 'Product',
    items: cachedProducts, // Use an empty list for remote-only search.
    recentItems: recentProducts, // Maintained by the application.
    itemId: (product) => product.id,
    itemLabel: (product) => product.name,
    search: (query) => productRepository.search(query),
    minQueryLength: 2,
    debounce: const Duration(milliseconds: 300),
    onSelected: (product) {
      // Update app state or history when product is non-null.
    },
  ),
)
```

The host supplies `Product`, `cachedProducts`, `recentProducts`, and
`productRepository`. The callback must return `Future<List<Product>>`.
The search query is trimmed before filtering and dispatch; `search` is not
called for an empty query, even with `minQueryLength: 0`. Matching local items
appear while the request is pending. Successful results merge by ID. A failed
request shows an error and retry row, replacing the visible local results.

#### 3. Control a selection from app state

```dart
final shipping = SmartSelectController<String>('Standard');

SmartFormField(
  config: SmartSelectConfig<String>(
    label: 'Delivery',
    searchable: false,
    items: const ['Standard', 'Express'],
    itemId: (item) => item.toLowerCase(),
    itemLabel: (item) => item,
    selectionController: shipping,
  ),
)

// In an event handler:
shipping.value = 'Express';
```

The read-only editor opens the options list. The host owns and disposes the
controller. An initial or controller-supplied selection must match an enabled
available item by ID when validated. `reset()` clears the selection.

#### 4. Customize matching, rows, and validation

```dart
SmartFormField(
  config: SmartSelectConfig<String>(
    label: 'Access role',
    items: const ['Admin', 'Guest'],
    itemId: (role) => role.toLowerCase(),
    itemLabel: (role) => role,
    isCaseSensitive: true,
    showClearButton: false,
    menuSpacing: 8,
    itemBuilder: (context, role) => Text(role),
    selectionValidator: (role) =>
        role == 'Guest' ? 'Guest access is unavailable' : null,
  ),
)
```

`Admin` matches the option and `admin` does not when case sensitivity is on.
The custom validator runs after selection checks. The menu follows the field
width, and `menuSpacing` sets the gap above it in logical pixels.

#### 5. Validate and read the selected ID

```dart
final state = countryKey.currentState;
if (state != null && state.validate() == null) {
  final countryId = state.value; // e.g. IN
  // Submit countryId to your app.
}
```

Tap the arrow to open or close suggestions. Tapping the editor preserves the
selection; editing or clearing it removes the selection. Clearing an open field
restores empty-query suggestions. Pending results are discarded when the menu
closes or an option is selected. Open **All Demos → Select Field** for local,
remote, and combined search, recent items, styling, focus, and validation. The
[Select demo source](example/lib/screens/select_demo_screen.dart) also shows
how to trigger the loading, empty, and error states.

#### Limitations

- Selection is single-valued. Free text and multiple selections are not
  supported. Partial, altered, and unknown labels fail validation even when
  the field is optional. Exact matching uses available local, recent, and last
  loaded remote items; it does not wait for an in-flight request.
- `isCaseSensitive` affects local filtering and typed exact matching. The
  application's `search` callback controls how the remote source matches text.
  Filtering trims the query, but exact typed selection compares the full text,
  including surrounding spaces.
- All selections, including initial and controller-supplied values, must match
  an enabled item by ID in `items`, `recentItems`, or the current loaded search
  results when validated. Supply a known remote selection in `recentItems` or
  `items` until it is loaded. The field cannot verify remote membership itself.
  An invalid supplied value remains visible and readable, so check `validate()`
  before submitting it.
- `initialSelection` populates the field but does not populate a null
  `selectionController`. Initialize the controller with a value when the app
  needs it populated from the start. `reset()` clears the selection rather
  than restoring `initialSelection`.
- Suggestions render within the form layout below the input. Their height is
  capped at 320 logical pixels and larger lists scroll. The field does not
  persist recent items or perform network requests by itself.

## `SmartTextConfig` Property Reference

| Property | Type | Description |
|---|---|---|
| `label` | `String?` | Field label header shown above input |
| `hint` | `String?` | Placeholder text inside input |
| `helperText` | `String?` | Supporting text shown below field |
| `isRequired` | `bool` | Adds `*` asterisk and runs empty validation |
| `validators` | `List<SmartValidator>` | Custom validation functions chain |
| `minLength` | `int?` | Minimum character length constraint |
| `maxLength` | `int?` | Maximum character length constraint (renders counter) |
| `maxLines` | `int?` | Maximum lines for multiline input |
| `minLines` | `int?` | Minimum lines for multiline input |
| `autoCapitalizeWords` | `bool` | Automatically capitalizes first letter of every word |
| `showClearButton` | `bool` | Renders (×) clear button when text is non-empty |
| `prefixIcon` | `Widget?` | Icon displayed at the start of input |
| `suffixIcon` | `Widget?` | Icon displayed at the end of input |
| `onSuffixIconTap` | `VoidCallback?` | Tap handler for `suffixIcon` |
| `readOnly` | `bool` | Focusable and selectable but prevents editing |
| `enabled` | `bool` | Disables field interactions and dims colors |
| `controller` | `TextEditingController?` | External controller override |
| `focusNode` | `FocusNode?` | External focus node override |
| `nextFocusNode` | `FocusNode?` | Focus node to request on keyboard submit |
| `debounce` | `Duration` | Delay for debounced callbacks (default: 300ms) |
| `onDebouncedChanged` | `ValueChanged<String>?` | Sync callback invoked after debounce delay |
| `onSearchAsync` | `Future<void> Function(query, isCurrent)?` | Async search callback with stale response checker |
| `showSearchLoadingIndicator` | `bool` | Auto-swaps suffix icon to spinner during async search |

---

## `SmartPasswordConfig` Property Reference

| Property | Type | Description |
|---|---|---|
| `label` | `String?` | Field label header shown above input |
| `hint` | `String?` | Placeholder text inside input |
| `helperText` | `String?` | Supporting text shown below field |
| `isRequired` | `bool` | Adds `*` asterisk and runs empty validation |
| `obscuringCharacter` | `String` | Mask symbol used when obscured (default: `'•'`) |
| `showToggleIcon` | `bool` | Renders visibility eye icon toggle (default: `true`) |
| `toggleIconBuilder` | `Widget Function(bool isObscured)?` | Builder for custom visibility toggle icon |
| `showStrengthMeter` | `bool` | Renders animated 4-segment password strength bar (default: `true`) |
| `strengthMeterBuilder` | `Widget Function(BuildContext, PasswordStrength)?` | Builder for replacing default strength meter UI |
| `customStrengthScorer` | `PasswordStrength Function(String, int)?` | Custom algorithm function for password strength scoring |
| `minPasswordLength` | `int` | Minimum password length requirement & strength threshold baseline (default: 8) |
| `requireUppercase` | `bool` | Requires at least one uppercase letter `[A-Z]` |
| `requireLowercase` | `bool` | Requires at least one lowercase letter `[a-z]` |
| `requireDigit` | `bool` | Requires at least one numeric digit `[0-9]` |
| `requireSpecialChar` | `bool` | Requires at least one special character `[!@#$%^&*...]` |
| `confirmPasswordController` | `TextEditingController?` | Controller of original password field for match validation |
| `confirmMismatchMessage` | `String?` | Custom error message when confirm password does not match |

---

## `SmartPhoneConfig` Property Reference

| Property | Type | Description |
|---|---|---|
| `label` | `String?` | Field label header shown above input |
| `hint` | `String?` | Placeholder text inside input |
| `helperText` | `String?` | Supporting text shown below field |
| `isRequired` | `bool` | Adds `*` asterisk and runs empty validation |
| `defaultCountryCode` | `String` | **Required.** ISO 3166-1 alpha-2 starting country (e.g. `'IN'`, `'US'`, `'GB'`) |
| `onCountryChanged` | `void Function(String isoCode, String dialCode)?` | Fires when the user picks a different country |
| `invalidNumberMessage` | `String?` | Custom error message for format validation failure |
| `showDropdownIcon` | `bool` | Show/hide the chevron next to the flag (flag stays tappable either way) |
| `flagsButtonPadding` | `EdgeInsetsGeometry?` | Padding around the flag/dial-code button |
| `flagsButtonMargin` | `EdgeInsets?` | Margin around the flag/dial-code button |
| `validateMode` | `AutovalidateMode` | Controls live re-validation behavior as the user types |
| `controller` | `TextEditingController?` | External controller override (holds the national number) |
| `focusNode` / `nextFocusNode` | `FocusNode?` | External focus control / focus traversal target |
| `validators` | `List<SmartValidator>` | Custom validators — receive the raw national number, no dial code |

## `SmartOtpConfig` Property Reference

| Property | Type | Description |
|---|---|---|
| `label` | `String?` | Field label header shown above the boxes |
| `helperText` | `String?` | Supporting text shown below the boxes |
| `isRequired` | `bool` | Adds `*` asterisk and runs empty validation |
| `length` | `int` | Number of boxes / required code length (default: 6) |
| `obscureText` | `bool` | Mask entered digits like a PIN |
| `obscuringCharacter` | `String` | Single UTF-16 code unit used for masking (default: `'●'`) |
| `enableSmsAutofill` | `bool` | Requests platform code suggestions. Enabled for OTP and off in `SmartOtpConfig.pin()`. |
| `onChanged` | `ValueChanged<String>?` | Reports text edits, including writes to the supplied controller. |
| `onCompleted` | `ValueChanged<String>?` | Reports a changed value with exactly the configured number of digits. |
| `onSubmitted` | `ValueChanged<String>?` | Receives a code after local validation on the keyboard action or auto-submit. |
| `autoSubmit` | `bool` | Submits automatically when a new complete code passes local validation (default: false). |
| `focusNode` / `nextFocusNode` | `FocusNode?` | Caller-owned focus controls. Successful submission moves focus to the next node if provided. |
| `enabledBorderColor` | `Color?` | Box border color in normal state (field-level override) |
| `focusedBorderColor` | `Color?` | Box border color for the currently active box |
| `errorBorderColor` | `Color?` | Box border color when validation fails |
| `controller` | `TextEditingController?` | Caller-owned text controller for reading, filling, or clearing a code. |
| `validators` | `List<SmartValidator>` | Custom validators — receive the full entered code as one string |

## `SmartDateConfig` Property Reference

| Property | Applies to | Description |
|---|---|---|
| `firstDate`, `lastDate` | Both | Inclusive bounds for selectable dates. |
| `initialDate` / `initialDateRange` | Date / range | Seeds the initial selection. |
| `onDateChanged` / `onRangeChanged` | Date / range | Reports the typed selection and reports `null` when cleared. |
| `dateValidator` / `rangeValidator` | Date / range | Custom validation for the typed selection. |
| `selectableDayPredicate` | Both | Restricts available days. Every day in a range must pass. |
| `dateFormatter` | Both | Formats each selected date for display. |
| `initialEntryMode` | Both | Controls whether the picker opens in calendar or text entry mode. |
| `autoFormatDateInput` | Date | Inserts slashes as users type in supported locales. Defaults to `false`. |
| `showClearButton` | Both | Shows a clear action when the field has a selection. |

---

## `SmartSelectConfig<T>` Property Reference

| Property | Type | Description |
|---|---|---|
| `items` | `List<T>` | Provide local options. An empty list is suitable for remote-only search. |
| `recentItems` | `List<T>` | Provide app-owned history shown first when the menu opens with an empty query. It does not preselect a value. |
| `search` | `Future<List<T>> Function(String)?` | Return remote suggestions for a query. The field merges them with matching local items and ignores stale responses. |
| `searchable` | `bool` | Set to `false` for a read-only choice field that requires picking an option. Defaults to `true`. |
| `minQueryLength` | `int` | Set the number of characters required before `search` runs for a non-empty query. Local filtering still works. Defaults to 1. |
| `debounce` | `Duration` | Set the wait after typing before `search` runs. Defaults to 300 milliseconds. |
| `itemId` | `String Function(T)` | Supply a unique, stable value to submit or deduplicate, such as a country code or product ID. Required for every item type. |
| `itemLabel` | `String Function(T)` | Supply the visible text and the label used for filtering and exact typed selection. |
| `isCaseSensitive` | `bool` | Set to `true` to distinguish uppercase and lowercase in filtering and exact label matching. The default is `false`. |
| `isItemEnabled` | `bool Function(T)?` | Show an option that cannot currently be chosen. Return `false` for that option. |
| `itemBuilder` | `Widget Function(BuildContext, T)?` | Optionally render a custom row. By default the row shows `itemLabel`. |
| `initialSelection` | `T?` | Provide the initial selected object when the field first appears. A non-null controller value takes precedence; changing `initialSelection` later does not reset the field. |
| `selectionController` | `SmartSelectController<T>?` | Read or change the selected object from app state. The app owns and disposes the controller. |
| `selectionValidator` | `FormFieldValidator<T>?` | Apply a business rule to the selected object. Return an error message to reject it or `null` to accept it. It can receive `null` for an empty optional field. |
| `onSelected` | `ValueChanged<T?>?` | React when a selection changes or is cleared. Receives `null` when cleared. |
| `showClearButton` | `bool` | Set to `false` to hide the clear icon. Users can still edit the text or choose another option. Defaults to `true`. |
| `menuSpacing` | `double` | Set the gap between the field and options panel in logical pixels. Defaults to 4. |

The shared properties `label`, `hint`, `helperText`, `isRequired`, `enabled`,
`validateMode`, and `focusNode` configure the field. Use
`labelStyle`, `inputStyle`, `hintStyle`, `helperStyle`, and `errorStyle` to
override the corresponding text styles. The caller owns an external focus node.
`validateMode` defaults to `AutovalidateMode.disabled`. Set it to `always` to
validate automatically, or `onUserInteraction` to begin validation after the
user edits, selects, or clears a value. `validate()` validates explicitly.
Updating the controller with another object that has the same ID refreshes the
display and validation state. `onSelected` reports changes in selected ID and
clearing, so a same-ID controller update does not invoke that callback.

---

## Develop and run the example

Use a Flutter SDK with Dart 3.10 or later. No environment variables or backend
credentials are needed for the example.

```bash
flutter pub get
flutter analyze
flutter test
flutter run -t example/lib/main.dart
```

The public entry point lives in `lib/smart_multi_form_fields.dart`, the field
configs and renderers are under `lib/src/`, and dedicated demos live under
`example/lib/screens/`. To build the example for Android, run
`flutter build apk -t example/lib/main.dart` from the repository root. For a package release, run
`dart pub publish --dry-run` from the repository root before publishing.
See [ARCHITECTURE.md](https://github.com/ArpitAswal/Smart-Multi-Form-Fields/blob/main/ARCHITECTURE.md) and [agent.md](https://github.com/ArpitAswal/Smart-Multi-Form-Fields/blob/main/agent.md) for conventions.

## 🤝 Community, Feedback & Contributing

### Why use `smart_multi_form_fields`?
Form building in Flutter shouldn't require copy-pasting hundreds of lines of `TextFormField` boilerplate or mixing separate third-party packages for every input type. 

`smart_multi_form_fields` unifies all your form fields into a **single, production-grade widget** with compile-time type safety, theme adaptability, built-in validation rules, animated strength feedback, and zero maintenance bloat.

If this package saves you development time or makes your Flutter codebase cleaner, please **⭐ star the repository on [GitHub](https://github.com/ArpitAswal/Smart-Multi-Form-Fields)** to support the project!

---

### 🐛 How to Report Issues & Request Features

We welcome feature requests, bug reports, and pull requests! To ensure issues are resolved as quickly as possible, please follow these guidelines when opening a GitHub issue.

#### Steps to File an Issue:
1. Check existing [GitHub Issues](https://github.com/ArpitAswal/Smart-Multi-Form-Fields/issues) to verify your bug or feature request hasn't already been reported.
2. Click **New Issue** on the repository's Issues tab.
3. Provide the required details listed below.

#### Required Issue Details Checklist:
- 📌 **Environment Info**: Include output of `flutter doctor -v` (Flutter SDK and Dart versions).
- 📦 **Package Version**: State the package version used (e.g. `smart_multi_form_fields: ^1.1.0`).
- 🧩 **Config Type**: Specify which configuration was used (e.g. `SmartTextConfig` or `SmartPasswordConfig`).
- 📝 **Minimal Reproducible Code**: Provide a complete, self-contained Flutter snippet reproducing the behavior.
- 🎯 **Expected vs Actual Behavior**: Clearly describe what should happen vs what actually occurred.
- 📷 **Screenshots / Logs**: Attach error stack traces or visual screenshots if applicable.

---

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

Developed with ❤️ by **Arpit Aswal**.
