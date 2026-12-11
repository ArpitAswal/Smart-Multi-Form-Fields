# Smart Multi Form Fields 1.4.0 scope

The package provides one widget for five field configurations. Each field
has a dedicated screen under **All Demos**.

| Config | Introduced | Capabilities |
| --- | --- | --- |
| `SmartTextConfig` | 1.0.0 | Formatting, validation, and debounced search |
| `SmartPasswordConfig` | 1.1.0 | Visibility, strength, and confirmation |
| `SmartPhoneConfig` | 1.2.0 | Country selection, validation, and E.164 output |
| `SmartOtpConfig` | 1.3.0 | OTP and PIN entry, paste, autofill suggestions, and auto-submit |
| `SmartDateConfig` | 1.4.0 | Single dates, inclusive ranges, and locale-aware date entry |

Run `flutter analyze`, `flutter test`, and `dart pub publish --dry-run`
when validating the package. See [ARCHITECTURE.md](ARCHITECTURE.md) for field
implementation patterns and [app_flow.md](app_flow.md) for the demo paths.
