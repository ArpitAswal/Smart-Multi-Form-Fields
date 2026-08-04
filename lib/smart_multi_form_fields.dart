// lib/smart_multi_form_fields.dart
//
// BARREL EXPORT - The ONLY public surface of the smart_form_field package.
//
// PRINCIPLE: Minimal public API.
// Everything not exported here is @internal (in src/).
//
// Developers should ONLY import from this file:
//   import 'package:smart_form_field/smart_multi_form_fields.dart';
//
// They will get:
// - SmartFormField (the single public widget)
// - SmartFieldConfig and all subclasses (sealed hierarchy)
// - SmartFieldType enum (for documentation)
// - SmartValidators (built-in validators)
// - String extensions (validation helpers)
// - SmartBaseShellState (for GlobalKey access)

// ─────────────────────────────────────────────────────────────────────────────
// PUBLIC: Widget
// ─────────────────────────────────────────────────────────────────────────────

export 'src/widgets/smart_form_field.dart' show SmartFormField;

// ─────────────────────────────────────────────────────────────────────────────
// PUBLIC: Configuration (Sealed Class Hierarchy)
// ─────────────────────────────────────────────────────────────────────────────

export 'src/config/smart_field_config.dart';

// ─────────────────────────────────────────────────────────────────────────────
// PUBLIC: Enum (for documentation)
// ─────────────────────────────────────────────────────────────────────────────

/// Enumeration of all supported field types (documentation only)
export 'src/core/enums/smart_field_type.dart' show SmartFieldType;

/// Password strength levels and scoring utility
export 'src/core/enums/password_strength.dart' show PasswordStrength;
export 'src/core/utils/password_strength_scorer.dart'
    show PasswordStrengthScorer;

// ─────────────────────────────────────────────────────────────────────────────
// PUBLIC: Validators
// ─────────────────────────────────────────────────────────────────────────────

/// Built-in validators for common validation scenarios
export 'src/core/utils/validators.dart' show SmartValidators, SmartValidator;

// ─────────────────────────────────────────────────────────────────────────────
// PUBLIC: Extensions
// ─────────────────────────────────────────────────────────────────────────────

/// String validation and transformation helpers
export 'src/core/extensions/string_extensions.dart'
    show SmartStringExtension, SmartNullableStringExtension;

// ─────────────────────────────────────────────────────────────────────────────
// PUBLIC: State Class (for GlobalKey<SmartBaseShellState> usage)
// ─────────────────────────────────────────────────────────────────────────────

/// Base state class for all field implementations
/// Use with GlobalKey to access validate(), reset(), value getters
export 'src/widgets/base/smart_base_shell.dart' show SmartBaseShellState;

// ─────────────────────────────────────────────────────────────────────────────
// INTENTIONALLY NOT EXPORTED (package-internal)
// ─────────────────────────────────────────────────────────────────────────────

// - SmartBaseShell (abstract, don't instantiate)
// - SmartTextFieldImpl, SmartPasswordFieldImpl, etc. (use SmartFormField instead)
// - SmartConstants (internal, use through configs)
// - Formatters (applied automatically, don't use directly)
// - Theme extensions (planned for Phase 8)
