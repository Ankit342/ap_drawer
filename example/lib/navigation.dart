import 'package:material_ui/material_ui.dart';

import 'pages/home_page.dart';
import 'pages/settings_page.dart';
import 'pages/styles_page.dart';

/// The three top-level screens of the demo.
enum Destination {
  /// Landing page.
  home,

  /// Drawer style picker.
  styles,

  /// Appearance settings.
  settings,
}

/// Builds the page for [destination].
Widget pageFor(Destination destination) => switch (destination) {
  Destination.home => const HomePage(),
  Destination.styles => const StylesPage(),
  Destination.settings => const SettingsPage(),
};

/// Replaces the current page with [destination] using a short fade.
void goTo(BuildContext context, Destination destination) {
  Navigator.of(context).pushReplacement(
    PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (_, _, _) => pageFor(destination),
      transitionsBuilder: (_, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
    ),
  );
}
