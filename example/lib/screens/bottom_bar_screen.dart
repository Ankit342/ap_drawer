import 'package:ap_drawer/ap_drawer.dart';
import 'package:material_ui/material_ui.dart';

import '../layout.dart';
import '../navigation.dart';
import '../state/showcase_state.dart';
import '../widgets/code_block.dart';
import 'showcase_shell.dart';

/// Interactive showcase for [ApBottomBar] including RTL verification.
class BottomBarScreen extends StatefulWidget {
  /// Creates the bottom bar showcase screen.
  const BottomBarScreen({super.key});

  @override
  State<BottomBarScreen> createState() => _BottomBarScreenState();
}

class _BottomBarScreenState extends State<BottomBarScreen> {
  static const List<ApBottomBarItem> _allItems = <ApBottomBarItem>[
    ApBottomBarItem(
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
      label: 'Home',
    ),
    ApBottomBarItem(
      icon: Icons.explore_outlined,
      activeIcon: Icons.explore_rounded,
      label: 'Explore',
    ),
    ApBottomBarItem(
      icon: Icons.layers_outlined,
      activeIcon: Icons.layers_rounded,
      label: 'Styles',
    ),
    ApBottomBarItem(
      icon: Icons.tune_outlined,
      activeIcon: Icons.tune_rounded,
      label: 'Lab',
    ),
    ApBottomBarItem(
      icon: Icons.settings_outlined,
      activeIcon: Icons.settings_rounded,
      label: 'Settings',
    ),
  ];

  int _index = 0;
  int _itemCount = 3;
  bool _showLabel = true;
  bool _floating = true;
  bool _rtlPreview = true;
  double _cornerRadius = 24;

  @override
  Widget build(BuildContext context) {
    final c = ShowcaseScope.of(context);
    final theme = ApDrawerTheme.of(context);
    final items = _allItems.take(_itemCount).toList();
    if (_index >= items.length) {
      _index = items.length - 1;
    }

    final snippet =
        '''
Directionality(
  textDirection: TextDirection.${_rtlPreview ? 'rtl' : 'ltr'},
  child: ApBottomBar(
    currentIndex: $_index,
    onTap: (index) => setState(() => currentIndex = index),
    showLabel: $_showLabel,
    floating: $_floating,
    cornerRadius: ${_cornerRadius.round()},
    items: const <ApBottomBarItem>[
      // $_itemCount destinations
    ],
  ),
)''';

    return ShowcaseShell(
      current: Destination.bottomBar,
      body: ListView(
        padding: pagePadding(context),
        children: <Widget>[
          Text(
            'Animated Bottom Bar (RTL Fixed)',
            style: theme.textStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: theme.textColor,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Toggle RTL below and switch tabs to confirm the raised active pill always locks onto its matching destination (GitHub Issue #1).',
            style: theme.textStyle(fontSize: 14, color: theme.mutedTextColor),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 28, 16, 20),
            decoration: BoxDecoration(
              color: theme.surfaceColor,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: theme.borderColor),
            ),
            child: Column(
              children: <Widget>[
                Text(
                  'Active route: ${items[_index].label} (index $_index) · ${_rtlPreview ? 'RTL' : 'LTR'}',
                  style: theme.textStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: theme.primaryColor,
                  ),
                ),
                const SizedBox(height: 28),
                Directionality(
                  textDirection: _rtlPreview
                      ? TextDirection.rtl
                      : TextDirection.ltr,
                  child: ApBottomBar(
                    currentIndex: _index,
                    onTap: (i) => setState(() => _index = i),
                    showLabel: _showLabel,
                    floating: _floating,
                    useSafeArea: false,
                    cornerRadius: _cornerRadius,
                    items: items,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.surfaceColor,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: theme.borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const ApSectionTitle(title: 'Bar controls'),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: <Widget>[
                    FilterChip(
                      label: const Text('Right-to-left (RTL)'),
                      selected: _rtlPreview,
                      onSelected: (v) => setState(() => _rtlPreview = v),
                    ),
                    FilterChip(
                      label: const Text('Show labels'),
                      selected: _showLabel,
                      onSelected: (v) => setState(() => _showLabel = v),
                    ),
                    FilterChip(
                      label: const Text('Floating dock'),
                      selected: _floating,
                      onSelected: (v) => setState(() => _floating = v),
                    ),
                    OutlinedButton(
                      onPressed: () => c.setRtl(!c.rtl),
                      child: Text(
                        c.rtl ? 'Switch site to LTR' : 'Switch site to RTL',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Destinations: $_itemCount',
                  style: theme.textStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: theme.textColor,
                  ),
                ),
                Slider(
                  value: _itemCount.toDouble(),
                  min: 2,
                  max: 5,
                  divisions: 3,
                  onChanged: (v) => setState(() => _itemCount = v.round()),
                ),
                Text(
                  'Corner radius: ${_cornerRadius.round()} px',
                  style: theme.textStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: theme.textColor,
                  ),
                ),
                Slider(
                  value: _cornerRadius,
                  min: 0,
                  max: 34,
                  onChanged: (v) => setState(() => _cornerRadius = v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          CodeBlock(title: 'dart · ApBottomBar', code: snippet),
        ],
      ),
    );
  }
}
