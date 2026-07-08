# AGENTS.md — AI Working Rules & Conventions
## smart_form_field Package

This file is the **single source of truth for any AI assistant** continuing development
on this package. Read every section before writing any code.

---

## 1. What This Package Is

A Flutter package providing **one public widget** (`SmartFormField`) that renders
any common form field type via a **sealed configuration hierarchy**.
The developer picks a config class; the package picks the correct renderer.

```
SmartFormField(config: SmartTextConfig(...))     → text input
SmartFormField(config: SmartPasswordConfig(...)) → password field
SmartFormField(config: SmartPhoneConfig(...))    → phone + country code
SmartFormField(config: SmartOtpConfig(...))      → OTP boxes
SmartFormField(config: SmartDateConfig(...))     → date/time picker
SmartFormField(config: SmartDropdownConfig(...)) → searchable dropdown
SmartFormField(config: SmartFileConfig(...))     → file/image picker
```

---

## 2. Absolute Rules

### Never break the sealed hierarchy
`SmartFieldConfig` is `sealed`. Every concrete config is `final`.
- Do NOT add properties to `SmartFieldConfig` base that are specific to one type.
- Do NOT remove the `sealed` or `final` modifiers.
- Adding a new field type = new `final class Xyz extends SmartFieldConfig`.

### Never render label/error/helper inside an impl
Label, error text, and helper text are **always rendered by `SmartBaseShell`**.
Impl widgets only implement `buildFieldWidget(BuildContext context)`.
Putting label rendering inside an impl is a hard violation.

### Never instantiate impl widgets directly
All impls (`SmartTextFieldImpl`, `SmartPasswordFieldImpl`, etc.) are
**package-internal**. They are not exported. Consumers always use `SmartFormField`.

### Never hardcode values
All magic numbers and strings live in `lib/src/core/constants/smart_constants.dart`
with the `k` prefix (`kDefaultBorderRadius`, `kFieldHorizontalPadding`, etc.).
Adding a literal number or string in any other file is a violation.

### Never import `string_extensions.dart` unless the extensions are actually called
The dead-import linter warning is treated as an error in this project.
Only import what the file actually uses.

---

## 3. Naming Conventions

| Artefact | Convention | Example |
|---|---|---|
| Config classes | `Smart` + PascalCase + `Config` (final) | `SmartTextConfig` |
| Impl widgets | `Smart` + PascalCase + `FieldImpl` | `SmartTextFieldImpl` |
| Impl states | `_Smart` + PascalCase + `FieldImplState` | `_SmartTextFieldImplState` |
| Constants | `k` + PascalCase | `kDefaultBorderRadius` |
| Validator functions | camelCase inside `SmartValidators` | `SmartValidators.email` |
| Extension methods | camelCase on the type | `String.isValidEmail` |
| Private methods | `_` + camelCase | `_buildCounter()` |
| Private getters | `_` + camelCase | `_resolvedMaxLines` |
| Typed config accessor | `_cfg` (inside impl state) | `SmartTextConfig get _cfg` |

---

## 4. Folder Responsibilities

```
smart_form_field/
│
├── lib/
│   ├── smart_form_field.dart        ← BARREL EXPORT (only public surface)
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
│       │   │   └── smart_base_shell.dart      (template method base)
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
├── ARCHITECTURE.md                  (this file)
├── AGENTS.md                        (AI working rules)
├── APP_SUMMARY.md                   (overview)
├── pubspec.yaml
└── README.md
```

**Never** put business logic in `widgets/`.
**Never** put UI code in `config/` or `core/`.

---

## 5. How to Add a New Field Type (Future Phases)

Follow these steps **in order**. Do not skip any.

### Step 1 — Config class
Create `lib/src/config/smart_xxx_config.dart`:
```
final class SmartXxxConfig extends SmartFieldConfig {
  // Only properties relevant to THIS field type
  // Include: copyWith()
}
```

### Step 2 — Impl widget
Create `lib/src/widgets/fields/smart_xxx_field_impl.dart`:
```
class SmartXxxFieldImpl extends SmartBaseShell { ... }

class _SmartXxxFieldImplState extends SmartBaseShellState<SmartXxxFieldImpl> {
  @override
  Widget buildFieldWidget(BuildContext context) {
    // Only the input widget — no label, no error text
  }
}
```

### Step 3 — Update dispatcher
In `lib/src/widgets/smart_form_field.dart`, add one arm to the switch:
```dart
SmartXxxConfig config => SmartXxxFieldImpl(config: config),
```

### Step 4 — Update barrel export
In `lib/smart_form_field.dart`, export the new config:
```dart
export 'src/config/smart_xxx_config.dart' show SmartXxxConfig;
```

### Step 5 — Add pubspec dependency (if needed)
Only add a dependency when the field type genuinely requires it.
Document the reason in a comment inside `pubspec.yaml`.

### Step 6 — Create demo screen
`example/lib/screens/xxx_demo_screen.dart` — must exercise every config property.

### Step 7 — Update PROGRESS.md and APP_SUMMARY.md
Mark the phase as complete. Fill in the testing checklist.

### Step 8 — Update this file (AGENTS.md)
Add any new conventions introduced by this phase.

---

## 6. SmartBaseShell Contract

Every impl state **must**:
- Call `super.initState()` first thing in `initState()`
- Use `fieldController` (not create its own controller)
- Use `fieldFocusNode` (not create its own focus node)
- NOT override `build()` — only override `buildFieldWidget()`
- NOT render label, error text, or helper text

Every impl state **may**:
- Add its own state variables (e.g., `_obscureText`, `_selectedDate`)
- Override `validate()` for type-specific validation logic (call `super.validate()` first)
- Override `reset()` to clear type-specific state (call `super.reset()` first)

---

## 7. Validation Rules

Validators run in this order:
1. **Required check** (in `SmartBaseShell._runValidation`) — always first
2. **Type-specific built-in validator** (in impl's `validate()`) — e.g., phone format
3. **Config.validators list** — developer-supplied, run in order, first error wins

Validators receive the **trimmed** value when `autoTrim: true` (the default).

A validator must return:
- `null` → value is valid
- `String` → error message to display

---

## 8. Prohibited Practices

| Prohibited | Correct alternative |
|---|---|
| Hardcoded `12.0` or `#FF0000` | Use `kFieldHorizontalPadding`, `theme.colorScheme.error` |
| `controller = TextEditingController()` in impl | Use `fieldController` from base |
| `focusNode = FocusNode()` in impl | Use `fieldFocusNode` from base |
| `widget.config as SmartTextConfig` spread across build | Use a typed getter `SmartTextConfig get _cfg => ...` |
| `SelectionCollapsed(offset: text.length)` in formatters | Clamp `newValue.selection` to the new text length |
| Separate label Widget inside `buildFieldWidget()` | Label lives in `SmartBaseShell._buildLabel()` |
| `import` without using the imported symbol | Remove the import |
| `maxLines: 1` when `minLines > 1` is also set | Use `_resolvedMaxLines` getter pattern |
| Defaulting textInputAction without checking nextFocusNode | Check `nextFocusNode != null → TextInputAction.next` |

---

## 9. Theme Integration Rules

All colours must come from `Theme.of(context).colorScheme`:
- Normal border → `colorScheme.outline`
- Focused border → `colorScheme.primary`
- Error state → `colorScheme.error`
- Label text → `colorScheme.onSurface`
- Disabled / dimmed text → `colorScheme.onSurface.withValues(alpha: 0.38)`
- Helper text → `colorScheme.onSurface.withValues(alpha: 0.6)`

No `Color(0xFF...)` literals inside widget files.

---

## 10. State Access via GlobalKey

Consumers access field state programmatically with:
```dart
final _key = GlobalKey<SmartBaseShellState>();

SmartFormField(key: _key, config: SmartTextConfig(...))

// Then:
_key.currentState?.validate();  // → String? error or null
_key.currentState?.value;       // → trimmed current text
_key.currentState?.reset();     // → clears field and error
_key.currentState?.setError('Server error'); // → external error
```

`SmartBaseShellState` is exported from the barrel file for this purpose.
The concrete state types (`_SmartTextFieldImplState`, etc.) are NOT exported.

---

## 11. Phase Status Quick Reference

| Phase | Config | Impl | Status |
|---|---|---|---|
| 1 Text | SmartTextConfig | SmartTextFieldImpl | ✅ Complete |
| 2 Password | SmartPasswordConfig | SmartPasswordFieldImpl | ⏳ Stub |
| 3 Phone | SmartPhoneConfig | SmartPhoneFieldImpl | ⏳ Stub |
| 4 OTP | SmartOtpConfig | SmartOtpFieldImpl | ⏳ Stub |
| 5 Date | SmartDateConfig | SmartDateFieldImpl | ⏳ Stub |
| 6 Dropdown | SmartDropdownConfig | SmartDropdownFieldImpl | ⏳ Stub |
| 7 File | SmartFileConfig | SmartFileFieldImpl | ⏳ Stub |
| 8 Theme | SmartFormTheme | ThemeExtension | 🔒 Locked |
| 9 Controller | SmartFormController | — | 🔒 Locked |
| 10 Pub.dev | README / CHANGELOG | — | 🔒 Locked |
