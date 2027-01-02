import 'package:ap_bottom_bar/ap_bottom_bar.dart' as apb;
import 'package:material_ui/material_ui.dart';

import '../theme/ap_drawer_theme.dart';

export 'package:ap_bottom_bar/ap_bottom_bar.dart'
    show ApBottomBarItem, ApBottomBarPreset, ApBottomBarShape, ApBottomBarStyle;

/// Theme-aware wrapper around the standalone [apb.ApBottomBar] package.
///
/// Automatically picks up [ApDrawerTheme] colors when [backgroundColor],
/// [foregroundColor], or [activeIconColor] are omitted, while unlocking all
/// **6 bar shapes**, **20 style presets**, native RTL alignment, badges,
/// disabled items, and custom widget icon support from `ap_bottom_bar`.
class ApBottomBar extends StatelessWidget {
  /// Creates an animated bottom navigation bar backed by `ap_bottom_bar`.
  const ApBottomBar({
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.preset,
    this.shape,
    this.style,
    this.backgroundColor,
    this.foregroundColor,
    this.activeIconColor,
    this.accentColor,
    this.maxWidth = 560,
    this.cornerRadius = 22,
    this.floatingBreakpoint = 900,
    this.floatingMargin = 18,
    this.floating,
    this.haptics = false,
    this.showLabel = true,
    this.useSafeArea = true,
    this.elevation = 6,
    this.animationDuration = const Duration(milliseconds: 340),
    this.animationCurve = Curves.easeInOutCubic,
    super.key,
  }) : assert(items.length >= 2, 'ApBottomBar requires at least two items.');

  /// Navigation destinations (at least two).
  final List<apb.ApBottomBarItem> items;

  /// Active destination index (clamped safely to the valid range).
  final int currentIndex;

  /// Called with the logical index of the tapped enabled destination.
  final ValueChanged<int> onTap;

  /// Optional preset from `ap_bottom_bar`. When `null`, uses [ApDrawerTheme].
  final apb.ApBottomBarPreset? preset;

  /// Optional bar shape geometry override (`curvedNotch`, `convexBump`,
  /// `floatingPill`, `flatIndicator`, `spotlight`, `splitIsland`).
  final apb.ApBottomBarShape? shape;

  /// Optional full style override. Takes priority over [preset].
  final apb.ApBottomBarStyle? style;

  /// Background fill color. Defaults to [ApDrawerTheme.primaryColor] when no
  /// [preset] or [style] is specified.
  final Color? backgroundColor;

  /// Color of labels, inactive icons, and the raised active bubble.
  final Color? foregroundColor;

  /// Color of the active icon inside the floating bubble/pill.
  final Color? activeIconColor;

  /// Accent indicator/dot/spotlight color.
  final Color? accentColor;

  /// Widest the bar may become before centering as a floating dock.
  final double maxWidth;

  /// Top corner radius (and bottom radius when floating).
  final double cornerRadius;

  /// Screen width threshold above which floating dock mode activates.
  final double floatingBreakpoint;

  /// Gap between a floating bar and the bottom edge.
  final double floatingMargin;

  /// Explicit override for floating mode (`null` = responsive breakpoint).
  final bool? floating;

  /// Whether tapping an item triggers a subtle haptic click.
  final bool haptics;

  /// Whether destination labels are shown below each icon.
  final bool showLabel;

  /// Whether bottom safe-area insets are reserved.
  final bool useSafeArea;

  /// Shadow elevation of the bar.
  final double elevation;

  /// Duration of the indicator transition animation.
  final Duration animationDuration;

  /// Curve of the indicator transition animation.
  final Curve animationCurve;

  @override
  Widget build(BuildContext context) {
    final theme = ApDrawerTheme.of(context);
    final useThemeColors = preset == null && style == null;
    final resolvedBg =
        backgroundColor ?? (useThemeColors ? theme.primaryColor : null);
    final effectiveBg = resolvedBg ?? (style ?? preset!.style).backgroundColor;
    final resolvedFg =
        foregroundColor ??
        (useThemeColors
            ? (effectiveBg.computeLuminance() > 0.5
                  ? const Color(0xFF0E1625)
                  : const Color(0xFFFFFFFF))
            : null);
    final resolvedActiveIcon =
        activeIconColor ?? (useThemeColors ? effectiveBg : null);

    return apb.ApBottomBar(
      items: items,
      currentIndex: currentIndex,
      onTap: onTap,
      preset: preset ?? apb.ApBottomBarPreset.midnight,
      shape: shape,
      style: style,
      backgroundColor: resolvedBg,
      foregroundColor: resolvedFg,
      activeIconColor: resolvedActiveIcon,
      accentColor: accentColor,
      maxWidth: maxWidth,
      cornerRadius: cornerRadius,
      floatingBreakpoint: floatingBreakpoint,
      floatingMargin: floatingMargin,
      floating: floating,
      haptics: haptics,
      showLabel: showLabel,
      useSafeArea: useSafeArea,
      elevation: elevation,
      animationDuration: animationDuration,
      animationCurve: animationCurve,
    );
  }
}
