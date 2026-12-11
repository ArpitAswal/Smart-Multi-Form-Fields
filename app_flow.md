# Package example flow

From the repository root, run `flutter run -t example/lib/main.dart`.
The initial screen shows a registration form.
Its required date of birth field opens a calendar and includes the selected
date in the registration summary.
Open **All Demos** from its top bar to reach dedicated field screens. Use the
system Back action to return to the list.

| Demo | What to try |
| --- | --- |
| Text | Required and email validation, multiline input, and debounced search |
| Password | Visibility, strength, custom policy, and confirmation matching |
| Phone | Country selection, validation, and reading the international number |
| OTP | Typing, pasting, manual verification, simulated autofill, masked PIN, and retry |
| Date | Entering a birthday, choosing a weekday visit, and selecting or clearing a stay range |

In the OTP demo, enter or paste `012345` to see manual verification succeed.
Any other valid six-digit value demonstrates the host app setting an error.
Use **Reset for retry** and enter the accepted code. The simulated autofill
section offers **Simulate SMS autofill**, which assigns the sample code to a
caller-owned controller and runs the completion and submission path. This
button simulates app-supplied input; actual platform suggestions depend on the
device. The PIN section only reports progress and successful entry.

In the Date demo, type a birthday or switch the dialog to the calendar.
The birthday dialog inserts slashes after the month and day or day and
month, following the app's date order.
The selected birthday appears with an abbreviated month and year. Office
visits are open Monday through Friday. The stay example allows weekends and
blocks one closure date shown under the field. **Review dates** validates all
three fields.

The example uses a local simulated verifier. It has no accounts, payments,
notifications, or backend. Android and iOS decide whether to offer SMS autofill.
The OTP field uses a platform hint and does not request SMS permissions. The app
follows the system theme. Demo controls only affect the current screen.
