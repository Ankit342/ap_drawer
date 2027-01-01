import 'package:ap_drawer/ap_drawer.dart';
import 'package:material_ui/material_ui.dart';

import '../layout.dart';
import '../navigation.dart';
import '../state/showcase_state.dart';
import '../theme/showcase_theme.dart';
import '../widgets/code_block.dart';
import '../widgets/fps_badge.dart';
import '../widgets/phone_preview.dart';
import 'showcase_shell.dart';

/// Interactive playground to tune every drawer parameter with live Dart code.
class PlaygroundScreen extends StatefulWidget {
  /// Creates the interactive playground screen.
  const PlaygroundScreen({super.key});

  @override
  State<PlaygroundScreen> createState() => _PlaygroundScreenState();
}

class _PlaygroundScreenState extends State<PlaygroundScreen> {
  final GlobalKey<PhonePreviewState> _previewKey =
      GlobalKey<PhonePreviewState>();

  String _snippet(ShowcaseController c, ApDrawerStyle style) {
    final bg = c.drawerTheme.drawerBackground.toARGB32().toRadixString(16);
    return '''
ApDrawer(
  style: ApDrawerStyle.${style.name},
  direction: ApDrawerDirection.${c.direction.name},
  drawerWidth: ${c.drawerWidthFraction.toStringAsFixed(2)},
  dragEnabled: true,
  dragThreshold: ${c.dragThreshold.toStringAsFixed(2)},
  minFlingVelocity: ${c.minFlingVelocity.round()},
  animationDuration: const Duration(milliseconds: ${c.animationDurationMs}),
  borderRadius: ${c.borderRadius.round()},
  animateItems: ${c.animateItems},
  decoration: const BoxDecoration(color: Color(0x$bg)),
  items: items,
  content: content,
)''';
  }

  @override
  Widget build(BuildContext context) {
    final c = ShowcaseScope.of(context);
    final theme = ApDrawerTheme.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 900;

    return ShowcaseShell(
      current: Destination.playground,
      body: ValueListenableBuilder<ApDrawerStyle>(
        valueListenable: c.styles,
        builder: (context, style, _) {
          final preview = Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.surfaceColor,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: theme.borderColor),
            ),
            child: Column(
              children: <Widget>[
                const Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: FpsBadge(),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: wide ? 480 : 400,
                  child: PhonePreview(
                    key: _previewKey,
                    style: style,
                    direction: c.direction,
                    drawerWidth: c.drawerWidthFraction,
                    dragThreshold: c.dragThreshold,
                    minFlingVelocity: c.minFlingVelocity,
                    animationDuration: Duration(
                      milliseconds: c.animationDurationMs,
                    ),
                    borderRadius: c.borderRadius,
                    animateItems: c.animateItems,
                    showProgressBar: true,
                    selected: true,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: <Widget>[
                    FilledButton.icon(
                      onPressed: () => _previewKey.currentState?.toggleDrawer(),
                      icon: const Icon(Icons.play_arrow_rounded, size: 18),
                      label: const Text('Toggle Phone'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () =>
                          ApDrawerShell.maybeOf(context)?.openDrawer(),
                      icon: const Icon(Icons.menu_open_rounded, size: 18),
                      label: const Text('Open Site Menu'),
                    ),
                    OutlinedButton.icon(
                      onPressed: c.resetPlayground,
                      icon: const Icon(Icons.restart_alt_rounded, size: 18),
                      label: const Text('Reset'),
                    ),
                  ],
                ),
              ],
            ),
          );

          final controls = Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.surfaceColor,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: theme.borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const ApSectionTitle(title: 'Transition style'),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    for (final s in ApDrawerStyle.values)
                      ChoiceChip(
                        label: Text(s.label),
                        selected: s == style,
                        onSelected: (_) => c.styles.select(s),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                const ApSectionTitle(title: 'Direction & layout'),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: <Widget>[
                    ChoiceChip(
                      label: const Text('Start'),
                      selected: c.direction == ApDrawerDirection.start,
                      onSelected: (_) =>
                          c.setDirection(ApDrawerDirection.start),
                    ),
                    ChoiceChip(
                      label: const Text('End'),
                      selected: c.direction == ApDrawerDirection.end,
                      onSelected: (_) => c.setDirection(ApDrawerDirection.end),
                    ),
                    FilterChip(
                      label: const Text('RTL layout'),
                      selected: c.rtl,
                      onSelected: c.setRtl,
                    ),
                    FilterChip(
                      label: const Text('Stagger items'),
                      selected: c.animateItems,
                      onSelected: c.setAnimateItems,
                    ),
                    FilterChip(
                      label: const Text('Dark mode'),
                      selected: c.dark,
                      onSelected: c.setDark,
                    ),
                    FilterChip(
                      label: const Text('Desktop rail (≥1200px)'),
                      selected: c.desktopRail,
                      onSelected: c.setDesktopRail,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    for (final p in ShowcasePalette.values)
                      ChoiceChip(
                        label: Text(p.label),
                        selected: c.palette == p,
                        onSelected: (_) => c.setPalette(p),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                const ApSectionTitle(title: 'Gesture & motion'),
                _SliderRow(
                  label: 'dragThreshold',
                  valueText: c.dragThreshold.toStringAsFixed(2),
                  value: c.dragThreshold,
                  min: 0.1,
                  max: 0.9,
                  onChanged: c.setDragThreshold,
                ),
                _SliderRow(
                  label: 'minFlingVelocity',
                  valueText: '${c.minFlingVelocity.round()} px/s',
                  value: c.minFlingVelocity,
                  min: 100,
                  max: 900,
                  onChanged: c.setMinFlingVelocity,
                ),
                _SliderRow(
                  label: 'drawerWidth',
                  valueText: '${(c.drawerWidthFraction * 100).round()}%',
                  value: c.drawerWidthFraction,
                  min: 0.5,
                  max: 0.85,
                  onChanged: c.setDrawerWidthFraction,
                ),
                _SliderRow(
                  label: 'animationDuration',
                  valueText: '${c.animationDurationMs} ms',
                  value: c.animationDurationMs.toDouble(),
                  min: 150,
                  max: 700,
                  onChanged: (v) => c.setAnimationDurationMs(v.round()),
                ),
                _SliderRow(
                  label: 'borderRadius',
                  valueText: '${c.borderRadius.round()} px',
                  value: c.borderRadius,
                  min: 0,
                  max: 40,
                  onChanged: c.setBorderRadius,
                ),
              ],
            ),
          );

          return ListView(
            padding: pagePadding(context),
            children: <Widget>[
              Text(
                'Drawer Playground',
                style: theme.textStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: theme.textColor,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Tune drag thresholds, fling velocity, direction, duration, and theme live—then copy the generated Dart snippet.',
                style: theme.textStyle(
                  fontSize: 14,
                  color: theme.mutedTextColor,
                ),
              ),
              const SizedBox(height: 20),
              if (wide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(flex: 4, child: preview),
                    const SizedBox(width: 20),
                    Expanded(flex: 6, child: controls),
                  ],
                )
              else ...<Widget>[preview, const SizedBox(height: 16), controls],
              const SizedBox(height: 20),
              CodeBlock(
                title: 'dart · generated config',
                code: _snippet(c, style),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.valueText,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final String valueText;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = ApDrawerTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SizedBox(height: 8),
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                label,
                style: theme.textStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: theme.textColor,
                ),
              ),
            ),
            Text(
              valueText,
              style: theme.textStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: theme.primaryColor,
              ),
            ),
          ],
        ),
        Slider(value: value, min: min, max: max, onChanged: onChanged),
      ],
    );
  }
}
