import 'package:material_ui/material_ui.dart';

import '../theme/ap_drawer_theme.dart';

/// A small caption with an accent bar, used to label a group of drawer items.
class ApSectionTitle extends StatelessWidget {
  /// Creates a section caption showing [title].
  const ApSectionTitle({
    required this.title,
    this.padding = const EdgeInsets.symmetric(horizontal: 8),
    super.key,
  });

  /// Text of the caption.
  final String title;

  /// Space around the caption.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final theme = ApDrawerTheme.of(context);
    return Padding(
      padding: padding,
      child: Row(
        children: <Widget>[
          Container(
            width: 4,
            height: 17,
            decoration: BoxDecoration(
              color: theme.highlightColor,
              borderRadius: BorderRadius.circular(8),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: theme.highlightColor.withValues(alpha: 0.3),
                  blurRadius: 7,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              title,
              style: theme.textStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: theme.mutedTextColor,
                letterSpacing: 1.1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
