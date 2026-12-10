// lib/src/widgets/base/smart_strength_meter.dart
//
// SmartStrengthMeter — animated 4-segment strength bar + label.
//
// KEPT IN base/ (not fields/) because it is a reusable sub-widget
// with no direct dependency on SmartPasswordFieldImpl.
// If future phases need a strength indicator (e.g., PIN strength),
// they can reuse this widget without importing the password impl.
//
// ANIMATION:
//   Each segment independently animates its width and color using
//   AnimatedContainer. The animation duration comes from the
//   kStrengthBarAnimationDuration constant — single source of truth.
//
// ACCESSIBILITY:
//   The Semantics wrapper announces the current strength label
//   to screen readers whenever it changes.

import 'package:flutter/material.dart';

import '../../core/constants/smart_constants.dart';
import '../../core/enums/password_strength.dart';

/// Animated 4-segment password strength bar with label.
///
/// Renders a row of 4 rectangular segments that fill left-to-right
/// as the password strength increases. Each segment animates its color
/// and width independently.
///
/// Consumed by [SmartPasswordFieldImpl] when
/// [SmartPasswordConfig.showStrengthMeter] is true.
///
/// Example (standalone use):
/// ```dart
/// SmartStrengthMeter(
///   strength: PasswordStrength.strong,
/// )
/// ```
class SmartStrengthMeter extends StatelessWidget {
  /// Creates a strength meter widget.
  const SmartStrengthMeter({
    required this.strength,
    this.isEmpty = false,
    super.key,
  });

  /// The current password strength level driving the display.
  final PasswordStrength strength;

  /// Leaves the bar empty until the user enters a password.
  final bool isEmpty;

  /// Total number of segments in the bar — fixed at 4.
  static const int _totalSegments = 4;

  /// Height of each segment rectangle.
  static const double _segmentHeight = 4.0;

  /// Gap between adjacent segments.
  static const double _segmentGap = 4.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filledCount = isEmpty ? 0 : strength.filledSegments;

    return Semantics(
      // Announce strength change to screen readers
      label: 'Password strength: ${strength.label}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── 4-segment bar ──────────────────────────────────────────────
          Row(
            children: List.generate(_totalSegments, (index) {
              final isFilled = index < filledCount;
              final isLast = index == _totalSegments - 1;

              return Expanded(
                child: Padding(
                  // Gap on right side of every segment except the last
                  padding: EdgeInsets.only(right: isLast ? 0 : _segmentGap),
                  child: AnimatedContainer(
                    duration: kStrengthBarAnimationDuration,
                    curve: Curves.easeInOut,
                    height: _segmentHeight,
                    decoration: BoxDecoration(
                      // Filled segment = strength color; empty = outline color
                      color: isFilled
                          ? strength.color
                          : theme.colorScheme.outline.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              );
            }),
          ),

          const SizedBox(height: 4),

          // ── Strength label ─────────────────────────────────────────────
          AnimatedSwitcher(
            duration: kStrengthBarAnimationDuration,
            child: Align(
              key: ValueKey(strength),
              alignment: Alignment.centerLeft,
              child: Text(
                strength.label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: strength == PasswordStrength.weak
                      ? theme.colorScheme.onSurface.withValues(alpha: 0.5)
                      : strength.color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
