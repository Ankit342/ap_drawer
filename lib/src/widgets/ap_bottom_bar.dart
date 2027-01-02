import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/ap_drawer_theme.dart';

/// One destination of an [ApBottomBar].
class ApBottomBarItem {
  /// Creates a bottom bar destination.
  const ApBottomBarItem({
    required this.icon,
    required this.label,
    this.activeIcon,
    this.badgeCount = 0,
  });

  /// Icon shown while the destination is not selected.
  final IconData icon;

  /// Icon shown while the destination is selected. Defaults to [icon].
  final IconData? activeIcon;

  /// Text shown under the icon.
  final String label;

  /// Optional unread badge count shown on the destination icon.
  final int badgeCount;
}

/// A zero-dependency animated bottom navigation bar with a gliding curved
/// notch, native RTL support, and [ApDrawerTheme] integration.
///
/// Built purely on `package:material_ui` — no third-party dependencies and no
/// `MaterialUiCompatibilityBridge` required.
///
/// On wide screens (from [floatingBreakpoint]) the bar is limited to
/// [maxWidth], centered and lifted off the bottom edge with rounded corners,
/// so it behaves like a floating dock instead of stretching across a monitor.
/// On phones and tablets it stays attached to the bottom edge.
class ApBottomBar extends StatefulWidget {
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
    this.haptics = false,
    this.showLabel = true,
    this.useSafeArea = true,
    this.elevation = 6,
    this.animationDuration = const Duration(milliseconds: 340),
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

  /// Whether tapping an item triggers a subtle haptic selection click.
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
  State<ApBottomBar> createState() => _ApBottomBarState();
}

class _ApBottomBarState extends State<ApBottomBar>
    with SingleTickerProviderStateMixin {
  static const double _barHeight = 68;
  static const double _fabRadius = 26;
  static const double _fabLift = 16;

  late AnimationController _controller;
  late double _fromSlot;
  late double _toSlot;

  int get _safeIndex =>
      widget.currentIndex.clamp(0, widget.items.length - 1).toInt();

  double _slotFor(int logicalIndex, bool rtl) =>
      (rtl ? widget.items.length - 1 - logicalIndex : logicalIndex).toDouble();

  double get _animatedSlot {
    final t = widget.animationCurve.transform(
      _controller.value.clamp(0.0, 1.0),
    );
    return _fromSlot + (_toSlot - _fromSlot) * t;
  }

  @override
  void initState() {
    super.initState();
    _fromSlot = _safeIndex.toDouble();
    _toSlot = _fromSlot;
    _controller = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
      value: 1.0,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final target = _slotFor(_safeIndex, rtl);
    if ((target - _toSlot).abs() > 0.001) {
      _fromSlot = _animatedSlot;
      _toSlot = target;
      if (MediaQuery.disableAnimationsOf(context)) {
        _controller.value = 1.0;
      } else {
        _controller
          ..value = 0.0
          ..forward();
      }
    }
  }

  @override
  void didUpdateWidget(ApBottomBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animationDuration != widget.animationDuration) {
      _controller.duration = widget.animationDuration;
    }
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final target = _slotFor(_safeIndex, rtl);
    if ((target - _toSlot).abs() > 0.001 ||
        oldWidget.items.length != widget.items.length) {
      _fromSlot = _animatedSlot.clamp(
        0.0,
        (widget.items.length - 1).toDouble(),
      );
      _toSlot = target;
      if (MediaQuery.disableAnimationsOf(context)) {
        _controller.value = 1.0;
      } else {
        _controller
          ..value = 0.0
          ..forward();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap(int logicalIndex) {
    if (widget.haptics) {
      HapticFeedback.selectionClick();
    }
    widget.onTap(logicalIndex);
  }

  @override
  Widget build(BuildContext context) {
    final theme = ApDrawerTheme.of(context);
    final background = widget.backgroundColor ?? theme.primaryColor;
    final foreground =
        widget.foregroundColor ??
        (background.computeLuminance() > 0.5
            ? const Color(0xFF0E1625)
            : const Color(0xFFFFFFFF));
    final activeIconTint = widget.activeIconColor ?? background;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final count = widget.items.length;
    final activeLogical = _safeIndex;
    final bottomInset = widget.useSafeArea
        ? MediaQuery.paddingOf(context).bottom
        : 0.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final available = constraints.maxWidth;
        final barWidth = available.isFinite && available > widget.maxWidth
            ? widget.maxWidth
            : (available.isFinite ? available : 360.0);
        final isFloating =
            widget.floating ??
            (available.isFinite && available >= widget.floatingBreakpoint);
        final totalHeight = _barHeight + _fabLift + bottomInset;

        final activeItem = widget.items[activeLogical];

        Widget content = SizedBox(
          width: barWidth,
          height: totalHeight,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final slot = _animatedSlot.clamp(0.0, (count - 1).toDouble());
              final slotWidth = barWidth / count;
              final notchCenterX = (slot + 0.5) * slotWidth;
              final fabTop = 2.0;

              return Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  // Curved notched bar background + elevation shadow
                  Positioned(
                    top: _fabLift,
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: CustomPaint(
                      painter: _CurvedBottomBarPainter(
                        color: background,
                        shadowColor: theme.shadowColor.withValues(alpha: 0.32),
                        elevation: widget.elevation,
                        notchCenterX: notchCenterX,
                        notchRadius: _fabRadius + 6,
                        topRadius: widget.cornerRadius,
                        bottomRadius: isFloating ? widget.cornerRadius : 0,
                      ),
                    ),
                  ),
                  // Floating circular active indicator pill
                  Positioned(
                    top: fabTop,
                    left: notchCenterX - _fabRadius,
                    width: _fabRadius * 2,
                    height: _fabRadius * 2,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: foreground,
                          shape: BoxShape.circle,
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: theme.shadowColor.withValues(alpha: 0.25),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Center(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            child: Icon(
                              activeItem.activeIcon ?? activeItem.icon,
                              key: ValueKey<int>(activeLogical),
                              size: 26,
                              color: activeIconTint,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Interactive destination slots
                  Positioned(
                    top: _fabLift,
                    left: 0,
                    right: 0,
                    bottom: bottomInset,
                    child: Row(
                      // Keep physical slot ordering left-to-right so visual
                      // index always matches notchCenterX; logical indices
                      // mirror cleanly for RTL above.
                      textDirection: TextDirection.ltr,
                      children: <Widget>[
                        for (var visual = 0; visual < count; visual++)
                          () {
                            final logical = rtl ? count - 1 - visual : visual;
                            final item = widget.items[logical];
                            final selected = logical == activeLogical;
                            return Expanded(
                              child: Semantics(
                                button: true,
                                selected: selected,
                                label: item.label,
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => _handleTap(logical),
                                  child: Padding(
                                    padding: const EdgeInsets.only(
                                      top: 6,
                                      bottom: 6,
                                    ),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: <Widget>[
                                        if (!selected)
                                          _IconWithBadge(
                                            icon: item.icon,
                                            color: foreground.withValues(
                                              alpha: 0.88,
                                            ),
                                            badgeCount: item.badgeCount,
                                            badgeColor: theme.dangerColor,
                                          )
                                        else
                                          const SizedBox(height: 24),
                                        if (widget.showLabel) ...<Widget>[
                                          const SizedBox(height: 3),
                                          Text(
                                            item.label,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: theme.textStyle(
                                              fontSize: selected ? 11 : 10,
                                              fontWeight: selected
                                                  ? FontWeight.w800
                                                  : FontWeight.w500,
                                              color: foreground.withValues(
                                                alpha: selected ? 1.0 : 0.84,
                                              ),
                                              height: 1.15,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }(),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        );

        return Align(
          heightFactor: 1,
          child: Padding(
            padding: EdgeInsets.only(
              bottom: isFloating ? widget.floatingMargin : 0,
            ),
            child: RepaintBoundary(child: content),
          ),
        );
      },
    );
  }
}

class _IconWithBadge extends StatelessWidget {
  const _IconWithBadge({
    required this.icon,
    required this.color,
    required this.badgeCount,
    required this.badgeColor,
  });

  final IconData icon;
  final Color color;
  final int badgeCount;
  final Color badgeColor;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Icon(icon, size: 23, color: color),
        if (badgeCount > 0)
          PositionedDirectional(
            top: -5,
            end: -8,
            child: Container(
              constraints: const BoxConstraints(minWidth: 15, minHeight: 15),
              padding: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                color: badgeColor,
                borderRadius: BorderRadius.circular(99),
              ),
              alignment: Alignment.center,
              child: Text(
                badgeCount > 99 ? '99+' : '$badgeCount',
                style: const TextStyle(
                  fontSize: 8.5,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFFFFFFFF),
                  height: 1.0,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _CurvedBottomBarPainter extends CustomPainter {
  const _CurvedBottomBarPainter({
    required this.color,
    required this.shadowColor,
    required this.elevation,
    required this.notchCenterX,
    required this.notchRadius,
    required this.topRadius,
    required this.bottomRadius,
  });

  final Color color;
  final Color shadowColor;
  final double elevation;
  final double notchCenterX;
  final double notchRadius;
  final double topRadius;
  final double bottomRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final tr = math.min(topRadius, math.min(w * 0.25, h * 0.45));
    final br = math.min(bottomRadius, math.min(w * 0.25, h * 0.45));
    final shoulder = 12.0;
    final cx = notchCenterX.clamp(
      tr + notchRadius + 4,
      w - tr - notchRadius - 4,
    );
    final leftStart = cx - notchRadius - shoulder;
    final rightEnd = cx + notchRadius + shoulder;
    final notchDepth = notchRadius * 0.56;

    final path = Path()
      ..moveTo(0, tr)
      ..quadraticBezierTo(0, 0, tr, 0)
      ..lineTo(math.max(tr, leftStart), 0)
      ..cubicTo(
        cx - notchRadius * 0.95,
        0,
        cx - notchRadius * 0.92,
        notchDepth,
        cx,
        notchDepth,
      )
      ..cubicTo(
        cx + notchRadius * 0.92,
        notchDepth,
        cx + notchRadius * 0.95,
        0,
        math.min(w - tr, rightEnd),
        0,
      )
      ..lineTo(w - tr, 0)
      ..quadraticBezierTo(w, 0, w, tr)
      ..lineTo(w, h - br)
      ..quadraticBezierTo(w, h, w - br, h)
      ..lineTo(br, h)
      ..quadraticBezierTo(0, h, 0, h - br)
      ..close();

    if (elevation > 0) {
      canvas.drawShadow(path, shadowColor, elevation, true);
    }
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_CurvedBottomBarPainter old) =>
      old.color != color ||
      old.notchCenterX != notchCenterX ||
      old.topRadius != topRadius ||
      old.bottomRadius != bottomRadius ||
      old.elevation != elevation;
}
