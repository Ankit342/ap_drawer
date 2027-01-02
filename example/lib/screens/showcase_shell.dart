import 'package:ap_drawer/ap_drawer.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../layout.dart';
import '../navigation.dart';
import '../state/showcase_state.dart';

void _toast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// Shared application shell wrapping every screen with the live [ApScaffold].
class ShowcaseShell extends StatelessWidget {
  /// Creates the showcase shell for [current].
  const ShowcaseShell({required this.current, required this.body, super.key});

  /// Currently selected top-level destination.
  final Destination current;

  /// Screen content.
  final Widget body;

  List<ApNavItem> _navItems(BuildContext context, ShowcaseController c) {
    return <ApNavItem>[
      ApNavItem(
        id: Destination.overview.name,
        title: c.t('home'),
        icon: Icons.home_rounded,
        onTap: () => goTo(context, Destination.overview),
      ),
      ApNavItem(
        id: Destination.styles.name,
        title: c.t('styles'),
        icon: Icons.auto_awesome_motion_rounded,
        badge: '52',
        onTap: () => goTo(context, Destination.styles),
      ),
      ApNavItem(
        id: Destination.playground.name,
        title: c.t('playground'),
        icon: Icons.tune_rounded,
        badge: 'NEW',
        onTap: () => goTo(context, Destination.playground),
      ),
      ApNavItem(
        id: Destination.bottomBar.name,
        title: c.t('bottomBar'),
        icon: Icons.call_to_action_rounded,
        onTap: () => goTo(context, Destination.bottomBar),
      ),
      ApNavItem(
        id: Destination.settings.name,
        title: c.t('settings'),
        icon: Icons.settings_outlined,
        onTap: () => goTo(context, Destination.settings),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final c = ShowcaseScope.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < kCompactBreakpoint;
    final tiny = width < kTinyBreakpoint;

    // Show the 4 primary tabs on the bottom bar (Overview, Styles, Playground,
    // Settings) so labels remain crisp on narrow phones.
    final barDestinations = <Destination>[
      Destination.overview,
      Destination.styles,
      Destination.playground,
      Destination.settings,
    ];
    final activeBarIndex = barDestinations.indexOf(current);

    return ApScaffold(
      styleController: c.styles,
      direction: c.direction,
      dragEnabled: true,
      dragThreshold: c.dragThreshold,
      minFlingVelocity: c.minFlingVelocity,
      animationDuration: Duration(milliseconds: c.animationDurationMs),
      enableDesktopRail: c.desktopRail,
      toggleShortcut: const SingleActivator(
        LogicalKeyboardKey.keyB,
        control: true,
      ),
      logo: const ApLogo(),
      topBarMaxWidth: kContentMaxWidth + 40,
      topBarHorizontalPadding: 20,
      topBarActions: <Widget>[
        ApLanguageButton(
          languages: ShowcaseController.languages,
          currentCode: c.languageCode,
          menuTitle: c.t('selectLanguage'),
          compact: compact,
          onChanged: c.setLanguage,
        ),
        if (!tiny)
          ApTopBarAction(
            icon: c.dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            tooltip: c.t('darkMode'),
            onTap: () => c.setDark(!c.dark),
          ),
        ApTopBarAction(
          icon: Icons.notifications_none_rounded,
          tooltip: c.t('notifications'),
          badgeCount: c.unread,
          onTap: () => c.setUnread(0),
        ),
      ],
      drawerHeader: ApProfileHeader(
        name: 'Ankit Poddar',
        subtitle: 'ankitpoddar.dev',
        onTap: () => _toast(context, 'Portfolio: https://ankitpoddar.dev'),
      ),
      sectionTitle: c.t('navigation'),
      drawerFooter: ApDrawerFooter(
        logoutLabel: c.t('logout'),
        onLogout: () => _toast(context, c.t('demoOnly')),
        versionText: 'ap_drawer · v0.2.2',
      ),
      selectedNavId: current.name,
      navItems: _navItems(context, c),
      bottomNavigationBar: current == Destination.bottomBar
          ? null
          : ApBottomBar(
              currentIndex: activeBarIndex < 0 ? 0 : activeBarIndex,
              onTap: (index) {
                final target = barDestinations[index];
                if (target != current) {
                  goTo(context, target);
                }
              },
              items: <ApBottomBarItem>[
                ApBottomBarItem(
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home_rounded,
                  label: c.t('home'),
                ),
                ApBottomBarItem(
                  icon: Icons.auto_awesome_motion_outlined,
                  activeIcon: Icons.auto_awesome_motion_rounded,
                  label: c.t('styles'),
                ),
                ApBottomBarItem(
                  icon: Icons.tune_outlined,
                  activeIcon: Icons.tune_rounded,
                  label: c.t('playground'),
                ),
                ApBottomBarItem(
                  icon: Icons.settings_outlined,
                  activeIcon: Icons.settings_rounded,
                  label: c.t('settings'),
                ),
              ],
            ),
      body: body,
    );
  }
}
