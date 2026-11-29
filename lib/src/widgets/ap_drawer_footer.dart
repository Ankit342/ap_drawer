import 'package:material_ui/material_ui.dart';

import '../theme/ap_drawer_theme.dart';

/// A raised card for the bottom of the drawer with a log-out button and an
/// optional version line.
class ApDrawerFooter extends StatelessWidget {
  /// Creates a footer card.
  const ApDrawerFooter({
    this.logoutLabel = 'Log out',
    this.onLogout,
    this.versionText,
    this.padding = const EdgeInsets.fromLTRB(14, 10, 14, 8),
    super.key,
  });

  /// Label of the log-out button.
  final String logoutLabel;

  /// Called when the log-out button is tapped. The button is hidden when this
  /// is `null`.
  final VoidCallback? onLogout;

  /// Text such as `Version 1.0.0`. Hidden when `null`.
  final String? versionText;

  /// Space around the card.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final theme = ApDrawerTheme.of(context);
    final radius = BorderRadius.circular(theme.panelRadius);

    return Padding(
      padding: padding,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: theme.surfaceColor,
          borderRadius: radius,
          border: Border.all(color: theme.borderColor),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: theme.shadowColor.withValues(alpha: 0.09),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (onLogout != null)
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onLogout,
                  borderRadius: BorderRadius.circular(theme.tileRadius),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(theme.tileRadius),
                      border: Border.all(
                        color: theme.dangerColor.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Icon(
                          Icons.logout_rounded,
                          size: 19,
                          color: theme.dangerColor,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          logoutLabel,
                          style: theme.textStyle(
                            fontWeight: FontWeight.w700,
                            color: theme.dangerColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            if (onLogout != null && versionText != null)
              const SizedBox(height: 12),
            if (versionText != null)
              Text(
                versionText!,
                style: theme.textStyle(
                  fontSize: 11,
                  color: theme.subtleTextColor,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
