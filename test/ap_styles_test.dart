import 'package:ap_drawer/ap_drawer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<ApDrawerController> _pump(
  WidgetTester tester,
  ApDrawerStyle style, {
  List<bool>? changes,
}) async {
  final controller = ApDrawerController(
    initialPage: const Center(child: Text('Home page')),
    items: const <ApDrawerItem>[ApDrawerItem(text: Text('Entry'))],
  );
  addTearDown(controller.dispose);

  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: ApDrawer(
          controller: controller,
          style: style,
          animateItems: true,
          header: const Text('Header'),
          footer: const Text('Footer'),
          direction: ApDrawerDirection.end,
          onDrawerChanged: changes?.add,
        ),
      ),
    ),
  );
  return controller;
}

void main() {
  for (final style in ApDrawerStyle.values) {
    testWidgets('${style.name} opens and closes without errors', (
      tester,
    ) async {
      final changes = <bool>[];
      final controller = await _pump(tester, style, changes: changes);

      controller.open!();
      await tester.pumpAndSettle();
      controller.close!();
      await tester.pumpAndSettle();

      expect(changes, <bool>[true, false]);
      expect(tester.takeException(), isNull);
    });
  }

  for (final style in <ApDrawerStyle>[
    ApDrawerStyle.none,
    ApDrawerStyle.glass,
    ApDrawerStyle.reveal,
    ApDrawerStyle.liquid,
    ApDrawerStyle.wipe,
  ]) {
    testWidgets('${style.name} keeps the page in place', (tester) async {
      final controller = await _pump(tester, style);
      final before = tester.getTopLeft(find.text('Home page'));

      controller.open!();
      await tester.pumpAndSettle();

      expect(tester.getTopLeft(find.text('Home page')), before);
    });
  }

  for (final style in <ApDrawerStyle>[
    ApDrawerStyle.none,
    ApDrawerStyle.glass,
    ApDrawerStyle.reveal,
    ApDrawerStyle.liquid,
    ApDrawerStyle.wipe,
  ]) {
    testWidgets('${style.name} shows nothing of the menu while closed', (
      tester,
    ) async {
      final controller = await _pump(tester, style);

      expect(find.text('Header'), findsNothing);
      expect(find.text('Footer'), findsNothing);

      controller.open!();
      await tester.pumpAndSettle();
      expect(find.text('Header'), findsOneWidget);
      expect(find.text('Footer'), findsOneWidget);

      controller.close!();
      await tester.pumpAndSettle();
      expect(find.text('Header'), findsNothing);
    });
  }

  testWidgets('slide moves the page aside', (tester) async {
    final controller = await _pump(tester, ApDrawerStyle.slide);
    final before = tester.getTopLeft(find.text('Home page'));

    controller.open!();
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(find.text('Home page')), isNot(before));
  });

  for (final style in <ApDrawerStyle>[
    ApDrawerStyle.parallax,
    ApDrawerStyle.stack,
    ApDrawerStyle.pivot,
    ApDrawerStyle.fold,
  ]) {
    testWidgets('${style.name} moves the page aside', (tester) async {
      final controller = await _pump(tester, style);
      final before = tester.getTopLeft(find.text('Home page'));

      controller.open!();
      await tester.pumpAndSettle();

      expect(tester.getTopLeft(find.text('Home page')), isNot(before));
    });
  }

  test('every style has a label, a description and a scale', () {
    for (final style in ApDrawerStyle.values) {
      expect(style.label, isNotEmpty);
      expect(style.description, isNotEmpty);
      expect(style.recommendedMinScale, inInclusiveRange(0.5, 1.0));
    }
  });

  group('ApSafeArea', () {
    const insets = EdgeInsets.fromLTRB(4, 44, 6, 34);

    test('protects top and bottom by default', () {
      expect(
        const ApSafeArea().resolve(insets),
        const EdgeInsets.fromLTRB(0, 44, 0, 34),
      );
    });

    test('all() keeps every side clear', () {
      expect(const ApSafeArea.all().resolve(insets), insets);
    });

    test('none() applies only the minimum padding', () {
      expect(
        const ApSafeArea.none(minimum: EdgeInsets.all(8)).resolve(insets),
        const EdgeInsets.all(8),
      );
    });

    test('minimum wins when larger than the inset', () {
      expect(
        const ApSafeArea(minimum: EdgeInsets.symmetric(vertical: 60))
            .resolve(insets),
        const EdgeInsets.fromLTRB(0, 60, 0, 60),
      );
    });
  });

  testWidgets('ApLogo shows the wordmark', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: Center(child: ApLogo())),
      ),
    );

    expect(find.byType(ApLogo), findsOneWidget);
    expect(find.textContaining('ap'), findsWidgets);
  });
}
