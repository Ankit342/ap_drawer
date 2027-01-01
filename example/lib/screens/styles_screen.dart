import 'package:ap_drawer/ap_drawer.dart';
import 'package:material_ui/material_ui.dart';

import '../layout.dart';
import '../navigation.dart';
import '../state/showcase_state.dart';
import '../widgets/phone_preview.dart';
import 'showcase_shell.dart';

/// Filterable gallery with a live interactive phone preview for all 32 styles.
class StylesScreen extends StatefulWidget {
  /// Creates the styles gallery screen.
  const StylesScreen({super.key});

  @override
  State<StylesScreen> createState() => _StylesScreenState();
}

class _StylesScreenState extends State<StylesScreen> {
  ApDrawerStyleCategory? _category;
  String _query = '';
  final Map<ApDrawerStyle, GlobalKey<PhonePreviewState>> _previewKeys =
      <ApDrawerStyle, GlobalKey<PhonePreviewState>>{};

  GlobalKey<PhonePreviewState> _keyFor(ApDrawerStyle style) =>
      _previewKeys.putIfAbsent(style, GlobalKey<PhonePreviewState>.new);

  List<ApDrawerStyle> get _filtered {
    final q = _query.trim().toLowerCase();
    return <ApDrawerStyle>[
      for (final style in ApDrawerStyle.values)
        if ((_category == null || style.category == _category) &&
            (q.isEmpty ||
                style.label.toLowerCase().contains(q) ||
                style.description.toLowerCase().contains(q) ||
                style.category.label.toLowerCase().contains(q)))
          style,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final c = ShowcaseScope.of(context);
    final theme = ApDrawerTheme.of(context);
    final styles = _filtered;

    return ShowcaseShell(
      current: Destination.styles,
      body: CustomScrollView(
        slivers: <Widget>[
          SliverPadding(
            padding: pagePadding(context).copyWith(bottom: 12),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    '${ApDrawerStyle.values.length} Live Interactive Menu Previews',
                    style: theme.textStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: theme.textColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Every phone is a live mini-app: tap Play, tap the menu/card, switch tabs inside, or apply directly to the site menubar.',
                    style: theme.textStyle(
                      fontSize: 14,
                      color: theme.mutedTextColor,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    onChanged: (value) => setState(() => _query = value),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search_rounded),
                      hintText: c.t('search'),
                      isDense: true,
                      filled: true,
                      fillColor: theme.surfaceColor,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: theme.borderColor),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      ChoiceChip(
                        label: Text('All (${ApDrawerStyle.values.length})'),
                        selected: _category == null,
                        onSelected: (_) => setState(() => _category = null),
                      ),
                      for (final cat in ApDrawerStyleCategory.values)
                        ChoiceChip(
                          label: Text(
                            '${cat.label} (${ApDrawerStyle.values.where((s) => s.category == cat).length})',
                          ),
                          selected: _category == cat,
                          onSelected: (_) => setState(() => _category = cat),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: pagePadding(context).copyWith(top: 8),
            sliver: styles.isEmpty
                ? SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 48),
                      child: Center(
                        child: Text(
                          'No styles match "$_query".',
                          style: theme.textStyle(color: theme.mutedTextColor),
                        ),
                      ),
                    ),
                  )
                : SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 290,
                          childAspectRatio: 0.42,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 20,
                        ),
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final style = styles[index];
                      final previewKey = _keyFor(style);
                      return ValueListenableBuilder<ApDrawerStyle>(
                        valueListenable: c.styles,
                        builder: (context, current, _) {
                          final active = current == style;
                          return Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: theme.surfaceColor,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: active
                                    ? theme.primaryColor
                                    : theme.borderColor,
                                width: active ? 2 : 1,
                              ),
                            ),
                            child: Column(
                              children: <Widget>[
                                Expanded(
                                  child: PhonePreview(
                                    key: previewKey,
                                    style: style,
                                    direction: c.direction,
                                    dragThreshold: c.dragThreshold,
                                    minFlingVelocity: c.minFlingVelocity,
                                    selected: active,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: <Widget>[
                                    Expanded(
                                      child: Text(
                                        style.label,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700,
                                          color: theme.textColor,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: theme.tileHoverColor,
                                        borderRadius: BorderRadius.circular(99),
                                      ),
                                      child: Text(
                                        style.category.label,
                                        style: theme.textStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                          color: theme.mutedTextColor,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                SizedBox(
                                  width: double.infinity,
                                  height: 34,
                                  child: Text(
                                    style.description,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textStyle(
                                      fontSize: 11.5,
                                      color: theme.mutedTextColor,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: <Widget>[
                                    OutlinedButton(
                                      onPressed: () => previewKey.currentState
                                          ?.toggleDrawer(),
                                      style: OutlinedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.play_arrow_rounded,
                                        size: 18,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: active
                                          ? FilledButton(
                                              onPressed: () =>
                                                  ApDrawerShell.maybeOf(context)
                                                      ?.openDrawer(),
                                              child: const Text('Open Site'),
                                            )
                                          : OutlinedButton(
                                              onPressed: () =>
                                                  c.styles.select(style),
                                              child: const Text('Use'),
                                            ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    }, childCount: styles.length),
                  ),
          ),
        ],
      ),
    );
  }
}
