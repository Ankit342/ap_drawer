import 'package:ap_drawer/ap_drawer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('ApDrawerController', () {
    test('selectItem shows the page of the matching alias', () {
      const pageA = Text('A');
      final controller = ApDrawerController(
        initialPage: const Text('Home'),
        items: <ApDrawerItem>[const ApDrawerItem(alias: 'a', page: pageA)],
      );
      addTearDown(controller.dispose);

      expect(controller.selectItem('missing'), isFalse);
      expect(controller.selectItem('a'), isTrue);
      expect(controller.page, same(pageA));
    });

    test('goBack restores the previous page when history is enabled', () {
      const home = Text('Home');
      final controller = ApDrawerController(
        initialPage: home,
        maintainPageHistory: true,
      );
      addTearDown(controller.dispose);

      controller.page = const Text('Other');
      expect(controller.canGoBack, isTrue);
      expect(controller.goBack(), isTrue);
      expect(controller.page, same(home));
      expect(controller.canGoBack, isFalse);
    });
  });

  testWidgets('drawer opens and closes through the controller', (tester) async {
    final controller = ApDrawerController(
      initialPage: const Center(child: Text('Home page')),
      items: const <ApDrawerItem>[ApDrawerItem(text: Text('Menu entry'))],
    );
    addTearDown(controller.dispose);

    final changes = <bool>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ApDrawer(controller: controller, onDrawerChanged: changes.add),
        ),
      ),
    );

    expect(find.text('Home page'), findsOneWidget);

    controller.open!();
    await tester.pumpAndSettle();
    controller.close!();
    await tester.pumpAndSettle();

    expect(changes, <bool>[true, false]);
  });
}
