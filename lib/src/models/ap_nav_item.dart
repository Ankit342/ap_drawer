import 'package:flutter/widgets.dart';

/// A second-level entry shown under an expandable [ApNavItem].
@immutable
class ApNavChild {
  /// Creates a child entry with a [title] and an optional [onTap] callback.
  const ApNavChild({required this.title, this.onTap});

  /// Text displayed for this entry.
  final String title;

  /// Called after the drawer has closed when the entry is tapped.
  final VoidCallback? onTap;
}

/// Describes one row of the drawer menu, independent of any router or state
/// management solution.
@immutable
class ApNavItem {
  /// Creates a navigation item.
  const ApNavItem({
    required this.title,
    this.id,
    this.icon,
    this.leading,
    this.trailing,
    this.onTap,
    this.children = const <ApNavChild>[],
  });

  /// Text displayed for this item.
  final String title;

  /// Stable identifier. Falls back to [title] when omitted.
  final String? id;

  /// Icon shown in the leading tile when [leading] is `null`.
  final IconData? icon;

  /// Custom widget shown in the leading tile, such as an image or SVG.
  /// Takes priority over [icon].
  final Widget? leading;

  /// Widget shown at the end of the row instead of the default chevron.
  final Widget? trailing;

  /// Called after the drawer has closed when the item is tapped.
  ///
  /// Ignored for expandable items, which toggle their children instead.
  final VoidCallback? onTap;

  /// Second-level entries. A non-empty list makes the item expandable.
  final List<ApNavChild> children;

  /// The identifier used to track selection and expansion.
  String get effectiveId => id ?? title;

  /// Whether this item expands to show [children].
  bool get isExpandable => children.isNotEmpty;
}
