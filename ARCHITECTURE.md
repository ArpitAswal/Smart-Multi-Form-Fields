# Smart Form Field — Architecture & Design Document

**Purpose:** Complete architectural reference for smart_form_field package.

This document explains the design decisions, patterns, and structures that make the package scalable, maintainable, and type-safe.

---

## Table of Contents

1. [Core Philosophy](#core-philosophy)
2. [Sealed Config Hierarchy](#sealed-config-hierarchy)
3. [Widget Routing Architecture](#widget-routing-architecture)
4. [Template Method Pattern](#template-method-pattern)
5. [Folder Structure](#folder-structure)
6. [Validation Flow](#validation-flow)
7. [Theme Integration](#theme-integration)
8. [Extensibility Strategy](#extensibility-strategy)
9. [Design Patterns Used](#design-patterns-used)
10. [SOLID Principles](#solid-principles)

---

## Core Philosophy

**One Widget. Any Field Type. Zero Duplication.**

The smart_form_field package is built around a single principle: developers should use ONE widget and specify the FIELD TYPE through configuration, not by choosing different widget classes.

### Why This Matters

**Without smart_form_field:**
```dart
// Developers must import and remember multiple widgets
SmartTextField(...) // For text
SmartPasswordField(...) // For password
SmartPhoneField(...) // For phone
SmartOTPField(...) // For OTP
// Learning curve: 7 different widgets to master
// Inconsistency: Each might have different APIs
```

**With smart_form_field:**
```dart
// Single widget. Config determines behavior.
SmartFormField(config: SmartTextConfig(...))
SmartFormField(config: SmartPasswordConfig(...))
SmartFormField(config: SmartPhoneConfig(...))
SmartFormField(config: SmartOtpConfig(...))
// Learning curve: One widget to master
// Consistency: Same API shape for all fields
```

---

## Sealed Config Hierarchy

### The Problem: Configuration Explosion

Without sealed classes, configuration looks like:

```dart
// BAD: One flat config with all possible properties
SmartFieldConfig(
  label: 'Email',
  hint: 'your@email.com',
  helperText: 'Never shared',
  isRequired: true,
  validators: [...],
  maxLength: 254,
  maxLines: null,
  keyboardType: TextInputType.emailAddress,
  // Text-specific, but password field doesn't need these:
  autoCapitalizeWords: false,
  minPasswordLength: 8, // ← WRONG: password property on text field
  showStrengthMeter: true, // ← WRONG: password property on text field
  otpLength: 6, // ← WRONG: OTP property on text field
  dropdownOptions: [...], // ← WRONG: dropdown property on text field
  // ... 30 more properties that don't apply to this field type
)
```

**Problems:**
- IDE autocomplete shows irrelevant properties
- Unused properties waste memory
- Easy to pass wrong config to wrong field
- No compile-time type checking

### The Solution: Sealed Class Hierarchy

```
SmartFieldConfig (sealed base)
├── SmartTextConfig
├── SmartPasswordConfig
├── SmartPhoneConfig
├── SmartOtpConfig
└── SmartDateConfig
```

Each config class is `final` (cannot be subclassed further) and contains ONLY properties relevant to that field type.

**Usage:**
```dart
// Only text-specific properties available
SmartFormField(
  config: SmartTextConfig(
    label: 'Email',
    maxLength: 254,
    keyboardType: TextInputType.emailAddress,
    // ✅ IDE ONLY shows these properties
  ),
)

// Password-specific properties available
SmartFormField(
  config: SmartPasswordConfig(
    label: 'Password',
    minPasswordLength: 8,
    showStrengthMeter: true,
    // ✅ IDE ONLY shows these properties
  ),
)
```

**Benefits:**
- ✅ Type-safe: compiler prevents misuse
- ✅ IDE guidance: autocomplete shows only relevant properties
- ✅ Memory efficient: no unused properties
- ✅ Self-documenting: config class name tells you the field type
- ✅ Extensible: new field types add new sealed subclasses

---

## Widget Routing Architecture

### SmartFormField: The Dispatcher

`SmartFormField` is a stateless widget that accepts a sealed `SmartFieldConfig` and routes to the correct field implementation.

```
SmartFormField (stateless dispatcher)
    ↓ receives SmartFieldConfig (sealed)
    ↓ uses pattern matching on config type
    ↓ delegates to correct implementation
    ├→ SmartTextConfig → SmartTextFieldImpl
    ├→ SmartPasswordConfig → SmartPasswordFieldImpl
    ├→ SmartPhoneConfig → SmartPhoneFieldImpl
    ├→ SmartOtpConfig → SmartOtpFieldImpl
    └→ SmartDateConfig → SmartDateFieldImpl
```

**Key Code:**
```dart
class _SmartFormFieldState extends State<SmartFormField> {
  @override
  Widget build(BuildContext context) {
    return switch (widget.config) {
      SmartTextConfig config => SmartTextFieldImpl(config: config),
      SmartPasswordConfig config => SmartPasswordFieldImpl(config: config),
      // ... pattern matching ensures all types handled
    };
  }
}
```

**Why Switch Instead of If-Else?**
- ✅ Exhaustive: compiler errors if a type is missing
- ✅ Type-safe: each arm has correct type
- ✅ Clean: no if/else nesting
- ✅ Readable: clear case-by-case handling

---

## Template Method Pattern

### The Problem: Shared Chrome Duplication

Every field needs:
- Label (with required asterisk)
- Input area (provided by field implementation)
- Error text
- Helper text

Without a base class, each field implementation duplicates this structure.

### The Solution: SmartBaseShell

`SmartBaseShell` is an abstract base class that renders the shared chrome. Subclasses only implement `buildFieldWidget()` (the input widget).

```
SmartBaseShell (abstract base)
    ├── Renders: Label + Required Asterisk
    ├── Renders: buildFieldWidget() [subclass provides]
    ├── Renders: Error Text OR Helper Text
    └── Handles: Focus, validation, callbacks

SmartTextFieldImpl extends SmartBaseShell
    └── Implements buildFieldWidget():
        return TextField(...)

SmartPasswordFieldImpl extends SmartBaseShell
    └── Implements buildFieldWidget():
        return TextField(...with eye toggle)

SmartPhoneFieldImpl extends SmartBaseShell
    └── Implements buildFieldWidget():
        return IntlPhoneField(...)
```

**Benefits:**
- ✅ Zero duplication of label/error rendering
- ✅ Guaranteed consistent structure
- ✅ Focus management shared
- ✅ Validation flow shared
- ✅ New field types only implement input widget

### OTP and PIN input

`SmartOtpConfig` and `SmartOtpConfig.pin()` route to the same renderer. A
single Flutter `TextField` owns editing, paste, platform autofill, and input
semantics. The segmented cells are decorative. Narrow constraints or large
text switch the same editor to a visible single input. Masked PINs use the
editor's obscured mode as well as masked cells. The field follows the shared
theme precedence for border colors and respects reduced-motion settings.

The shell owns required validation and the custom validator chain. The OTP
renderer checks numeric format and exact length between those steps. Flutter
formatters reject invalid or oversized edits as a whole. Validation also
checks caller-supplied controller data, since programmatic assignments bypass
formatters. Invalid controller values remain visible in the segmented layout,
with extra cells scrollable. Values are strings so leading zeroes survive.

Changes to the controller's text drive completion and auto-submit. Selection
and composition changes do not count as edits. Callbacks can clear or replace
the value before automatic submission. The keyboard action uses the same
validation and focus rules as auto-submit. An opt-in shell lifecycle path lets
the OTP field rebind a replacement controller or focus node while keeping
caller-owned objects alive.

### Date and date range fields

`SmartDateConfig` and `SmartDateConfig.range()` share a renderer. It stores
the selection as a typed calendar day or range. The shell validates its
serialized value through the same required and custom validation pipeline
used by other fields. The app's Material locale controls picker labels and
input parsing. A custom display formatter changes the visible selection
while the serialized value retains its fixed calendar-date format.

The Material picker receives the configured bounds and availability rule.
Range validation checks every calendar day in the interval, including the
endpoints. The renderer checks the result again before committing it, since
the app may change availability while the dialog is open. A dialog result is
ignored if the field has since been reset, disabled, or changed to another mode.

Opt-in formatted single-date entry uses the app's compact Material date
pattern to select month-first or day-first order. It inserts separators
before passing the completed date to Material localization for parsing.
The dialog shares the same calendar bounds and availability rules.

---

## Folder Structure

```
smart_form_field/
│
├── lib/
│   ├── smart_multi_form_fields.dart ← BARREL EXPORT (only public surface)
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
│       │   └── smart_date_config.dart
│       │
│       ├── widgets/
│       │   ├── smart_form_field.dart          (the dispatcher)
│       │   ├── base/
│       │   │   └── smart_base_shell.dart      (template method base)
│       │   └── fields/                        (implementations)
│       │       ├── smart_text_field_impl.dart
│       │       ├── smart_password_field_impl.dart
│       │       ├── smart_phone_field_impl.dart
│       │       ├── smart_otp_field_impl.dart
│       │       └── smart_date_field_impl.dart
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
│           └── date_demo_screen.dart
│
├── ARCHITECTURE.md                  (this file)
├── PACKAGE_SUMMARY.md               (overview)
├── pubspec.yaml
└── README.md
```

### Folder Responsibilities

| Folder | Purpose |
|---|---|
| `core/enums/` | SmartFieldType enum (5 implemented types) |
| `core/constants/` | All magic values (k-prefix convention) |
| `core/extensions/` | String validation helpers |
| `core/utils/` | Shared validators (SmartValidators) |
| `config/` | Sealed config hierarchy (5 configurations) |
| `widgets/` | Dispatcher + base + implementations |
| `widgets/base/` | SmartBaseShell (template method base) |
| `widgets/fields/` | 5 field implementations |
| `formatters/` | TextInputFormatter subclasses |

---

## Validation Flow

### Password strength

The default strength scorer first checks `minPasswordLength`, then counts
lowercase letters, uppercase letters, digits, and recognized special characters.
One through four categories map to Weak through Very Strong and one through
four filled segments. The empty input has no filled segments. This heuristic
does not detect common passwords and does not replace validation or a
consumer-supplied strength estimator.

### Built-In Validation

1. User leaves field (blur) → `_onFocusChange()`
2. Field calls `_runValidation(value)`
3. Auto-trim applied (if configured)
4. Required check runs first
5. Custom validators run in sequence (first error wins)
6. Error text updated via `setState()`
7. UI rebuilds showing error

### Programmatic Validation

```dart
final error = _fieldKey.currentState?.validate();
if (error == null) {
  // Field is valid
  final value = _fieldKey.currentState?.value;
} else {
  // Field has error
  print('Error: $error');
}
```

### Validator Chain

```dart
SmartTextConfig(
  validators: [
    (value) => value!.length < 5 ? 'Too short' : null,
    (value) => value!.contains('@') ? null : 'Need @',
    (value) => !value!.isValidEmail ? 'Invalid email' : null,
  ],
  // Validators run in order
  // First error is shown, others don't run
)
```

---

## Theme Integration

Every visual property on a text field (`border`, `enabledBorder`, `focusedBorder`,
`errorBorder`, `focusedErrorBorder`, `filled`, `fillColor`, `labelStyle`, `hintStyle`,
`helperStyle`, `errorStyle`) resolves in this priority order:

```dart
someProperty: _cfg.someProperty ?? theme.inputDecorationTheme.someProperty ?? _packageDefault(theme)
```

1. **Tier 1 — Field-level override**: an explicit value set on this specific
   `SmartTextConfig` instance
2. **Tier 2 — App-level theme**: `Theme.of(context).inputDecorationTheme`, the
   developer's own app-wide styling (if configured) — respected automatically,
   with **zero extra registration step**
3. **Tier 3 — Package default**: reads `theme.colorScheme` directly, so it stays
   light/dark adaptive even when the developer configures nothing at all

**Why not a `ThemeExtension`?** An earlier design considered a custom
`SmartFormTheme extends ThemeExtension<SmartFormTheme>` requiring registration via
`ThemeData.extensions: [...]`. This was rejected: it would require developers to
learn a NEW registration concept specific to this package, and — critically — it
would do nothing to fix the actual bug (the package silently overriding whatever
`InputDecorationTheme` the developer already had configured for every OTHER
`TextFormField` in their app). The 3-tier `??` chain against the EXISTING
`Theme.of(context).inputDecorationTheme` solves the real problem with no new
concept — a `SmartFormField` behaves exactly like any other Flutter text field
already in the app.

### Custom Styling (Field-Level)

```dart
SmartTextConfig(
  label: 'Email',
  labelStyle: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
  fillColor: Colors.grey[100],
  filled: true,
)
```

### Custom Styling (App-Level)

```dart
MaterialApp(
  theme: ThemeData(
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
      filled: true,
      fillColor: Colors.grey[100],
    ),
  ),
)
```
Every `SmartFormField` in the app now uses these settings automatically, unless a
specific field overrides them itself.

### Error Border Without Layout Shift

Setting `InputDecoration.errorText: ''` still reserves a line of vertical space in
Flutter (empty string ≠ no text). The fix uses a zero-width space character instead:

```dart
errorText: errorText != null ? '\u200B' : null,
```

This correctly triggers `errorBorder`/`focusedErrorBorder` styling with **zero**
visible layout space — the actual error message is rendered separately by the field
in its own `Row`, grouped with the character counter / minLength hint.

## Controller Ownership Pattern

`SmartFieldConfig.controller` is optional and nullable, following the exact same
pattern already used for `focusNode`:

```dart
if (widget.config.controller != null) {
  _controller = widget.config.controller!;
  _ownsController = false;   // caller's responsibility to dispose
} else {
  _controller = TextEditingController();
  _ownsController = true;    // we created it, we dispose it
}
```

`dispose()` only calls `_controller.dispose()` when `_ownsController` is true. This
matches Flutter's own `TextField.controller` convention and every mature pub.dev
form package — controllers are opt-in, never required, ownership is unambiguous.

## Debounced / Async Search Support

No new sealed config type was created for "search" — a search field is
structurally still a `TextField`; it needs specific wiring (debounce timer,
icons, `TextInputAction.search`), not a different widget or state machine.
This became new optional properties on `SmartTextConfig` (`debounce`,
`onDebouncedChanged`, `onSearchAsync`, `showSearchLoadingIndicator`,
`showClearButton`), plus a `SmartTextConfig.search(...)` named factory
constructor as a convenience preset.

**Race-condition safety.** The package's internal generation counter alone
only protects its OWN `_isSearching` spinner state — it cannot protect the
developer's own result state, since the package has no visibility into where
the developer stores results. `onSearchAsync`'s signature is
`Future<void> Function(String query, bool Function() isCurrent)` — the
`isCurrent` closure captures the same generation number the package tracks
internally, exposed so the developer can check it themselves immediately
before applying their result:

```dart
onSearchAsync: (query, isCurrent) async {
  final results = await api.search(query);
  if (isCurrent()) setState(() => _results = results); // required check
},
```

Skipping this check means an older, slower request resolving after a newer,
faster one can silently overwrite correct results with stale ones.

## Extensibility Strategy

### How to Add a New Field Type (After Phase 1)

1. **Create config class** (`lib/src/config/smart_xxx_config.dart`)
   ```dart
   final class SmartXxxConfig extends SmartFieldConfig {
     final String someProperty;
     
     SmartXxxConfig({
       String? label,
       // ... shared properties
       this.someProperty,
     }) : super(...);
   }
   ```

2. **Create implementation** (`lib/src/widgets/fields/smart_xxx_field_impl.dart`)
   ```dart
   class SmartXxxFieldImpl extends SmartBaseShell {
     @override
     State<SmartXxxFieldImpl> createState() => _SmartXxxFieldImplState();
   }
   
   class _SmartXxxFieldImplState extends SmartBaseShellState<SmartXxxFieldImpl> {
     @override
     Widget buildFieldWidget(BuildContext context) {
       return MyCustomWidget(...);
     }
   }
   ```

3. **Update dispatcher** (`lib/src/widgets/smart_form_field.dart`)
   ```dart
   return switch (widget.config) {
     // ... existing cases
     SmartXxxConfig config => SmartXxxFieldImpl(config: config),
   };
   ```

4. **Update barrel export** (`lib/smart_multi_form_fields.dart`)
   ```dart
   export 'src/config/smart_xxx_config.dart' show SmartXxxConfig;
   ```

5. **Create demo screen** (`example/lib/screens/xxx_demo_screen.dart`)

6. **Test thoroughly**

**That's it!** The sealed class system ensures everything wires up correctly.

---

## Design Patterns Used

### 1. Sealed Classes
- **What:** Base class that can only be extended by defined subclasses
- **Why:** Type-safe config hierarchy, compile-time guarantees
- **Where:** SmartFieldConfig (sealed base)

### 2. Template Method
- **What:** Base class defines structure, subclasses fill in variation
- **Why:** Zero duplication of label/error rendering
- **Where:** SmartBaseShell & SmartBaseShellState

### 3. Strategy Pattern
- **What:** Select algorithm at runtime based on type
- **Why:** Route to correct field implementation
- **Where:** SmartFormField switch expression

### 4. Value Object
- **What:** Immutable carrier of configuration data
- **Why:** Functional updates, equality, clarity
- **Where:** SmartTextConfig, SmartPasswordConfig, etc. (all configs)

### 5. Chain of Responsibility
- **What:** Multiple validators run in sequence
- **Why:** Flexible, extensible validation
- **Where:** SmartValidators, validator list in configs

### 6. Dispatcher
- **What:** Thin router that delegates to handlers
- **Why:** Single entry point, clean separation
- **Where:** SmartFormField

### 7. Extension Methods
- **What:** Add methods to existing types without inheritance
- **Why:** Readable code at call-site
- **Where:** String.isValidEmail, String.isNumeric, etc.

---

## SOLID Principles

### S — Single Responsibility

Each class has one reason to change:

| Class | Responsibility |
|---|---|
| SmartTextConfig | Carry text field configuration |
| SmartTextFieldImpl | Render text input |
| SmartBaseShell | Render shared label/error/helper |
| SmartValidators | Provide built-in validators |
| CapitalizeFormatter | Apply word capitalization |

✅ **Applied throughout.**

### O — Open/Closed

Classes are open for extension, closed for modification:

- ✅ Add new field type by creating new sealed subclass (open for extension)
- ✅ Don't modify existing SmartBaseShell or SmartFormField (closed for modification)
- ✅ Add validators without changing validation flow (open for extension)

✅ **Sealed classes enforce this.**

### L — Liskov Substitution

Any field implementation can substitute SmartBaseShell:

```dart
// Both work the same way:
SmartTextFieldImpl // is a SmartBaseShell
SmartPasswordFieldImpl // is a SmartBaseShell
SmartPhoneFieldImpl // is a SmartBaseShell
```

✅ **Template method base ensures this.**

### I — Interface Segregation

Classes don't depend on interfaces they don't use:

- ✅ Text field config has maxLength, password config doesn't (no empty properties)
- ✅ SmartBaseShellState doesn't force field-specific methods
- ✅ Each field only implements buildFieldWidget(), not irrelevant methods

✅ **Sealed configs enforce this.**

### D — Dependency Inversion

High-level modules depend on abstractions, not concrete implementations:

```dart
// NOT: depends on SmartTextFieldImpl directly
// YES: depends on SmartFieldConfig abstraction
SmartFormField(config: SmartFieldConfig) // ← abstract
```

✅ **Sealed base classes enable this.**

---

## Error Handling

### Validation Errors

- Built-in: Required check (automatic)
- Custom: Developer-supplied validators
- Display: Error text below field (red)
- Clear: When field is valid or user clicks reset

### Edge Cases Handled

1. **Empty/null values**
   - `isNullOrBlank` extension checks both
   - Auto-trim before validation
   
2. **Disabled fields**
   - Skip validation on blur
   - Appear grayed out
   - Still selectable (read value)

3. **Focus management**
   - External focus node provided: don't dispose
   - Internal focus node created: dispose in cleanup
   - NextFocusNode: focus moves correctly

4. **Widget updates**
   - Config changes: handle via didUpdateWidget (if needed per field)
   - Controller lifecycle: proper disposal

---

## Performance Considerations

### Optimizations Made

1. **String extensions** (not utility classes)
   - Avoids object allocation
   - Direct method calls

2. **Const constructors**
   - Where supported by the widget or config
   - Saves widget allocation overhead

3. **LazyInitialization**
   - Controllers created in initState, not constructor
   - Prevents unnecessary allocations

4. **setState() scoping**
   - Only update necessary parts
   - Not rebuilding entire field on every character

## Testing Strategy

Run `flutter test` for unit and widget coverage. The suite covers field rendering,
password scoring, OTP paste and submission, and date and range selection. Date
regressions include locale-specific input, cursor placement, cancellation,
clearing, and blocked interior days.

---

## Security Considerations

1. **No hardcoded secrets**
   - All strings injected via config
   
2. **Autofill support**
   - `autofillHints` parameter for password managers
   - Accessibility best practice

3. **Validation before use**
   - All inputs validated before processing
   - Extensible for custom validation

4. **Field state stays local**
   - Text-based fields hold input in a controller. Date fields retain typed
     selections in widget state.
   - Applications own persistence and server-side verification.

---
