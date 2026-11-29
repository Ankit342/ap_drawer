import 'package:ap_drawer/ap_drawer.dart';
import 'package:material_ui/material_ui.dart';

import '../layout.dart';
import '../navigation.dart';
import '../net_image.dart';
import '../showcase_controller.dart';
import '../showcase_scaffold.dart';

/// Landing page of the demo.
class HomePage extends StatelessWidget {
  /// Creates the landing page.
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = ShowcaseScope.of(context);
    final compact = isCompact(context);

    return ShowcaseScaffold(
      current: Destination.home,
      body: ListView(
        padding: pagePadding(context),
        children: <Widget>[
          _Hero(
            title: c.t('welcome'),
            subtitle: c.t('welcomeSub'),
            height: compact ? 200 : 280,
          ),
          const SizedBox(height: 24),
          ApSectionTitle(title: c.t('quick')),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: compact ? 2 : 4,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: compact ? 2.1 : 2.2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: <Widget>[
              _QuickCard(
                icon: Icons.menu_open_rounded,
                label: c.t('openMenu'),
                onTap: () => ApDrawerShell.maybeOf(context)?.openDrawer(),
              ),
              _QuickCard(
                icon: Icons.auto_awesome_motion_rounded,
                label: c.t('styles'),
                onTap: () => goTo(context, Destination.styles),
              ),
              _QuickCard(
                icon: c.dark
                    ? Icons.light_mode_rounded
                    : Icons.dark_mode_rounded,
                label: c.t('darkMode'),
                onTap: () => c.setDark(!c.dark),
              ),
              _QuickCard(
                icon: Icons.translate_rounded,
                label: c.t('language'),
                onTap: c.nextLanguage,
              ),
            ],
          ),
          const SizedBox(height: 24),
          ApSectionTitle(title: c.t('featured')),
          const SizedBox(height: 12),
          _FeaturedList(
            wide: !compact,
            controller: c.styles,
            onSelect: (style) {
              c.styles.select(style);
              ApDrawerShell.maybeOf(context)?.openDrawer();
            },
          ),
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({
    required this.title,
    required this.subtitle,
    required this.height,
  });

  final String title;
  final String subtitle;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = ApDrawerTheme.of(context);
    const white = Color(0xFFFFFFFF);
    return ClipRRect(
      borderRadius: BorderRadius.circular(theme.panelRadius + 4),
      child: SizedBox(
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            NetImage(
              'https://picsum.photos/seed/ap-hero/1200/600',
              height: height,
              radius: 0,
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    const Color(0x00000000),
                    const Color(0xFF000000).withValues(alpha: 0.7),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 18,
              right: 18,
              bottom: 18,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    title,
                    style: theme.textStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      color: white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: theme.textStyle(
                      fontSize: 13,
                      color: white.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickCard extends StatelessWidget {
  const _QuickCard({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = ApDrawerTheme.of(context);
    final radius = BorderRadius.circular(theme.tileRadius + 4);
    return Material(
      color: theme.surfaceColor,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: theme.borderColor),
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: theme.primaryColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 19, color: theme.onPrimaryColor),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: theme.primaryColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard({
    required this.style,
    required this.selected,
    required this.onTap,
  });

  final ApDrawerStyle style;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = ApDrawerTheme.of(context);
    final radius = BorderRadius.circular(theme.panelRadius);
    return Material(
      color: theme.surfaceColor,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: selected ? theme.primaryColor : theme.borderColor,
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              NetImage(
                'https://picsum.photos/seed/ap-${style.name}/700/360',
                height: 120,
                radius: 12,
              ),
              const SizedBox(height: 10),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      style.label,
                      style: theme.textStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: theme.primaryColor,
                      ),
                    ),
                  ),
                  if (selected)
                    Icon(
                      Icons.check_circle_rounded,
                      size: 20,
                      color: theme.primaryColor,
                    ),
                ],
              ),
              Text(
                style.description,
                style: theme.textStyle(
                  fontSize: 12,
                  color: theme.mutedTextColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeaturedList extends StatelessWidget {
  const _FeaturedList({
    required this.wide,
    required this.controller,
    required this.onSelect,
  });

  static const List<ApDrawerStyle> _styles = <ApDrawerStyle>[
    ApDrawerStyle.cube,
    ApDrawerStyle.liquid,
    ApDrawerStyle.stack,
  ];

  final bool wide;
  final ApDrawerStyleController controller;
  final ValueChanged<ApDrawerStyle> onSelect;

  @override
  Widget build(BuildContext context) {
    // Listening to the controller keeps the highlighted card in sync.
    return ValueListenableBuilder<ApDrawerStyle>(
      valueListenable: controller,
      builder: (context, selected, _) {
        Widget card(ApDrawerStyle style) => _FeaturedCard(
          style: style,
          selected: selected == style,
          onTap: () => onSelect(style),
        );

        if (wide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              for (var i = 0; i < _styles.length; i++) ...<Widget>[
                Expanded(child: card(_styles[i])),
                if (i != _styles.length - 1) const SizedBox(width: 14),
              ],
            ],
          );
        }
        return Column(
          children: <Widget>[
            for (final style in _styles)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: card(style),
              ),
          ],
        );
      },
    );
  }
}
