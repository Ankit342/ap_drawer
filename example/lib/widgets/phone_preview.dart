import 'package:ap_drawer/ap_drawer.dart';
import 'package:material_ui/material_ui.dart';

/// A realistic, interactive mobile phone preview showcasing one [ApDrawerStyle].
///
/// Tap the menu icon, tap the preview body, or edge-swipe horizontally inside
/// the phone screen to test the real [ApDrawer] transition live.
class PhonePreview extends StatelessWidget {
  /// Creates a live phone preview for [style].
  const PhonePreview({
    required this.style,
    this.direction = ApDrawerDirection.start,
    this.drawerWidth = 0.72,
    this.dragThreshold = 0.4,
    this.minFlingVelocity = 365,
    this.animationDuration = const Duration(milliseconds: 360),
    this.borderRadius = 26,
    this.animateItems = true,
    this.selected = false,
    this.maxWidth = 280,
    super.key,
  });

  /// Transition style demonstrated inside the device.
  final ApDrawerStyle style;

  /// Logical side from which the preview drawer opens.
  final ApDrawerDirection direction;

  /// Drawer width fraction inside the phone viewport.
  final double drawerWidth;

  /// Drag threshold forwarded to [ApDrawer].
  final double dragThreshold;

  /// Minimum fling velocity forwarded to [ApDrawer].
  final double minFlingVelocity;

  /// Duration of the open/close transition.
  final Duration animationDuration;

  /// Content corner radius when open.
  final double borderRadius;

  /// Whether menu items animate in staggered sequence.
  final bool animateItems;

  /// Highlights the device bezel when active on the site.
  final bool selected;

  /// Maximum rendered width of the phone bezel.
  final double maxWidth;

  static const Size _screen = Size(290, 580);

  @override
  Widget build(BuildContext context) {
    final theme = ApDrawerTheme.of(context);
    final isDark = theme.pageBackground.computeLuminance() < 0.4;
    final bezelColor = isDark
        ? const Color(0xFF0B1120)
        : const Color(0xFF1E293B);
    final borderColor = selected ? theme.primaryColor : const Color(0xFF334155);

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: FittedBox(
        fit: BoxFit.contain,
        child: RepaintBoundary(
          child: Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: bezelColor,
              borderRadius: BorderRadius.circular(42),
              border: Border.all(
                color: borderColor,
                width: selected ? 2.5 : 1.5,
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: selected
                      ? theme.primaryColor.withValues(alpha: 0.28)
                      : Colors.black.withValues(alpha: isDark ? 0.45 : 0.16),
                  blurRadius: selected ? 28 : 18,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(33),
              child: SizedBox.fromSize(
                size: _screen,
                child: MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    size: _screen,
                    padding: const EdgeInsets.only(top: 30, bottom: 16),
                    viewPadding: const EdgeInsets.only(top: 30, bottom: 16),
                  ),
                  child: Stack(
                    children: <Widget>[
                      ApDrawer(
                        style: style,
                        direction: direction,
                        drawerWidth: drawerWidth,
                        minScale: style.recommendedMinScale,
                        borderRadius: borderRadius,
                        dragEnabled: true,
                        dragThreshold: dragThreshold,
                        minFlingVelocity: minFlingVelocity,
                        edgeDragWidth: 44,
                        animationDuration: animationDuration,
                        animateItems: animateItems,
                        menuPadding: const EdgeInsets.fromLTRB(12, 42, 12, 24),
                        decoration: BoxDecoration(
                          color: theme.drawerBackground,
                        ),
                        contentColor: theme.pageBackground,
                        header: _PreviewDrawerHeader(theme: theme),
                        footer: _PreviewDrawerFooter(theme: theme),
                        items: <ApDrawerItem>[
                          _previewItem(theme, Icons.home_rounded, 'Home', true),
                          _previewItem(
                            theme,
                            Icons.auto_awesome_motion_rounded,
                            'Styles',
                            false,
                          ),
                          _previewItem(
                            theme,
                            Icons.tune_rounded,
                            'Playground',
                            false,
                          ),
                          _previewItem(
                            theme,
                            Icons.settings_outlined,
                            'Settings',
                            false,
                          ),
                        ],
                        content: _PreviewAppContent(
                          style: style,
                          direction: direction,
                          theme: theme,
                          isDark: isDark,
                        ),
                      ),
                      // Status bar & Dynamic Island overlay
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: IgnorePointer(
                          child: Container(
                            height: 30,
                            padding: const EdgeInsets.symmetric(horizontal: 18),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: <Widget>[
                                Text(
                                  '9:41',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: theme.textColor,
                                    decoration: TextDecoration.none,
                                  ),
                                ),
                                Container(
                                  width: 72,
                                  height: 18,
                                  decoration: BoxDecoration(
                                    color: Colors.black,
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    Icon(
                                      Icons.wifi_rounded,
                                      size: 11,
                                      color: theme.textColor,
                                    ),
                                    const SizedBox(width: 3),
                                    Icon(
                                      Icons.battery_full_rounded,
                                      size: 12,
                                      color: theme.textColor,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      // Home indicator pill
                      Positioned(
                        bottom: 6,
                        left: 0,
                        right: 0,
                        child: IgnorePointer(
                          child: Center(
                            child: Container(
                              width: 96,
                              height: 4,
                              decoration: BoxDecoration(
                                color: theme.textColor.withValues(alpha: 0.25),
                                borderRadius: BorderRadius.circular(99),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  ApDrawerItem _previewItem(
    ApDrawerTheme theme,
    IconData icon,
    String label,
    bool active,
  ) {
    return ApDrawerItem(
      onPressed: () {},
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: active ? theme.selectedTileColor : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: <Widget>[
            Icon(
              icon,
              size: 16,
              color: active ? theme.primaryColor : theme.mutedTextColor,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: theme.textStyle(
                  fontSize: 12,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  color: active ? theme.primaryColor : theme.textColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PreviewDrawerHeader extends StatelessWidget {
  const _PreviewDrawerHeader({required this.theme});

  final ApDrawerTheme theme;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 4, 6, 12),
      child: Row(
        children: <Widget>[
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: <Color>[theme.primaryColor, theme.accentColor],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: const Text(
              'AP',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  'ap_drawer',
                  style: theme.textStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: theme.textColor,
                  ),
                ),
                Text(
                  'v0.2.0',
                  style: theme.textStyle(
                    fontSize: 10,
                    color: theme.mutedTextColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewDrawerFooter extends StatelessWidget {
  const _PreviewDrawerFooter({required this.theme});

  final ApDrawerTheme theme;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 10, 6, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: theme.tileHoverColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: theme.borderColor),
        ),
        child: Row(
          children: <Widget>[
            Icon(Icons.swipe_rounded, size: 14, color: theme.primaryColor),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'Swipe or press Esc',
                style: theme.textStyle(
                  fontSize: 10,
                  color: theme.mutedTextColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PreviewAppContent extends StatelessWidget {
  const _PreviewAppContent({
    required this.style,
    required this.direction,
    required this.theme,
    required this.isDark,
  });

  final ApDrawerStyle style;
  final ApDrawerDirection direction;
  final ApDrawerTheme theme;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final menuButton = IconButton(
      tooltip: 'Open ${style.label} menu',
      icon: Icon(Icons.menu_rounded, color: theme.textColor, size: 22),
      onPressed: () => ApDrawer.of(context)?.toggle(),
    );

    return Scaffold(
      backgroundColor: theme.pageBackground,
      body: SafeArea(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => ApDrawer.of(context)?.toggle(),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    if (direction == ApDrawerDirection.start) menuButton,
                    Expanded(
                      child: Text(
                        style.label,
                        textAlign: direction == ApDrawerDirection.start
                            ? TextAlign.start
                            : TextAlign.start,
                        style: theme.textStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: theme.textColor,
                        ),
                      ),
                    ),
                    if (direction == ApDrawerDirection.end) menuButton,
                  ],
                ),
                const SizedBox(height: 8),
                // Mini Hero card
                Container(
                  height: 128,
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: <Color>[
                        theme.primaryColor.withValues(
                          alpha: isDark ? 0.28 : 0.92,
                        ),
                        theme.accentColor.withValues(
                          alpha: isDark ? 0.24 : 0.85,
                        ),
                      ],
                    ),
                    border: Border.all(
                      color: theme.primaryColor.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.24),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          style.category.label.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Tap to preview',
                            style: theme.textStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            style.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textStyle(
                              fontSize: 10.5,
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                // Quick stat row
                Row(
                  children: <Widget>[
                    _miniMetric(theme, 'FPS', '60/120'),
                    const SizedBox(width: 8),
                    _miniMetric(
                      theme,
                      'Scale',
                      style.recommendedMinScale.toStringAsFixed(2),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                for (var i = 0; i < 3; i++)
                  Container(
                    height: 54,
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: theme.surfaceColor,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: theme.borderColor),
                    ),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: theme.tileHoverColor,
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Icon(
                            const <IconData>[
                              Icons.bolt_rounded,
                              Icons.swap_horiz_rounded,
                              Icons.keyboard_rounded,
                            ][i],
                            size: 15,
                            color: theme.primaryColor,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                const <String>[
                                  'GPU-accelerated',
                                  'RTL & LTR ready',
                                  'Focus-trapped',
                                ][i],
                                style: theme.textStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: theme.textColor,
                                ),
                              ),
                              Text(
                                const <String>[
                                  'RepaintBoundary isolated',
                                  'Mirrored indicators',
                                  'Esc restores trigger',
                                ][i],
                                style: theme.textStyle(
                                  fontSize: 9.5,
                                  color: theme.mutedTextColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                const Spacer(),
                Center(
                  child: Text(
                    direction == ApDrawerDirection.start
                        ? 'Swipe → or tap menu'
                        : '← Swipe or tap menu',
                    style: theme.textStyle(
                      fontSize: 10,
                      color: theme.subtleTextColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _miniMetric(ApDrawerTheme theme, String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: theme.surfaceColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: theme.borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              label,
              style: theme.textStyle(fontSize: 9, color: theme.subtleTextColor),
            ),
            Text(
              value,
              style: theme.textStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: theme.primaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
