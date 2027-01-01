import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/ap_drawer_theme.dart';

/// An app bar with a logo area, a row of actions and an animated menu button.
///
/// Every part is optional, so nothing in this widget depends on a particular
/// brand, router or state management solution. On very wide screens the
/// content is limited to [maxContentWidth] and centered.
class ApTopBar extends StatelessWidget implements PreferredSizeWidget {
  /// Creates a top bar.
  const ApTopBar({
    this.logo,
    this.actions = const <Widget>[],
    this.onMenuTap,
    this.menuOpenListenable,
    this.maxContentWidth = 1200,
    this.horizontalPadding = 16,
    super.key,
  });

  /// The height of the bar.
  static const double height = 72;

  /// Widget shown at the start of the bar, such as a logo or a title. It may
  /// shrink when space is tight.
  final Widget? logo;

  /// Widgets shown before the menu button, for example [ApTopBarAction]s or
  /// a language button.
  final List<Widget> actions;

  /// Called when the menu button is tapped. The button is hidden when this is
  /// `null`.
  final VoidCallback? onMenuTap;

  /// Tells the menu button whether the drawer is open, so it can show a close
  /// icon. When `null` the button always shows the menu icon.
  final ValueListenable<bool>? menuOpenListenable;

  /// Widest the bar content may become before it is centered.
  final double maxContentWidth;

  /// Space between the bar content and the edges of its box. Match it to the
  /// padding of your page so the bar and the page line up.
  final double horizontalPadding;

  @override
  Size get preferredSize => const Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    final theme = ApDrawerTheme.of(context);

    return AppBar(
      backgroundColor: theme.surfaceColor,
      foregroundColor: theme.primaryColor,
      elevation: 0,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false,
      centerTitle: false,
      titleSpacing: 0,
      toolbarHeight: height,
      surfaceTintColor: Colors.transparent,
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              theme.surfaceColor,
              Color.lerp(theme.surfaceColor, theme.tileHoverColor, 0.5)!,
              theme.tileHoverColor,
            ],
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: theme.shadowColor.withValues(alpha: 0.07),
              blurRadius: 18,
              offset: const Offset(0, 5),
            ),
          ],
        ),
      ),
      shape: Border(bottom: BorderSide(color: theme.borderColor, width: 0.7)),
      title: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxContentWidth),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            child: Row(
              children: <Widget>[
                if (logo != null)
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: logo!,
                    ),
                  )
                else
                  const Spacer(),
                const SizedBox(width: 12),
                for (final action in actions) ...<Widget>[
                  action,
                  const SizedBox(width: 10),
                ],
                if (onMenuTap != null) _buildMenuButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMenuButton() {
    final listenable = menuOpenListenable;
    if (listenable == null) {
      return ApMenuButton(isOpen: false, onTap: onMenuTap!);
    }
    return ValueListenableBuilder<bool>(
      valueListenable: listenable,
      builder: (context, open, _) =>
          ApMenuButton(isOpen: open, onTap: onMenuTap!),
    );
  }
}

/// A square action button for [ApTopBar], with an optional unread badge.
class ApTopBarAction extends StatelessWidget {
  /// Creates an action button.
  const ApTopBarAction({
    required this.icon,
    required this.onTap,
    this.tooltip,
    this.badgeCount = 0,
    super.key,
  });

  /// Icon shown in the button.
  final IconData icon;

  /// Called when the button is tapped.
  final VoidCallback onTap;

  /// Text used as tooltip and accessibility label.
  final String? tooltip;

  /// Number shown in a badge. Nothing is shown when it is zero or negative.
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final theme = ApDrawerTheme.of(context);
    final radius = BorderRadius.circular(15);

    Widget button = SizedBox(
      width: 40,
      height: 40,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[theme.surfaceColor, theme.tileHoverColor],
                ),
                borderRadius: radius,
                border: Border.all(color: theme.surfaceColor, width: 1.2),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: theme.shadowColor.withValues(alpha: 0.12),
                    blurRadius: 10,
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
                  child: Center(
                    child: Icon(icon, size: 22, color: theme.mutedTextColor),
                  ),
                ),
              ),
            ),
          ),
          if (badgeCount > 0)
            PositionedDirectional(
              top: -6,
              end: -7,
              child: IgnorePointer(
                child: Container(
                  constraints: const BoxConstraints(
                    minWidth: 17,
                    minHeight: 17,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: theme.dangerColor,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: theme.surfaceColor, width: 1.5),
                  ),
                  child: Text(
                    badgeCount > 99 ? '99+' : '$badgeCount',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFFFFFFFF),
                      fontSize: 9,
                      height: 1.1,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );

    if (tooltip != null) {
      button = Tooltip(message: tooltip, child: button);
    }
    return Semantics(button: true, label: tooltip, child: button);
  }
}

/// The animated menu button that morphs between a menu and a close icon.
class ApMenuButton extends StatelessWidget {
  /// Creates a menu button.
  const ApMenuButton({
    required this.isOpen,
    required this.onTap,
    this.iconColor,
    super.key,
  });

  /// Whether the drawer is open. Shows the close icon when `true`.
  final bool isOpen;

  /// Called when the button is tapped.
  final VoidCallback onTap;

  /// Color of the icon. Chosen for contrast with the theme's primary color
  /// when `null`.
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final theme = ApDrawerTheme.of(context);
    final radius = BorderRadius.circular(14);

    return Semantics(
      button: true,
      label: isOpen ? 'Close menu' : 'Open menu',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[
                  Color.lerp(theme.primaryColor, theme.onPrimaryColor, 0.15)!,
                  theme.primaryColor,
                ],
              ),
              borderRadius: radius,
              border: Border.all(
                color: theme.onPrimaryColor.withValues(alpha: 0.22),
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: theme.primaryColor.withValues(alpha: 0.25),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                transitionBuilder: (child, animation) => RotationTransition(
                  turns: animation,
                  child: FadeTransition(opacity: animation, child: child),
                ),
                child: Icon(
                  isOpen ? Icons.close_rounded : Icons.menu_rounded,
                  key: ValueKey<bool>(isOpen),
                  color: iconColor ?? theme.onPrimaryColor,
                  size: 27,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
