# Repository working guide

- Read [ARCHITECTURE.md](ARCHITECTURE.md), [plan.md](plan.md),
  [app_flow.md](app_flow.md), [app_summary.md](app_summary.md), and
  [README.md](README.md) before changing behavior. Preserve unrelated edits.
- Keep field configs in `lib/src/config/` as final parts of the sealed config
  library. Route field types through the exhaustive `SmartFormField` switch.
  Use the public package import in consumers and examples.
- Put field rendering in `lib/src/widgets/fields/`. Use the shared shell for
  labels, supporting text, validation, and controller and focus ownership.
  Follow Material theming and check narrow layouts and large text.
- Keep examples for each field in `example/lib/screens/` and route them from
  All Demos. Use sample data and avoid logging verification codes and PINs.
- Explain decisions and edge cases in comments. Update the README, changelog,
  progress tracker, and architecture or example flow when behavior changes.
  Use Flutter widget tests for field behavior and devices for native autofill.
