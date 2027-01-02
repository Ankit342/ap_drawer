import 'package:ap_drawer/ap_drawer.dart';
import 'package:material_ui/material_ui.dart';

import '../layout.dart';
import '../navigation.dart';
import '../state/showcase_state.dart';
import '../theme/showcase_theme.dart';
import 'showcase_shell.dart';

/// Appearance, RTL, language, notification count, and author/package metadata.
class SettingsScreen extends StatelessWidget {
  /// Creates the settings screen.
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = ShowcaseScope.of(context);
    final theme = ApDrawerTheme.of(context);

    Widget card(List<Widget> children) => Material(
      color: theme.surfaceColor,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(theme.panelRadius),
        side: BorderSide(color: theme.borderColor),
      ),
      child: Column(children: children),
    );

    return ShowcaseShell(
      current: Destination.settings,
      body: ListView(
        padding: pagePadding(context),
        children: <Widget>[
          Text(
            c.t('settings'),
            style: theme.textStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: theme.textColor,
            ),
          ),
          const SizedBox(height: 18),
          ApSectionTitle(title: c.t('appearance')),
          const SizedBox(height: 12),
          card(<Widget>[
            SwitchListTile(
              value: c.dark,
              onChanged: c.setDark,
              title: Text(c.t('darkMode')),
              secondary: const Icon(Icons.dark_mode_outlined),
            ),
            SwitchListTile(
              value: c.rtl,
              onChanged: c.setRtl,
              title: Text(c.t('rtl')),
              secondary: const Icon(Icons.format_textdirection_r_to_l),
            ),
            SwitchListTile(
              value: c.desktopRail,
              onChanged: c.setDesktopRail,
              title: const Text('Adaptive desktop rail'),
              subtitle: const Text(
                'Pins a collapsible sidebar on screens ≥ 1200 px (Ctrl+B)',
              ),
              secondary: const Icon(Icons.view_sidebar_outlined),
            ),
          ]),
          const SizedBox(height: 20),
          ApSectionTitle(title: c.t('palette')),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: <Widget>[
              for (final palette in ShowcasePalette.values)
                ChoiceChip(
                  label: Text(palette.label),
                  selected: c.palette == palette,
                  onSelected: (_) => c.setPalette(palette),
                ),
            ],
          ),
          const SizedBox(height: 20),
          ApSectionTitle(title: c.t('language')),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: <Widget>[
              for (final language in ShowcaseController.languages)
                ChoiceChip(
                  label: Text('${language.flag} ${language.name}'),
                  selected: c.languageCode == language.code,
                  onSelected: (_) => c.setLanguage(language.code),
                ),
            ],
          ),
          const SizedBox(height: 20),
          ApSectionTitle(title: c.t('unread')),
          const SizedBox(height: 12),
          card(<Widget>[
            ListTile(
              leading: const Icon(Icons.notifications_none_rounded),
              title: Text('${c.unread}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  IconButton(
                    tooltip: '-1',
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: () => c.setUnread(c.unread - 1),
                  ),
                  IconButton(
                    tooltip: '+1',
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed: () => c.setUnread(c.unread + 1),
                  ),
                ],
              ),
            ),
          ]),
          const SizedBox(height: 20),
          const ApSectionTitle(title: 'Package & author'),
          const SizedBox(height: 12),
          card(<Widget>[
            const ListTile(
              leading: Icon(Icons.inventory_2_outlined),
              title: Text('ap_drawer v0.2.2'),
              subtitle: Text('Flutter >=3.47 · Dart >=3.13 · material_ui'),
            ),
            const ListTile(
              leading: Icon(Icons.person_outline_rounded),
              title: Text('Ankit Poddar'),
              subtitle: Text('ankitpoddar.dev · github.com/Ankit342/ap_drawer'),
            ),
            ListTile(
              leading: const Icon(Icons.call_to_action_outlined),
              title: const Text('Bottom Bar RTL Lab'),
              subtitle: const Text('Verify Issue #1 fix interactively'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => goTo(context, Destination.bottomBar),
            ),
          ]),
        ],
      ),
    );
  }
}
