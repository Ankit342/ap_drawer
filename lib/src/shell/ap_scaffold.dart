import 'package:material_ui/material_ui.dart';

import '../core/ap_drawer.dart';
import '../models/ap_nav_item.dart';
import '../models/ap_safe_area.dart';
import '../style/ap_drawer_animation_registry.dart';
import '../style/ap_drawer_style_controller.dart';
import '../theme/ap_drawer_theme.dart';
import 'ap_drawer_shell.dart';

/// A ready-made application page: top bar, body, bottom bar and a drawer.
///
/// It combines [ApDrawerShell], [ApShellTopBar] and a [Scaffold], so a
/// complete screen needs only a [body] and a list of [navItems].
class ApScaffold extends StatelessWidget {
  /// Creates an application scaffold.
  const ApScaffold({
    required this.body,
    required this.navItems,
    super.key,
    this.logo,
    this.topBarActions = const <Widget>[],
    this.appBar,
    this.showAppBar = true,
    this.bottomNavigationBar,
    this.backgroundColor,
    this.resizeToAvoidBottomInset,
    this.extendBody = true,
    this.scaffoldKey,
    this.style,
    this.styleController,
    this.theme,
    this.drawerHeader,
    this.drawerFooter,
    this.sectionTitle,
    this.selectedNavId,
    this.direction = ApDrawerDirection.end,
    this.dragEnabled = false,
    this.dragThreshold = 0.4,
    this.minFlingVelocity = 365,
    this.animationDuration = const Duration(milliseconds: 520),
    this.menuSafeArea = ApSafeArea.standard,
    this.topBarMaxWidth = 1200,
    this.topBarHorizontalPadding = 16,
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

  /// The main content of the page.
  final Widget body;

  /// The drawer menu entries.
  final List<ApNavItem> navItems;

  /// Widget shown at the start of the default top bar.
  final Widget? logo;

  /// Widgets shown before the menu button in the default top bar.
  final List<Widget> topBarActions;

  /// Replaces the default top bar. Use [ApShellTopBar] to keep the menu
  /// button connected to the drawer.
  final PreferredSizeWidget? appBar;

  /// Whether a top bar is displayed at all.
  final bool showAppBar;

  /// Widget displayed at the bottom of the page, such as an `ApBottomBar`.
  final Widget? bottomNavigationBar;

  /// Page background. Defaults to [ApDrawerTheme.pageBackground].
  final Color? backgroundColor;

  /// Forwarded to [Scaffold.resizeToAvoidBottomInset].
  final bool? resizeToAvoidBottomInset;

  /// Forwarded to [Scaffold.extendBody].
  final bool extendBody;

  /// Key for the inner [Scaffold].
  final GlobalKey<ScaffoldState>? scaffoldKey;

  /// Fixed transition style. Takes priority over [styleController].
  final ApDrawerStyle? style;

  /// Supplies the transition style and lets it change at runtime.
  final ApDrawerStyleController? styleController;

  /// Theme used by the page and the drawer.
  final ApDrawerTheme? theme;

  /// Widget shown above the drawer menu.
  final Widget? drawerHeader;

  /// Widget shown below the drawer menu.
  final Widget? drawerFooter;

  /// Caption displayed above the drawer items.
  final String? sectionTitle;

  /// The [ApNavItem.effectiveId] to highlight in the drawer.
  final String? selectedNavId;

  /// Logical side from which the drawer opens.
  final ApDrawerDirection direction;

  /// Whether the drawer can be opened by dragging.
  final bool dragEnabled;

  /// See [ApDrawer.dragThreshold].
  final double dragThreshold;

  /// See [ApDrawer.minFlingVelocity].
  final double minFlingVelocity;

  /// Duration of the drawer open and close animation.
  final Duration animationDuration;

  /// Which screen insets the drawer menu keeps clear. Defaults to
  /// [ApSafeArea.standard].
  final ApSafeArea menuSafeArea;

  /// Widest the default top bar content may become before it is centered.
  /// Set it to your page width plus its side padding to line both up.
  final double topBarMaxWidth;

  /// Side padding of the default top bar content.
  final double topBarHorizontalPadding;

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

  /// See [ApDrawerShell.enableDesktopRail].
  final bool enableDesktopRail;

  /// See [ApDrawerShell.desktopBreakpoint].
  final double desktopBreakpoint;

  /// See [ApDrawerShell.sidebarWidth].
  final double sidebarWidth;

  /// See [ApDrawerShell.railWidth].
  final double railWidth;

  /// See [ApDrawerShell.initialRailCollapsed].
  final bool initialRailCollapsed;

  /// See [ApDrawer.backdrop].
  final Widget? backdrop;

  /// See [ApDrawer.enableOverscrollOpen].
  final bool enableOverscrollOpen;

  @override
  Widget build(BuildContext context) {
    final resolvedTheme = theme ?? ApDrawerTheme.of(context);

    return ApDrawerShell(
      items: navItems,
      style: style,
      styleController: styleController,
      theme: theme,
      header: drawerHeader,
      footer: drawerFooter,
      sectionTitle: sectionTitle,
      selectedId: selectedNavId,
      direction: direction,
      dragEnabled: dragEnabled,
      dragThreshold: dragThreshold,
      minFlingVelocity: minFlingVelocity,
      animationDuration: animationDuration,
      menuSafeArea: menuSafeArea,
      onDrawerChanged: onDrawerChanged,
      onTransitionProgress: onTransitionProgress,
      manageFocus: manageFocus,
      customAnimation: customAnimation,
      toggleShortcut: toggleShortcut,
      enableDesktopRail: enableDesktopRail,
      desktopBreakpoint: desktopBreakpoint,
      sidebarWidth: sidebarWidth,
      railWidth: railWidth,
      initialRailCollapsed: initialRailCollapsed,
      backdrop: backdrop,
      enableOverscrollOpen: enableOverscrollOpen,
      content: Scaffold(
        key: scaffoldKey,
        backgroundColor: backgroundColor ?? resolvedTheme.pageBackground,
        resizeToAvoidBottomInset: resizeToAvoidBottomInset,
        extendBody: extendBody,
        appBar: showAppBar
            ? (appBar ??
                  ApShellTopBar(
                    logo: logo,
                    actions: topBarActions,
                    maxContentWidth: topBarMaxWidth,
                    horizontalPadding: topBarHorizontalPadding,
                  ))
            : null,
        bottomNavigationBar: bottomNavigationBar,
        body: body,
      ),
    );
  }
}
