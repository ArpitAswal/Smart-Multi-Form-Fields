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
├── SmartOtpConfig         → length, isObscure, obscureCharacter, autoFocus,
│                            onCompleted, onChanged, keyboardType
│                            (NO label/hint — OTP fields look different)
│
├── SmartDateConfig        → label, hint, isRequired, mode (date/range/time),
│                            firstDate, lastDate, initialDate, dateFormat,
│                            validator, onChanged
│
├── SmartDropdownConfig    → label, hint, isRequired, options, isSearchable,
│                            searchHint, noResultsText, onChanged, validator,
│                            itemBuilder (optional custom tile)
│
└── SmartFileConfig        → label, hint, isRequired, mode (image/pdf/custom),
allowedExtensions, maxSizeBytes, allowMultiple,
onPicked, onRemove, validator, showPreview