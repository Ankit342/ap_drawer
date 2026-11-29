import 'package:material_ui/material_ui.dart';

import 'ap_drawer.dart';

/// A tappable row displayed in a [ApDrawer].
class ApDrawerItem extends StatelessWidget {
  /// Creates a drawer item.
  const ApDrawerItem({
    super.key,
    this.onPressed,
    this.text,
    this.icon,
    this.alias,
    this.page,
    this.closeOnTap = true,
    this.child,
  });

  /// Creates a drawer item that selects [page] when tapped.
  factory ApDrawerItem.initWithPage({
    Widget? text,
    Widget? child,
    Widget? icon,
    String? alias,
    GestureTapCallback? onPressed,
    bool closeOnTap = true,
    required Widget page,
  }) {
    return ApDrawerItem(
      alias: alias,
      closeOnTap: closeOnTap,
      icon: icon,
      onPressed: onPressed,
      page: page,
      text: text,
      child: child,
    );
  }

  /// Creates a page-selecting drawer item with an optional extra callback.
  factory ApDrawerItem.withPage({
    Widget? text,
    Widget? child,
    Widget? icon,
    String? alias,
    GestureTapCallback? onPressed,
    bool closeOnTap = true,
    required Widget page,
  }) {
    return ApDrawerItem.initWithPage(
      alias: alias,
      closeOnTap: closeOnTap,
      icon: icon,
      onPressed: onPressed,
      page: page,
      text: text,
      child: child,
    );
  }

  /// Custom callback invoked when the item is tapped.
  final GestureTapCallback? onPressed;

  /// Primary item label.
  final Widget? text;

  /// Optional leading icon.
  final Widget? icon;

  /// Optional stable identifier used by controller lookup APIs.
  final String? alias;

  /// Optional page selected when the item is tapped.
  final Widget? page;

  /// Whether selecting [page] also closes the containing drawer.
  final bool closeOnTap;

  /// Optional fully custom row. When set, every other field is ignored and
  /// this widget is displayed as is.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    if (child != null) return child!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: page == null && onPressed == null
              ? null
              : () {
                  final drawer = ApDrawer.of(context);
                  if (page != null) {
                    drawer?.setPage(page!);
                    if (closeOnTap) {
                      drawer?.close();
                    }
                  }
                  onPressed?.call();
                },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: <Widget>[
                if (icon != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: 16,
                      end: 8,
                    ),
                    child: icon,
                  ),
                ?text,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
