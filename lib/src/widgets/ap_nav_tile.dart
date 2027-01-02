import 'package:material_ui/material_ui.dart';

import '../models/ap_nav_item.dart';
import '../theme/ap_drawer_theme.dart';

/// The square icon container shown at the start of a navigation row.
class ApNavIconBox extends StatelessWidget {
  /// Creates an icon box for [item].
  ///
  /// A custom [ApNavItem.leading] widget is shown as is; an
  /// [ApNavItem.icon] is tinted to match the [selected] state.
  const ApNavIconBox({required this.item, this.selected = false, super.key});

  /// The item whose icon is displayed.
  final ApNavItem item;

  /// Whether the box is drawn in its highlighted state.
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = ApDrawerTheme.of(context);
    return Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: selected ? theme.primaryColor : theme.tileHoverColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child:
          item.leading ??
          Icon(
            item.icon ?? Icons.grid_view_rounded,
            size: 19,
            color: selected ? theme.onPrimaryColor : theme.mutedTextColor,
          ),
    );
  }
}

/// A tappable row for a plain (non-expandable) [ApNavItem].
class ApNavTile extends StatelessWidget {
  /// Creates a tile for [item].
  const ApNavTile({
    required this.item,
    this.onTap,
    this.selected = false,
    super.key,
  });

  /// The item displayed by this tile.
  final ApNavItem item;

  /// Called when the tile is tapped.
  final VoidCallback? onTap;

  /// Whether the tile is drawn as the current destination.
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = ApDrawerTheme.of(context);
    final radius = BorderRadius.circular(theme.tileRadius);
    final badgeText = item.effectiveBadge;
    return Semantics(
      button: true,
      enabled: item.enabled,
      selected: selected,
      child: Opacity(
        opacity: item.enabled ? 1.0 : 0.45,
        child: Material(
          color: selected ? theme.selectedTileColor : Colors.transparent,
          borderRadius: radius,
          child: InkWell(
            onTap: item.enabled ? onTap : null,
            borderRadius: radius,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: <Widget>[
                  ApNavIconBox(item: item, selected: selected),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      item.title,
                      style: theme.textStyle(
                        color: selected ? theme.primaryColor : theme.textColor,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                  if (badgeText != null) ...<Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: theme.primaryColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        badgeText,
                        style: theme.textStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: theme.primaryColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                  item.trailing ??
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 19,
                        color: theme.subtleTextColor,
                      ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A row that expands to reveal the [ApNavItem.children] of its item.
class ApExpandableNavTile extends StatelessWidget {
  /// Creates an expandable tile for [item].
  const ApExpandableNavTile({
    required this.item,
    required this.expanded,
    required this.onToggle,
    this.onChildTap,
    super.key,
  });

  /// The item displayed by this tile.
  final ApNavItem item;

  /// Whether the children are currently visible.
  final bool expanded;

  /// Called when the header row is tapped.
  final VoidCallback onToggle;

  /// Called when one of the children is tapped.
  final ValueChanged<ApNavChild>? onChildTap;

  @override
  Widget build(BuildContext context) {
    final theme = ApDrawerTheme.of(context);
    final radius = BorderRadius.circular(theme.tileRadius);
    return Column(
      children: <Widget>[
        Material(
          color: expanded ? theme.selectedTileColor : Colors.transparent,
          borderRadius: radius,
          child: InkWell(
            onTap: onToggle,
            borderRadius: radius,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              child: Row(
                children: <Widget>[
                  ApNavIconBox(item: item, selected: expanded),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      item.title,
                      style: theme.textStyle(
                        color: theme.primaryColor,
                        fontWeight: expanded
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: expanded ? 0.5 : 0.0,
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeInOutCubic,
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: theme.subtleTextColor,
                      size: 22,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeInOut,
          child: expanded && item.isExpandable
              ? Container(
                  margin: const EdgeInsetsDirectional.only(
                    start: 48,
                    top: 4,
                    bottom: 8,
                  ),
                  padding: const EdgeInsetsDirectional.only(start: 12),
                  decoration: BoxDecoration(
                    border: BorderDirectional(
                      start: BorderSide(color: theme.accentColor, width: 2),
                    ),
                  ),
                  child: Column(
                    children: <Widget>[
                      for (final child in item.children)
                        _ChildRow(
                          child: child,
                          onTap: onChildTap == null
                              ? null
                              : () => onChildTap!(child),
                        ),
                    ],
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}

class _ChildRow extends StatelessWidget {
  const _ChildRow({required this.child, required this.onTap});

  final ApNavChild child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = ApDrawerTheme.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Row(
            children: <Widget>[
              Icon(Icons.circle, size: 6, color: theme.accentColor),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  child.title,
                  style: theme.textStyle(
                    fontSize: 13,
                    color: theme.mutedTextColor,
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 17,
                color: theme.subtleTextColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
