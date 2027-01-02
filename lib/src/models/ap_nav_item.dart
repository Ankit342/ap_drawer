import 'package:flutter/widgets.dart';

/// A second-level entry shown under an expandable [ApNavItem].
@immutable
class ApNavChild {
  /// Creates a child entry with a [title] and an optional [onTap] callback.
  const ApNavChild({
    required this.title,
    this.onTap,
    this.badge,
    this.enabled = true,
  });

  /// Text displayed for this entry.
  final String title;

  /// Called after the drawer has closed when the entry is tapped.
  final VoidCallback? onTap;

  /// Optional short badge label shown beside the child entry.
  final String? badge;

  /// Whether the child entry can be tapped.
  final bool enabled;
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
    this.badge,
    this.badgeCount,
    this.enabled = true,
    this.visible = true,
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

  /// Optional text badge displayed near the end of the row (e.g. `'NEW'`).
  final String? badge;

  /// Optional numeric badge count (e.g. `3`, formatted `'99+'` above 99).
  final int? badgeCount;

  /// Whether the item responds to taps. Disabled items appear dimmed.
  final bool enabled;

  /// Whether the item is shown in the menu or desktop rail.
  final bool visible;

  /// Resolved badge label (`badge` takes priority over `badgeCount`).
  String? get effectiveBadge {
    if (badge != null && badge!.isNotEmpty) return badge;
    if (badgeCount != null && badgeCount! > 0) {
      return badgeCount! > 99 ? '99+' : '$badgeCount';
    }
    return null;
  }

  /// The identifier used to track selection and expansion.
  String get effectiveId => id ?? title;

  /// Whether this item expands to show [children].
  bool get isExpandable => children.isNotEmpty;
}
