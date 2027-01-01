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
/// In right-to-left layouts, items and the raised active indicator are both
/// mirrored so the active pill always stays aligned with its tab.
///
/// If your app runs on `material_ui` and the bar reports missing theme or
/// localization data, wrap your app in `MaterialUiCompatibilityBridge`.
class ApBottomBar extends StatelessWidget {
  /// Creates a bottom bar with at least two [items].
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
    this.floating,
    this.haptics = true,
    this.showLabel = true,
    this.useSafeArea = true,
    this.elevation = 6,
    this.animationDuration = const Duration(milliseconds: 360),
    this.animationCurve = Curves.easeInOutCubic,
    super.key,
  }) : assert(items.length >= 2, 'ApBottomBar requires at least two items.');

  /// The destinations, typically between two and six.
  final List<ApBottomBarItem> items;

  /// Index of the selected destination (clamped safely to the valid range).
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

  /// Radius of the top corners of the bar (and bottom corners when floating).
  final double cornerRadius;

  /// Screen width from which the bar floats above the bottom edge.
  final double floatingBreakpoint;

  /// Gap between a floating bar and the bottom edge.
  final double floatingMargin;

  /// Explicit override for floating dock mode. When `null`, floats from
  /// [floatingBreakpoint].
  final bool? floating;

  /// Whether tapping an item gives haptic feedback.
  final bool haptics;

  /// Whether destination labels are shown below each icon.
  final bool showLabel;

  /// Whether to reserve bottom safe-area insets.
  final bool useSafeArea;

  /// Shadow elevation of the curved bar.
  final double elevation;

  /// Duration of the notch transition animation.
  final Duration animationDuration;

  /// Curve of the notch transition animation.
  final Curve animationCurve;

  @override
  Widget build(BuildContext context) {
    final theme = ApDrawerTheme.of(context);
    final background = backgroundColor ?? theme.primaryColor;
    final foreground =
        foregroundColor ??
        (background.computeLuminance() > 0.5
            ? const Color(0xFF0E1625)
            : const Color(0xFFFFFFFF));

    final safeIndex = currentIndex.clamp(0, items.length - 1).toInt();

    // CurvedNavigationBarPro mirrors its item Row in RTL but positions the
    // raised indicator from the left. Force LTR on the underlying bar and
    // mirror both item order and indices here so the indicator always aligns
    // with the active tab across every transition.
    final rtl = Directionality.of(context) == TextDirection.rtl;
    int mirror(int index) => rtl ? items.length - 1 - index : index;

    return LayoutBuilder(
      builder: (context, constraints) {
        final available = constraints.maxWidth;
        final width = available.isFinite && available > maxWidth
            ? maxWidth
            : available;
        final isFloating =
            floating ?? (available.isFinite && available >= floatingBreakpoint);

        Widget bar = CurvedNavigationBarPro(
          items: <CurvedNavigationItemPro>[
            for (var i = 0; i < items.length; i++)
              CurvedNavigationItemPro(
                inactiveIcon: items[mirror(i)].icon,
                activeIcon:
                    items[mirror(i)].activeIcon ?? items[mirror(i)].icon,
                label: items[mirror(i)].label,
              ),
          ],
          currentIndex: mirror(safeIndex),
          onTap: (index) => onTap(mirror(index)),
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
          elevation: elevation,
          shadowColor: theme.shadowColor.withValues(alpha: 0.35),
          animationDuration: animationDuration,
          animationCurve: animationCurve,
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
          showLabel: showLabel,
          useSafeArea: useSafeArea,
          inactiveIconSize: 24,
          activeIconSize: 28,
          hapticFeedback: haptics
              ? CNBPHapticFeedback.selectionClick
              : CNBPHapticFeedback.none,
        );

        bar = Directionality(textDirection: TextDirection.ltr, child: bar);

        if (isFloating) {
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
            padding: EdgeInsets.only(bottom: isFloating ? floatingMargin : 0),
            child: SizedBox(
              width: width.isFinite ? width : null,
              child: RepaintBoundary(child: bar),
            ),
          ),
        );
      },
    );
  }
}
