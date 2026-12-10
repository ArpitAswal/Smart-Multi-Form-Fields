# Smart Multi Form Fields roadmap

Provide one Flutter widget for common form inputs, with typed configurations,
consistent validation and theming, and a runnable example for each field.

| Milestone | Status |
| --- | --- |
| Text, Password, and Phone | Implemented |
| Numeric OTP and PIN | Implemented on the OTP branch. This change adds PIN defaults, validates both submission paths, and covers accessible input and retry flows. |
| Date and time, searchable Dropdown, and File or Image | Planned. The local checkout contains scaffolding. |
| Localization and form-wide coordination | Backlog |

The package targets Android and iOS. The app owns code verification, expiration
and resend. Automatic SMS suggestions depend on the system autofill service.
Alphanumeric code entry is outside the current OTP scope.

See [PROGRESS.md](PROGRESS.md) for the phase checklist and [ARCHITECTURE.md](ARCHITECTURE.md)
for implementation patterns. Run the package tests and exercise the field demos
when reviewing a field for release.
