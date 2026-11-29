import 'package:ap_drawer/ap_drawer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('ApDrawerStylePicker selects a style on tap', (tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final controller = ApDrawerStyleController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ApDrawerStylePicker(controller: controller),
          ),
        ),
      ),
    );

    expect(find.text('Current: Slide'), findsOneWidget);

    await tester.tap(find.text('Cube'));
    await tester.pump();

    expect(controller.value, ApDrawerStyle.cube);
    expect(find.text('Current: Cube'), findsOneWidget);
  });
}
