import 'package:flutter/foundation.dart';

import '../core/ap_drawer.dart';

/// Holds the active [ApDrawerStyle] and notifies listeners when it changes.
///
/// The package does not store anything itself. To persist the user's choice,
/// save the value in [onChanged] and restore it at startup with [restore].
class ApDrawerStyleController extends ValueNotifier<ApDrawerStyle> {
  /// Creates a controller that starts with [initial].
  ApDrawerStyleController({
    ApDrawerStyle initial = ApDrawerStyle.slide,
    this.onChanged,
  }) : super(initial);

  /// Called after the user selects a different style through [select].
  final ValueChanged<ApDrawerStyle>? onChanged;

  /// Parses a style from its [ApDrawerStyle.name], for example a stored value.
  ///
  /// Returns [fallback] when [name] is `null` or unknown.
  static ApDrawerStyle parse(
    String? name, {
    ApDrawerStyle fallback = ApDrawerStyle.slide,
  }) {
    for (final style in ApDrawerStyle.values) {
      if (style.name == name) {
        return style;
      }
    }
    return fallback;
  }

  /// Switches to [style] and reports the change through [onChanged].
  void select(ApDrawerStyle style) {
    if (style == value) {
      return;
    }
    value = style;
    onChanged?.call(style);
  }

  /// Restores a previously stored style name without calling [onChanged].
  void restore(String? name) {
    value = parse(name, fallback: value);
  }
}
