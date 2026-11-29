import 'package:ap_drawer/ap_drawer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const List<ApNavItem> _items = <ApNavItem>[
  ApNavItem(title: 'Home', icon: Icons.home_rounded),
  ApNavItem(title: 'Settings', icon: Icons.settings_rounded),
];

void main() {
  testWidgets('ApScaffold menu button opens and closes the drawer', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ApScaffold(
          logo: Text('Brand'),
          navItems: _items,
          body: Center(child: Text('Body')),
        ),
      ),
    );

    expect(find.text('Body'), findsOneWidget);
    expect(find.text('Brand'), findsOneWidget);
    expect(find.byIcon(Icons.menu_rounded), findsOneWidget);

    await tester.tap(find.byIcon(Icons.menu_rounded));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.close_rounded), findsOneWidget);

    // While the drawer is open the page is covered by an absorber that closes
    // it on tap, so the tap is intentionally not delivered to the icon itself.
    await tester.tap(find.byIcon(Icons.close_rounded), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.menu_rounded), findsOneWidget);
  });

  testWidgets('ApDrawerShell exposes programmatic control', (tester) async {
    final key = GlobalKey<ApDrawerShellState>();
    final changes = <bool>[];

    await tester.pumpWidget(
      MaterialApp(
        home: ApDrawerShell(
          key: key,
          items: _items,
          onDrawerChanged: changes.add,
          content: const Scaffold(body: Center(child: Text('Body'))),
        ),
      ),
    );

    key.currentState!.openDrawer();
    await tester.pumpAndSettle();
    expect(key.currentState!.isDrawerOpen, isTrue);

    final closing = key.currentState!.closeDrawer();
    await tester.pumpAndSettle();
    await closing;

    expect(key.currentState!.isDrawerOpen, isFalse);
    expect(changes, <bool>[true, false]);
  });

  testWidgets('ApDrawerShell follows the style controller', (tester) async {
    final styles = ApDrawerStyleController();
    addTearDown(styles.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: ApDrawerShell(
          items: _items,
          styleController: styles,
          content: const Scaffold(body: Text('Body')),
        ),
      ),
    );

    styles.select(ApDrawerStyle.cube);
    await tester.pump();

    expect(find.text('Body'), findsOneWidget);
  });
}
