import 'package:ap_drawer/ap_drawer.dart';
import 'package:material_ui/material_ui.dart';

import '../layout.dart';
import '../navigation.dart';
import '../state/showcase_state.dart';
import '../widgets/code_block.dart';
import '../widgets/phone_preview.dart';
import 'showcase_shell.dart';

/// Landing screen showcasing the `ap_drawer` menubar front-and-center.
class OverviewScreen extends StatelessWidget {
  /// Creates the overview screen.
  const OverviewScreen({super.key});

  static const String _installCmd = 'flutter pub add ap_drawer';

  static const List<ApDrawerStyle> _featured = <ApDrawerStyle>[
    ApDrawerStyle.cube,
    ApDrawerStyle.macStage,
    ApDrawerStyle.windowsFluent,
    ApDrawerStyle.fold,
  ];

  @override
  Widget build(BuildContext context) {
    final c = ShowcaseScope.of(context);
    final theme = ApDrawerTheme.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 900;

    return ShowcaseShell(
      current: Destination.overview,
      body: ListView(
        padding: pagePadding(context),
        children: <Widget>[
          _HeroSection(wide: wide, c: c, theme: theme),
          const SizedBox(height: 28),
          _MetricsStrip(theme: theme),
          const SizedBox(height: 32),
          const CodeBlock(title: 'terminal · install', code: _installCmd),
          const SizedBox(height: 36),
          Row(
            children: <Widget>[
              Expanded(child: ApSectionTitle(title: 'Featured menu styles')),
              TextButton.icon(
                onPressed: () => goTo(context, Destination.styles),
                icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                label: const Text('View all 52'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ValueListenableBuilder<ApDrawerStyle>(
            valueListenable: c.styles,
            builder: (context, active, _) => GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: wide ? 4 : 2,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: wide ? 0.56 : 0.54,
              ),
              itemCount: _featured.length,
              itemBuilder: (context, index) {
                final style = _featured[index];
                final selected = active == style;
                return _FeaturedPreviewTile(
                  style: style,
                  selected: selected,
                  onApply: () {
                    c.styles.select(style);
                    ApDrawerShell.maybeOf(context)?.openDrawer();
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 36),
          const ApSectionTitle(title: 'What shipped in v0.2.2'),
          const SizedBox(height: 14),
          _HighlightsGrid(wide: wide, theme: theme),
        ],
      ),
    );
  }
}

class _HeroSection extends StatelessWidget {
  const _HeroSection({
    required this.wide,
    required this.c,
    required this.theme,
  });

  final bool wide;
  final ShowcaseController c;
  final ApDrawerTheme theme;

  @override
  Widget build(BuildContext context) {
    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: theme.primaryColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: theme.primaryColor.withValues(alpha: 0.35),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 7,
                height: 7,
                decoration: const BoxDecoration(
                  color: Color(0xFF34D399),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'v0.2.2 · Zero Deps · 52 Transitions · Desktop Rail · showApDrawer',
                  style: theme.textStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: theme.primaryColor,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Animated side drawers built for smooth 60/120 fps navigation.',
          style: theme.textStyle(
            fontSize: wide ? 38 : 28,
            fontWeight: FontWeight.w800,
            color: theme.textColor,
            height: 1.14,
            letterSpacing: -0.6,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Showcase your app menu with 52 GPU-friendly transitions across Classic, 3D, Desktop/Web/Win/Mac, Motion, Creative, and Reveal—plus an adaptive desktop rail, custom animation registry, Ctrl+B shortcut, and RTL-aligned bottom bar.',
          style: theme.textStyle(
            fontSize: 15,
            color: theme.mutedTextColor,
            height: 1.6,
          ),
        ),
        const SizedBox(height: 22),
        Wrap(
          spacing: 12,
          runSpacing: 10,
          children: <Widget>[
            FilledButton.icon(
              onPressed: () => ApDrawerShell.maybeOf(context)?.openDrawer(),
              icon: const Icon(Icons.menu_open_rounded),
              label: Text(c.t('openMenu')),
            ),
            OutlinedButton.icon(
              onPressed: () => goTo(context, Destination.styles),
              icon: const Icon(Icons.auto_awesome_motion_rounded),
              label: const Text('Explore 52 Styles'),
            ),
            TextButton.icon(
              onPressed: () => goTo(context, Destination.playground),
              icon: const Icon(Icons.tune_rounded),
              label: const Text('Open Playground'),
            ),
            TextButton.icon(
              onPressed: () => showApDrawer<void>(
                context: context,
                edge: ApDrawerEdge.end,
                backdropBlur: 6,
                builder: (ctx) => Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'showApDrawer<T>()',
                        style: theme.textStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: theme.textColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Imperative modal overlay — works from any context without a Scaffold, supports all 4 edges (start, end, top, bottom), frosted backdropBlur, drag-to-dismiss, Escape key, and returns a Future<T?>.',
                        style: theme.textStyle(
                          color: theme.mutedTextColor,
                          height: 1.5,
                        ),
                      ),
                      const Spacer(),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          child: const Text('Close Overlay'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              icon: const Icon(Icons.layers_rounded),
              label: const Text('Try Overlay API'),
            ),
          ],
        ),
      ],
    );

    final heroPhone = Center(
      child: ValueListenableBuilder<ApDrawerStyle>(
        valueListenable: c.styles,
        builder: (context, active, _) => SizedBox(
          height: wide ? 440 : 380,
          child: PhonePreview(
            style: active,
            direction: c.direction,
            dragThreshold: c.dragThreshold,
            minFlingVelocity: c.minFlingVelocity,
            selected: true,
          ),
        ),
      ),
    );

    return Container(
      padding: EdgeInsets.all(wide ? 32 : 20),
      decoration: BoxDecoration(
        color: theme.surfaceColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: theme.borderColor),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            theme.primaryColor.withValues(alpha: 0.08),
            theme.surfaceColor,
            theme.accentColor.withValues(alpha: 0.07),
          ],
        ),
      ),
      child: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Expanded(flex: 6, child: copy),
                const SizedBox(width: 28),
                Expanded(flex: 4, child: heroPhone),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[copy, const SizedBox(height: 24), heroPhone],
            ),
    );
  }
}

class _MetricsStrip extends StatelessWidget {
  const _MetricsStrip({required this.theme});

  final ApDrawerTheme theme;

  @override
  Widget build(BuildContext context) {
    const items = <(String, String)>[
      ('52', 'Drawer styles'),
      ('8', 'Desktop/Web FX'),
      ('Rail', 'Adaptive sidebar'),
      ('Ctrl+B', 'Toggle hotkey'),
      ('Registry', 'Custom plugins'),
    ];
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: <Widget>[
        for (final (value, label) in items)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: theme.surfaceColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: theme.borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  value,
                  style: theme.textStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: theme.primaryColor,
                  ),
                ),
                Text(
                  label,
                  style: theme.textStyle(
                    fontSize: 12,
                    color: theme.mutedTextColor,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _FeaturedPreviewTile extends StatelessWidget {
  const _FeaturedPreviewTile({
    required this.style,
    required this.selected,
    required this.onApply,
  });

  final ApDrawerStyle style;
  final bool selected;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    final theme = ApDrawerTheme.of(context);
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: theme.surfaceColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: selected ? theme.primaryColor : theme.borderColor,
          width: selected ? 1.8 : 1,
        ),
      ),
      child: Column(
        children: <Widget>[
          Expanded(
            child: PhonePreview(style: style, selected: selected),
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  style.label,
                  style: theme.textStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: theme.textColor,
                  ),
                ),
              ),
              TextButton(
                onPressed: onApply,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(selected ? 'Open' : 'Try'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HighlightsGrid extends StatelessWidget {
  const _HighlightsGrid({required this.wide, required this.theme});

  final bool wide;
  final ApDrawerTheme theme;

  @override
  Widget build(BuildContext context) {
    const features = <(IconData, String, String)>[
      (
        Icons.format_textdirection_r_to_l_rounded,
        'RTL Bottom Bar Fix (#1)',
        'Items and the raised indicator pill are both mirrored so the active highlight stays locked to its tab.',
      ),
      (
        Icons.layers_clear_rounded,
        'Single-Sheet Fold Fix',
        'Fold now hinges as one continuous 3D panel with clean backdrop handling—no 2-piece split or GlobalKey clash.',
      ),
      (
        Icons.swipe_rounded,
        'Custom Drag Thresholds',
        'Configure dragThreshold and minFlingVelocity on ApDrawer, ApDrawerShell, and ApScaffold with smooth linear release.',
      ),
      (
        Icons.keyboard_rounded,
        'Web Focus & Escape A11y',
        'Moves focus into the menu on open, traps Tab inside, closes with Escape, and restores focus to the trigger button.',
      ),
      (
        Icons.speed_rounded,
        '60/120 FPS Tuning',
        'Isolated RepaintBoundary layers, cached page subtree inside AnimatedBuilder, and MediaQuery.disableAnimations support.',
      ),
      (
        Icons.extension_rounded,
        'Decoupled material_ui',
        'Built cleanly on package:material_ui with MaterialUiCompatibilityBridge documented for curved_navigation_bar_pro.',
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: wide ? 3 : 1,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        mainAxisExtent: 128,
      ),
      itemCount: features.length,
      itemBuilder: (context, index) {
        final (icon, title, body) = features[index];
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.surfaceColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: theme.borderColor),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: theme.primaryColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 20, color: theme.primaryColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: theme.textStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: theme.textColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Expanded(
                      child: Text(
                        body,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textStyle(
                          fontSize: 12,
                          color: theme.mutedTextColor,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
