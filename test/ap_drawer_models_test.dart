import 'package:ap_drawer/ap_drawer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('ApDrawerStyleController', () {
    test('select updates the value and reports the change once', () {
      final seen = <ApDrawerStyle>[];
      final controller = ApDrawerStyleController(onChanged: seen.add);
      addTearDown(controller.dispose);

      controller.select(ApDrawerStyle.cube);
      controller.select(ApDrawerStyle.cube);

      expect(controller.value, ApDrawerStyle.cube);
      expect(seen, <ApDrawerStyle>[ApDrawerStyle.cube]);
    });

    test('restore parses names and keeps the current style when unknown', () {
      final seen = <ApDrawerStyle>[];
      final controller = ApDrawerStyleController(onChanged: seen.add);
      addTearDown(controller.dispose);

      controller.restore('door');
      expect(controller.value, ApDrawerStyle.door);

      controller.restore('nonsense');
      expect(controller.value, ApDrawerStyle.door);
      expect(seen, isEmpty);
    });
  });

  test('ApExpandableState keeps a single item open', () {
    final state = ApExpandableState();
    addTearDown(state.dispose);

    state.toggle('a');
    state.toggle('b');
    expect(state.isExpanded('a'), isFalse);
    expect(state.isExpanded('b'), isTrue);

    state.toggle('b');
    expect(state.expandedId, isNull);
  });

  test('ApNavItem is expandable only when it has children', () {
    const plain = ApNavItem(title: 'Home');
    const parent = ApNavItem(
      title: 'Services',
      id: 'services',
      children: <ApNavChild>[ApNavChild(title: 'Federal')],
    );

    expect(plain.isExpandable, isFalse);
    expect(plain.effectiveId, 'Home');
    expect(parent.isExpandable, isTrue);
    expect(parent.effectiveId, 'services');
  });

  testWidgets('ApDrawerTheme.of falls back to defaults and honours scope', (
    tester,
  ) async {
    ApDrawerTheme? fallback;
    ApDrawerTheme? scoped;
    const custom = ApDrawerTheme(primaryColor: Color(0xFFFF0000));

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Column(
          children: <Widget>[
            Builder(
              builder: (c) {
                fallback = ApDrawerTheme.of(c);
                return const SizedBox();
              },
            ),
            ApDrawerThemeScope(
              theme: custom,
              child: Builder(
                builder: (c) {
                  scoped = ApDrawerTheme.of(c);
                  return const SizedBox();
                },
              ),
            ),
          ],
        ),
      ),
    );

    expect(fallback!.primaryColor, const Color(0xFF142B4D));
    expect(scoped!.primaryColor, const Color(0xFFFF0000));
  });
}
