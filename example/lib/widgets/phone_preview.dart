import 'package:ap_drawer/ap_drawer.dart';
import 'package:material_ui/material_ui.dart';

/// A realistic, **fully interactive** mobile phone preview for one [ApDrawerStyle].
///
/// Users can:
/// - Tap the menu icon or the hero card to open/close the drawer
/// - Swipe horizontally from the screen edge to scrub with custom thresholds
/// - Tap drawer items (`Home`, `Messages`, `Analytics`, `Settings`) to switch
///   real mini-app screens inside the phone
/// - Use the mini bottom navigation bar inside the phone
/// - Watch live transition progress via [ApDrawer.onTransitionProgress]
class PhonePreview extends StatefulWidget {
  /// Creates an interactive phone preview for [style].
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
    this.showProgressBar = false,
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

  /// Whether to display a live progress indicator wired to `onTransitionProgress`.
  final bool showProgressBar;

  /// Maximum rendered width of the phone bezel.
  final double maxWidth;

  @override
  State<PhonePreview> createState() => PhonePreviewState();
}

/// Public state so parent cards can trigger [toggleDrawer] programmatically.
class PhonePreviewState extends State<PhonePreview> {
  static const Size _screen = Size(290, 580);
  ApDrawerControl? _drawerControl;
  final ValueNotifier<double> _progress = ValueNotifier<double>(0);
  int _tab = 0;

  static const List<(IconData, String)> _tabs = <(IconData, String)>[
    (Icons.home_rounded, 'Home'),
    (Icons.chat_bubble_outline_rounded, 'Messages'),
    (Icons.insights_rounded, 'Analytics'),
    (Icons.settings_outlined, 'Settings'),
  ];

  /// Opens or closes the drawer inside this phone preview.
  void toggleDrawer() => _drawerControl?.toggle();

  void _selectTab(int index) {
    setState(() => _tab = index);
    _drawerControl?.close();
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ApDrawerTheme.of(context);
    final isDark = theme.pageBackground.computeLuminance() < 0.4;
    final bezelColor = isDark
        ? const Color(0xFF0B1120)
        : const Color(0xFF1E293B);
    final borderColor = widget.selected
        ? theme.primaryColor
        : const Color(0xFF334155);

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: widget.maxWidth),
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
                width: widget.selected ? 2.5 : 1.5,
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: widget.selected
                      ? theme.primaryColor.withValues(alpha: 0.28)
                      : Colors.black.withValues(alpha: isDark ? 0.45 : 0.16),
                  blurRadius: widget.selected ? 28 : 18,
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
                        style: widget.style,
                        direction: widget.direction,
                        drawerWidth: widget.drawerWidth,
                        minScale: widget.style.recommendedMinScale,
                        borderRadius: widget.borderRadius,
                        dragEnabled: true,
                        dragThreshold: widget.dragThreshold,
                        minFlingVelocity: widget.minFlingVelocity,
                        edgeDragWidth: 44,
                        animationDuration: widget.animationDuration,
                        animateItems: widget.animateItems,
                        manageFocus: false,
                        onTransitionProgress: (v) => _progress.value = v,
                        menuPadding: const EdgeInsets.fromLTRB(12, 42, 12, 24),
                        decoration: BoxDecoration(
                          color: theme.drawerBackground,
                        ),
                        contentColor: theme.pageBackground,
                        header: _PreviewDrawerHeader(theme: theme),
                        footer: _PreviewDrawerFooter(
                          theme: theme,
                          onToggle: toggleDrawer,
                        ),
                        items: <ApDrawerItem>[
                          for (var i = 0; i < _tabs.length; i++)
                            _previewItem(
                              theme,
                              _tabs[i].$1,
                              _tabs[i].$2,
                              i == _tab,
                              () => _selectTab(i),
                            ),
                        ],
                        content: Builder(
                          builder: (innerContext) {
                            _drawerControl = ApDrawer.of(innerContext);
                            return _PreviewAppContent(
                              style: widget.style,
                              direction: widget.direction,
                              theme: theme,
                              isDark: isDark,
                              activeTab: _tab,
                              onTabSelected: (i) => setState(() => _tab = i),
                              onMenuToggle: toggleDrawer,
                            );
                          },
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
                      // Optional live progress indicator driven by onTransitionProgress
                      if (widget.showProgressBar)
                        Positioned(
                          top: 30,
                          left: 0,
                          right: 0,
                          child: IgnorePointer(
                            child: ValueListenableBuilder<double>(
                              valueListenable: _progress,
                              builder: (context, value, _) =>
                                  LinearProgressIndicator(
                                    value: value,
                                    minHeight: 2.5,
                                    backgroundColor: Colors.transparent,
                                    color: theme.primaryColor,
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
    VoidCallback onTap,
  ) {
    return ApDrawerItem(
      onPressed: onTap,
      child: Material(
        color: active ? theme.selectedTileColor : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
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
                if (active)
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 14,
                    color: theme.primaryColor,
                  ),
              ],
            ),
          ),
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
                  'v0.2.1 · 52 styles',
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
  const _PreviewDrawerFooter({required this.theme, required this.onToggle});

  final ApDrawerTheme theme;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 10, 6, 0),
      child: InkWell(
        onTap: onToggle,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: theme.tileHoverColor,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: theme.borderColor),
          ),
          child: Row(
            children: <Widget>[
              Icon(Icons.close_rounded, size: 14, color: theme.primaryColor),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Tap to close menu',
                  style: theme.textStyle(
                    fontSize: 10,
                    color: theme.mutedTextColor,
                  ),
                ),
              ),
            ],
          ),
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
    required this.activeTab,
    required this.onTabSelected,
    required this.onMenuToggle,
  });

  final ApDrawerStyle style;
  final ApDrawerDirection direction;
  final ApDrawerTheme theme;
  final bool isDark;
  final int activeTab;
  final ValueChanged<int> onTabSelected;
  final VoidCallback onMenuToggle;

  @override
  Widget build(BuildContext context) {
    final menuButton = IconButton(
      tooltip: 'Toggle ${style.label} menu',
      icon: Icon(Icons.menu_rounded, color: theme.textColor, size: 22),
      onPressed: onMenuToggle,
    );

    const titles = <String>['Home', 'Messages', 'Analytics', 'Settings'];
    final headerTitle = activeTab == 0 ? style.label : titles[activeTab];

    return Scaffold(
      backgroundColor: theme.pageBackground,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            // AppBar row
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 2, 8, 2),
              child: Row(
                children: <Widget>[
                  if (direction == ApDrawerDirection.start) menuButton,
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Text(
                        headerTitle,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          color: theme.textColor,
                        ),
                      ),
                    ),
                  ),
                  if (direction == ApDrawerDirection.end) menuButton,
                ],
              ),
            ),
            // Mini-app body
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 4, 14, 6),
                child: _buildTabBody(),
              ),
            ),
            // Interactive mini bottom bar
            Container(
              height: 46,
              margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
              decoration: BoxDecoration(
                color: theme.surfaceColor,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: theme.borderColor),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: <Widget>[
                  for (var i = 0; i < 4; i++)
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: titles[i],
                      icon: Icon(
                        const <IconData>[
                          Icons.home_rounded,
                          Icons.chat_bubble_outline_rounded,
                          Icons.insights_rounded,
                          Icons.settings_outlined,
                        ][i],
                        size: 18,
                        color: activeTab == i
                            ? theme.primaryColor
                            : theme.subtleTextColor,
                      ),
                      onPressed: () => onTabSelected(i),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBody() {
    if (activeTab == 1) {
      return ListView(
        physics: const NeverScrollableScrollPhysics(),
        children: <Widget>[
          for (final (name, msg) in const <(String, String)>[
            ('Ankit', 'v0.2.1 adds 32 transitions!'),
            ('Maya', 'macOS Stage feels super smooth'),
            ('Liam', 'RTL pill is finally aligned'),
          ])
            _infoCard(Icons.chat_bubble_rounded, name, msg),
        ],
      );
    }
    if (activeTab == 2) {
      return Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              _miniMetric('Styles', '52'),
              const SizedBox(width: 8),
              _miniMetric('FPS', '120'),
            ],
          ),
          const SizedBox(height: 10),
          _infoCard(
            Icons.auto_graph_rounded,
            'Smooth frame times',
            'RepaintBoundary isolated layers',
          ),
          _infoCard(
            Icons.devices_rounded,
            'Desktop & Web ready',
            'Stage, Fluent, Split, Arc & Aero',
          ),
        ],
      );
    }
    if (activeTab == 3) {
      return Column(
        children: <Widget>[
          _infoCard(
            Icons.swipe_rounded,
            'Drag threshold',
            'Tap menu to test live scrubbing',
          ),
          _infoCard(
            Icons.keyboard_rounded,
            'Keyboard A11y',
            'Tab trap + Esc focus restore',
          ),
          _infoCard(
            Icons.format_textdirection_r_to_l_rounded,
            'RTL support',
            'Direction-aware geometry',
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        GestureDetector(
          onTap: onMenuToggle,
          child: Container(
            height: 122,
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[
                  theme.primaryColor.withValues(alpha: isDark ? 0.30 : 0.92),
                  theme.accentColor.withValues(alpha: isDark ? 0.24 : 0.85),
                ],
              ),
              border: Border.all(
                color: theme.primaryColor.withValues(alpha: 0.38),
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
                    color: Colors.black.withValues(alpha: 0.26),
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
                      'Tap here to preview',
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
                        color: Colors.white.withValues(alpha: 0.88),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: <Widget>[
            _miniMetric('FPS', '60/120'),
            const SizedBox(width: 8),
            _miniMetric('Scale', style.recommendedMinScale.toStringAsFixed(2)),
          ],
        ),
        const SizedBox(height: 10),
        _infoCard(
          Icons.bolt_rounded,
          'Interactive preview',
          'Tap card, menu, or tabs below',
        ),
        _infoCard(
          Icons.swap_horiz_rounded,
          'RTL & LTR ready',
          'Mirrored bottom bar indicator',
        ),
      ],
    );
  }

  Widget _infoCard(IconData icon, String title, String subtitle) {
    return Container(
      height: 52,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: theme.surfaceColor,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: theme.borderColor),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: theme.tileHoverColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 14, color: theme.primaryColor),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: theme.textColor,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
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
    );
  }

  Widget _miniMetric(String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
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
