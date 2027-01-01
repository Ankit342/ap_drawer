import 'package:material_ui/material_ui.dart';

import 'screens/bottom_bar_screen.dart';
import 'screens/overview_screen.dart';
import 'screens/playground_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/styles_screen.dart';

/// Top-level destinations of the ap_drawer showcase.
enum Destination {
  /// Hero overview showcasing the live menubar.
  overview,

  /// Gallery of live phone previews for all 14 styles.
  styles,

  /// Interactive drawer configuration playground with live Dart code.
  playground,

  /// Animated bottom navigation bar showcase (LTR & RTL).
  bottomBar,

  /// Theme, language, RTL and package metadata.
  settings,
}

/// Builds the screen widget for [destination].
Widget pageFor(Destination destination) => switch (destination) {
  Destination.overview => const OverviewScreen(),
  Destination.styles => const StylesScreen(),
  Destination.playground => const PlaygroundScreen(),
  Destination.bottomBar => const BottomBarScreen(),
  Destination.settings => const SettingsScreen(),
};

/// Replaces the current route with [destination] using a smooth fade.
void goTo(BuildContext context, Destination destination) {
  Navigator.of(context).pushReplacement(
    PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (_, _, _) => pageFor(destination),
      transitionsBuilder: (_, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
    ),
  );
}
