import 'package:ap_drawer/ap_drawer.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('showApDrawer works without Scaffold and returns typed result', (
    tester,
  ) async {
    String? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Center(
            child: TextButton(
              onPressed: () async {
                result = await showApDrawer<String>(
                  context: context,
                  edge: ApDrawerEdge.bottom,
                  backdropBlur: 4,
                  builder: (ctx) => Center(
                    child: TextButton(
                      onPressed: () => Navigator.of(ctx).pop('chosen'),
                      child: const Text('Pick me'),
                    ),
                  ),
                );
              },
              child: const Text('Launch Overlay'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Launch Overlay'));
    await tester.pumpAndSettle();
    expect(find.text('Pick me'), findsOneWidget);

    await tester.tap(find.text('Pick me'));
    await tester.pumpAndSettle();
    expect(result, 'chosen');
  });

  testWidgets('showApDrawer supports all 4 edges and Escape dismissal', (
    tester,
  ) async {
    for (final edge in ApDrawerEdge.values) {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => showApDrawer<void>(
                context: context,
                edge: edge,
                builder: (_) => Text('Edge ${edge.name}'),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('Edge ${edge.name}'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Edge ${edge.name}'), findsNothing);
    }
  });

  testWidgets('ApDrawer renders custom backdrop behind transformed page', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ApDrawer(
            style: ApDrawerStyle.cube,
            backdrop: Text('Custom Ambient Backdrop'),
            content: Center(child: Text('Foreground Page')),
          ),
        ),
      ),
    );
    expect(find.text('Custom Ambient Backdrop'), findsOneWidget);
    expect(find.text('Foreground Page'), findsOneWidget);
  });

  testWidgets('ApNavItem supports badge, badgeCount, enabled, and visible', (
    tester,
  ) async {
    var disabledTaps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: ApDrawerShell(
          items: <ApNavItem>[
            const ApNavItem(title: 'Inbox', badgeCount: 7),
            const ApNavItem(title: 'Beta', badge: 'NEW'),
            ApNavItem(
              title: 'Locked',
              enabled: false,
              onTap: () => disabledTaps++,
            ),
            const ApNavItem(title: 'Secret', visible: false),
          ],
          content: const Scaffold(body: Center(child: Text('Home'))),
        ),
      ),
    );

    expect(find.text('7'), findsOneWidget);
    expect(find.text('NEW'), findsOneWidget);
    expect(find.text('Secret'), findsNothing);

    await tester.tap(find.text('Locked'), warnIfMissed: false);
    await tester.pump();
    expect(disabledTaps, 0);
  });

  testWidgets('zero-dep ApBottomBar renders tab badge counts', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: ApBottomBar(
            currentIndex: 0,
            onTap: (_) {},
            items: const <ApBottomBarItem>[
              ApBottomBarItem(icon: Icons.home, label: 'Home'),
              ApBottomBarItem(
                icon: Icons.mail_outline,
                label: 'Inbox',
                badgeCount: 120,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('99+'), findsOneWidget);
  });
}
