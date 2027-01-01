import 'package:ap_drawer/ap_drawer.dart';
import 'package:example/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('showcase renders and its menu button toggles the drawer', (
    tester,
  ) async {
    await tester.pumpWidget(const ShowcaseApp());
    await tester.pump();

    expect(find.text('ap_drawer'), findsWidgets);

    final topBarMenu = find.descendant(
      of: find.byType(ApShellTopBar),
      matching: find.byIcon(Icons.menu_rounded),
    );
    expect(topBarMenu, findsOneWidget);

    await tester.tap(topBarMenu);
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(ApShellTopBar),
        matching: find.byIcon(Icons.close_rounded),
      ),
      findsOneWidget,
    );
  });

  testWidgets('choosing Arabic switches the layout to right-to-left', (
    tester,
  ) async {
    await tester.pumpWidget(const ShowcaseApp());
    await tester.pump();

    TextDirection direction() =>
        Directionality.of(tester.element(find.byType(ApScaffold)));
    expect(direction(), TextDirection.ltr);

    await tester.tap(find.byType(ApLanguageButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();

    expect(direction(), TextDirection.rtl);
  });
}
