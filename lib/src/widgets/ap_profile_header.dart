import 'package:material_ui/material_ui.dart';

import '../theme/ap_drawer_theme.dart';

/// A compact user card for the top of the drawer.
///
/// The avatar falls back to the initial of [name] when no [avatar] is given or
/// the image cannot be loaded.
class ApProfileHeader extends StatelessWidget {
  /// Creates a profile card.
  const ApProfileHeader({
    required this.name,
    this.subtitle,
    this.avatar,
    this.onTap,
    this.trailing,
    super.key,
  });

  /// The user's display name.
  final String name;

  /// Secondary line, such as an e-mail address or a role.
  final String? subtitle;

  /// Optional avatar image, for example a `NetworkImage`.
  final ImageProvider? avatar;

  /// Called when the card is tapped.
  final VoidCallback? onTap;

  /// Widget shown at the end of the card.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = ApDrawerTheme.of(context);
    final radius = BorderRadius.circular(theme.panelRadius);
    final initial = name.trim().isEmpty
        ? '?'
        : name.trim().substring(0, 1).toUpperCase();

    return Material(
      color: theme.surfaceColor,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: theme.borderColor),
          ),
          child: Row(
            children: <Widget>[
              CircleAvatar(
                radius: 25,
                backgroundColor: theme.primaryColor,
                backgroundImage: avatar,
                onBackgroundImageError: avatar == null ? null : (_, _) {},
                child: Text(
                  initial,
                  style: theme.textStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: theme.onPrimaryColor,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: theme.primaryColor,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textStyle(
                          fontSize: 12,
                          color: theme.mutedTextColor,
                        ),
                      ),
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}
