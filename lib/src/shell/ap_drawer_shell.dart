import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/ap_drawer.dart';
import '../models/ap_expandable_state.dart';
import '../models/ap_nav_item.dart';
import '../models/ap_safe_area.dart';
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
    this.menuSafeArea = ApSafeArea.standard,
    this.onDrawerChanged,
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

  /// Which screen insets the menu keeps clear. Defaults to
  /// [ApSafeArea.standard]: top and bottom insets plus 16 px of margin.
  final ApSafeArea menuSafeArea;

  /// Called when the drawer starts opening (`true`) or closing (`false`).
  final ValueChanged<bool>? onDrawerChanged;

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

  /// Notifies listeners whenever the drawer opens or closes.
  final ValueNotifier<bool> isOpenNotifier = ValueNotifier<bool>(false);

  /// Whether the drawer is open or opening.
  bool get isDrawerOpen => _isOpen;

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
        ApDrawerItem(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
            child: item.isExpandable
                ? ListenableBuilder(
                    listenable: _expandable,
                    builder: (context, _) => ApExpandableNavTile(
                      item: item,
                      expanded: _expandable.isExpanded(item.effectiveId),
                      onToggle: () => _expandable.toggle(item.effectiveId),
                      onChildTap: (child) => _activate(child.onTap),
                    ),
                  )
                : ApNavTile(
                    item: item,
                    selected: item.effectiveId == widget.selectedId,
                    onTap: () => _activate(item.onTap),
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

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.escape): _closeIfOpen,
      },
      child: Focus(
        autofocus: true,
        skipTraversal: true,
        child: PopScope(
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
            disableContentTap: true,
            menuPadding: widget.menuSafeArea.resolve(padding),
            decoration: BoxDecoration(color: theme.drawerBackground),
            contentColor: theme.pageBackground,
            backdropColor: style == ApDrawerStyle.fold
                ? theme.accentColor
                : null,
            onDrawerChanged: _handleDrawerChanged,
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
        ),
      ),
    );
  }

  void _closeIfOpen() {
    final drawer = _drawer;
    if (drawer != null && drawer.isOpen) {
      drawer.close();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme ?? ApDrawerTheme.of(context);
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
