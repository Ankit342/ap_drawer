import 'package:ap_drawer/ap_drawer.dart';
import 'package:material_ui/material_ui.dart';

import '../layout.dart';
import '../navigation.dart';
import '../showcase_controller.dart';
import '../showcase_scaffold.dart';

/// Page that hosts the [ApDrawerStylePicker].
class StylesPage extends StatelessWidget {
  /// Creates the style picker page.
  const StylesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = ShowcaseScope.of(context);
    final compact = isCompact(context);

    return ShowcaseScaffold(
      current: Destination.styles,
      body: SingleChildScrollView(
        padding: pagePadding(context),
        child: ApDrawerStylePicker(
          controller: c.styles,
          crossAxisCount: compact ? 2 : 3,
          childAspectRatio: compact ? 0.72 : 0.8,
          currentLabel: c.t('current'),
          hint: c.t('hint'),
        ),
      ),
    );
  }
}
