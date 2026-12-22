# Sealed configuration hierarchy

This is a quick map of configuration types. For usage and property details,
see [README.md](README.md). For dispatch and source relationships, see
[ARCHITECTURE.md](ARCHITECTURE.md).

```text
SmartFieldConfig (sealed — cannot be extended externally)
│
├── SmartTextConfig        → label, hint, maxLength, minLength, isRequired,
│                            validators, inputFormatters, onChanged, onSubmitted,
│                            autoCapitalizeWords, controller, focusNode, keyboardType
│
├── SmartPasswordConfig    → label, hint, minPasswordLength, isRequired, validators,
│                            showStrengthMeter, showToggleIcon, toggleIconBuilder,
│                            controller, focusNode, confirmPasswordController
│
├── SmartPhoneConfig       → label, hint, isRequired, validators, defaultCountryCode,
│                            showDropdownIcon, flagsButtonPadding, flagsButtonMargin,
│                            controller, focusNode, onCountryChanged
│
├── SmartOtpConfig         → label, helperText, length, obscureText,
│                            obscuringCharacter, autofocus, enableSmsAutofill,
│                            onChanged, onCompleted, onSubmitted, autoSubmit,
│                            controller, focusNode, nextFocusNode, border colors
│                            SmartOtpConfig.pin() defaults to 4 masked digits
│
├── SmartDateConfig        → inclusive bounds, calendar or dialog input,
                             optional clear action, availability, display formatting,
                             and locale-aware slash insertion for single dates
                             .range() selects a typed DateTimeRange
│
└── SmartSelectConfig<T>   → local and asynchronous single selection,
                             recent items, stable IDs, typed callbacks,
                             validation, custom rows, and menu spacing
```

`SmartSelectConfig<T>` is included in version 1.5.0.
