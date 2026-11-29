import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Chooses which screen insets (notch, status bar, home indicator, rounded
/// corners) the drawer menu keeps clear.
///
/// The default protects the top and bottom, which suits most phones. Enable
/// [left] or [right] for landscape devices, or add [minimum] padding that
/// applies even on screens without insets.
@immutable
class ApSafeArea {
  /// Creates a safe-area rule.
  const ApSafeArea({
    this.top = true,
    this.bottom = true,
    this.left = false,
    this.right = false,
    this.minimum = EdgeInsets.zero,
  });

  /// Ignores every system inset. Only [minimum] padding is applied.
  const ApSafeArea.none({this.minimum = EdgeInsets.zero})
    : top = false,
      bottom = false,
      left = false,
      right = false;

  /// Keeps all four sides clear of system insets.
  const ApSafeArea.all({this.minimum = EdgeInsets.zero})
    : top = true,
      bottom = true,
      left = true,
      right = true;

  /// The default used by the shell: top and bottom insets plus at least 16
  /// logical pixels of breathing room above and below the menu, even on
  /// screens without system insets such as desktop browsers.
  static const ApSafeArea standard = ApSafeArea(
    minimum: EdgeInsets.symmetric(vertical: 16),
  );

  /// Keeps the menu below the status bar and notch.
  final bool top;

  /// Keeps the menu above the home indicator and navigation bar.
  final bool bottom;

  /// Keeps the menu clear of the physical left inset.
  final bool left;

  /// Keeps the menu clear of the physical right inset.
  final bool right;

  /// Padding applied on every side regardless of the system insets.
  final EdgeInsets minimum;

  /// Combines the enabled system [insets] with [minimum].
  EdgeInsets resolve(EdgeInsets insets) {
    return EdgeInsets.fromLTRB(
      math.max(left ? insets.left : 0.0, minimum.left),
      math.max(top ? insets.top : 0.0, minimum.top),
      math.max(right ? insets.right : 0.0, minimum.right),
      math.max(bottom ? insets.bottom : 0.0, minimum.bottom),
    );
  }
}
