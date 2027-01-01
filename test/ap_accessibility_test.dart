import 'package:ap_drawer/ap_drawer.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _app(
  FocusNode trigger, {
  double threshold = 0.4,
  double minFlingVelocity = 365,
  ApDrawerStyle style = ApDrawerStyle.slide,
  GlobalKey? itemKey,
  bool disableAnimations = false,
}) => MaterialApp(
  home: Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(disableAnimations: disableAnimations),
      child: Scaffold(
        body: ApDrawer(
          style: style,
          dragThreshold: threshold,
          minFlingVelocity: minFlingVelocity,
          items: <ApDrawerItem>[
            ApDrawerItem(
              key: itemKey,
              text: const Text('First'),
              onPressed: () {},
            ),
            ApDrawerItem(text: const Text('Second'), onPressed: () {}),
          ],
          content: Builder(
            builder: (context) => Center(
              child: TextButton(
                focusNode: trigger,
                onPressed: () => ApDrawer.of(context)!.open(),
                child: const Text('Trigger'),
              ),
            ),
          ),
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets('keyboard: open, tab through items, escape, focus returns', (
    tester,
  ) async {
    final trigger = FocusNode();
    addTearDown(trigger.dispose);
    await tester.pumpWidget(_app(trigger));

    trigger.requestFocus();
    await tester.pump();
    expect(trigger.hasPrimaryFocus, isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(trigger.hasFocus, isFalse);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(Focus.of(tester.element(find.text('First'))).hasFocus, isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(Focus.of(tester.element(find.text('Second'))).hasFocus, isTrue);

    // Tabbing past the last item stays inside the menu scope.
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(trigger.hasFocus, isFalse);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(trigger.hasPrimaryFocus, isTrue);
  });

  testWidgets('closed menu items and covered page cannot steal focus', (
    tester,
  ) async {
    final trigger = FocusNode();
    addTearDown(trigger.dispose);
    await tester.pumpWidget(_app(trigger));

    // When closed, menu items are excluded from focus traversal.
    final menuExclude = find.ancestor(
      of: find.text('First'),
      matching: find.byType(ExcludeFocus),
    );
    expect(tester.widget<ExcludeFocus>(menuExclude.first).excluding, isTrue);

    trigger.requestFocus();
    await tester.pump();
    await tester.tap(find.text('Trigger'));
    await tester.pumpAndSettle();

    // When open, covered page content is excluded from focus traversal.
    final pageExclude = find.ancestor(
      of: find.text('Trigger'),
      matching: find.byType(ExcludeFocus),
    );
    expect(tester.widget<ExcludeFocus>(pageExclude.first).excluding, isTrue);
  });

  for (final (threshold, opens) in <(double, bool)>[
    (0.2, true),
    (0.8, false),
  ]) {
    testWidgets('drag to half with threshold $threshold', (tester) async {
      final trigger = FocusNode();
      addTearDown(trigger.dispose);
      await tester.pumpWidget(_app(trigger, threshold: threshold));

      // The test viewport is 800 wide, so the drawer is 528 wide.
      await tester.dragFrom(const Offset(5, 300), const Offset(264, 0));
      await tester.pumpAndSettle();

      final control = ApDrawer.of(tester.element(find.text('Trigger')))!;
      expect(control.isOpen, opens);
    });
  }

  testWidgets('open drawer can be dragged closed', (tester) async {
    final trigger = FocusNode();
    addTearDown(trigger.dispose);
    await tester.pumpWidget(_app(trigger, threshold: 0.4));

    final control = ApDrawer.of(tester.element(find.text('Trigger')))!;
    control.open();
    await tester.pumpAndSettle();
    expect(control.isOpen, isTrue);

    await tester.dragFrom(const Offset(500, 300), const Offset(-400, 0));
    await tester.pumpAndSettle();
    expect(control.isOpen, isFalse);
  });

  testWidgets('fold renders a single sheet mid-animation with GlobalKey', (
    tester,
  ) async {
    final trigger = FocusNode();
    final key = GlobalKey();
    addTearDown(trigger.dispose);

    await tester.pumpWidget(
      _app(trigger, style: ApDrawerStyle.fold, itemKey: key),
    );

    final control = ApDrawer.of(tester.element(find.text('Trigger')))!;
    control.open();
    // Advance partway through the open transition.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 140));

    expect(find.text('First'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpAndSettle();
    expect(find.text('First'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('respects MediaQuery disableAnimations', (tester) async {
    final trigger = FocusNode();
    addTearDown(trigger.dispose);
    await tester.pumpWidget(_app(trigger, disableAnimations: true));

    final control = ApDrawer.of(tester.element(find.text('Trigger')))!;
    control.open();
    await tester.pump();
    expect(control.isOpen, isTrue);
    control.close();
    await tester.pump();
    expect(control.isOpen, isFalse);
  });

  testWidgets('RTL bottom bar aligns active indicator with active tab', (
    tester,
  ) async {
    int currentIndex = 0;
    late StateSetter rebuild;

    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            bottomNavigationBar: StatefulBuilder(
              builder: (context, setState) {
                rebuild = setState;
                return ApBottomBar(
                  currentIndex: currentIndex,
                  onTap: (i) => setState(() => currentIndex = i),
                  items: const <ApBottomBarItem>[
                    ApBottomBarItem(
                      icon: Icons.home_outlined,
                      activeIcon: Icons.home_rounded,
                      label: 'Home',
                    ),
                    ApBottomBarItem(
                      icon: Icons.layers_outlined,
                      activeIcon: Icons.layers_rounded,
                      label: 'Styles',
                    ),
                    ApBottomBarItem(
                      icon: Icons.settings_outlined,
                      activeIcon: Icons.settings_rounded,
                      label: 'Settings',
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // First item (Home) sits on the right, last item (Settings) on the left.
    final homeX = tester.getCenter(find.text('Home')).dx;
    final stylesX = tester.getCenter(find.text('Styles')).dx;
    final settingsX = tester.getCenter(find.text('Settings')).dx;
    expect(homeX, greaterThan(stylesX));
    expect(stylesX, greaterThan(settingsX));

    // When Home (index 0) is active, the active home icon aligns with Home.
    final activeHomeX = tester.getCenter(find.byIcon(Icons.home_rounded)).dx;
    expect((activeHomeX - homeX).abs(), lessThan(24));

    // Tapping Settings reports index 2 and moves the active icon to Settings.
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(currentIndex, 2);
    final activeSettingsX = tester
        .getCenter(find.byIcon(Icons.settings_rounded))
        .dx;
    expect((activeSettingsX - settingsX).abs(), lessThan(24));

    // Switching back to Styles (index 1) centers the active icon.
    rebuild(() => currentIndex = 1);
    await tester.pumpAndSettle();
    final activeStylesX = tester
        .getCenter(find.byIcon(Icons.layers_rounded))
        .dx;
    expect((activeStylesX - stylesX).abs(), lessThan(24));
  });

  testWidgets('ApDrawerShell forwards dragThreshold and minFlingVelocity', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ApScaffold(
          dragEnabled: true,
          dragThreshold: 0.25,
          minFlingVelocity: 500,
          navItems: <ApNavItem>[
            ApNavItem(title: 'Home', icon: Icons.home_rounded),
          ],
          body: Center(child: Text('Body')),
        ),
      ),
    );
    final drawer = tester.widget<ApDrawer>(find.byType(ApDrawer));
    expect(drawer.dragThreshold, 0.25);
    expect(drawer.minFlingVelocity, 500);
  });
}
