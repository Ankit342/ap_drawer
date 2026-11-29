import 'package:ap_drawer/ap_drawer.dart';
import 'package:material_ui/material_ui.dart';

import '../layout.dart';
import '../navigation.dart';
import '../showcase_controller.dart';
import '../showcase_scaffold.dart';

/// Appearance settings: theme, direction, palette, language and badge count.
class SettingsPage extends StatelessWidget {
  /// Creates the settings page.
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = ShowcaseScope.of(context);
    final theme = ApDrawerTheme.of(context);

    // A Material (not a decorated Container) so ListTile ink stays visible.
    Widget card(List<Widget> children) => Material(
      color: theme.surfaceColor,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(theme.panelRadius),
        side: BorderSide(color: theme.borderColor),
      ),
      child: Column(children: children),
    );

    return ShowcaseScaffold(
      current: Destination.settings,
      body: ListView(
        padding: pagePadding(context),
        children: <Widget>[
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
        ],
      ),
    );
  }
}
