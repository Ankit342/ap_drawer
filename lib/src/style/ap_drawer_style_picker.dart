import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/ap_drawer.dart';
import '../theme/ap_drawer_theme.dart';
import 'ap_drawer_style_controller.dart';
import 'ap_drawer_style_info.dart';
import 'ap_drawer_style_preview.dart';

/// A grid of animated previews that lets the user choose a drawer style.
///
/// The picker has no scaffold of its own. Place it inside any scrollable page;
/// selecting a card calls [ApDrawerStyleController.select], so drawers that
/// listen to the same controller switch immediately.
class ApDrawerStylePicker extends StatelessWidget {
  /// Creates a style picker.
  const ApDrawerStylePicker({
    required this.controller,
    this.currentLabel = 'Current',
    this.hint = 'Pick how the side menu opens. Applies instantly.',
    this.crossAxisCount = 2,
    this.childAspectRatio = 0.72,
    super.key,
  });

  /// The controller that holds and receives the selected style.
  final ApDrawerStyleController controller;

  /// Word shown before the selected style name in the banner.
  final String currentLabel;

  /// Helper sentence shown in the banner.
  final String hint;

  /// Number of cards per row.
  final int crossAxisCount;

  /// Width-to-height ratio of each card.
  final double childAspectRatio;

  @override
  Widget build(BuildContext context) {
    final theme = ApDrawerTheme.of(context);

    return ValueListenableBuilder<ApDrawerStyle>(
      valueListenable: controller,
      builder: (context, selected, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _CurrentBanner(
              title: '$currentLabel: ${selected.label}',
              hint: hint,
              theme: theme,
            ),
            const SizedBox(height: 18),
            GridView.count(
              crossAxisCount: crossAxisCount,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: childAspectRatio,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: <Widget>[
                for (final style in ApDrawerStyle.values)
                  _StyleCard(
                    style: style,
                    selected: style == selected,
                    theme: theme,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      controller.select(style);
                    },
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _CurrentBanner extends StatelessWidget {
  const _CurrentBanner({
    required this.title,
    required this.hint,
    required this.theme,
  });

  final String title;
  final String hint;
  final ApDrawerTheme theme;

  @override
  Widget build(BuildContext context) {
    final white = theme.onPrimaryColor;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color.lerp(theme.primaryColor, white, 0.12)!,
            theme.primaryColor,
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: theme.primaryColor.withValues(alpha: 0.22),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.auto_awesome_motion_rounded,
              color: white,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: theme.textStyle(
                    color: white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  hint,
                  style: theme.textStyle(
                    color: white.withValues(alpha: 0.78),
                    fontSize: 12,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StyleCard extends StatelessWidget {
  const _StyleCard({
    required this.style,
    required this.selected,
    required this.theme,
    required this.onTap,
  });

  final ApDrawerStyle style;
  final bool selected;
  final ApDrawerTheme theme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(20);

    return Semantics(
      button: true,
      selected: selected,
      label: style.label,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: theme.surfaceColor,
          borderRadius: radius,
          border: Border.all(
            color: selected ? theme.primaryColor : theme.borderColor,
            width: selected ? 2 : 1,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: theme.shadowColor.withValues(
                alpha: selected ? 0.16 : 0.05,
              ),
              blurRadius: selected ? 16 : 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: radius,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Stack(
                      children: <Widget>[
                        Positioned.fill(
                          child: ApDrawerStylePreview(style: style),
                        ),
                        PositionedDirectional(
                          top: 6,
                          end: 6,
                          child: AnimatedScale(
                            scale: selected ? 1 : 0,
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOutBack,
                            child: Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                color: theme.primaryColor,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.check_rounded,
                                size: 15,
                                color: theme.onPrimaryColor,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    style.label,
                    style: theme.textStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: theme.primaryColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    style.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textStyle(
                      fontSize: 10.5,
                      color: theme.mutedTextColor,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
