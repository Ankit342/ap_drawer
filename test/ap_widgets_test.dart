import 'package:ap_drawer/ap_drawer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _host(Widget child) {
  return MaterialApp(
    home: Scaffold(body: Center(child: child)),
  );
}

void main() {
  testWidgets('ApNavTile shows its title and reports taps', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _host(
        ApNavTile(
          item: const ApNavItem(title: 'Settings', icon: Icons.settings),
          onTap: () => taps++,
        ),
      ),
    );

    expect(find.text('Settings'), findsOneWidget);
    await tester.tap(find.text('Settings'));
    expect(taps, 1);
  });

  testWidgets('ApExpandableNavTile reveals children only when expanded', (
    tester,
  ) async {
    ApNavChild? tapped;
    const item = ApNavItem(
      title: 'Services',
      children: <ApNavChild>[ApNavChild(title: 'Federal')],
    );

    Widget build({required bool expanded}) => _host(
      ApExpandableNavTile(
        item: item,
        expanded: expanded,
        onToggle: () {},
        onChildTap: (child) => tapped = child,
      ),
    );

    await tester.pumpWidget(build(expanded: false));
    expect(find.text('Federal'), findsNothing);

    await tester.pumpWidget(build(expanded: true));
    await tester.pumpAndSettle();
    expect(find.text('Federal'), findsOneWidget);

    await tester.tap(find.text('Federal'));
    expect(tapped?.title, 'Federal');
  });

  testWidgets('ApBottomBar reports the tapped index', (tester) async {
    int? index;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: ApBottomBar(
            currentIndex: 0,
            onTap: (i) => index = i,
            items: const <ApBottomBarItem>[
              ApBottomBarItem(icon: Icons.home, label: 'Home'),
              ApBottomBarItem(icon: Icons.person, label: 'Profile'),
            ],
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(index, 1);
  });

  testWidgets('ApLanguageButton opens a menu and reports the choice', (
    tester,
  ) async {
    String? chosen;
    await tester.pumpWidget(
      _host(
        ApLanguageButton(
          languages: const <ApLanguage>[ApLanguage.english, ApLanguage.spanish],
          currentCode: 'en',
          onChanged: (code) => chosen = code,
        ),
      ),
    );

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Español'));
    await tester.pumpAndSettle();

    expect(chosen, 'es-419');
  });

  testWidgets('ApTopBar shows the menu button and a badge', (tester) async {
    var menuTaps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: ApTopBar(
            logo: const Text('Brand'),
            onMenuTap: () => menuTaps++,
            actions: <Widget>[
              ApTopBarAction(
                icon: Icons.notifications_none_rounded,
                tooltip: 'Notifications',
                badgeCount: 120,
                onTap: () {},
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Brand'), findsOneWidget);
    expect(find.text('99+'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.menu_rounded));
    expect(menuTaps, 1);
  });
}
