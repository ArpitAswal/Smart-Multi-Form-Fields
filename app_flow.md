# Example app flow

The app opens on a registration form containing name, email, phone, password,
confirmation, OTP, date of birth, and department fields. Enter each value and
tap **Submit Registration** to validate the form and view its values. The top
bar opens **All Demos**, where each field has a dedicated screen. Return to the
list with the system Back action.

| Demo | What to try |
| --- | --- |
| Text | Enter a name and email, write a multiline bio, search fruits, and use the read-only and newline fields. Validate, read, or reset the fields. |
| Password | Enter a password and watch the strength meter, test the strict rules, confirm a matching password, and try the custom appearance and login examples. Validate or reset the fields. |
| Phone | Choose or change a country, enter a number, try the custom error and country callback examples, and read the international number. Validate or reset the fields. |
| OTP | Type or paste a code, try manual verification and retry, simulate autofill, and enter a masked PIN. |
| Date | Enter or pick a birthday, choose an available office visit, select a stay range, and review or clear dates. |
| Select | Search local countries, try a case-sensitive role, search remote and combined product lists, choose a team, and change a controlled choice. |

## Text demo

Use **Live Controls** to enable or disable the fields and turn the name
validator on or off. Enter a name and email to see required and email errors.
Write a longer bio to see the character limit. Search for a fruit to see
results update after typing pauses. Try the city, read-only email, and multiline
message fields, then use **Validate All**, **Get Values**, or **Reset All**.

## Password demo

Type in the basic password field to watch the strength meter change. Try the
strict field's character rules, then enter the same password in its confirmation
field. The other examples show custom strength display and visibility controls,
an extra validation rule, and a login field without a meter. Use the actions to
validate, read, or reset the fields.

## Phone demo

Enter a number with the initial country, then choose a different country from
the flag picker. Try the field with a fixed initial country and the one with a
custom invalid-number message. The remaining examples show a hidden dropdown
icon, a country-change result, and custom flag spacing. Use **Validate All** and
**Get Values** to see the international-format numbers, or **Reset All** to
start again.

## OTP demo

Enter or paste `012345` for the successful manual verification path. Another
six-digit code shows the app's verification error. Use **Reset for retry** and
enter the accepted code. **Simulate SMS autofill** fills the sample code through
the app and follows the completion path. The PIN field masks entered digits.

## Date demo

Type a birthday or switch to calendar selection. The typed date follows the
app's date order. Choose an office visit on a weekday. Select a stay range that
does not cross the closure date shown under the field. **Review dates** validates
the selections, and the clear action resets all three fields.

## Select demo

The country field filters local options. An exact country name selects its
option when the field loses focus. The role field distinguishes letter case.
Open the remote product field with no query to see recent choices. Type `Pixel`
for results, `xyz` for no suggestions, or `error` for a retry action. The
combined field shows local matches while remote results load. **Focus team**
opens the styled team field and **Validate team** shows its required error when
empty. The controlled choice can be changed with **Set Express** or cleared with
**Reset controlled**. **Validate and read IDs** displays the selected values.
