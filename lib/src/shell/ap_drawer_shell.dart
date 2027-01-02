import 'package:material_ui/material_ui.dart';

import '../core/ap_drawer.dart';
import '../models/ap_expandable_state.dart';
import '../models/ap_nav_item.dart';
import '../models/ap_safe_area.dart';
import '../style/ap_drawer_animation_registry.dart';
import '../style/ap_drawer_style_controller.dart';
import '../style/ap_drawer_style_info.dart';
import '../theme/ap_drawer_theme.dart';
import '../widgets/ap_nav_tile.dart';
import '../widgets/ap_section_title.dart';
import '../widgets/ap_top_bar.dart';

/// Wraps [content] in an [ApDrawer] whose menu is built from [items].
///
/// The shell takes care of the details every app needs: closing the drawer
/// before running a tap callback, expandable groups, the back button, safe
/// areas and theming. Descendants can reach it through
/// [ApDrawerShell.maybeOf].
class ApDrawerShell extends StatefulWidget {
  /// Creates a drawer shell.
  const ApDrawerShell({
    required this.content,
    required this.items,
    super.key,
    this.style,
    this.styleController,
    this.theme,
    this.header,
    this.footer,
    this.sectionTitle,
    this.selectedId,
    this.direction = ApDrawerDirection.end,
    this.maxDrawerWidth = 320,
    this.animationDuration = const Duration(milliseconds: 520),
    this.dragEnabled = false,
    this.dragThreshold = 0.4,
    this.minFlingVelocity = 365,
    this.menuSafeArea = ApSafeArea.standard,
    this.onDrawerChanged,
    this.onTransitionProgress,
    this.manageFocus = true,
    this.customAnimation,
    this.toggleShortcut,
    this.enableDesktopRail = false,
    this.desktopBreakpoint = 1200,
    this.sidebarWidth = 260,
    this.railWidth = 76,
    this.initialRailCollapsed = false,
    this.backdrop,
    this.enableOverscrollOpen = true,
  });

  /// The page revealed when the drawer is closed.
  final Widget content;

  /// The menu entries.
  final List<ApNavItem> items;

  /// Fixed transition style. Takes priority over [styleController].
  final ApDrawerStyle? style;

  /// Supplies the transition style and lets it change at runtime.
  final ApDrawerStyleController? styleController;

  /// Theme for the drawer and every `ap_drawer` widget below it. When `null`
  /// the nearest [ApDrawerThemeScope], or the default theme, is used.
  final ApDrawerTheme? theme;

  /// Widget shown above the menu, such as an [ApProfileHeader].
  final Widget? header;

  /// Widget shown below the menu, such as an [ApDrawerFooter].
  final Widget? footer;

  /// Optional caption displayed above the items.
  final String? sectionTitle;

  /// The [ApNavItem.effectiveId] to highlight as the current destination.
  final String? selectedId;

  /// Logical side from which the drawer opens.
  final ApDrawerDirection direction;

  /// Upper limit, in logical pixels, for the width of the revealed menu.
  final double maxDrawerWidth;

  /// Duration of the open and close animation.
  final Duration animationDuration;

  /// Whether the drawer can be opened and closed by dragging.
  final bool dragEnabled;

  /// See [ApDrawer.dragThreshold].
  final double dragThreshold;

  /// See [ApDrawer.minFlingVelocity].
  final double minFlingVelocity;

  /// Which screen insets the menu keeps clear. Defaults to
  /// [ApSafeArea.standard]: top and bottom insets plus 16 px of margin.
  final ApSafeArea menuSafeArea;

  /// Called when the drawer starts opening (`true`) or closing (`false`).
  final ValueChanged<bool>? onDrawerChanged;

  /// See [ApDrawer.onTransitionProgress].
  final ValueChanged<double>? onTransitionProgress;

  /// See [ApDrawer.manageFocus].
  final bool manageFocus;

  /// See [ApDrawer.customAnimation].
  final ApDrawerCustomAnimation? customAnimation;

  /// See [ApDrawer.toggleShortcut].
  final ShortcutActivator? toggleShortcut;

  /// When `true` and the viewport width is at least [desktopBreakpoint],
  /// pins a collapsible navigation rail/sidebar beside [content] instead of
  /// using the modal animated drawer.
  final bool enableDesktopRail;

  /// Viewport width at which [enableDesktopRail] activates.
  final double desktopBreakpoint;

  /// Expanded width of the pinned desktop sidebar.
  final double sidebarWidth;

  /// Collapsed icon-only width of the pinned desktop rail.
  final double railWidth;

  /// Whether the desktop rail starts collapsed.
  final bool initialRailCollapsed;

  /// See [ApDrawer.backdrop].
  final Widget? backdrop;

  /// See [ApDrawer.enableOverscrollOpen].
  final bool enableOverscrollOpen;

  /// Returns the state of the nearest shell above [context], if any.
  static ApDrawerShellState? maybeOf(BuildContext context) =>
      context.findAncestorStateOfType<ApDrawerShellState>();

  /// Returns the state of the nearest shell above [context].
  ///
  /// Throws in debug mode when there is none.
  static ApDrawerShellState of(BuildContext context) {
    final state = maybeOf(context);
    assert(state != null, 'No ApDrawerShell found in the widget tree.');
    return state!;
  }

  @override
  ApDrawerShellState createState() => ApDrawerShellState();
}

/// State of an [ApDrawerShell], exposing programmatic control of the drawer.
class ApDrawerShellState extends State<ApDrawerShell> {
  static const Duration _closeDelay = Duration(milliseconds: 280);

  final ApExpandableState _expandable = ApExpandableState();
  ApDrawerControl? _drawer;
  bool _isOpen = false;
  late bool _railCollapsed = widget.initialRailCollapsed;

  /// Notifies listeners whenever the drawer opens or closes.
  final ValueNotifier<bool> isOpenNotifier = ValueNotifier<bool>(false);

  /// Whether the drawer is open or opening.
  bool get isDrawerOpen => _isOpen;

  /// Whether the pinned desktop rail is currently collapsed.
  bool get isRailCollapsed => _railCollapsed;

  /// Toggles the pinned desktop rail between expanded and icon-only states.
  void toggleRail() => setState(() => _railCollapsed = !_railCollapsed);

  /// Opens the drawer.
  void openDrawer() => _drawer?.open();

  /// Opens a closed drawer or closes an open one.
  void toggleDrawer() => _drawer?.toggle();

  /// Closes the drawer and completes once the animation has mostly finished.
  Future<void> closeDrawer() => _close();

  @override
  void dispose() {
    isOpenNotifier.dispose();
    _expandable.dispose();
    super.dispose();
  }

  void _handleDrawerChanged(bool open) {
    if (!mounted) {
      return;
    }
    isOpenNotifier.value = open;
    if (!open) {
      _expandable.collapseAll();
    }
    setState(() => _isOpen = open);
    widget.onDrawerChanged?.call(open);
  }

  Future<void> _close() async {
    final drawer = _drawer;
    if (drawer == null || !drawer.isOpen) {
      return;
    }
    drawer.close();
    await Future<void>.delayed(_closeDelay);
  }

  Future<void> _activate(VoidCallback? callback) async {
    await _close();
    if (!mounted) {
      return;
    }
    callback?.call();
  }

  List<ApDrawerItem> _buildItems() {
    return <ApDrawerItem>[
      for (final item in widget.items)
        if (item.visible)
          ApDrawerItem(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
              child: item.isExpandable
                  ? ListenableBuilder(
                      listenable: _expandable,
                      builder: (context, _) => ApExpandableNavTile(
                        item: item,
                        expanded: _expandable.isExpanded(item.effectiveId),
                        onToggle: () => item.enabled
                            ? _expandable.toggle(item.effectiveId)
                            : null,
                        onChildTap: (child) =>
                            child.enabled ? _activate(child.onTap) : null,
                      ),
                    )
                  : ApNavTile(
                      item: item,
                      selected: item.effectiveId == widget.selectedId,
                      onTap: item.enabled ? () => _activate(item.onTap) : null,
                    ),
            ),
          ),
    ];
  }

  Widget? _buildHeader() {
    final header = widget.header;
    final title = widget.sectionTitle;
    if (header == null && title == null) {
      return null;
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          ?header,
          if (header != null && title != null) const SizedBox(height: 24),
          if (title != null) ...<Widget>[
            ApSectionTitle(title: title),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }

  Widget _buildDrawer(
    BuildContext context,
    ApDrawerTheme theme,
    ApDrawerStyle style,
  ) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final menuWidth = (screenWidth * 0.85).clamp(0.0, widget.maxDrawerWidth);
    final fraction = screenWidth <= 0
        ? 0.85
        : (menuWidth / screenWidth).clamp(0.1, 0.9).toDouble();
    final padding = MediaQuery.paddingOf(context);

    return PopScope(
      canPop: !_isOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _drawer?.close();
        }
      },
      child: ApDrawer(
        direction: widget.direction,
        drawerWidth: fraction,
        style: style,
        animateItems: true,
        minScale: style.recommendedMinScale,
        borderRadius: theme.contentRadius,
        shadowOffset: 0,
        shadowBorderRadius: theme.contentRadius + 2,
        shadowColor: theme.shadowColor.withValues(alpha: 0.2),
        scaleCurve: Curves.easeOutCubic,
        slideCurve: Curves.easeInOutCubic,
        animationDuration: widget.animationDuration,
        dragEnabled: widget.dragEnabled,
        dragThreshold: widget.dragThreshold,
        minFlingVelocity: widget.minFlingVelocity,
        disableContentTap: true,
        menuPadding: widget.menuSafeArea.resolve(padding),
        decoration: BoxDecoration(color: theme.drawerBackground),
        contentColor: theme.pageBackground,
        onDrawerChanged: _handleDrawerChanged,
        onTransitionProgress: widget.onTransitionProgress,
        manageFocus: widget.manageFocus,
        customAnimation: widget.customAnimation,
        toggleShortcut: widget.toggleShortcut,
        backdrop: widget.backdrop,
        enableOverscrollOpen: widget.enableOverscrollOpen,
        header: _buildHeader(),
        items: _buildItems(),
        footer: widget.footer,
        footerPinned: false,
        headerPinned: true,
        content: Builder(
          builder: (innerContext) {
            _drawer = ApDrawer.of(innerContext);
            return widget.content;
          },
        ),
      ),
    );
  }

  Widget _buildDesktopRail(BuildContext context, ApDrawerTheme theme) {
    final isLtr = Directionality.of(context) == TextDirection.ltr;
    final opensFromLeft = widget.direction == ApDrawerDirection.start
        ? isLtr
        : !isLtr;
    final width = _railCollapsed ? widget.railWidth : widget.sidebarWidth;

    final sidebar = AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      width: width,
      decoration: BoxDecoration(
        color: theme.drawerBackground,
        border: Border(
          left: opensFromLeft
              ? BorderSide.none
              : BorderSide(color: theme.borderColor),
          right: opensFromLeft
              ? BorderSide(color: theme.borderColor)
              : BorderSide.none,
        ),
      ),
      child: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 12, 10, 8),
              child: Row(
                mainAxisAlignment: _railCollapsed
                    ? MainAxisAlignment.center
                    : MainAxisAlignment.end,
                children: <Widget>[
                  IconButton(
                    tooltip: _railCollapsed
                        ? 'Expand sidebar'
                        : 'Collapse sidebar',
                    icon: Icon(
                      (_railCollapsed == opensFromLeft)
                          ? Icons.chevron_right_rounded
                          : Icons.chevron_left_rounded,
                      color: theme.mutedTextColor,
                    ),
                    onPressed: toggleRail,
                  ),
                ],
              ),
            ),
            if (!_railCollapsed && widget.header != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: widget.header!,
              ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                children: <Widget>[
                  for (final item in widget.items)
                    if (item.visible)
                      _railCollapsed
                          ? Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Tooltip(
                                message: item.title,
                                child: IconButton(
                                  isSelected:
                                      item.effectiveId == widget.selectedId,
                                  icon: Stack(
                                    clipBehavior: Clip.none,
                                    children: <Widget>[
                                      Icon(
                                        item.icon ?? Icons.circle_outlined,
                                        color: item.enabled
                                            ? (item.effectiveId ==
                                                      widget.selectedId
                                                  ? theme.primaryColor
                                                  : theme.mutedTextColor)
                                            : theme.subtleTextColor.withValues(
                                                alpha: 0.45,
                                              ),
                                      ),
                                      if (item.effectiveBadge != null)
                                        PositionedDirectional(
                                          top: -3,
                                          end: -4,
                                          child: Container(
                                            width: 8,
                                            height: 8,
                                            decoration: BoxDecoration(
                                              color: theme.dangerColor,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  onPressed: item.enabled ? item.onTap : null,
                                ),
                              ),
                            )
                          : Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: ApNavTile(
                                item: item,
                                selected: item.effectiveId == widget.selectedId,
                                onTap: item.enabled ? item.onTap : null,
                              ),
                            ),
                ],
              ),
            ),
            if (!_railCollapsed && widget.footer != null) widget.footer!,
          ],
        ),
      ),
    );

    Widget layout = Row(
      children: opensFromLeft
          ? <Widget>[sidebar, Expanded(child: widget.content)]
          : <Widget>[Expanded(child: widget.content), sidebar],
    );

    if (widget.toggleShortcut != null) {
      layout = CallbackShortcuts(
        bindings: <ShortcutActivator, VoidCallback>{
          widget.toggleShortcut!: toggleRail,
        },
        child: layout,
      );
    }
    return layout;
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme ?? ApDrawerTheme.of(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    if (widget.enableDesktopRail && screenWidth >= widget.desktopBreakpoint) {
      final rail = _buildDesktopRail(context, theme);
      return widget.theme != null
          ? ApDrawerThemeScope(theme: theme, child: rail)
          : rail;
    }

    final controller = widget.styleController;

    Widget result = controller == null
        ? _buildDrawer(context, theme, widget.style ?? ApDrawerStyle.slide)
        : ValueListenableBuilder<ApDrawerStyle>(
            valueListenable: controller,
            builder: (innerContext, current, _) =>
                _buildDrawer(innerContext, theme, widget.style ?? current),
          );

    if (widget.theme != null) {
      result = ApDrawerThemeScope(theme: theme, child: result);
    }
    return result;
  }
}

/// An [ApTopBar] whose menu button is connected to the nearest
/// [ApDrawerShell].
///
/// Use it as the `appBar` of a `Scaffold` that is the content of the shell.
class ApShellTopBar extends StatelessWidget implements PreferredSizeWidget {
  /// Creates a top bar wired to the surrounding shell.
  const ApShellTopBar({
    this.logo,
    this.actions = const <Widget>[],
    this.maxContentWidth = 1200,
    this.horizontalPadding = 16,
    super.key,
  });

  /// Widget shown at the start of the bar.
  final Widget? logo;

  /// Widgets shown before the menu button.
  final List<Widget> actions;

  /// Widest the bar content may become before it is centered.
  final double maxContentWidth;

  /// Space between the bar content and the edges of its box.
  final double horizontalPadding;

  @override
  Size get preferredSize => const Size.fromHeight(ApTopBar.height);

  @override
  Widget build(BuildContext context) {
    final shell = ApDrawerShell.maybeOf(context);
    return ApTopBar(
      logo: logo,
      actions: actions,
      onMenuTap: shell?.toggleDrawer,
      menuOpenListenable: shell?.isOpenNotifier,
      maxContentWidth: maxContentWidth,
      horizontalPadding: horizontalPadding,
    );
  }
}
