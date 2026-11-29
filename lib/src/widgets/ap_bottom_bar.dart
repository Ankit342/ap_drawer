import 'package:curved_navigation_bar_pro/curved_navigation_bar_pro.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/ap_drawer_theme.dart';

/// One destination of an [ApBottomBar].
class ApBottomBarItem {
  /// Creates a bottom bar destination.
  const ApBottomBarItem({
    required this.icon,
    required this.label,
    this.activeIcon,
  });

  /// Icon shown while the destination is not selected.
  final IconData icon;

  /// Icon shown while the destination is selected. Defaults to [icon].
  final IconData? activeIcon;

  /// Text shown under the icon.
  final String label;
}

/// An animated bottom navigation bar with a gliding curved notch, built on
/// `curved_navigation_bar_pro` and themed by [ApDrawerTheme].
///
/// On wide screens (from [floatingBreakpoint]) the bar is limited to
/// [maxWidth], centered and lifted off the bottom edge with rounded corners,
/// so it behaves like a floating dock instead of stretching across a monitor.
/// On phones and tablets it stays attached to the bottom edge.
///
/// If your app runs on `material_ui` and the bar reports missing theme or
/// localization data, wrap your app in `MaterialUiCompatibilityBridge`.
class ApBottomBar extends StatelessWidget {
  /// Creates a bottom bar with two to six [items].
  const ApBottomBar({
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.backgroundColor,
    this.foregroundColor,
    this.activeIconColor,
    this.maxWidth = 560,
    this.cornerRadius = 22,
    this.floatingBreakpoint = 900,
    this.floatingMargin = 18,
    this.haptics = true,
    super.key,
  });

  /// The destinations, between two and six.
  final List<ApBottomBarItem> items;

  /// Index of the selected destination.
  final int currentIndex;

  /// Called with the index of the tapped destination.
  final ValueChanged<int> onTap;

  /// Background of the bar. Defaults to [ApDrawerTheme.primaryColor].
  final Color? backgroundColor;

  /// Color of labels, inactive icons and the raised bubble. Chosen
  /// automatically for contrast with the background when `null`.
  final Color? foregroundColor;

  /// Color of the selected icon inside the bubble. Defaults to the bar
  /// background.
  final Color? activeIconColor;

  /// Widest the bar may become, in logical pixels.
  final double maxWidth;

  /// Radius of the top corners of the bar.
  final double cornerRadius;

  /// Screen width from which the bar floats above the bottom edge.
  final double floatingBreakpoint;

  /// Gap between a floating bar and the bottom edge.
  final double floatingMargin;

  /// Whether tapping an item gives haptic feedback.
  final bool haptics;

  @override
  Widget build(BuildContext context) {
    final theme = ApDrawerTheme.of(context);
    final background = backgroundColor ?? theme.primaryColor;
    final foreground =
        foregroundColor ??
        (background.computeLuminance() > 0.5
            ? const Color(0xFF0E1625)
            : const Color(0xFFFFFFFF));

    return LayoutBuilder(
      builder: (context, constraints) {
        final available = constraints.maxWidth;
        final width = available.isFinite && available > maxWidth
            ? maxWidth
            : available;
        final floating = available.isFinite && available >= floatingBreakpoint;

        Widget bar = CurvedNavigationBarPro(
          items: <CurvedNavigationItemPro>[
            for (final item in items)
              CurvedNavigationItemPro(
                inactiveIcon: item.icon,
                activeIcon: item.activeIcon ?? item.icon,
                label: item.label,
              ),
          ],
          currentIndex: currentIndex,
          onTap: onTap,
          backgroundColor: background,
          activeColor: foreground,
          activeIconColor: activeIconColor ?? background,
          inactiveColor: foreground,
          fabColor: foreground,
          fabRadius: 28,
          fabGap: 5,
          fabSink: 18,
          notchShoulderRadius: 12,
          cornerRadius: cornerRadius,
          contentPadding: 8,
          elevation: 6,
          shadowColor: theme.shadowColor.withValues(alpha: 0.35),
          animationDuration: const Duration(milliseconds: 360),
          animationCurve: Curves.easeInOutCubic,
          activeTextStyle: theme.textStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: foreground,
            height: 1.2,
          ),
          inactiveTextStyle: theme.textStyle(
            fontSize: 10,
            color: foreground,
            height: 1.2,
          ),
          showLabel: true,
          inactiveIconSize: 24,
          activeIconSize: 28,
          hapticFeedback: haptics
              ? CNBPHapticFeedback.selectionClick
              : CNBPHapticFeedback.none,
        );

        if (floating) {
          // Round the bottom corners too, so the dock reads as a floating pill.
          bar = ClipRRect(
            borderRadius: BorderRadius.vertical(
              bottom: Radius.circular(cornerRadius),
            ),
            child: bar,
          );
        }

        return Align(
          heightFactor: 1,
          child: Padding(
            padding: EdgeInsets.only(bottom: floating ? floatingMargin : 0),
            child: SizedBox(width: width.isFinite ? width : null, child: bar),
          ),
        );
      },
    );
  }
}
