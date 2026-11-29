import 'package:ap_drawer/ap_drawer.dart';
import 'package:material_ui/material_ui.dart';

import 'layout.dart';
import 'navigation.dart';
import 'showcase_controller.dart';

void _snack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// Wraps a page in [ApScaffold] and wires it to the demo's settings.
class ShowcaseScaffold extends StatelessWidget {
  /// Creates a scaffold for the page [current] showing [body].
  const ShowcaseScaffold({
    required this.current,
    required this.body,
    super.key,
  });

  /// The destination this page represents.
  final Destination current;

  /// Page content.
  final Widget body;

  List<ApNavItem> _navItems(BuildContext context, ShowcaseController c) {
    void demo() => _snack(context, c.t('demoOnly'));
    return <ApNavItem>[
      ApNavItem(
        id: Destination.home.name,
        title: c.t('home'),
        icon: Icons.home_rounded,
        onTap: () => goTo(context, Destination.home),
      ),
      ApNavItem(
        id: Destination.styles.name,
        title: c.t('styles'),
        icon: Icons.auto_awesome_motion_rounded,
        onTap: () => goTo(context, Destination.styles),
      ),
      ApNavItem(
        id: Destination.settings.name,
        title: c.t('settings'),
        icon: Icons.settings_outlined,
        onTap: () => goTo(context, Destination.settings),
      ),
      ApNavItem(title: c.t('share'), icon: Icons.share_outlined, onTap: demo),
      ApNavItem(
        title: c.t('rate'),
        icon: Icons.star_outline_rounded,
        onTap: demo,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final c = ShowcaseScope.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < kCompactBreakpoint;
    final tiny = width < kTinyBreakpoint;

    return ApScaffold(
      styleController: c.styles,
      dragEnabled: true,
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
            icon: Icons.search_rounded,
            tooltip: c.t('search'),
            onTap: () => _snack(context, c.t('demoOnly')),
          ),
        ApTopBarAction(
          icon: Icons.notifications_none_rounded,
          tooltip: c.t('notifications'),
          badgeCount: c.unread,
          onTap: () => c.setUnread(0),
        ),
      ],
      drawerHeader: ApProfileHeader(
        name: 'Alex Morgan',
        subtitle: 'alex@example.com',
        avatar: const NetworkImage(
          'https://picsum.photos/seed/ap-user/120/120',
        ),
        onTap: () => _snack(context, c.t('demoOnly')),
      ),
      sectionTitle: c.t('navigation'),
      drawerFooter: ApDrawerFooter(
        logoutLabel: c.t('logout'),
        onLogout: () => _snack(context, c.t('demoOnly')),
        versionText: 'ap_drawer showcase · v0.1.0',
      ),
      selectedNavId: current.name,
      navItems: _navItems(context, c),
      bottomNavigationBar: ApBottomBar(
        currentIndex: current.index,
        onTap: (index) {
          final target = Destination.values[index];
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
