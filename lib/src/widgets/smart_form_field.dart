// lib/src/widgets/smart_multi_form_fields.dart
//
// SmartFormField is the SINGLE PUBLIC WIDGET from this package.
//
// It is a thin dispatcher that:
// 1. Accepts a sealed SmartFieldConfig
// 2. Routes to the correct field implementation based on config type
// 3. Does NOT render anything itself (delegation pattern)
//
// This design ensures:
// - Single entry point for developers
// - Type-safe config handling
// - Compiler-guaranteed exhaustive routing
// - No duplicated logic across field types

import 'package:flutter/material.dart';
import 'fields/smart_text_field_impl.dart';
// import 'fields/smart_password_field_impl.dart';
// import 'fields/smart_phone_field_impl.dart';
// import 'fields/smart_otp_field_impl.dart';
// import 'fields/smart_date_field_impl.dart';
// import 'fields/smart_dropdown_field_impl.dart';
// import 'fields/smart_file_field_impl.dart';

import '../config/smart_field_config.dart';

/// The ONLY public widget from the smart_form_field package.
///
/// SmartFormField is a thin dispatcher that delegates rendering to the
/// appropriate field implementation based on the config type.
///
/// NEVER instantiate field implementations directly
/// (SmartTextFieldImpl, SmartPasswordFieldImpl, etc).
/// Always use SmartFormField with the corresponding config type.
///
/// ARCHITECTURE:
/// ```
/// SmartFormField (dispatcher)
///     ↓
/// receives SmartFieldConfig (sealed)
///     ↓
/// switch on config type
///     ↓
/// delegate to correct implementation
///     ├→ SmartTextConfig       → SmartTextFieldImpl
///     ├→ SmartPasswordConfig   → SmartPasswordFieldImpl
///     ├→ SmartPhoneConfig      → SmartPhoneFieldImpl
///     ├→ SmartOtpConfig        → SmartOtpFieldImpl
///     ├→ SmartDateConfig       → SmartDateFieldImpl
///     ├→ SmartDropdownConfig   → SmartDropdownFieldImpl
///     └→ SmartFileConfig       → SmartFileFieldImpl
/// ```
///
/// EXAMPLE USAGE:
/// ```dart
/// // Text field
/// SmartFormField(
///   config: SmartTextConfig(
///     label: 'Full Name',
///     hint: 'Enter your name',
///     isRequired: true,
///     maxLength: 100,
///     autoCapitalizeWords: true,
///   ),
/// )
///
/// // Password field (Phase 2)
/// SmartFormField(
///   config: SmartPasswordConfig(
///     label: 'Password',
///     isRequired: true,
///     minPasswordLength: 8,
///   ),
/// )
///
/// // Phone field (Phase 3)
/// SmartFormField(
///   config: SmartPhoneConfig(
///     label: 'Phone',
///     isRequired: true,
///     initialCountryCode: 'US',
///   ),
/// )
/// ```
///
/// KEY DESIGN PRINCIPLES:
/// 1. Single Public Entry Point: One widget, infinite possibilities
/// 2. Sealed Config Hierarchy: Type-safe, IDE-guided configuration
/// 3. Exhaustive Routing: Compiler ensures all types handled
/// 4. Delegation: Only routes, doesn't render
/// 5. Stateless: All state lives in implementations
///
/// IMPORTANT: SmartFormField is a StatefulWidget, but its state is trivial
/// (only holds the config reference). All real state lives in implementation states.
class SmartFormField extends StatelessWidget {
  /// Creates a SmartFormField.
  ///
  /// The [config] parameter is required and determines which field type
  /// will be rendered.
  ///
  /// Example:
  /// ```dart
  /// SmartFormField(
  ///   key: GlobalKey<SmartBaseShellState>(),  // Optional: for validation control
  ///   config: SmartTextConfig(
  ///     label: 'Username',
  ///     validators: [SmartValidators.required],
  ///   ),
  /// )
  /// ```
  const SmartFormField({required this.config, Key? key}) : _innerKey = key;

  /// The configuration object (sealed base class).
  ///
  /// Use the specific config subclass matching your desired field type:
  /// - SmartTextConfig for text input
  /// - SmartPasswordConfig for password (Phase 2)
  /// - SmartPhoneConfig for phone (Phase 3)
  /// - SmartOtpConfig for OTP (Phase 4)
  /// - SmartDateConfig for date picker (Phase 5)
  /// - SmartDropdownConfig for dropdown (Phase 6)
  /// - SmartFileConfig for file picker (Phase 7)
  final SmartFieldConfig config;

  /// The key that is forwarded to the concrete implementation widget.
  /// This allows consumers to use GlobalKey<SmartBaseShellState>.
  final Key? _innerKey;

  @override
  Widget build(BuildContext context) {
    // Pattern matching ensures all types are handled
    // If you add a new type, compiler will error here until you handle it
    return switch (config) {
      // PHASE 1 - Implemented
      final SmartTextConfig c => SmartTextFieldImpl(key: _innerKey, config: c),

      // // PHASE 2 - Stub
      // final SmartPasswordConfig c => SmartPasswordFieldImpl(
      //   key: _innerKey,
      //   config: c,
      // ),

      // // PHASE 3 - Stub
      // final SmartPhoneConfig c => SmartPhoneFieldImpl(
      //   key: _innerKey,
      //   config: c,
      // ),

      // // PHASE 4 - Stub
      // final SmartOtpConfig c => SmartOtpFieldImpl(key: _innerKey, config: c),

      // // PHASE 5 - Stub
      // final SmartDateConfig c => SmartDateFieldImpl(key: _innerKey, config: c),

      // // PHASE 6 - Stub
      // final SmartDropdownConfig c => SmartDropdownFieldImpl(
      //   key: _innerKey,
      //   config: c,
      // ),

      // // PHASE 7 - Stub
      // final SmartFileConfig c => SmartFileFieldImpl(key: _innerKey, config: c),
    };
  }
}
