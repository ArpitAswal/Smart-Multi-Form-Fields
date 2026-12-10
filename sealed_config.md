SmartFieldConfig (sealed — cannot be extended externally)
│
├── SmartTextConfig        → label, hint, maxLength, minLength, isRequired,
│                            validators, inputFormatters, onChanged, onSubmit,
│                            capitalization, controller, focusNode, keyboardType
│
├── SmartPasswordConfig    → label, hint, minLength, isRequired, validators,
│                            showStrengthMeter, showToggleIcon, toggleIcon,
│                            controller, focusNode, confirmPasswordController
│
├── SmartPhoneConfig       → label, hint, isRequired, validators, defaultCountry,
│                            allowedCountries, showCountryFlag, showDialCode,
│                            controller, focusNode, onCountryChanged
│
└── SmartOtpConfig         → label, helperText, length, obscureText,
│                            obscuringCharacter, autofocus, enableSmsAutofill,
│                            onChanged, onCompleted, onSubmitted, autoSubmit,
│                            controller, focusNode, nextFocusNode, border colors
│                            SmartOtpConfig.pin() defaults to 4 masked digits
│
