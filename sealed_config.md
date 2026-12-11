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
└── SmartDateConfig        → inclusive bounds, calendar or dialog input,
                             optional clear action, availability, display formatting,
                             and locale-aware slash insertion for single dates
                             .range() selects a typed DateTimeRange
